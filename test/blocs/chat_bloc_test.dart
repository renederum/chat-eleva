import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:chat_eleva/domain/entities/message_entity.dart';
import 'package:chat_eleva/domain/repositories/auth_repository.dart';
import 'package:chat_eleva/domain/repositories/chat_repository.dart';
import 'package:chat_eleva/presentation/blocs/chat/chat_bloc.dart';
import 'package:chat_eleva/presentation/blocs/chat/chat_event.dart';
import 'package:chat_eleva/presentation/blocs/chat/chat_state.dart';

class MockChatRepository extends Mock implements ChatRepository {}

void main() {
  late MockChatRepository mockChatRepository;

  setUpAll(() {
    registerFallbackValue(Failure(''));
  });

  setUp(() {
    mockChatRepository = MockChatRepository();
    when(() => mockChatRepository.messageStream)
        .thenAnswer((_) => const Stream.empty());
    when(() => mockChatRepository.syncHistoryForContact(any()))
        .thenAnswer((_) async {});
  });

  group('ChatBloc', () {
    final testMessage = MessageEntity(
      id: '1',
      fromJid: 'alice@localhost',
      toJid: 'bob@localhost',
      body: 'Hello!',
      timestamp: DateTime(2025, 1, 1),
      isOutgoing: true,
    );

    blocTest<ChatBloc, ChatState>(
      'emits ChatLoaded on LoadMessages',
      setUp: () {
        when(
          () => mockChatRepository.getMessagesForContact(any()),
        ).thenAnswer((_) async => []);
        when(
          () => mockChatRepository.markMessagesAsRead(any(), any()),
        ).thenAnswer((_) async {});
        when(
          () => mockChatRepository.markConversationAsRead(any()),
        ).thenAnswer((_) async {});
      },
      build: () => ChatBloc(mockChatRepository),
      act: (bloc) => bloc.add(
        const LoadMessages(contactJid: 'alice@localhost'),
      ),
      expect: () => [
        isA<ChatLoading>(),
        isA<ChatLoaded>().having(
          (s) => s.contactJid,
          'contactJid',
          'alice@localhost',
        ),
      ],
    );

    blocTest<ChatBloc, ChatState>(
      'does not emit on successful SendMessage',
      setUp: () {
        when(
          () => mockChatRepository.sendMessage(
            toJid: any(named: 'toJid'),
            body: any(named: 'body'),
          ),
        ).thenAnswer((_) async => Right(testMessage));
      },
      build: () => ChatBloc(mockChatRepository),
      seed: () => const ChatLoaded(messages: [], contactJid: 'alice@localhost'),
      act: (bloc) => bloc.add(const SendMessage(text: 'Hello!')),
      expect: () => [],
    );

    blocTest<ChatBloc, ChatState>(
      'emits ChatFailure on send error',
      setUp: () {
        when(
          () => mockChatRepository.sendMessage(
            toJid: any(named: 'toJid'),
            body: any(named: 'body'),
          ),
        ).thenAnswer(
          (_) async => Left(Failure('Send failed')),
        );
      },
      build: () => ChatBloc(mockChatRepository),
      seed: () => const ChatLoaded(messages: [], contactJid: 'alice@localhost'),
      act: (bloc) => bloc.add(const SendMessage(text: 'Hello!')),
      expect: () => [isA<ChatFailure>()],
    );

    blocTest<ChatBloc, ChatState>(
      'adds message to list on MessageReceived',
      build: () => ChatBloc(mockChatRepository),
      seed: () => const ChatLoaded(messages: [], contactJid: 'alice@localhost'),
      act: (bloc) => bloc.add(MessageReceived(message: testMessage)),
      expect: () => [
        isA<ChatLoaded>().having(
          (s) => s.messages.length,
          'messages length',
          1,
        ),
      ],
    );
  });
}
