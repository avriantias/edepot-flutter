import 'dart:convert';
import 'package:edepot/models/signin_form_model.dart';
import 'package:edepot/models/signup_form_model.dart';
import 'package:edepot/services/storage_service.dart';
import 'package:edepot/shared/share_values.dart';
import 'package:http/http.dart' as http;

class AuthService {
  final StorageService storageService = StorageService();

  Future<String> register(RegisterRequest request) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode == 201) {
      return 'Register berhasil!';
    } else {
      throw Exception('Gagal register: ${response.body}');
    }
  }

  Future<String> login(LoginRequest request) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final user = data['data']['user'];
      final token = data['data']['token'];
      final role = data['data']['user']['role'];
      if (token == null || role == null) {
        throw Exception('Login gagal, data tidak lengkap');
      }

      await storageService.saveToken(token);
      await storageService.saveRole(role);
      await storageService.saveUser(jsonEncode(user));

      return role;
    } else {
      throw Exception('Gagal login: ${response.body}');
    }
  }
}
