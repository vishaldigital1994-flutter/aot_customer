import 'dart:convert';
import 'package:customer/config/api_config.dart';
import 'package:http/http.dart' as http;

class BookingService {
  static const baseUrl = "http://localhost:5000"; // CHANGE IP IF NEEDED

  static Future<List> getLiveBookings(String adminId) async {
    final res = await http.get(Uri.parse("$baseUrl/bookings/live/$adminId"));

    return jsonDecode(res.body);
  }

  static Future<void> raiseSOS(String id) async {
    await http.post(Uri.parse("$baseUrl/bookings/$id/sos"));
  }

  static Future<void> cancelBooking(String id) async {
    await http.put(Uri.parse("$baseUrl/bookings/$id/cancel"));
  }

  static Future<List> bookingHistory(String adminId) async {
    final res = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/bookings/history/$adminId"),
    );

    if (res.statusCode != 200) {
      throw Exception("Failed to load booking history");
    }

    return jsonDecode(res.body);
  }
}
