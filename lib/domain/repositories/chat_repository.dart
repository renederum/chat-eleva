import 'dart:async';

import 'package:dartz/dartz.dart';

import '../entities/message_entity.dart';
import 'auth_repository.dart';

abstract class ChatRepository {
  Future<Either<Failure, MessageEntity>> sendMessage({
    required String toJid,
    required String body,
  });

  Stream<MessageEntity> get messageStream;

  List<MessageEntity> getMessagesForContact(String jid);
}
