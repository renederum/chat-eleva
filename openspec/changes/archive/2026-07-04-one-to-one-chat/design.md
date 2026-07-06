## Context

Current state after login: `/home` shows a welcome screen with a FAB to `/contacts`. The contacts page lists contacts but tapping does nothing. There is no messaging capability. `xmpp_stone` is already a dependency but only used for roster management. It provides `MessageHandler`, `ChatManager`, `MessageStanza`, and a `messagesStream` for real-time messaging.

## Goals / Non-Goals

**Goals:**
- Rewrite `/home` as a chat list showing contacts sorted by most recent message activity
- Add `/chat/:jid` route for one-to-one real-time messaging
- Enable sending and receiving XMPP chat messages
- Tapping a contact (from contacts page or chat list) opens the chat page
- In-memory message state (no persistence)

**Non-Goals:**
- MAM history sync (future)
- File/media transfer (future)
- Group chat (future)
- Push notifications (future)
- E2E encryption (future)

## Decisions

1. **ChatManager from xmpp_stone** over raw MessageHandler — `ChatManager` provides per-conversation `Chat` objects with `newMessageStream` and `sendMessage()`. It handles routing incoming stanzas to the right conversation automatically. `XmppService` will expose `ChatManager`-based methods.
2. **Global message stream for chat list** — `XmppService` exposes a `messageStream` that emits `(fromJid, body, timestamp)` for all messages (incoming and outgoing). `ChatListBloc` subscribes to this to build the conversation list on the home page.
3. **ChatBloc per conversation** — Each chat page creates a `ChatBloc` scoped to that JID via `BlocProvider.value`. The bloc filters the global message stream for its JID. Messages are held in the bloc state (in-memory).
4. **Home page loads contacts** — The chat list (home) leverages the existing `ContactsRepository` to get the user's roster. Contacts with messages appear with a last-message preview; contacts without messages appear with a prompt to start chatting.

## Decisions (continued)

5. **GoRouter path parameter** — Route `/chat/:jid` with `jid` as a path parameter. The `ChatPage` extracts it and creates the `ChatBloc` for that conversation.
6. **No separate ChatDataSource** — `ChatRepositoryImpl` talks directly to `XmppService` (which already wraps the XMPP connection). A separate datasource layer adds indirection without benefit at this scale.

## Risks / Trade-offs

- **Memory-only messages** → Messages are lost on app restart. Acceptable until MAM sync is implemented.
- **ChatListBloc duplicates contact loading** → The home page reuses `ContactsRepository` to load contacts independently from `ContactsBloc`. Slight redundancy but keeps blocs decoupled.
- **Bloc lifecycle** → `ChatBloc` is created per chat page visit and disposed when leaving. Message history is not preserved across navigation. Mitigation: the global message stream in `XmppService` could buffer messages in a simple map for the session.
