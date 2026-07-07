## Context

Current `MessageStatus` enum has three values: `sending`, `sent`, `failed`. Messages are tracked locally via SQLite (`status` column as text). The `incomingStanzasStream` from `xmpp_stone` provides raw XMPP stanzas, and `MessageHandler.sendMessage()` handles outbound messages. No delivery receipt or chat marker processing exists.

ejabberd supports XEP-0184 (Message Delivery Receipts) and XEP-0333 (Chat Markers) — standard XMPP extensions. `xmpp_stone` does not expose dedicated handlers for these, but their stanzas appear in the `inStanzasStream` and can be parsed manually.

## Goals / Non-Goals

**Goals:**
- Expand `MessageStatus` enum from 3 states to 5: `pending`, `sent`, `received`, `read`, `failed`
- Map status to icons: pending → clock, sent → single check, received → double check, read → blue double check, failed → error (keep existing)
- Parse incoming XEP-0184 delivery receipt stanzas to advance `sent` → `received`
- Parse incoming XEP-0333 `displayed` chat markers to advance `received` → `read`
- Update `getFailedMessages` query to use `pending` instead of `sending`
- Update UI in chat page and home page conversation tiles

**Non-Goals:**
- Sending delivery receipts for incoming messages (server handles these for ejabberd)
- Sending chat markers for incoming messages (future change)
- Multi-device read state sync (server-side only for now)
- UI read receipts display ("Seen at 10:42") — status icon only
- Any new dependencies or schema migrations

## Decisions

1. **Parse delivery receipts and chat markers from raw stanza stream**.
   `xmpp_stone`'s `MessageHandler` does not expose receipt/marker callbacks. The `inStanzasStream` already delivers all stanzas; we filter for `<message>` stanzas containing `<received xmlns='urn:xmpp:receipt'/>` (XEP-0184) or `<displayed xmlns='urn:xmpp:chat-markers:0'/>` (XEP-0333). These are matched to the local message by stanza ID, then the status is updated in DB and re-emitted via the message stream.

2. **No enum rename migration — use `pending` going forward**.
   Old DB rows with `status = 'sending'` will not match `MessageStatus.pending.name` which is `'pending'`. The `MessageModel.toEntity()` fallback defaults unknown statuses to `sent`, so old `sending` rows appear as `sent`. Acceptable since this is a development-phase app with no production data. We update the string used when saving new messages and update `getFailedMessages` to query `'pending'` instead of `'sending'`.

3. **Status transitions are driven by XMPP stanzas only**.
   - `pending`: set immediately on local persistence before send (replaces `sending`)
   - `sent`: set after `_xmppService.sendMessage()` succeeds
   - `received`: set when a delivery receipt stanza is received from the server for the sent message
   - `read`: set when a chat marker `<displayed/>` stanza is received for a received message
   - Transitions only go forward; a message at `read` stays `read`

4. **Status update re-emission via StreamController**.
   When a delivery receipt or chat marker updates a message's status, the updated `MessageEntity` is pushed to `_messageController` so both `ChatBloc` and `ChatListBloc` react to the change. This matches the existing pattern used in `sendMessage`.

5. **Icons**:
   - pending: `Icons.access_time` (clock)
   - sent: `Icons.check` (single checkmark) — existing, keep
   - received: `Icons.done_all` (double checkmark)
   - read: `Icons.done_all` with `Colors.blue` tint
   - failed: `Icons.error_outline` red — existing, keep

## Risks / Trade-offs

- **XEP-0184/0333 support varies by server** → ejabberd supports both. If the server does not send receipts, messages stay at `sent` forever. No functional regression.
- **Stanza ID matching is fragile** → The receipt `<message>` references the original stanza by `<received id='...'/>`. We use the local message `id` (millis-based) which differs from the actual XMPP stanza ID. Mitigation: store the actual XMPP stanza ID returned by `MessageHandler.sendMessage()` (or extract from the outbound stanza's `id` attribute) in `stanzaId`. Use `stanzaId` to match receipts. Update `sendMessage` to capture and store the XMPP stanza ID.
- **Race condition: receipt arrives before DB write** → Incoming stanzas are processed sequentially; the receipt will arrive after the send response, so by the time the receipt is parsed, the DB already has the row. Low risk.
- **`pending` query filter** → `getFailedMessages` currently queries `'sending'` and `'failed'`. After rename, query `'pending'` and `'failed'`. If old DB rows have `'sending'`, they are silently excluded from retry. Acceptable for dev-phase app.
