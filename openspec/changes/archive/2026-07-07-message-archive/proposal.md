## Why

Messages are currently stored only in memory and lost on app restart, disconnect, or navigation away. Users cannot retrieve conversation history after restarting the app, and there is no way to sync historical messages from the server. This makes the app unusable for real-world communication where message history is essential.

## What Changes

- Add **local database** (SQLite via `sqflite`) for persistent message storage
- Add **post-login MAM (XEP-0313) history sync** to fetch archived messages from ejabberd
- Update `ChatRepository` to persist every sent/received message to the local database
- Update `ChatRepository` to load history from local DB on chat open, supplemented by MAM sync
- Update `ChatListBloc` to derive conversation list from persisted messages instead of in-memory only
- Update `ChatPage` to support loading older messages (pagination / scroll-to-top load-more)
- Add a `MessageEntity` status field (`sending`, `sent`, `failed`) to track delivery
- Add offline message queue with retry for failed sends

## Capabilities

### New Capabilities
- `message-archive`: Local persistence of messages via SQLite and server-side MAM (XEP-0313) history sync from ejabberd. Includes offline message queue with retry.

### Modified Capabilities
- `one-to-one-chat`: **BREAKING** — Message history is no longer session-only. `getMessagesForContact()` now returns paginated results from local DB. Messages now have delivery status (`sending`/`sent`/`failed`). The chat page gains a "load older" mechanism.
- `chat-list`: Conversation list is now derived from persisted messages rather than in-memory list. The last message preview persists across restarts.

## Impact

- **New dependencies**: `sqflite`, `path_provider` (for DB path), `path` (for join)
- **Data layer**: New `LocalMessageDataSource` (SQLite wrapper), updated `ChatRepositoryImpl`, new MAM sync service in `XmppService`
- **Domain layer**: Extended `MessageEntity` with `status` field; new `ChatFailure` subtype for send failures
- **Presentation layer**: ChatBloc pagination; ChatListBloc uses persisted data; offline retry UX (failed indicator, retry button)
- **Tests**: New local datasource tests, MAM sync tests, updated ChatBloc/ChatListBloc tests with DB mocking
