import 'dart:async';
import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:xmpp_stone/xmpp_stone.dart';

import '../../core/xmpp/xmpp_service.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  final XmppService _xmppService;
  final List<MessageEntity> _messages = [];
  final StreamController<MessageEntity> _messageController =
      StreamController<MessageEntity>.broadcast();
  StreamSubscription<MessageStanza>? _incomingSub;

  ChatRepositoryImpl(this._xmppService) {
    _incomingSub = _xmppService.messageStream.listen(_onIncomingMessage);
  }

  void _onIncomingMessage(MessageStanza stanza) {
    final from = stanza.fromJid?.userAtDomain ?? '';
    final to = stanza.toJid?.userAtDomain ?? '';
    final body = stanza.body ?? '';
    if (body.isEmpty) return;

    final currentJid = _xmppService.currentUserJid ?? '';
    final isOutgoing = from == currentJid;

    final message = MessageEntity(
      id: stanza.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      fromJid: from,
      toJid: to,
      body: body,
      timestamp: DateTime.now(),
      isOutgoing: isOutgoing,
    );
    _messages.add(message);
    _messageController.add(message);
  }

  @override
  Future<Either<Failure, MessageEntity>> sendMessage({
    required String toJid,
    required String body,
  }) async {
    try {
      final currentJid = _xmppService.currentUserJid ?? '';
      final message = MessageEntity(
        id: DateTime.now().millisecondsSinceEpoch.toString() +
            Random().nextInt(9999).toString(),
        fromJid: currentJid,
        toJid: toJid,
        body: body,
        timestamp: DateTime.now(),
        isOutgoing: true,
      );
      _messages.add(message);
      _messageController.add(message);
      _xmppService.sendMessage(toJid, body);
      return Right(message);
    } catch (e) {
      return Left(Failure('Failed to send message: $e'));
    }
  }

  @override
  Stream<MessageEntity> get messageStream => _messageController.stream;

  @override
  List<MessageEntity> getMessagesForContact(String jid) {
    return _messages
        .where((m) => m.fromJid == jid || m.toJid == jid)
        .toList();
  }

  void dispose() {
    _incomingSub?.cancel();
    _messageController.close();
  }
}
