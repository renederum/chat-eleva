import '../../domain/entities/user_entity.dart';

class UserModel {
  final String id;
  final String username;
  final String email;
  final String displayName;
  final String token;

  const UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.displayName,
    required this.token,
  });

  factory UserModel.fromEjabberdResponse(Map<String, dynamic> json) {
    final username = json['user'] as String;
    final host = json['host'] as String? ?? 'localhost';
    return UserModel(
      id: '$username@$host',
      username: username,
      email: '$username@$host',
      displayName: username,
      token: '',
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      displayName: json['display_name'] as String,
      token: json['token'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'display_name': displayName,
      'token': token,
    };
  }

  UserEntity toEntity() {
    return UserEntity(
      id: id,
      username: username,
      email: email,
      displayName: displayName,
      token: token,
    );
  }
}
