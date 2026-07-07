## 1. Dependencies & Models

- [x] 1.1 Add `sqflite`, `path_provider`, and `path` to `pubspec.yaml` and run `flutter pub get`
- [x] 1.2 Add `MessageStatus` enum (`sending`, `sent`, `failed`) to `lib/domain/entities/message_entity.dart`
- [x] 1.3 Add `stanzaId` field to `MessageEntity` and update `Equatable` props
- [x] 1.4 Create `MessageModel` in `lib/data/models/message_model.dart` with `fromEntity`, `toEntity`, `toMap`, `fromMap` for SQLite row mapping

## 2. Local Database Layer

- [x] 2.1 Create `LocalMessageDataSource` in `lib/data/datasources/local_message_datasource.dart` with `openDb`, `closeDb`, table creation for `messages` (columns: id, stanzaId, fromJid, toJid, partnerJid, body, timestamp, isOutgoing, status)
- [x] 2.2 Implement `insertMessage` in `LocalMessageDataSource`
- [x] 2.3 Implement `updateMessageStatus` in `LocalMessageDataSource`
- [x] 2.4 Implement `getMessagesForContact` with pagination (limit + offset) in `LocalMessageDataSource`
- [x] 2.5 Implement `getConversations` (aggregate query per partnerJid) in `LocalMessageDataSource`
- [x] 2.6 Implement `getFailedMessages` for offline retry in `LocalMessageDataSource`
- [x] 2.7 Register `LocalMessageDataSource` singleton in `get_it` DI

## 3. MAM Sync Service

- [x] 3.1 Add MAM query method to `XmppService` — send MAM IQ (XEP-0313 `urn:xmpp:mam:2`) for a given JID with RSM pagination
- [x] 3.2 Add MAM result handler in `XmppService` — parse MAM result stanzas into `MessageEntity` objects
- [x] 3.3 Add method to check server MAM support via `MessageArchiveManager.enabled`
- [x] 3.4 Create `MamSyncService` in `lib/data/services/mam_sync_service.dart` that orchestrates MAM queries, deduplication, and local DB insertion

## 4. Update Chat Repository

- [x] 4.1 Update `ChatRepository` interface — add `status` to send return, add pagination to `getMessagesForContact`, add `getConversations`, add `retryFailedMessages`
- [x] 4.2 Update `ChatRepositoryImpl.sendMessage` — persist message locally with status `sending` first, send via XMPP, update to `sent` on success or `failed` on error
- [x] 4.3 Update `ChatRepositoryImpl._onIncomingMessage` — persist incoming message to local DB with status `sent`
- [x] 4.4 Update `ChatRepositoryImpl.getMessagesForContact` — load paginated results from `LocalMessageDataSource`
- [x] 4.5 Implement `getConversations` in `ChatRepositoryImpl` — delegate to `LocalMessageDataSource.getConversations`
- [x] 4.6 Implement `retryFailedMessages` in `ChatRepositoryImpl` — iterate failed messages, resend, update status
- [x] 4.7 On login, trigger `retryFailedMessages` + lightweight MAM sync of last N messages per conversation

## 5. Update Chat BLoC

- [x] 5.1 Add `LoadOlderMessages` event to `ChatBloc` with pagination support
- [x] 5.2 Update `ChatBloc._onLoadMessages` — load initial batch from local DB, then trigger MAM sync
- [x] 5.3 Update `ChatBloc._onMessageReceived` — handle status field from new message events
- [x] 5.4 Add `ChatBloc._onLoadOlderMessages` — load next batch from repo and prepend to existing list
- [x] 5.5 Update `ChatState` to include `hasMore` flag and loading indicator for pagination

## 6. Update Chat List BLoC

- [x] 6.1 Update `ChatListBloc._onLoadChats` — derive conversations from `getConversations` (persisted) instead of per-contact iteration
- [x] 6.2 Update `ChatListBloc._onMessageReceived` — update conversation tile in-place (move to top, update preview, update status icon)

## 7. Update Chat Page UI

- [x] 7.1 Add scroll-to-top detection with `ScrollController` to trigger `LoadOlderMessages`
- [x] 7.2 Add "loading older messages" indicator at top of message list
- [x] 7.3 Add delivery status icons per message bubble (spinner for `sending`, checkmark for `sent`, error icon for `failed`)
- [x] 7.4 Add tap handler on failed icon to retry single message
- [x] 7.5 Add "No more messages" text when `hasMore` is false

## 8. Update Home Page UI

- [x] 8.1 Update conversation tile to show delivery status icon for last outgoing message
- [x] 8.2 Ensure conversation tiles render from persisted data (no empty state after restart with history)

## 9. Tests

- [x] 9.1 Write unit tests for `LocalMessageDataSource` (insert, update, query, pagination, conversations aggregate)
- [x] 9.2 Write unit tests for `MamSyncService` (MAM query, deduplication, error fallback)
- [x] 9.3 Update `ChatRepositoryImpl` tests — mock `LocalMessageDataSource`, test persistence flow, send status, retry
- [x] 9.4 Update `ChatBloc` tests — test pagination load, status updates, MAM sync trigger
- [x] 9.5 Update `ChatListBloc` tests — test conversations derived from persisted data, status icon data
- [x] 9.6 Run `flutter test` and fix any failures

## 10. Verification

- [x] 10.1 Run `flutter analyze` and fix any lint issues
