import 'package:dartz/dartz.dart';

import '../entities/contact_entity.dart';
import 'auth_repository.dart';

abstract class ContactsRepository {
  Future<Either<Failure, List<ContactEntity>>> getContacts();
  Future<Either<Failure, void>> addContact(String username, String jid);
}
