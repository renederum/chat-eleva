import 'package:equatable/equatable.dart';

import '../../../domain/entities/message_entity.dart';

abstract class ChatState extends Equatable {
  const ChatState();

  @override
  List<Object?> get props => [];
}

class ChatInitial extends ChatState {}

class ChatLoading extends ChatState {}

class ChatLoaded extends ChatState {
  final List<MessageEntity> messages;
  final String contactJid;
  final bool hasMore;
  final bool loadingOlder;

  const ChatLoaded({
    required this.messages,
    required this.contactJid,
    this.hasMore = true,
    this.loadingOlder = false,
  });

  ChatLoaded copyWith({
    List<MessageEntity>? messages,
    String? contactJid,
    bool? hasMore,
    bool? loadingOlder,
  }) {
    return ChatLoaded(
      messages: messages ?? this.messages,
      contactJid: contactJid ?? this.contactJid,
      hasMore: hasMore ?? this.hasMore,
      loadingOlder: loadingOlder ?? this.loadingOlder,
    );
  }

  @override
  List<Object?> get props => [messages, contactJid, hasMore, loadingOlder];
}

class ChatFailure extends ChatState {
  final String message;

  const ChatFailure(this.message);

  @override
  List<Object?> get props => [message];
}
