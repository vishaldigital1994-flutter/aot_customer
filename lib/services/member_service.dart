import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class MemberService {
  static Future<List> getMembers(String adminId) async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/members/$adminId"),
      headers: {"Accept": "application/json"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load members: ${response.body}");
    }
  }

  static Future<void> addMember(Map data) async {
    await http.post(
      Uri.parse("${ApiConfig.baseUrl}/members"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    );
  }

  static Future<void> updateMember(String id, Map data) async {
    await http.put(
      Uri.parse("${ApiConfig.baseUrl}/members/$id"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    );
  }

  static Future<void> deleteMember(String id) async {
    await http.delete(Uri.parse("${ApiConfig.baseUrl}/members/$id"));
  }
}
