import 'dart:async';

import 'package:dartz/dartz.dart';

import '../entities/message_entity.dart';
import 'auth_repository.dart';

abstract class ChatRepository {
  Future<Either<Failure, MessageEntity>> sendMessage({
    required String toJid,
    required String body,
    String? messageId,
  });

  Stream<MessageEntity> get messageStream;

  Future<List<MessageEntity>> getMessagesForContact(
    String jid, {
    int limit = 50,
    int offset = 0,
  });

  Future<List<ConversationData>> getConversations();

  Future<void> retryFailedMessages();

  Future<void> syncHistoryForContact(String jid);

  Future<void> markMessagesAsRead(String contactJid, String stanzaId);

  Future<void> markConversationAsRead(String contactJid);
}

class ConversationData {
  final String partnerJid;
  final MessageEntity lastMessage;
  final int unreadCount;

  const ConversationData({
    required this.partnerJid,
    required this.lastMessage,
    this.unreadCount = 0,
  });
}
