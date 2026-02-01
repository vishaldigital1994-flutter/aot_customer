import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';
import '../theme/app_colors.dart';

class EmergencyContactsScreen extends StatefulWidget {
  final String profileId;
  const EmergencyContactsScreen({super.key, required this.profileId});

  @override
  State<EmergencyContactsScreen> createState() =>
      _EmergencyContactsScreenState();
}

class _EmergencyContactsScreenState extends State<EmergencyContactsScreen> {
  List contacts = [];

  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final relationCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadContacts();
  }

  Future<void> loadContacts() async {
    try {
      final res = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/support/emergency/${widget.profileId}"),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        // Always ensure contacts is a List
        if (data is List) {
          setState(() => contacts = data);
        } else if (data is Map) {
          setState(() => contacts = [data]);
        } else {
          setState(() => contacts = []);
        }
      } else {
        setState(() => contacts = []);
      }
    } catch (e) {
      debugPrint("Failed to load contacts: $e");
      setState(() => contacts = []);
    }
  }

  Future<void> addContact() async {
    await http.post(
      Uri.parse("${ApiConfig.baseUrl}/support/emergency"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "profileId": widget.profileId,
        "name": nameCtrl.text,
        "phone": phoneCtrl.text,
        "relation": relationCtrl.text,
      }),
    );
    nameCtrl.clear();
    phoneCtrl.clear();
    relationCtrl.clear();
    loadContacts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Emergency Contacts"),
        backgroundColor: AppColors.primary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: "Name"),
            ),
            TextField(
              controller: phoneCtrl,
              decoration: const InputDecoration(labelText: "Phone"),
            ),
            TextField(
              controller: relationCtrl,
              decoration: const InputDecoration(labelText: "Relation"),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: addContact,
              child: const Text("Add Contact"),
            ),
            const Divider(),
            Expanded(
              child: ListView(
                children: contacts
                    .map(
                      (c) => ListTile(
                        leading: const Icon(Icons.phone),
                        title: Text(c["name"]),
                        subtitle: Text("${c["relation"]} • ${c["phone"]}"),
                        onTap: () {
                          Navigator.pop(context, c); // ✅ RETURN CONTACT
                        },
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
