import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mobile/models/user.dart';

class ApiService {
  Future<User> register(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/User/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'userEmail': email, 'password': password}),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return User.fromMap(jsonDecode(response.body));
    } else {
      throw Exception('Failed to register: ${response.body}');
    }
  }

  Future<String> login(String email, String password) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/User/getusercode?UserEmail=$email&Password=$password'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['usercode'] as String;
    } else {
      throw Exception('Failed to login: ${response.body}');
    }
  }

  static const String _baseUrl = 'https://fakerestaurantapi.runasp.net/api';

  Future<List<dynamic>> fetchRestaurants() async {
    final response = await http.get(Uri.parse('$_baseUrl/Restaurant'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load restaurants');
    }
  }

  Future<List<dynamic>> fetchMenuItems(int restaurantId) async {
    final response = await http.get(Uri.parse('$_baseUrl/Restaurant/$restaurantId/menu'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load menu items');
    }
  }
}
