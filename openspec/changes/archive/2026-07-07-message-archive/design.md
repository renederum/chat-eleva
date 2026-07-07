## Context

The current chat implementation stores all messages in an in-memory `List<MessageEntity>` inside `ChatRepositoryImpl`. Messages are lost on app restart, disconnect, or navigation. The XMPP server (ejabberd) supports MAM (XEP-0313) but it is not used. There is no local database, no offline queue, and no message delivery tracking.

The app uses Clean Architecture with `get_it` DI, `flutter_bloc` for state, and `dartz` for error handling. No codegen/build_runner is used. `sqflite` is the natural choice for local storage given the Flutter ecosystem (no Hive/Drift in `pubspec.yaml`).

## Goals / Non-Goals

**Goals:**
- Persist all sent and received messages to a local SQLite database
- Fetch historical messages from ejabberd via MAM (XEP-0313) after login and on chat open
- Load persisted messages on chat open with pagination (older messages loaded on scroll-to-top)
- Track message delivery status: `sending`, `sent`, `failed`
- Queue failed outgoing messages and retry when connectivity resumes
- Derive conversation list from persisted messages so last-message preview survives restart

**Non-Goals:**
- Full MAM sync of all conversations (sync only the chat being viewed, with background sync for others)
- End-to-end encryption (not on roadmap)
- File/image transfer persistence (future work)
- Multi-device sync (MAM already provides this via server)
- Search across messages (future work)

## Decisions

1. **Local database: `sqflite`** over Hive or Drift.
   - `sqflite` is mature, lightweight, SQL-based, and well-suited for relational message data (messages, conversations, status).
   - No codegen required (unlike Drift), aligning with the project's no-build_runner policy.
   - A `LocalMessageDataSource` class encapsulates all SQLite operations; no direct SQL in repositories.

2. **MAM sync strategy: Lazy + background**.
   - On chat open: query MAM for messages more recent than the last known message timestamp for that JID, plus paginated older messages if the user scrolls up.
   - On login: trigger a lightweight MAM sync (last N messages per conversation) to update all conversation previews.
   - ejabberd's MAM implementation (`mod_mam`) supports `urn:xmpp:mam:2` with RSM (Result Set Management) for pagination.

3. **Message entity: Add `status` and `stanzaId` fields**.
   - `status`: `MessageStatus` enum with `sending`, `sent`, `failed`.
   - `stanzaId`: the XMPP stanza ID (from MAM or sent stanza) for deduplication during MAM sync.
   - A local-only `id` (UUID) stays for DB primary key.

4. **Offline queue: Outbox table in SQLite**.
   - Messages with status `sending` or `failed` are stored in the messages table with `isOutgoing=true`.
   - On connectivity restore or app start, `ChatRepositoryImpl` retries all `failed`/`sending` outgoing messages.
   - Retry uses exponential backoff (3 attempts max), then stays `failed`.

5. **Pagination: Cursor-based via local DB**.
   - `getMessagesForContact(jid, beforeId, limit)` returns messages older than `beforeId`.
   - The UI triggers load when the user scrolls to the top of the list and older messages exist locally or on the server.

6. **ChatList derivation: Aggregate query on messages table**.
   - Instead of iterating contacts and calling `getMessagesForContact` per contact, do a single SQL query: `SELECT jid, MAX(timestamp), body, isOutgoing FROM messages GROUP BY partnerJid ORDER BY MAX(timestamp) DESC`.

## Risks / Trade-offs

- **MAM ID deduplication complexity** → Messages from MAM may overlap with locally-sent/received messages. Mitigation: match on `stanzaId` + `jid` before insert; use `INSERT OR IGNORE` with a unique constraint on `(partnerJid, stanzaId)`.
- **SQLite thread safety** → `sqflite` runs on a background isolate, but BLoC streams emit on the main thread. Mitigation: all DB writes use `await`, reads are synchronous from the repository's perspective with proper `Database` access serialization.
- **MAM not available on all servers** → Currently only targeting ejabberd. If MAM fails (timeout/error/feature-not-available), fall back to local-only storage and skip server sync.
- **Storage growth** → Unbounded message storage could grow large. Mitigation: a future task can add a configurable retention policy (e.g., keep last 6 months). Not in scope for this change.
