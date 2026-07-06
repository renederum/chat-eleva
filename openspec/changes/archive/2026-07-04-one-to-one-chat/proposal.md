## Why

The app currently has no way for users to actually chat. After login, users see a welcome screen and can view their contacts, but cannot send messages. Home should show recent conversations (chat list) instead of a blank welcome page.

## What Changes

- Home page (`/home`) becomes a chat list showing recent conversations, sorted by most recent message
- Add a chat page (`/chat/:jid`) for one-to-one messaging
- Tapping a contact navigates to the chat page instead of being static
- Chat messages are sent and received in real-time via XMPP (xmpp_stone)
- Messages are held in memory during the session (no persistence beyond MAM sync in future)

## Capabilities

### New Capabilities
- `chat-list`: Displays recent conversations sorted by last message time. Acts as the home screen. Shows contact avatar, name, last message preview, and timestamp. Empty state when no conversations exist.
- `one-to-one-chat`: Real-time messaging screen between two users. Shows message history for the current session. Input bar with send button. Messages appear in a scrollable list with sender differentiation.

### Modified Capabilities
- `user-auth`: After login, navigate to `/home` (chat list) instead of the current welcome screen
- `<existing-name>`: Contacts page — tapping a contact navigates to `/chat/:jid` instead of being a static list tile

## Impact

- `lib/presentation/pages/home_page.dart` — rewrite from welcome screen to chat list
- `lib/presentation/pages/contacts_page.dart` — add tap handler on contact tiles to navigate to `/chat/:jid`
- New files: chat page, chat bloc, chat repository, chat data source, message entity
- `lib/core/xmpp/xmpp_service.dart` — add message sending/receiving methods
- `lib/core/di/injection.dart` — register new dependencies
- `lib/main.dart` — add `/chat/:jid` route
- `pubspec.yaml` — no new dependencies needed (xmpp_stone already included)
