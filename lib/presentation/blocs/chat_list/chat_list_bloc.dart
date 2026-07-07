import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/contact_entity.dart';
import '../../../domain/repositories/chat_repository.dart';
import '../../../domain/repositories/contacts_repository.dart';
import 'chat_list_event.dart';
import 'chat_list_state.dart';

class ChatListBloc extends Bloc<ChatListEvent, ChatListState> {
  final ContactsRepository _contactsRepository;
  final ChatRepository _chatRepository;
  StreamSubscription? _messageSub;

  ChatListBloc(this._contactsRepository, this._chatRepository)
      : super(ChatListInitial()) {
    on<LoadChats>(_onLoadChats);
    on<MessageReceived>(_onMessageReceived);
  }

  @override
  Future<void> close() {
    _messageSub?.cancel();
    return super.close();
  }

  Future<void> _onLoadChats(
    LoadChats event,
    Emitter<ChatListState> emit,
  ) async {
    emit(ChatListLoading());
    final result = await _contactsRepository.getContacts();
    await result.fold(
      (failure) async =>
          emit(ChatListFailure('Failed to load contacts: ${failure.message}')),
      (_) async {
        _messageSub?.cancel();
        _messageSub = _chatRepository.messageStream.listen((message) {
          add(MessageReceived(message: message));
        });
        await _emitConversations(emit);
      },
    );
  }

  void _onMessageReceived(
    MessageReceived event,
    Emitter<ChatListState> emit,
  ) async {
    await _emitConversations(emit);
  }

  Future<void> _emitConversations(Emitter<ChatListState> emit) async {
    final conversations = await _chatRepository.getConversations();
    final sorted = conversations..sort((a, b) {
      return b.lastMessage.timestamp.compareTo(a.lastMessage.timestamp);
    });
    emit(ChatListLoaded(
      conversations: sorted.map((c) {
        return Conversation(
          contact: ContactEntity(
            jid: c.partnerJid,
            username: c.partnerJid.split('@').first,
          ),
          lastMessage: c.lastMessage,
          unreadCount: c.unreadCount,
        );
      }).toList(),
    ));
  }
}
