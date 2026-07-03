import 'package:equatable/equatable.dart';

class ContactEntity extends Equatable {
  final String jid;
  final String username;
  final String? displayName;

  const ContactEntity({
    required this.jid,
    required this.username,
    this.displayName,
  });

  @override
  List<Object?> get props => [jid, username, displayName];
}
