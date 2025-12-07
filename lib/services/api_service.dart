import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'https://freeapi.tahuaci.com/api';

  static Map<String, dynamic> _extractUserAndToken(Map<String, dynamic> json) {
    final container = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;

    final user = (container['user'] is Map<String, dynamic>)
        ? container['user'] as Map<String, dynamic>
        : <String, dynamic>{};

    final token = container['token']?.toString() ?? '';
    return {'user': user, 'token': token};
  }

  // REGISTER
  static Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/register').replace(
        queryParameters: {'name': name, 'email': email, 'password': password},
      );

      final response = await http.post(url);
      debugPrint('REGISTER URL: $url');
      debugPrint('REGISTER STATUS: ${response.statusCode}');
      debugPrint('REGISTER BODY: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final raw = jsonDecode(response.body) as Map<String, dynamic>;
        final extracted = _extractUserAndToken(raw);
        final user = extracted['user'] as Map<String, dynamic>;
        final token = extracted['token'] as String;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('id', user['id']?.toString() ?? '');
        await prefs.setString('name', user['name']?.toString() ?? '');
        await prefs.setString('email', user['email']?.toString() ?? '');
        await prefs.setString('token', token);

        return true;
      }
      return false;
    } catch (e) {
      debugPrint('REGISTER ERROR: $e');
      return false;
    }
  }

  // LOGIN
  static Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/login').replace(
        queryParameters: {'email': email, 'password': password},
      );

      final response = await http.post(url);
      debugPrint('LOGIN URL: $url');
      debugPrint('LOGIN STATUS: ${response.statusCode}');
      debugPrint('LOGIN BODY: ${response.body}');

      if (response.statusCode == 200) {
        final raw = jsonDecode(response.body) as Map<String, dynamic>;
        final extracted = _extractUserAndToken(raw);
        final user = extracted['user'] as Map<String, dynamic>;
        final token = extracted['token'] as String;

        // Simpan ke SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('id', user['id']?.toString() ?? '');
        await prefs.setString('name', user['name']?.toString() ?? '');
        await prefs.setString('email', user['email']?.toString() ?? '');
        await prefs.setString('token', token);

        return true;
      }
      return false;
    } catch (e) {
      debugPrint('LOGIN ERROR: $e');
      return false;
    }
  }

  // LOGOUT
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
