import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:chat_eleva/domain/entities/contact_entity.dart';
import 'package:chat_eleva/domain/entities/message_entity.dart';
import 'package:chat_eleva/domain/repositories/auth_repository.dart';
import 'package:chat_eleva/domain/repositories/chat_repository.dart';
import 'package:chat_eleva/domain/repositories/contacts_repository.dart';
import 'package:chat_eleva/presentation/blocs/chat_list/chat_list_bloc.dart';
import 'package:chat_eleva/presentation/blocs/chat_list/chat_list_event.dart';
import 'package:chat_eleva/presentation/blocs/chat_list/chat_list_state.dart';

class MockContactsRepository extends Mock implements ContactsRepository {}
class MockChatRepository extends Mock implements ChatRepository {}

void main() {
  late MockContactsRepository mockContactsRepository;
  late MockChatRepository mockChatRepository;

  setUpAll(() {
    registerFallbackValue(Failure(''));
  });

  setUp(() {
    mockContactsRepository = MockContactsRepository();
    mockChatRepository = MockChatRepository();
    when(() => mockChatRepository.messageStream)
        .thenAnswer((_) => const Stream.empty());
  });

  group('ChatListBloc', () {
    final testContact = ContactEntity(
      jid: 'alice@localhost',
      username: 'alice',
      displayName: 'Alice',
    );

    blocTest<ChatListBloc, ChatListState>(
      'emits [ChatListLoading, ChatListLoaded] on LoadChats',
      setUp: () {
        when(
          () => mockContactsRepository.getContacts(),
        ).thenAnswer((_) async => Right([testContact]));
        when(
          () => mockChatRepository.getConversations(),
        ).thenAnswer((_) async => []);
      },
      build: () => ChatListBloc(mockContactsRepository, mockChatRepository),
      act: (bloc) => bloc.add(LoadChats()),
      expect: () => [
        isA<ChatListLoading>(),
        isA<ChatListLoaded>().having(
          (s) => s.conversations.length,
          'conversations length',
          0,
        ),
      ],
    );

    blocTest<ChatListBloc, ChatListState>(
      'emits [ChatListLoading, ChatListFailure] on load error',
      setUp: () {
        when(
          () => mockContactsRepository.getContacts(),
        ).thenAnswer(
          (_) async => Left(Failure('Network error')),
        );
      },
      build: () => ChatListBloc(mockContactsRepository, mockChatRepository),
      act: (bloc) => bloc.add(LoadChats()),
      expect: () => [
        isA<ChatListLoading>(),
        isA<ChatListFailure>(),
      ],
    );

    blocTest<ChatListBloc, ChatListState>(
      'updates conversation when MessageReceived',
      setUp: () {
        when(
          () => mockContactsRepository.getContacts(),
        ).thenAnswer((_) async => Right([testContact]));
        when(
          () => mockChatRepository.getConversations(),
        ).thenAnswer((_) async => [
          ConversationData(
            partnerJid: 'alice@localhost',
            lastMessage: MessageEntity(
              id: '1',
              fromJid: 'alice@localhost',
              toJid: 'me@localhost',
              body: 'Hi!',
              timestamp: DateTime(2025, 1, 1),
              isOutgoing: false,
            ),
          ),
        ]);
      },
      build: () => ChatListBloc(mockContactsRepository, mockChatRepository),
      seed: () => ChatListLoaded(
        conversations: [
          Conversation(contact: testContact, lastMessage: null),
        ],
      ),
      act: (bloc) {
        bloc.add(
          MessageReceived(
            message: MessageEntity(
              id: '1',
              fromJid: 'alice@localhost',
              toJid: 'me@localhost',
              body: 'Hi!',
              timestamp: DateTime(2025, 1, 1),
              isOutgoing: false,
            ),
          ),
        );
      },
      expect: () => [
        isA<ChatListLoaded>().having(
          (s) => s.conversations.first.lastMessage?.body,
          'last message body',
          'Hi!',
        ),
      ],
    );
  });
}
