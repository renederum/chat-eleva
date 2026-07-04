import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:go_router/go_router.dart';

import 'package:chat_eleva/domain/entities/contact_entity.dart';
import 'package:chat_eleva/domain/entities/message_entity.dart';
import 'package:chat_eleva/presentation/blocs/chat_list/chat_list_bloc.dart';
import 'package:chat_eleva/presentation/blocs/chat_list/chat_list_state.dart';
import 'package:chat_eleva/presentation/pages/home_page.dart';

class MockChatListBloc extends Mock implements ChatListBloc {}

void main() {
  late MockChatListBloc mockChatListBloc;

  setUp(() {
    mockChatListBloc = MockChatListBloc();
    when(() => mockChatListBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => mockChatListBloc.state).thenReturn(ChatListInitial());
    when(() => mockChatListBloc.close()).thenAnswer((_) async {});
  });

  Widget createTestWidget() {
    return BlocProvider<ChatListBloc>.value(
      value: mockChatListBloc,
      child: MaterialApp.router(
        routerConfig: GoRouter(
          initialLocation: '/home',
          routes: [
            GoRoute(path: '/home', builder: (_, _) => const HomePage()),
            GoRoute(path: '/contacts', builder: (_, _) => const SizedBox()),
            GoRoute(path: '/login', builder: (_, _) => const SizedBox()),
            GoRoute(
              path: '/chat/:jid',
              builder: (_, _) => const SizedBox(),
            ),
          ],
        ),
      ),
    );
  }

  group('HomePage', () {
    testWidgets('shows loading indicator', (tester) async {
      when(() => mockChatListBloc.state).thenReturn(ChatListLoading());

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows empty state when no conversations', (tester) async {
      when(() => mockChatListBloc.state).thenReturn(
        const ChatListLoaded(conversations: []),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(
        find.text('No conversations yet. Tap + to find contacts.'),
        findsOneWidget,
      );
    });

    testWidgets('shows conversations list', (tester) async {
      final contact = ContactEntity(
        jid: 'alice@localhost',
        username: 'alice',
        displayName: 'Alice',
      );
      when(() => mockChatListBloc.state).thenReturn(
        ChatListLoaded(
          conversations: [
            Conversation(
              contact: contact,
              lastMessage: MessageEntity(
                id: '1',
                fromJid: 'alice@localhost',
                toJid: 'me@localhost',
                body: 'Hey there!',
                timestamp: DateTime(2025, 1, 1),
                isOutgoing: false,
              ),
            ),
          ],
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('Hey there!'), findsOneWidget);
    });

    testWidgets('shows FAB and app bar', (tester) async {
      when(() => mockChatListBloc.state).thenReturn(
        const ChatListLoaded(conversations: []),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.text('Chat Eleva'), findsOneWidget);
      expect(find.byIcon(Icons.logout), findsOneWidget);
    });
  });
}
