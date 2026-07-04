import 'package:equatable/equatable.dart';

import '../../../domain/entities/contact_entity.dart';
import '../../../domain/entities/message_entity.dart';

class Conversation extends Equatable {
  final ContactEntity contact;
  final MessageEntity? lastMessage;

  const Conversation({required this.contact, this.lastMessage});

  @override
  List<Object?> get props => [contact, lastMessage];
}

abstract class ChatListState extends Equatable {
  const ChatListState();

  @override
  List<Object?> get props => [];
}

class ChatListInitial extends ChatListState {}

class ChatListLoading extends ChatListState {}

class ChatListLoaded extends ChatListState {
  final List<Conversation> conversations;

  const ChatListLoaded({required this.conversations});

  @override
  List<Object?> get props => [conversations];
}

class ChatListFailure extends ChatListState {
  final String message;

  const ChatListFailure(this.message);

  @override
  List<Object?> get props => [message];
}
