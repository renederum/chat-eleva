import 'package:equatable/equatable.dart';

import '../../../domain/entities/message_entity.dart';

abstract class ChatListEvent extends Equatable {
  const ChatListEvent();

  @override
  List<Object?> get props => [];
}

class LoadChats extends ChatListEvent {}

class MessageReceived extends ChatListEvent {
  final MessageEntity message;

  const MessageReceived({required this.message});

  @override
  List<Object?> get props => [message];
}
