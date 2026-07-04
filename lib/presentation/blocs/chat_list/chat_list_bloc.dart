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
      (contacts) async {
        _messageSub?.cancel();
        _messageSub = _chatRepository.messageStream.listen((message) {
          add(MessageReceived(message: message));
        });
        emit(_buildState(contacts));
      },
    );
  }

  void _onMessageReceived(
    MessageReceived event,
    Emitter<ChatListState> emit,
  ) {
    if (state is ChatListLoaded) {
      final loaded = state as ChatListLoaded;
      final contacts =
          loaded.conversations.map((c) => c.contact).toList();
      emit(_buildState(contacts));
    }
  }

  ChatListState _buildState(List<ContactEntity> contacts) {
    final conversations = contacts.map((contact) {
      final msg = _chatRepository.getMessagesForContact(contact.jid);
      return Conversation(
        contact: contact,
        lastMessage: msg.isNotEmpty ? msg.last : null,
      );
    }).toList();

    conversations.sort((a, b) {
      if (a.lastMessage == null && b.lastMessage == null) return 0;
      if (a.lastMessage == null) return 1;
      if (b.lastMessage == null) return -1;
      return b.lastMessage!.timestamp.compareTo(a.lastMessage!.timestamp);
    });

    return ChatListLoaded(conversations: conversations);
  }
}
