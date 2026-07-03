import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String username;
  final String email;
  final String displayName;
  final String token;

  const UserEntity({
    required this.id,
    required this.username,
    required this.email,
    required this.displayName,
    required this.token,
  });

  @override
  List<Object?> get props => [id, username, email, displayName, token];
}
