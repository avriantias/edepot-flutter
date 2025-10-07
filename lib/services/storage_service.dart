import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  final _storage = const FlutterSecureStorage();

  Future<void> saveToken(String token) async {
    await _storage.write(key: 'token', value: token);
  }

  Future<String?> getToken() async {
    return await _storage.read(key: 'token');
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: 'token');
  }

  Future<void> saveRole(String role) async {
    await _storage.write(key: 'role', value: role);
  }

  Future<String?> getRole() async {
    return await _storage.read(key: 'role');
  }

  Future<void> deleteRole() async {
    await _storage.delete(key: 'role');
  }

  Future<void> logout() async {
    await _storage.deleteAll(); // atau bisa hapus satu-satu
  }

  Future<void> saveUser(String userJson) async {
    await _storage.write(key: 'user', value: userJson);
  }

  Future<Map<String, dynamic>?> getUser() async {
    final userJson = await _storage.read(key: 'user');
    if (userJson == null) return null;
    return jsonDecode(userJson);
  }

  Future<void> deleteUser() async {
    await _storage.delete(key: 'user');
  }
}
