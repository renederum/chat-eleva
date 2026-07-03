import 'package:equatable/equatable.dart';

import '../../../domain/entities/contact_entity.dart';

abstract class ContactsState extends Equatable {
  const ContactsState();

  @override
  List<Object?> get props => [];
}

class ContactsInitial extends ContactsState {}

class ContactsLoading extends ContactsState {}

class ContactsLoaded extends ContactsState {
  final List<ContactEntity> contacts;

  const ContactsLoaded(this.contacts);

  @override
  List<Object?> get props => [contacts];
}

class ContactsFailure extends ContactsState {
  final String message;

  const ContactsFailure(this.message);

  @override
  List<Object?> get props => [message];
}
