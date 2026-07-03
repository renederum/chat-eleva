import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:chat_eleva/domain/entities/user_entity.dart';
import 'package:chat_eleva/domain/repositories/auth_repository.dart';
import 'package:chat_eleva/presentation/blocs/auth/auth_bloc.dart';
import 'package:chat_eleva/presentation/blocs/auth/auth_event.dart';
import 'package:chat_eleva/presentation/blocs/auth/auth_state.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepository;
  late UserEntity testUser;

  setUpAll(() {
    registerFallbackValue(Failure(''));
  });

  setUp(() {
    mockRepository = MockAuthRepository();
    testUser = const UserEntity(
      id: 'testuser@localhost',
      username: 'testuser',
      email: 'testuser@localhost',
      displayName: 'testuser',
      token: '',
    );
  });

  group('AuthBloc', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthSuccess] when registration succeeds',
      setUp: () {
        when(
          () => mockRepository.register(
            username: any(named: 'username'),
            password: any(named: 'password'),
          ),
        ).thenAnswer((_) async => Right(testUser));
      },
      build: () => AuthBloc(mockRepository),
      act: (bloc) => bloc.add(
        const RegisterSubmitted(
          username: 'testuser',
          password: 'password123',
        ),
      ),
      expect: () => [isA<AuthLoading>(), isA<AuthSuccess>()],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthFailure] when registration fails',
      setUp: () {
        when(
          () => mockRepository.register(
            username: any(named: 'username'),
            password: any(named: 'password'),
          ),
        ).thenAnswer((_) async => Left(Failure('Username already taken')));
      },
      build: () => AuthBloc(mockRepository),
      act: (bloc) => bloc.add(
        const RegisterSubmitted(
          username: 'existinguser',
          password: 'password123',
        ),
      ),
      expect: () => [isA<AuthLoading>(), isA<AuthFailure>()],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthSuccess] when login succeeds',
      setUp: () {
        when(
          () => mockRepository.login(
            username: any(named: 'username'),
            password: any(named: 'password'),
          ),
        ).thenAnswer((_) async => Right(testUser));
      },
      build: () => AuthBloc(mockRepository),
      act: (bloc) => bloc.add(
        const LoginSubmitted(
          username: 'testuser',
          password: 'password123',
        ),
      ),
      expect: () => [isA<AuthLoading>(), isA<AuthSuccess>()],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthFailure] when login fails with wrong password',
      setUp: () {
        when(
          () => mockRepository.login(
            username: any(named: 'username'),
            password: any(named: 'password'),
          ),
        ).thenAnswer(
          (_) async => Left(Failure('Invalid username or password')),
        );
      },
      build: () => AuthBloc(mockRepository),
      act: (bloc) => bloc.add(
        const LoginSubmitted(
          username: 'testuser',
          password: 'wrongpass',
        ),
      ),
      expect: () => [isA<AuthLoading>(), isA<AuthFailure>()],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthFailure] when login fails with connection error',
      setUp: () {
        when(
          () => mockRepository.login(
            username: any(named: 'username'),
            password: any(named: 'password'),
          ),
        ).thenAnswer(
          (_) async => Left(
            Failure('Could not connect to server. Is Docker running?'),
          ),
        );
      },
      build: () => AuthBloc(mockRepository),
      act: (bloc) => bloc.add(
        const LoginSubmitted(
          username: 'testuser',
          password: 'password123',
        ),
      ),
      expect: () => [isA<AuthLoading>(), isA<AuthFailure>()],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthFailure] when login times out',
      setUp: () {
        when(
          () => mockRepository.login(
            username: any(named: 'username'),
            password: any(named: 'password'),
          ),
        ).thenAnswer(
          (_) async => Left(Failure('Connection timed out. Please try again.')),
        );
      },
      build: () => AuthBloc(mockRepository),
      act: (bloc) => bloc.add(
        const LoginSubmitted(
          username: 'testuser',
          password: 'password123',
        ),
      ),
      expect: () => [isA<AuthLoading>(), isA<AuthFailure>()],
    );

    blocTest<AuthBloc, AuthState>(
      'emits AuthInitial on AuthReset',
      setUp: () {
        when(
          () => mockRepository.register(
            username: any(named: 'username'),
            password: any(named: 'password'),
          ),
        ).thenAnswer((_) async => Right(testUser));
      },
      build: () => AuthBloc(mockRepository),
      seed: () => AuthSuccess(testUser),
      act: (bloc) => bloc.add(AuthReset()),
      expect: () => [isA<AuthInitial>()],
    );
  });
}
