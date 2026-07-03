import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:chat_eleva/core/xmpp/xmpp_service.dart';
import 'package:chat_eleva/data/datasources/auth_remote_datasource.dart';
import 'package:chat_eleva/data/repositories/auth_repository_impl.dart';
import 'package:chat_eleva/domain/repositories/auth_repository.dart';

class MockDio extends Mock implements Dio {}

class MockXmppService extends Mock implements XmppService {}

void main() {
  late MockDio mockDio;
  late MockXmppService mockXmppService;
  late AuthRemoteDatasource datasource;
  late AuthRepository repository;

  setUp(() {
    mockDio = MockDio();
    mockXmppService = MockXmppService();
    datasource = AuthRemoteDatasource(mockDio);
    repository = AuthRepositoryImpl(datasource, mockXmppService);
  });

  group('AuthRepositoryImpl', () {
    test('returns UserEntity on successful registration via ejabberd API',
        () async {
      when(
        () => mockDio.post(
          any(),
          data: any(named: 'data'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/api/register'),
          statusCode: 200,
          data: {'user': 'testuser', 'host': 'localhost'},
        ),
      );

      final result = await repository.register(
        username: 'testuser',
        password: 'password123',
      );

      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected Right'),
        (user) {
          expect(user.id, 'testuser@localhost');
          expect(user.username, 'testuser');
          expect(user.email, 'testuser@localhost');
          expect(user.displayName, 'testuser');
          expect(user.token, '');
        },
      );
    });

    test('sends correct payload to ejabberd API', () async {
      when(
        () => mockDio.post(
          '/api/register',
          data: any(named: 'data'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/api/register'),
          statusCode: 200,
          data: {'user': 'testuser', 'host': 'localhost'},
        ),
      );

      await repository.register(
        username: 'testuser',
        password: 'password123',
      );

      verify(
        () => mockDio.post(
          '/api/register',
          data: {
            'user': 'testuser',
            'host': 'localhost',
            'password': 'password123',
          },
        ),
      ).called(1);
    });

    test('returns Failure with error message on ejabberd API error', () async {
      when(
        () => mockDio.post(
          any(),
          data: any(named: 'data'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/register'),
          response: Response(
            requestOptions: RequestOptions(path: '/api/register'),
            statusCode: 409,
            data: {'error': 'User already exists'},
          ),
        ),
      );

      final result = await repository.register(
        username: 'existinguser',
        password: 'password123',
      );

      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure.message, 'User already exists'),
        (_) => fail('Expected Left'),
      );
    });

    test('returns Failure with server error on unknown status code',
        () async {
      when(
        () => mockDio.post(
          any(),
          data: any(named: 'data'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/register'),
          response: Response(
            requestOptions: RequestOptions(path: '/api/register'),
            statusCode: 500,
            data: {'unexpected': 'format'},
          ),
        ),
      );

      final result = await repository.register(
        username: 'testuser',
        password: 'password123',
      );

      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure.message, 'Server error (500)'),
        (_) => fail('Expected Left'),
      );
    });

    test('returns Failure with connection error when server is unreachable',
        () async {
      when(
        () => mockDio.post(
          any(),
          data: any(named: 'data'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/register'),
          type: DioExceptionType.connectionError,
        ),
      );

      final result = await repository.register(
        username: 'testuser',
        password: 'password123',
      );

      expect(result.isLeft(), true);
      result.fold(
        (failure) =>
            expect(failure.message, 'Could not connect to server. Is Docker running?'),
        (_) => fail('Expected Left'),
      );
    });
  });
}
