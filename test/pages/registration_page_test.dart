import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:go_router/go_router.dart';

import 'package:chat_eleva/presentation/blocs/auth/auth_bloc.dart';
import 'package:chat_eleva/presentation/blocs/auth/auth_state.dart';
import 'package:chat_eleva/presentation/pages/registration_page.dart';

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
          initialLocation: '/register',
          routes: [
            GoRoute(path: '/register', builder: (_, _) => const RegistrationPage()),
            GoRoute(path: '/login', builder: (_, _) => const SizedBox()),
            GoRoute(path: '/home', builder: (_, _) => const SizedBox()),
          ],
        ),
      ),
    );
  }

  group('RegistrationPage', () {
    testWidgets('renders form fields', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.text('Create Account'), findsOneWidget);
      expect(find.text('Username'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Submit'), findsOneWidget);
    });

    testWidgets('shows required validation errors on empty submit',
        (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      await tester.tap(find.text('Submit'));
      await tester.pump();

      expect(find.text('Required'), findsNWidgets(2));
    });

    testWidgets('validates password minimum length', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      await tester.enterText(find.byType(TextFormField).at(1), 'short');
      await tester.tap(find.text('Submit'));
      await tester.pump();

      expect(
        find.text('Password must be at least 8 characters'),
        findsOneWidget,
      );
    });

    testWidgets('shows link to login page', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.text("Already have an account? Log in"), findsOneWidget);
    });
  });
}
