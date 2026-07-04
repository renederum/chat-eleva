import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../blocs/contacts/contacts_bloc.dart';
import '../blocs/contacts/contacts_event.dart';
import '../blocs/contacts/contacts_state.dart';

class ContactsPage extends StatefulWidget {
  const ContactsPage({super.key});

  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  @override
  void initState() {
    super.initState();
    context.read<ContactsBloc>().add(LoadContacts());
  }

  void _showAddContactDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) {
        String? errorText;
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('New contact'),
              content: TextField(
                controller: controller,
                decoration: InputDecoration(
                  labelText: 'Username',
                  errorText: errorText,
                ),
                autofocus: true,
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    final username = controller.text.trim();
                    if (username.isEmpty) {
                      setDialogState(() {
                        errorText = 'Username is required';
                      });
                      return;
                    }
                    Navigator.of(ctx).pop();
                    context
                        .read<ContactsBloc>()
                        .add(AddContact(username: username));
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ContactsBloc>().state;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/home'),
        ),
        title: const Text('Contacts'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 100,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: [
                InkWell(
                  onTap: _showAddContactDialog,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 28,
                          child: Icon(Icons.person_add, size: 28),
                        ),
                        const SizedBox(height: 4),
                        const Text('New contact', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _buildBody(state),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(ContactsState state) {
    if (state is ContactsLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state is ContactsFailure) {
      return Center(child: Text('Error: ${state.message}'));
    }
    if (state is ContactsLoaded) {
      final contacts = state.contacts;
      if (contacts.isEmpty) {
        return const Center(child: Text('No contacts'));
      }
      return ListView.separated(
        itemCount: contacts.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (_, i) {
          final contact = contacts[i];
          return ListTile(
            leading: CircleAvatar(
              child: Text(contact.username[0].toUpperCase()),
            ),
            title: Text(contact.displayName ?? contact.username),
            subtitle: Text(contact.jid),
            onTap: () => context.go('/chat/${contact.jid}'),
          );
        },
      );
    }
    return const SizedBox.shrink();
  }
}
