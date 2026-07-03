import 'package:dio/dio.dart';

import '../models/user_model.dart';

class AuthRemoteDatasource {
  final Dio _dio;

  AuthRemoteDatasource(this._dio);

  Future<UserModel> register({
    required String username,
    required String password,
  }) async {
    final response = await _dio.post(
      '/api/register',
      data: {
        'user': username,
        'host': 'localhost',
        'password': password,
      },
    );
    return UserModel.fromEjabberdResponse(
      response.data as Map<String, dynamic>,
    );
  }
}
