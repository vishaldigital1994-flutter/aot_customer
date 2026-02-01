import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../../config/api_config.dart';
import '../theme/app_colors.dart';
import 'create_ticket_screen.dart';
import 'chat_screen.dart';
import 'emergency_contacts_screen.dart';

class SupportScreen extends StatefulWidget {
  final String profileId;
  const SupportScreen({super.key, required this.profileId});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  List tickets = [];
  String supportNumber = "";

  @override
  void initState() {
    super.initState();
    loadTickets();
    loadSupportNumber();
  }

  Future<void> loadTickets() async {
    try {
      final res = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/support/${widget.profileId}"),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() => tickets = data is List ? data : []);
      }
    } catch (e) {
      debugPrint("Error loading tickets: $e");
    }
  }

  Future<void> loadSupportNumber() async {
    try {
      final res = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/support/support-number"),
      );
      if (res.statusCode == 200) {
        setState(() => supportNumber = jsonDecode(res.body)["phone"] ?? "");
      }
    } catch (e) {
      debugPrint("Failed to load support number: $e");
    }
  }

  Future<void> callSupport() async {
    if (supportNumber.isEmpty) return;
    final Uri uri = Uri.parse("tel:$supportNumber");
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> shareLocation(String phone) async {
    try {
      // Check if location service is enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception("Location services are disabled.");
      }

      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception("Location permissions are denied");
        }
      }
      if (permission == LocationPermission.deniedForever) {
        throw Exception(
          "Location permissions are permanently denied, we cannot request permissions.",
        );
      }

      // Get current position
      Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Create SMS URL
      String locationUrl =
          "https://www.google.com/maps?q=${pos.latitude},${pos.longitude}";
      final Uri smsUri = Uri(
        scheme: 'sms',
        path: phone,
        queryParameters: <String, String>{
          'body': 'My live location: $locationUrl',
        },
      );

      // Launch SMS
      if (await canLaunchUrl(smsUri)) {
        await launchUrl(smsUri, mode: LaunchMode.externalApplication);
      } else {
        throw Exception("Could not launch SMS app");
      }
    } catch (e) {
      print("Error sharing location: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.accent,
      appBar: AppBar(
        title: const Text("Help & Support"),
        backgroundColor: AppColors.primary,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.support_agent),
        label: const Text("New Ticket"),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CreateTicketScreen(profileId: widget.profileId),
            ),
          );
          loadTickets();
        },
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          emergencyCard(),
          const SizedBox(height: 10),
          emergencyContactsCard(),
          const SizedBox(height: 20),
          const Text(
            "Your Tickets",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...tickets.map(ticketCard).toList(),
        ],
      ),
    );
  }

  Widget emergencyCard() {
    return Card(
      color: Colors.red.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        leading: const Icon(Icons.call, color: Colors.red),
        title: const Text("Ride Safety Executive"),
        subtitle: Text(
          supportNumber.isEmpty ? "Loading..." : "Call $supportNumber",
        ),
        onTap: callSupport,
      ),
    );
  }

  Widget emergencyContactsCard() {
    return Card(
      color: Colors.orange.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        leading: const Icon(Icons.contacts, color: Colors.orange),
        title: const Text("Emergency Contacts"),
        subtitle: const Text("Trusted people for safety"),
        onTap: () async {
          // open Emergency Contacts Screen
          final contact = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  EmergencyContactsScreen(profileId: widget.profileId),
            ),
          );
          // contact returned after tap
          if (contact != null) {
            shareLocation(contact['phone']); // share live location
          }
        },
      ),
    );
  }

  Widget ticketCard(dynamic t) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: const Icon(Icons.help_outline, color: AppColors.primary),
        title: Text(t["subject"] ?? ""),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Status: ${t["status"] ?? "Unknown"}"),
            Text("Type: ${t["type"] ?? "Enquiry"}"),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) async {
            if (value == "reset") {
              await http.patch(
                Uri.parse("${ApiConfig.baseUrl}/support/${t["_id"]}/status"),
                headers: {"Content-Type": "application/json"},
                body: jsonEncode({"status": "Open"}),
              );
              loadTickets();
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: "reset", child: Text("Reset Status")),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ChatScreen(ticket: t)),
          );
        },
      ),
    );
  }
}
