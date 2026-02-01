import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class NotificationService {
  static Future<List<dynamic>> getNotifications(String profileId) async {
    final res = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/notifications/$profileId"),
    );

    if (res.statusCode != 200) {
      throw Exception("Failed to load notifications");
    }

    return jsonDecode(res.body);
  }

  static Future<void> markRead(String id) async {
    final res = await http.patch(
      Uri.parse("${ApiConfig.baseUrl}/notifications/$id/read"),
    );

    if (res.statusCode != 200) {
      throw Exception("Failed to update notification");
    }
  }
}
