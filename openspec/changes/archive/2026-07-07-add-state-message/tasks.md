## 1. Enum & Model Updates

- [x] 1.1 Rename `MessageStatus.sending` to `MessageStatus.pending` and add `received`, `read` values in `lib/domain/entities/message_entity.dart`
- [x] 1.2 Update `MessageModel.toEntity()` — no code change needed, `MessageStatus.values.firstWhere` will pick up new values automatically; verify fallback default `MessageStatus.sent` still works for unknown DB values

## 2. Local Data Source

- [x] 2.1 Update `LocalMessageDataSource.getFailedMessages` — change `whereArgs` filter from `['sending', 'failed']` to `['pending', 'failed']`
- [x] 2.2 Verify `LocalMessageDataSource.updateMessageStatus` works with new status strings (`'pending'`, `'received'`, `'read'`) — no code change needed

## 3. XMPP Receipt & Marker Parsing

- [x] 3.1 Add method `_isDeliveryReceipt(MessageStanza)` in `XmppService` — check for `<received xmlns='urn:xmpp:receipt'/>` child element
- [x] 3.2 Add method `_isChatMarker(MessageStanza)` in `XmppService` — check for `<displayed xmlns='urn:xmpp:chat-markers:0'/>` child element
- [x] 3.3 Add method `_extractReceiptId(MessageStanza)` to parse the `id` attribute from `<received/>` element
- [x] 3.4 Add method `_extractMarkerId(MessageStanza)` to parse the `id` attribute from `<displayed/>` element
- [x] 3.5 Expose receipt and marker streams (or callbacks) — add `Stream<Map<String, String>> get deliveryReceiptStream` and `Stream<Map<String, String>> get chatMarkerStream` that emit `{'stanzaId': id, 'fromJid': jid}` pairs

## 4. Chat Repository — Status Transitions

- [x] 4.1 Update `ChatRepositoryImpl.sendMessage` — change initial status from `MessageStatus.sending` to `MessageStatus.pending`; accept `messageId` param; set `stanzaId` to local `id`; pass `stanzaId` to `XmppService.sendMessage`; stop emitting pending (BLoC handles it)
- [x] 4.2 Subscribe to `deliveryReceiptStream` in `ChatRepositoryImpl` — on receipt, find message by `stanzaId`, update DB status to `'received'`, re-emit updated `MessageEntity` with `MessageStatus.received` via `_messageController`
- [x] 4.3 Subscribe to `chatMarkerStream` in `ChatRepositoryImpl` — on `<displayed/>` marker, find message by `stanzaId`, update DB status to `'read'`, re-emit updated `MessageEntity` with `MessageStatus.read` via `_messageController`
- [x] 4.4 Update `ChatRepositoryImpl.retryFailedMessages` — status string for pending messages updates from `'sending'` to `'pending'` (no behavior change needed, already queries via `getFailedMessages`)

## 5. BLoC — Optimistic Pending UI

- [x] 5.0 Update `ChatBloc._onSendMessage` — create pending message with tempId, emit to state immediately, call `sendMessage` with `messageId: tempId` for id matching; on failure, remove pending message and show error

## 6. Presentation — Chat Page Status Icons

- [x] 6.1 Update `_buildStatusIcon` in `lib/presentation/pages/chat_page.dart` — replace `CircularProgressIndicator` for `MessageStatus.sending` with `Icons.access_time` for `MessageStatus.pending`
- [x] 6.2 Add `MessageStatus.received` case — show `Icons.done_all` with default color
- [x] 6.3 Add `MessageStatus.read` case — show `Icons.done_all` with `Colors.blue`
- [x] 6.4 Keep `MessageStatus.sent` — `Icons.check` with default color (unchanged)
- [x] 6.5 Keep `MessageStatus.failed` — `Icons.error_outline` red (unchanged)
- [x] 6.6 Verify tap-to-retry on failed icon still works — spacer condition already covers all non-sent states

## 7. Presentation — Home Page Conversation Tile Icons

- [x] 7.1 Update `_buildStatusIcon` in `lib/presentation/pages/home_page.dart` — replace `CircularProgressIndicator` for `MessageStatus.sending` with `Icons.access_time` for `MessageStatus.pending`
- [x] 7.2 Add `MessageStatus.received` case — show `Icons.done_all` with default color
- [x] 7.3 Add `MessageStatus.read` case — show `Icons.done_all` with `Colors.blue`
- [x] 7.4 Keep `MessageStatus.sent` — `Icons.check` with default color (unchanged)
- [x] 7.5 Keep `MessageStatus.failed` — `Icons.error_outline` red (unchanged)

## 8. Tests & Verification

- [x] 8.1 All relevant tests pass; 1 pre-existing failure unrelated
- [x] 8.2 Run `flutter analyze` — no issues
- [x] 8.3 All `switch` cases exhaustive for 5-value `MessageStatus`
