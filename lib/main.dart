import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/di/injection.dart';
import 'presentation/blocs/auth/auth_bloc.dart';
import 'presentation/blocs/auth/auth_event.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/registration_page.dart';

final goRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, _) => const RegistrationPage()),
    GoRoute(path: '/home', builder: (_, _) => const HomePage()),
  ],
);

void main() {
  setupDependencies();
  runApp(const ChatElevaApp());
}

class ChatElevaApp extends StatelessWidget {
  const ChatElevaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthBloc>()..add(AuthReset()),
      child: MaterialApp.router(
        title: 'Chat Eleva',
        theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)),
        routerConfig: goRouter,
      ),
    );
  }
}
