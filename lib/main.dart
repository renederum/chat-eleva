import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:go_router/go_router.dart';

import 'core/di/injection.dart';
import 'presentation/blocs/auth/auth_bloc.dart';
import 'presentation/blocs/auth/auth_event.dart';
import 'presentation/blocs/chat/chat_bloc.dart';
import 'presentation/blocs/chat_list/chat_list_bloc.dart';
import 'presentation/blocs/contacts/contacts_bloc.dart';
import 'presentation/pages/chat_page.dart';
import 'presentation/pages/contacts_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/login_page.dart';
import 'presentation/pages/registration_page.dart';

final goRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
    GoRoute(path: '/register', builder: (_, _) => const RegistrationPage()),
    GoRoute(
      path: '/home',
      builder: (_, _) => BlocProvider(
        create: (_) => getIt<ChatListBloc>(),
        child: const HomePage(),
      ),
    ),
    GoRoute(
      path: '/contacts',
      builder: (_, _) => BlocProvider(
        create: (_) => getIt<ContactsBloc>(),
        child: const ContactsPage(),
      ),
    ),
    GoRoute(
      path: '/chat/:jid',
      builder: (_, _) => BlocProvider(
        create: (_) => getIt<ChatBloc>(),
        child: const ChatPage(),
      ),
    ),
  ],
);

void main() async {
  await dotenv.load();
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
