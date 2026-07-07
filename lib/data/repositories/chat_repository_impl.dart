import 'dart:async';
import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:xmpp_stone/xmpp_stone.dart';

import '../../core/xmpp/xmpp_service.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/local_message_datasource.dart';
import '../models/message_model.dart';
import '../services/mam_sync_service.dart';

class ChatRepositoryImpl implements ChatRepository {
  final XmppService _xmppService;
  final LocalMessageDataSource _localDataSource;
  final MamSyncService _mamSyncService;
  final StreamController<MessageEntity> _messageController =
      StreamController<MessageEntity>.broadcast();
  StreamSubscription<MessageStanza>? _incomingSub;
  StreamSubscription<MessageEntity>? _mamSub;
  StreamSubscription<Map<String, String>>? _receiptSub;
  StreamSubscription<Map<String, String>>? _markerSub;

  ChatRepositoryImpl(
    this._xmppService,
    this._localDataSource,
    this._mamSyncService,
  ) {
    _incomingSub = _xmppService.messageStream.listen(_onIncomingMessage);
    _receiptSub = _xmppService.deliveryReceiptStream.listen(_onDeliveryReceipt);
    _markerSub = _xmppService.chatMarkerStream.listen(_onChatMarker);
  }

  void startMamSync() {
    _mamSyncService.startListening();
  }

  void _onIncomingMessage(MessageStanza stanza) {
    final from = stanza.fromJid?.userAtDomain ?? '';
    final to = stanza.toJid?.userAtDomain ?? '';
    final body = stanza.body ?? '';
    if (body.isEmpty) return;

    final currentJid = _xmppService.currentUserJid ?? '';
    final isOutgoing = from == currentJid;
    if (isOutgoing) return;
    final stanzaId = stanza.id;

    if (stanzaId != null) {
      _xmppService.sendDeliveryReceipt(from, stanzaId);
    }

    final message = MessageEntity(
      id: stanzaId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      stanzaId: stanzaId,
      fromJid: from,
      toJid: to,
      body: body,
      timestamp: DateTime.now(),
      isOutgoing: isOutgoing,
      status: MessageStatus.sent,
    );

    final partnerJid = isOutgoing ? to : from;
    final model = MessageModel.fromEntity(message, partnerJid);
    _localDataSource.insertMessage(model);

    _messageController.add(message);
  }

  Future<void> _onDeliveryReceipt(Map<String, String> data) async {
    final stanzaId = data['stanzaId'] ?? '';
    if (stanzaId.isEmpty) return;
    final model = await _localDataSource.getMessageByStanzaId(stanzaId);
    if (model == null) return;
    await _localDataSource.updateMessageStatus(model.id, 'received');
    final updated = model.toEntity().copyWith(status: MessageStatus.received);
    _messageController.add(updated);
  }

  Future<void> _onChatMarker(Map<String, String> data) async {
    final stanzaId = data['stanzaId'] ?? '';
    if (stanzaId.isEmpty) return;
    final model = await _localDataSource.getMessageByStanzaId(stanzaId);
    if (model == null) return;
    await _localDataSource.updateMessageStatus(model.id, 'read');
    final updated = model.toEntity().copyWith(status: MessageStatus.read);
    _messageController.add(updated);
  }

  @override
  Future<Either<Failure, MessageEntity>> sendMessage({
    required String toJid,
    required String body,
    String? messageId,
  }) async {
    try {
      final currentJid = _xmppService.currentUserJid ?? '';
      final id = messageId ?? DateTime.now().millisecondsSinceEpoch.toString() +
          Random().nextInt(9999).toString();

      final message = MessageEntity(
        id: id,
        stanzaId: id,
        fromJid: currentJid,
        toJid: toJid,
        body: body,
        timestamp: DateTime.now(),
        isOutgoing: true,
        status: MessageStatus.pending,
      );

      final model = MessageModel.fromEntity(message, toJid);
      await _localDataSource.insertMessage(model);

      try {
        _xmppService.sendMessage(toJid, body, stanzaId: id);
        await _localDataSource.updateMessageStatus(id, 'sent');
        final updated = message.copyWith(status: MessageStatus.sent);
        _messageController.add(updated);
        return Right(updated);
      } catch (e) {
        final failed = message.copyWith(status: MessageStatus.failed);
        await _localDataSource.updateMessageStatus(id, 'failed');
        _messageController.add(failed);
        return Left(Failure('Failed to send message: $e'));
      }
    } catch (e) {
      return Left(Failure('Failed to send message: $e'));
    }
  }

  @override
  Stream<MessageEntity> get messageStream => _messageController.stream;

  @override
  Future<List<MessageEntity>> getMessagesForContact(
    String jid, {
    int limit = 50,
    int offset = 0,
  }) async {
    final models = await _localDataSource.getMessagesForContact(
      jid,
      limit: limit,
      offset: offset,
    );
    return models.map((m) => m.toEntity()).toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
  }

  @override
  Future<List<ConversationData>> getConversations() async {
    final models = await _localDataSource.getConversations();
    final unreadCounts = await _localDataSource.getAllUnreadCounts();
    return models.map((m) {
      final entity = m.toEntity();
      return ConversationData(
        partnerJid: m.partnerJid,
        lastMessage: entity,
        unreadCount: unreadCounts[m.partnerJid] ?? 0,
      );
    }).toList();
  }

  @override
  Future<void> retryFailedMessages() async {
    final failed = await _localDataSource.getFailedMessages();
    for (final model in failed) {
      final entity = model.toEntity();
      try {
        _xmppService.sendMessage(model.partnerJid, entity.body, stanzaId: entity.stanzaId);
        await _localDataSource.updateMessageStatus(model.id, 'sent');
        final updated = entity.copyWith(status: MessageStatus.sent);
        _messageController.add(updated);
      } catch (_) {
        // leave as failed
      }
    }
  }

  @override
  Future<void> syncHistoryForContact(String jid) async {
    await _mamSyncService.syncForContact(jid);
  }

  Future<void> loadOlderMessages(String jid, {required String beforeId}) async {
    await _mamSyncService.syncOlderMessages(jid: jid, beforeId: beforeId);
  }

  @override
  Future<void> markMessagesAsRead(String contactJid, String stanzaId) async {
    _xmppService.sendChatMarker(contactJid, stanzaId);
  }

  @override
  Future<void> markConversationAsRead(String contactJid) async {
    await _localDataSource.markIncomingAsRead(contactJid);
    final messages = await _localDataSource.getMessagesForContact(
      contactJid,
      limit: 50,
    );
    for (final model in messages) {
      if (model.isOutgoing == 0 && model.status == 'read') {
        final entity = model.toEntity();
        _messageController.add(entity);
      }
    }
  }

  void dispose() {
    _incomingSub?.cancel();
    _mamSub?.cancel();
    _receiptSub?.cancel();
    _markerSub?.cancel();
    _messageController.close();
  }
}
