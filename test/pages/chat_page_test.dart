import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:go_router/go_router.dart';

import 'package:chat_eleva/domain/entities/message_entity.dart';
import 'package:chat_eleva/presentation/blocs/chat/chat_bloc.dart';
import 'package:chat_eleva/presentation/blocs/chat/chat_state.dart';
import 'package:chat_eleva/presentation/pages/chat_page.dart';

class MockChatBloc extends Mock implements ChatBloc {}

void main() {
  late MockChatBloc mockChatBloc;

  setUp(() {
    mockChatBloc = MockChatBloc();
    when(() => mockChatBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => mockChatBloc.state).thenReturn(ChatInitial());
    when(() => mockChatBloc.close()).thenAnswer((_) async {});
  });

  Widget createTestWidget() {
    return BlocProvider<ChatBloc>.value(
      value: mockChatBloc,
      child: MaterialApp.router(
        routerConfig: GoRouter(
          initialLocation: '/chat/alice@localhost',
          routes: [
            GoRoute(
              path: '/chat/:jid',
              builder: (_, _) => const ChatPage(),
            ),
            GoRoute(path: '/home', builder: (_, _) => const SizedBox()),
          ],
        ),
      ),
    );
  }

  group('ChatPage', () {
    testWidgets('shows contact name in app bar', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.text('alice'), findsOneWidget);
    });

    testWidgets('shows empty state when no messages', (tester) async {
      when(() => mockChatBloc.state).thenReturn(
        const ChatLoaded(messages: [], contactJid: 'alice@localhost'),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.text('No messages yet. Say hello!'), findsOneWidget);
    });

    testWidgets('shows message bubbles', (tester) async {
      when(() => mockChatBloc.state).thenReturn(
        ChatLoaded(
          messages: [
            MessageEntity(
              id: '1',
              fromJid: 'alice@localhost',
              toJid: 'me@localhost',
              body: 'Hello!',
              timestamp: DateTime(2025, 1, 1),
              isOutgoing: false,
            ),
          ],
          contactJid: 'alice@localhost',
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.text('Hello!'), findsOneWidget);
    });

    testWidgets('has input field and send button', (tester) async {
      when(() => mockChatBloc.state).thenReturn(
        const ChatLoaded(messages: [], contactJid: 'alice@localhost'),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.byType(TextField), findsOneWidget);
      expect(find.byIcon(Icons.send), findsOneWidget);
    });
  });
}
