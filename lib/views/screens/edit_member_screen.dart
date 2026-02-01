import 'package:flutter/material.dart';
import '../../services/member_service.dart';
import '../theme/app_colors.dart';

class EditMemberScreen extends StatefulWidget {
  final Map member;

  const EditMemberScreen({super.key, required this.member});

  @override
  State<EditMemberScreen> createState() => _EditMemberScreenState();
}

class _EditMemberScreenState extends State<EditMemberScreen> {
  late TextEditingController nameCtrl;
  late TextEditingController mobileCtrl;
  late String category;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: widget.member['name']);
    mobileCtrl = TextEditingController(text: widget.member['mobile']);
    category = widget.member['category'];
  }

  Future<void> updateMember() async {
    await MemberService.updateMember(widget.member['_id'], {
      "name": nameCtrl.text,
      "mobile": mobileCtrl.text,
      "category": category,
    });

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Member"),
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
            const SizedBox(height: 12),
            TextField(
              controller: mobileCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: "Mobile"),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField(
              value: category,
              decoration: const InputDecoration(labelText: "Category"),
              items: const [
                DropdownMenuItem(value: "Family", child: Text("Family")),
                DropdownMenuItem(value: "Friends", child: Text("Friends")),
                DropdownMenuItem(
                  value: "Colleagues",
                  child: Text("Colleagues"),
                ),
                DropdownMenuItem(value: "Custom", child: Text("Custom")),
              ],
              onChanged: (v) => setState(() => category = v!),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: updateMember,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(double.infinity, 48),
              ),
              child: const Text("Update Member"),
            ),
          ],
        ),
      ),
    );
  }
}
