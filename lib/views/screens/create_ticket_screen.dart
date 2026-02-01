import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';
import '../theme/app_colors.dart';

class CreateTicketScreen extends StatefulWidget {
  final String profileId;
  const CreateTicketScreen({super.key, required this.profileId});

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  final subjectCtrl = TextEditingController();
  final descCtrl = TextEditingController();

  Future<void> submitTicket() async {
    await http.post(
      Uri.parse("${ApiConfig.baseUrl}/support"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "profileId": widget.profileId,
        "subject": subjectCtrl.text,
        "description": descCtrl.text,
      }),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("New Support Ticket"),
        backgroundColor: AppColors.primary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: subjectCtrl,
              decoration: const InputDecoration(labelText: "Subject"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descCtrl,
              maxLines: 4,
              decoration: const InputDecoration(labelText: "Description"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: submitTicket,
              child: const Text("Submit Ticket"),
            ),
          ],
        ),
      ),
    );
  }
}
