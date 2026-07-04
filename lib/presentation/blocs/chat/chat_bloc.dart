import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/repositories/chat_repository.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository _chatRepository;
  StreamSubscription? _messageSub;
  String _contactJid = '';

  ChatBloc(this._chatRepository) : super(ChatInitial()) {
    on<LoadMessages>(_onLoadMessages);
    on<SendMessage>(_onSendMessage);
    on<MessageReceived>(_onMessageReceived);
  }

  @override
  Future<void> close() {
    _messageSub?.cancel();
    return super.close();
  }

  void _onLoadMessages(LoadMessages event, Emitter<ChatState> emit) {
    _contactJid = event.contactJid;
    final messages = _chatRepository.getMessagesForContact(_contactJid);
    emit(ChatLoaded(messages: messages, contactJid: _contactJid));
    _messageSub?.cancel();
    _messageSub = _chatRepository.messageStream.listen((message) {
      if (message.fromJid == _contactJid || message.toJid == _contactJid) {
        add(MessageReceived(message: message));
      }
    });
  }

  Future<void> _onSendMessage(
    SendMessage event,
    Emitter<ChatState> emit,
  ) async {
    if (state is! ChatLoaded) return;
    final result = await _chatRepository.sendMessage(
      toJid: _contactJid,
      body: event.text,
    );
    result.fold(
      (failure) => emit(ChatFailure(failure.message)),
      (_) {},
    );
  }

  void _onMessageReceived(
    MessageReceived event,
    Emitter<ChatState> emit,
  ) {
    if (state is ChatLoaded) {
      final loaded = state as ChatLoaded;
      final messages = [
        ...loaded.messages,
        event.message,
      ];
      emit(ChatLoaded(messages: messages, contactJid: _contactJid));
    }
  }
}
