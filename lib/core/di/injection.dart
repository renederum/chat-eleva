import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../presentation/blocs/auth/auth_bloc.dart';
import '../network/server_config.dart';

final getIt = GetIt.instance;

void setupDependencies() {
  final dio = Dio(
    BaseOptions(
      baseUrl: ServerConfig.baseUrl,
      headers: {
        'Authorization':
            'Basic ${base64Encode(utf8.encode('admin@localhost:admin'))}',
      },
    ),
  );

  getIt.registerLazySingleton<Dio>(() => dio);
  getIt.registerLazySingleton<AuthRemoteDatasource>(
    () => AuthRemoteDatasource(dio),
  );
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(getIt<AuthRemoteDatasource>()),
  );
  getIt.registerFactory<AuthBloc>(() => AuthBloc(getIt<AuthRepository>()));
}
