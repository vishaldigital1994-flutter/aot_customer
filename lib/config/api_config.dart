class ApiConfig {
  // ✅ Local backend IP + port
  //static const String baseIp = "http://192.168.31.113:3000";
  static const String baseIp = "http://192.168.1.2:3000";

  // ✅ Base API URL (THIS WAS MISSING)
  static const String baseUrl = "$baseIp/api";

  // ✅ Specific endpoints (optional but recommended)
  static String get profileUrl => "$baseUrl/profile";
  static String get supportUrl => "$baseUrl/support";
  static String get walletUrl => "$baseUrl/wallet";
  static String get notificationUrl => "$baseUrl/notifications";
  static String get membersUrl => "$baseUrl/members";
  static String get bookingsUrl => "$baseUrl/bookings";
  static String get schedulersUrl => "$baseUrl/schedulers";
}
