import 'package:dartz/dartz.dart';

import '../entities/user_entity.dart';

class Failure {
  final String message;
  final int? statusCode;

  const Failure(this.message, {this.statusCode});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure &&
          runtimeType == other.runtimeType &&
          message == other.message &&
          statusCode == other.statusCode;

  @override
  int get hashCode => message.hashCode ^ statusCode.hashCode;
}

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> register({
    required String username,
    required String password,
  });

  Future<Either<Failure, UserEntity>> login({
    required String username,
    required String password,
  });
}
