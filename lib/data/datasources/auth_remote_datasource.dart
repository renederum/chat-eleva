import 'package:dio/dio.dart';

import '../../core/network/server_config.dart';
import '../models/user_model.dart';

class AuthRemoteDatasource {
  final Dio _dio;

  AuthRemoteDatasource(this._dio);

  Future<UserModel> register({
    required String username,
    required String password,
  }) async {
    await _dio.post(
      '/api/register',
      data: {
        'user': username,
        'host': ServerConfig.xmppDomain,
        'password': password,
      },
    );
    return UserModel.fromCredentials(
      username: username,
      host: ServerConfig.xmppDomain,
    );
  }
}
