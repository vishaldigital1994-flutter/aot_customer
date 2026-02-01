import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class SchedulerService {
  /// GET SCHEDULERS FOR MEMBER
  static Future<List> getMemberSchedulers(String memberId) async {
    final res = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/schedulers/member/$memberId"),
      headers: {"Content-Type": "application/json"},
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      return [];
    }
  }

  /// CREATE SCHEDULER  ✅ THIS WAS MISSING
  static Future<void> createScheduler(Map<String, dynamic> data) async {
    final res = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/schedulers"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    );

    if (res.statusCode != 201 && res.statusCode != 200) {
      throw Exception("Failed to create scheduler");
    }
  }

  /// DELETE SCHEDULER
  static Future<void> deleteScheduler(String id) async {
    final res = await http.delete(
      Uri.parse("${ApiConfig.baseUrl}/schedulers/$id"),
    );

    if (res.statusCode != 200) {
      throw Exception("Failed to delete scheduler");
    }
  }
}
