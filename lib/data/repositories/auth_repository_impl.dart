import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource _datasource;

  AuthRepositoryImpl(this._datasource);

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
}
