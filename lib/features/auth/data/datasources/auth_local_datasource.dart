import 'dart:convert';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/storage/key_value_storage.dart';
import '../models/user_model.dart';

abstract interface class AuthLocalDataSource {
  Future<List<UserModel>> getUsers();
  Future<void> saveUsers(List<UserModel> users);
  Future<String?> getSessionUserId();
  Future<void> saveSession(String userId);
  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  const AuthLocalDataSourceImpl(this._storage);

  static const String _usersKey = 'auth.users.v2';
  static const String _sessionKey = 'auth.session.v2';

  final KeyValueStorage _storage;

  @override
  Future<List<UserModel>> getUsers() async {
    final raw = _storage.getString(_usersKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on FormatException catch (e) {
      throw StorageException('Dados de usuários corrompidos', e);
    }
  }

  @override
  Future<void> saveUsers(List<UserModel> users) =>
      _storage.setString(_usersKey, jsonEncode(users.map((u) => u.toJson()).toList()));

  @override
  Future<String?> getSessionUserId() async => _storage.getString(_sessionKey);

  @override
  Future<void> saveSession(String userId) => _storage.setString(_sessionKey, userId);

  @override
  Future<void> clearSession() => _storage.remove(_sessionKey);
}
