import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  static Future<void> postDevice(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/posts'),
      body: jsonEncode(data),
      headers: {'Content-Type': 'application/json'},
    );
    print('POST Device Response: ${response.statusCode}');
  }

  static Future<void> patchDevice(String id, Map<String, dynamic> data) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/posts/1'),
      body: jsonEncode(data),
      headers: {'Content-Type': 'application/json'},
    );
    print('PATCH Device Response: ${response.statusCode}');
  }

  static Future<void> postScenario(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/posts'),
      body: jsonEncode(data),
      headers: {'Content-Type': 'application/json'},
    );
    print('POST Scenario Response: ${response.statusCode}');
  }

  static Future<List<double>> fetchStatistics() async {
    await Future.delayed(Duration(seconds: 1));
    return [10.5, 12.0, 8.5, 15.0, 20.2, 18.0, 14.5];
  }
}
