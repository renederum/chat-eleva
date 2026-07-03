import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:go_router/go_router.dart';

import 'package:chat_eleva/presentation/blocs/auth/auth_bloc.dart';
import 'package:chat_eleva/presentation/blocs/auth/auth_state.dart';
import 'package:chat_eleva/presentation/pages/login_page.dart';

class MockAuthBloc extends Mock implements AuthBloc {}

void main() {
  late MockAuthBloc mockAuthBloc;

  setUp(() {
    mockAuthBloc = MockAuthBloc();
    when(() => mockAuthBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => mockAuthBloc.state).thenReturn(AuthInitial());
    when(() => mockAuthBloc.close()).thenAnswer((_) async {});
  });

  Widget createTestWidget() {
    return BlocProvider<AuthBloc>.value(
      value: mockAuthBloc,
      child: MaterialApp.router(
        routerConfig: GoRouter(
          initialLocation: '/login',
          routes: [
            GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
            GoRoute(path: '/register', builder: (_, _) => const SizedBox()),
            GoRoute(path: '/home', builder: (_, _) => const SizedBox()),
          ],
        ),
      ),
    );
  }

  group('LoginPage', () {
    testWidgets('renders form fields', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.text('Log In'), findsWidgets);
      expect(find.text('Username'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
    });

    testWidgets('shows validation errors on empty submit', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      await tester.tap(find.widgetWithText(FilledButton, 'Log In'));
      await tester.pump();

      expect(find.text('Username is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
    });

    testWidgets('shows login link to registration page', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.text("Don't have an account? Register"), findsOneWidget);
    });
  });
}
