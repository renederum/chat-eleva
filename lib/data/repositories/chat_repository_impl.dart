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

  ChatRepositoryImpl(
    this._xmppService,
    this._localDataSource,
    this._mamSyncService,
  ) {
    _incomingSub = _xmppService.messageStream.listen(_onIncomingMessage);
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

  @override
  Future<Either<Failure, MessageEntity>> sendMessage({
    required String toJid,
    required String body,
  }) async {
    try {
      final currentJid = _xmppService.currentUserJid ?? '';
      final id = DateTime.now().millisecondsSinceEpoch.toString() +
          Random().nextInt(9999).toString();

      final message = MessageEntity(
        id: id,
        fromJid: currentJid,
        toJid: toJid,
        body: body,
        timestamp: DateTime.now(),
        isOutgoing: true,
        status: MessageStatus.sending,
      );

      final model = MessageModel.fromEntity(message, toJid);
      await _localDataSource.insertMessage(model);

      _messageController.add(message);

      try {
        _xmppService.sendMessage(toJid, body);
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
    return models.map((m) {
      final entity = m.toEntity();
      return ConversationData(
        partnerJid: m.partnerJid,
        lastMessage: entity,
      );
    }).toList();
  }

  @override
  Future<void> retryFailedMessages() async {
    final failed = await _localDataSource.getFailedMessages();
    for (final model in failed) {
      final entity = model.toEntity();
      try {
        _xmppService.sendMessage(model.partnerJid, entity.body);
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

  void dispose() {
    _incomingSub?.cancel();
    _mamSub?.cancel();
    _messageController.close();
  }
}
