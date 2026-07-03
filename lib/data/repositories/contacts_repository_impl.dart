import 'package:dartz/dartz.dart';

import '../../core/xmpp/xmpp_service.dart';
import '../../domain/entities/contact_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/contacts_repository.dart';

class ContactsRepositoryImpl implements ContactsRepository {
  final XmppService _xmppService;

  ContactsRepositoryImpl(this._xmppService);

  @override
  Future<Either<Failure, List<ContactEntity>>> getContacts() async {
    try {
      final contacts = _xmppService.getRoster();
      return Right(contacts);
    } catch (e) {
      return Left(Failure('Failed to load contacts: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> addContact(String username, String jid) async {
    try {
      await _xmppService.addRosterContact(jid, username);
      return const Right(null);
    } catch (e) {
      return Left(Failure('Failed to add contact: $e'));
    }
  }
}
