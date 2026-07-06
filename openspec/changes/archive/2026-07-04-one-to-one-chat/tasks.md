## 1. Domain Layer — Message Entity & Chat Repository

- [x] 1.1 Create `lib/domain/entities/message_entity.dart` with fields: id, fromJid, toJid, body, timestamp, isOutgoing
- [x] 1.2 Create `lib/domain/repositories/chat_repository.dart` with methods: sendMessage, messageStream, getMessagesForContact

## 2. Data Layer — XMPP Messaging & Repository Impl

- [x] 2.1 Add message sending/receiving to `XmppService`: `sendMessage(Jid to, String text)`, expose `messageStream` from ChatManager or MessageHandler
- [x] 2.2 Create `lib/data/repositories/chat_repository_impl.dart` implementing ChatRepository via XmppService
- [x] 2.3 Register ChatRepository and ChatBloc/ChatListBloc in `lib/core/di/injection.dart`

## 3. Presentation — Chat Bloc

- [x] 3.1 Create `chat_event.dart` with events: SendMessage(text), LoadMessages(contactJid), IncomingMessage(message)
- [x] 3.2 Create `chat_state.dart` with states: ChatInitial, ChatLoaded(messages, contactJid), ChatFailure
- [x] 3.3 Create `chat_bloc.dart` — handles SendMessage via repository, listens to messageStream for incoming, maintains message list in state

## 4. Presentation — Chat List Bloc

- [x] 4.1 Create `chat_list_event.dart` with events: LoadChats, MessageReceived
- [x] 4.2 Create `chat_list_state.dart` with states: ChatListInitial, ChatListLoading, ChatListLoaded(conversations), ChatListFailure
- [x] 4.3 Create `chat_list_bloc.dart` — loads contacts, subscribes to global message stream, builds sorted conversation list

## 5. UI — Chat Page

- [x] 5.1 Create `lib/presentation/pages/chat_page.dart` with Scaffold, AppBar (contact name + back), message list, input bar
- [x] 5.2 Implement message bubble widget (right-aligned for outgoing, left for incoming)
- [x] 5.3 Implement auto-scroll-to-bottom on new messages
- [x] 5.4 Implement send button (disabled when empty) and text input

## 6. UI — Home Page as Chat List

- [x] 6.1 Rewrite `home_page.dart`: replace welcome body with conversation list loaded from ChatListBloc
- [x] 6.2 Implement conversation tile (avatar, name, last message preview, timestamp)
- [x] 6.3 Show loading state and empty state ("No conversations yet")
- [x] 6.4 Keep FAB (→ /contacts), app bar with logout

## 7. Routing & Navigation

- [x] 7.1 Add `/chat/:jid` route to goRouter in `main.dart`, provide ChatBloc and ChatListBloc
- [x] 7.2 Update `contacts_page.dart` — add tap handler on contact ListTile to navigate to `/chat/<jid>`
- [x] 7.3 Verify all navigation flows: login → home (chat list), tap conversation → chat, contacts → chat, back → home

## 8. Tests

- [x] 8.1 Unit test ChatBloc — send message, receive message, failure
- [x] 8.2 Unit test ChatListBloc — load chats, message updates conversation list
- [x] 8.3 Widget test ChatPage — message rendering, input, send
- [x] 8.4 Widget test HomePage (chat list) — conversations render, empty state, tap navigation
