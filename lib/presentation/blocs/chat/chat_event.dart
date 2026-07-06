import 'package:equatable/equatable.dart';

import '../../../domain/entities/message_entity.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class LoadMessages extends ChatEvent {
  final String contactJid;

  const LoadMessages({required this.contactJid});

  @override
  List<Object?> get props => [contactJid];
}

class LoadOlderMessages extends ChatEvent {
  const LoadOlderMessages();

  @override
  List<Object?> get props => [];
}

class SendMessage extends ChatEvent {
  final String text;

  const SendMessage({required this.text});

  @override
  List<Object?> get props => [text];
}

class RetryMessage extends ChatEvent {
  final String messageId;

  const RetryMessage({required this.messageId});

  @override
  List<Object?> get props => [messageId];
}

class MessageReceived extends ChatEvent {
  final MessageEntity message;

  const MessageReceived({required this.message});

  @override
  List<Object?> get props => [message];
}
