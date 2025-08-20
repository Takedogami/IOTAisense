// lib/services/user_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class UserService {
  final String baseUrl;

  UserService({required this.baseUrl});

  Future<bool> createUsuario({required Map<String, dynamic> user}) async {
    final url = Uri.parse('$baseUrl/usuarios');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(user),
    );
    return response.statusCode == 200;
  }
}
