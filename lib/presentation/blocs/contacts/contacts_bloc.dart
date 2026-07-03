import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/server_config.dart';
import '../../../domain/repositories/contacts_repository.dart';
import 'contacts_event.dart';
import 'contacts_state.dart';

class ContactsBloc extends Bloc<ContactsEvent, ContactsState> {
  final ContactsRepository _contactsRepository;

  ContactsBloc(this._contactsRepository) : super(ContactsInitial()) {
    on<LoadContacts>(_onLoadContacts);
    on<AddContact>(_onAddContact);
  }

  Future<void> _onLoadContacts(
    LoadContacts event,
    Emitter<ContactsState> emit,
  ) async {
    emit(ContactsLoading());
    final result = await _contactsRepository.getContacts();
    result.fold(
      (failure) => emit(ContactsFailure(failure.message)),
      (contacts) => emit(ContactsLoaded(contacts)),
    );
  }

  Future<void> _onAddContact(
    AddContact event,
    Emitter<ContactsState> emit,
  ) async {
    final jid = '${event.username}@${ServerConfig.xmppDomain}';
    final result = await _contactsRepository.addContact(event.username, jid);
    result.fold(
      (failure) => emit(ContactsFailure(failure.message)),
      (_) {
        add(LoadContacts());
      },
    );
  }
}
