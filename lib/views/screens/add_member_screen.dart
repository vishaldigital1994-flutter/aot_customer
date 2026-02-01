import 'package:customer/services/member_service.dart';
import 'package:flutter/material.dart';

class AddMemberScreen extends StatefulWidget {
  final String adminId;
  const AddMemberScreen({super.key, required this.adminId});

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  String category = "Family";
  bool isAdmin = false;

  void saveMember() async {
    await MemberService.addMember({
      "adminProfileId": widget.adminId,
      "name": nameCtrl.text,
      "mobile": phoneCtrl.text,
      "category": category,
      "isAdmin": isAdmin,
    });

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Member")),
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
              decoration: const InputDecoration(labelText: "Mobile"),
            ),
            DropdownButton<String>(
              value: category,
              items: [
                "Family",
                "Culleagues",
                "Friends",
                "Custom",
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => category = v!),
            ),
            SwitchListTile(
              title: const Text("Set as Admin"),
              value: isAdmin,
              onChanged: (v) => setState(() => isAdmin = v),
            ),
            ElevatedButton(
              onPressed: saveMember,
              child: const Text("Save Member"),
            ),
          ],
        ),
      ),
    );
  }
}
