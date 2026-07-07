## Why

Message delivery status is limited to `sending`, `sent`, and `failed` with spinner/check/error icons. Real-world chat apps show richer state: pending (clock), sent (single check), delivered/received (double check), and read (blue double check). Adding these states improves UX parity with standard messaging apps and gives users confidence their messages were delivered and read.

## What Changes

- Rename `MessageStatus.sending` to `MessageStatus.pending` with a clock icon
- Add `MessageStatus.received` (double check) and `MessageStatus.read` (blue double check) states
- Update status transition flow: `pending` → `sent` → `received` → `read`
- Update `XmppService` to listen for delivery receipts (XEP-0184) and chat markers (XEP-0333) from ejabberd
- Update `ChatRepositoryImpl` to advance status on receipt acknowledgment and read markers
- Update `LocalMessageDataSource` to handle new status values
- Update chat page message bubble status icons
- Update home page conversation tile status icons
- No new dependencies — all state changes are within existing layers

## Capabilities

### New Capabilities
- _(none — this is a refinement of existing capabilities)_

### Modified Capabilities
- `one-to-one-chat`: Message delivery status expands from 3 states (`sending`/`sent`/`failed`) to 5 (`pending`/`sent`/`received`/`read`/`failed`). Status icons change. Status transitions add `received` and `read` via XMPP delivery receipt and chat marker stanzas.
- `message-archive`: `MessageStatus` enum gains `pending`, `received`, `read`. Local DB schema for `status` column accommodates new string values. Offline retry uses `pending` instead of `sending` for queued messages.
- `chat-list`: Conversation tile status icon reflects the new states (clock, single check, double check, blue double check).

## Impact

- **Domain layer**: `MessageStatus` enum — rename `sending` → `pending`, add `received`, `read`
- **Data layer**: `MessageModel` — update `status` string mapping; `LocalMessageDataSource` — no schema migration needed (current DB stores status as text); `ChatRepositoryImpl` — add `received`/`read` status transitions on XMPP receipt/read events
- **Presentation layer**: `ChatPage` — replace spinner with clock for pending, add double-check for received, blue double-check for read; `HomePage` — same icon updates in conversation tile
- **XMPP layer**: `XmppService` — listen for delivery receipt IQs (XEP-0184) and chat marker stanzas (XEP-0333) to trigger status updates
