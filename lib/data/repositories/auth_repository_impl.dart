import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../core/network/server_config.dart';
import '../../core/xmpp/xmpp_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource _datasource;
  final XmppService _xmppService;

  AuthRepositoryImpl(this._datasource, this._xmppService);

  @override
  Future<Either<Failure, UserEntity>> register({
    required String username,
    required String password,
  }) async {
    try {
      final user = await _datasource.register(
        username: username,
        password: password,
      );
      return Right(user.toEntity());
    } on DioException catch (e) {
      String message;
      if (e.response?.data is Map) {
        message = (e.response!.data as Map)['error'] as String? ??
            (e.response!.data as Map)['message'] as String? ??
            'Server error (${e.response?.statusCode})';
      } else if (e.response?.data is String) {
        message = e.response!.data as String;
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        message = 'Connection timed out. Check that the server is running.';
      } else if (e.type == DioExceptionType.connectionError) {
        message = 'Could not connect to server. Is Docker running?';
      } else {
        message = 'Registration failed. Please try again.';
      }
      return Left(Failure(message, statusCode: e.response?.statusCode));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> login({
    required String username,
    required String password,
  }) async {
    final result = await _xmppService.login(
      username: username,
      password: password,
      host: ServerConfig.host,
    );

    switch (result) {
      case XmppLoginResult.success:
        final user = _userFromUsername(username);
        return Right(user);
      case XmppLoginResult.invalidCredentials:
        return Left(const Failure('Invalid username or password'));
      case XmppLoginResult.connectionError:
        return Left(const Failure('Could not connect to server. Is Docker running?'));
      case XmppLoginResult.timeout:
        return Left(const Failure('Connection timed out. Please try again.'));
    }
  }

  UserEntity _userFromUsername(String username) {
    return UserEntity(
      id: '$username@${ServerConfig.xmppDomain}',
      username: username,
      email: '$username@${ServerConfig.xmppDomain}',
      displayName: username,
      token: '',
    );
  }
}
