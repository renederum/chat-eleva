import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/auth/auth_bloc.dart';
import '../blocs/auth/auth_state.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthBloc>().state;
    final displayName =
        state is AuthSuccess ? state.user.username : 'User';

    return Scaffold(
      appBar: AppBar(title: const Text('Chat Eleva')),
      body: Center(
        child: Text('Welcome, $displayName'),
      ),
    );
  }
}
