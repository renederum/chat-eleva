import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/message_entity.dart';
import '../blocs/auth/auth_bloc.dart';
import '../blocs/auth/auth_event.dart';
import '../blocs/chat_list/chat_list_bloc.dart';
import '../blocs/chat_list/chat_list_event.dart';
import '../blocs/chat_list/chat_list_state.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    context.read<ChatListBloc>().add(LoadChats());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat Eleva'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthBloc>().add(AuthReset());
              context.go('/login');
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/contacts'),
        child: const Icon(Icons.contacts),
      ),
      body: BlocBuilder<ChatListBloc, ChatListState>(
        builder: (context, state) {
          if (state is ChatListLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is ChatListFailure) {
            return Center(child: Text('Error: ${state.message}'));
          }
          if (state is ChatListLoaded) {
            final conversations = state.conversations;
            if (conversations.isEmpty) {
              return const Center(
                child: Text('No conversations yet. Tap + to find contacts.'),
              );
            }
            return ListView.separated(
              itemCount: conversations.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final conv = conversations[i];
                  return ListTile(
                    leading: Badge(
                      isLabelVisible: conv.unreadCount > 0,
                      label: Text('${conv.unreadCount}'),
                      child: CircleAvatar(
                        child: Text(
                          (conv.contact.displayName ?? conv.contact.username)[0]
                              .toUpperCase(),
                        ),
                      ),
                    ),
                    title: Text(
                      conv.contact.displayName ?? conv.contact.username,
                      style: TextStyle(
                        fontWeight: conv.unreadCount > 0
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    subtitle: conv.lastMessage != null
                        ? Text(
                            conv.lastMessage!.body,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          )
                        : null,
                    trailing: conv.lastMessage != null
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (conv.lastMessage!.isOutgoing)
                                _buildStatusIcon(
                                    context, conv.lastMessage!.status),
                              const SizedBox(width: 4),
                              Text(
                                _formatTime(conv.lastMessage!.timestamp),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                              ),
                            ],
                          )
                        : null,
                    onTap: () => context.go('/chat/${conv.contact.jid}'),
                  );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildStatusIcon(BuildContext context, MessageStatus status) {
    switch (status) {
      case MessageStatus.pending:
        return Icon(
          Icons.access_time,
          size: 12,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        );
      case MessageStatus.sent:
        return Icon(
          Icons.check,
          size: 12,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        );
      case MessageStatus.received:
        return Icon(
          Icons.done_all,
          size: 12,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        );
      case MessageStatus.read:
        return const Icon(Icons.done_all, size: 12, color: Colors.blue);
      case MessageStatus.failed:
        return const Icon(Icons.error_outline, size: 12, color: Colors.red);
    }
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'Now';
    if (diff.inHours < 1) return '${diff.inMinutes}m';
    if (diff.inDays < 1) {
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    }
    return '${dt.day}/${dt.month}';
  }
}
