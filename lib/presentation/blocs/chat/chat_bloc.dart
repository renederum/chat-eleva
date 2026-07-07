import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/message_entity.dart';
import '../../../domain/repositories/chat_repository.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository _chatRepository;
  StreamSubscription? _messageSub;
  String _contactJid = '';
  static const int _pageSize = 20;

  ChatBloc(this._chatRepository) : super(ChatInitial()) {
    on<LoadMessages>(_onLoadMessages);
    on<LoadOlderMessages>(_onLoadOlderMessages);
    on<SendMessage>(_onSendMessage);
    on<RetryMessage>(_onRetryMessage);
    on<MessageReceived>(_onMessageReceived);
  }

  @override
  Future<void> close() {
    _messageSub?.cancel();
    return super.close();
  }

  Future<void> _onLoadMessages(
    LoadMessages event,
    Emitter<ChatState> emit,
  ) async {
    _contactJid = event.contactJid;
    emit(ChatLoading());
    try {
      final messages = await _chatRepository.getMessagesForContact(
        _contactJid,
        limit: _pageSize,
        offset: 0,
      );
      final hasMore = messages.length >= _pageSize;
      emit(ChatLoaded(messages: messages, contactJid: _contactJid, hasMore: hasMore));

      final incoming = messages.where((m) => !m.isOutgoing && m.stanzaId != null);
      for (final msg in incoming) {
        _chatRepository.markMessagesAsRead(_contactJid, msg.stanzaId!);
      }
      await _chatRepository.markConversationAsRead(_contactJid);

      _messageSub?.cancel();
      _messageSub = _chatRepository.messageStream.listen((message) {
        if (message.fromJid == _contactJid || message.toJid == _contactJid) {
          add(MessageReceived(message: message));
        }
      });
      _chatRepository.syncHistoryForContact(_contactJid);
    } catch (e) {
      emit(ChatFailure('Failed to load messages: $e'));
    }
  }

  Future<void> _onLoadOlderMessages(
    LoadOlderMessages event,
    Emitter<ChatState> emit,
  ) async {
    if (state is! ChatLoaded) return;
    final loaded = state as ChatLoaded;
    if (!loaded.hasMore || loaded.loadingOlder) return;
    emit(loaded.copyWith(loadingOlder: true));
    try {
      final olderMessages = await _chatRepository.getMessagesForContact(
        _contactJid,
        limit: _pageSize,
        offset: loaded.messages.length,
      );
      final hasMore = olderMessages.length >= _pageSize;
      emit(ChatLoaded(
        messages: [...olderMessages, ...loaded.messages],
        contactJid: _contactJid,
        hasMore: hasMore,
        loadingOlder: false,
      ));
    } catch (e) {
      emit(loaded.copyWith(loadingOlder: false));
    }
  }

  Future<void> _onSendMessage(
    SendMessage event,
    Emitter<ChatState> emit,
  ) async {
    if (state is! ChatLoaded) return;
    final loaded = state as ChatLoaded;

    final tempId = '${DateTime.now().millisecondsSinceEpoch}_pending';
    final pendingMsg = MessageEntity(
      id: tempId,
      fromJid: '',
      toJid: _contactJid,
      body: event.text,
      timestamp: DateTime.now(),
      isOutgoing: true,
      status: MessageStatus.pending,
    );
    emit(ChatLoaded(
      messages: [...loaded.messages, pendingMsg],
      contactJid: _contactJid,
      hasMore: loaded.hasMore,
    ));

    final result = await _chatRepository.sendMessage(
      toJid: _contactJid,
      body: event.text,
      messageId: tempId,
    );
    result.fold(
      (failure) {
        final current = state as ChatLoaded;
        emit(ChatLoaded(
          messages: current.messages.where((m) => m.id != tempId).toList(),
          contactJid: _contactJid,
          hasMore: current.hasMore,
        ));
        emit(ChatFailure(failure.message));
      },
      (_) {},
    );
  }

  Future<void> _onRetryMessage(
    RetryMessage event,
    Emitter<ChatState> emit,
  ) async {
    await _chatRepository.retryFailedMessages();
  }

  void _onMessageReceived(
    MessageReceived event,
    Emitter<ChatState> emit,
  ) {
    if (state is ChatLoaded) {
      final loaded = state as ChatLoaded;

      if (!event.message.isOutgoing && event.message.stanzaId != null) {
        _chatRepository.markMessagesAsRead(_contactJid, event.message.stanzaId!);
      }

      final existingIndex = loaded.messages.indexWhere(
        (m) => m.id == event.message.id,
      );
      final List<MessageEntity> messages;
      if (existingIndex >= 0) {
        messages = [...loaded.messages];
        messages[existingIndex] = event.message;
      } else {
        messages = [...loaded.messages, event.message];
      }
      emit(ChatLoaded(messages: messages, contactJid: _contactJid, hasMore: loaded.hasMore));
    }
  }
}
