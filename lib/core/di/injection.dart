import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../data/repositories/contacts_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/repositories/contacts_repository.dart';
import '../../presentation/blocs/auth/auth_bloc.dart';
import '../../presentation/blocs/chat/chat_bloc.dart';
import '../../presentation/blocs/chat_list/chat_list_bloc.dart';
import '../../presentation/blocs/contacts/contacts_bloc.dart';
import '../network/server_config.dart';
import '../xmpp/xmpp_service.dart';

final getIt = GetIt.instance;

void setupDependencies() {
  final dio = Dio(
    BaseOptions(
      baseUrl: ServerConfig.baseUrl,
      headers: {
        'Authorization': 'Basic ${base64Encode(utf8.encode('${ServerConfig.adminUsername}:${ServerConfig.adminPassword}'))}',
      },
    ),
  );

  getIt.registerLazySingleton<Dio>(() => dio);
  getIt.registerLazySingleton<AuthRemoteDatasource>(
    () => AuthRemoteDatasource(dio),
  );
  getIt.registerLazySingleton<XmppService>(() => XmppService());
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      getIt<AuthRemoteDatasource>(),
      getIt<XmppService>(),
    ),
  );
  getIt.registerFactory<AuthBloc>(() => AuthBloc(getIt<AuthRepository>()));

  getIt.registerLazySingleton<ContactsRepository>(
    () => ContactsRepositoryImpl(getIt<XmppService>()),
  );
  getIt.registerFactory<ContactsBloc>(
    () => ContactsBloc(getIt<ContactsRepository>()),
  );

  getIt.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(getIt<XmppService>()),
  );
  getIt.registerFactory<ChatBloc>(
    () => ChatBloc(getIt<ChatRepository>()),
  );
  getIt.registerFactory<ChatListBloc>(
    () => ChatListBloc(
      getIt<ContactsRepository>(),
      getIt<ChatRepository>(),
    ),
  );
}
