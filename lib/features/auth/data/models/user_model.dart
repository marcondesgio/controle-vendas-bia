import '../../domain/entities/app_user.dart';

/// Modelo persistido do usuário (inclui hash e salt da senha, que nunca
/// saem da camada de dados).
class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.salt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        passwordHash: json['passwordHash'] as String,
        salt: json['salt'] as String,
      );

  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final String salt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'passwordHash': passwordHash,
        'salt': salt,
      };

  AppUser toEntity() => AppUser(id: id, name: name, email: email);
}
