import 'dart:convert';
import 'dart:io';
import 'package:customer/config/api_config.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' as intl;
import '../theme/app_colors.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final nameCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final emergencyCtrl = TextEditingController();
  final bioCtrl = TextEditingController();
  final languageCtrl = TextEditingController();

  String customerType = "Individual";
  String gender = "Male";
  DateTime? dob;

  bool isEditMode = true;
  bool profileExists = false;

  File? pickedImage;
  File? verificationDoc;
  String? imageUrl;
  String? verificationDocUrl;

  final String baseUrl = ApiConfig.profileUrl;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  /// Load profile from backend
  Future<void> loadProfile() async {
    try {
      final res = await http.get(Uri.parse(baseUrl));
      if (res.statusCode == 200 && res.body.isNotEmpty) {
        final data = jsonDecode(res.body);
        if (data.isNotEmpty) {
          setState(() {
            nameCtrl.text = data["name"] ?? "";
            addressCtrl.text = data["address"] ?? "";
            emergencyCtrl.text = data["emergencyContact"] ?? "";
            bioCtrl.text = data["bio"] ?? "";
            languageCtrl.text = data["language"] ?? "";
            customerType = data["customerType"] ?? "Individual";
            gender = data["gender"] ?? "Male";
            dob = data["dob"] != null ? DateTime.parse(data["dob"]) : null;
            imageUrl = data["imageUrl"];
            verificationDocUrl = data["verificationDocUrl"];
            profileExists = true;
            isEditMode = false;
          });
        }
      }
    } catch (e) {
      debugPrint("Load error: $e");
    }
  }

  /// Save / update profile
  Future<void> saveProfile() async {
    try {
      final method = profileExists ? "PUT" : "POST";
      final request = http.MultipartRequest(method, Uri.parse(baseUrl));

      request.fields.addAll({
        "name": nameCtrl.text.trim(),
        "address": addressCtrl.text.trim(),
        "emergencyContact": emergencyCtrl.text.trim(),
        "customerType": customerType,
        "dob": dob != null ? dob!.toIso8601String() : "",
        "gender": gender,
        "language": languageCtrl.text.trim(),
        "bio": bioCtrl.text.trim(),
      });

      if (pickedImage != null) {
        request.files.add(
          await http.MultipartFile.fromPath("image", pickedImage!.path),
        );
      }

      if (verificationDoc != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            "verificationDoc",
            verificationDoc!.path,
          ),
        );
      }

      final response = await request.send();
      if (response.statusCode == 200 || response.statusCode == 201) {
        await loadProfile(); // refresh
        setState(() => isEditMode = false);
      } else {
        debugPrint("Save failed: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Save error: $e");
    }
  }

  /// Delete profile
  Future<void> deleteProfile() async {
    try {
      final res = await http.delete(Uri.parse(baseUrl));
      if (res.statusCode == 200) {
        setState(() {
          nameCtrl.clear();
          addressCtrl.clear();
          emergencyCtrl.clear();
          bioCtrl.clear();
          languageCtrl.clear();
          customerType = "Individual";
          gender = "Male";
          dob = null;
          imageUrl = null;
          verificationDocUrl = null;
          pickedImage = null;
          verificationDoc = null;
          profileExists = false;
          isEditMode = true;
        });
      }
    } catch (e) {
      debugPrint("Delete error: $e");
    }
  }

  /// Pick profile image
  Future<void> pickImage() async {
    if (!isEditMode) return;
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) setState(() => pickedImage = File(picked.path));
  }

  /// Pick verification document
  Future<void> pickVerificationDoc() async {
    if (!isEditMode) return;
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) setState(() => verificationDoc = File(picked.path));
  }

  /// Pick DOB
  Future<void> pickDob() async {
    if (!isEditMode) return;
    final picked = await showDatePicker(
      context: context,
      initialDate: dob ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => dob = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.accent,
      appBar: AppBar(
        title: const Text("My Profile"),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: Icon(isEditMode ? Icons.save : Icons.edit),
            onPressed: () async {
              if (isEditMode) {
                await saveProfile();
              } else {
                setState(() => isEditMode = true);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: isEditMode ? buildForm() : buildProfileCard(),
      ),
    );
  }

  /// Form View
  Widget buildForm() {
    return Column(
      children: [
        GestureDetector(
          onTap: pickImage,
          child: CircleAvatar(
            radius: 60,
            backgroundColor: AppColors.primary.withOpacity(.2),
            backgroundImage: pickedImage != null
                ? FileImage(pickedImage!)
                : imageUrl != null
                ? NetworkImage(imageUrl!) as ImageProvider
                : null,
            child: pickedImage == null && imageUrl == null
                ? const Icon(Icons.camera_alt, size: 30)
                : null,
          ),
        ),
        const SizedBox(height: 16),
        inputField(Icons.person, "Name", nameCtrl),
        inputField(Icons.location_on, "Address", addressCtrl),
        inputField(Icons.phone, "Emergency Contact", emergencyCtrl),

        /// DOB
        GestureDetector(
          onTap: pickDob,
          child: AbsorbPointer(
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.cake),
                labelText: "Date of Birth",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              controller: TextEditingController(
                text: dob != null
                    ? intl.DateFormat("yyyy-MM-dd").format(dob!)
                    : "",
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        /// Gender
        DropdownButtonFormField<String>(
          value: gender,
          items: const [
            DropdownMenuItem(value: "Male", child: Text("Male")),
            DropdownMenuItem(value: "Female", child: Text("Female")),
            DropdownMenuItem(value: "Other", child: Text("Other")),
          ],
          onChanged: (v) => setState(() => gender = v!),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.person_outline),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
          ),
        ),
        const SizedBox(height: 16),
        inputField(Icons.language, "Language", languageCtrl),
        inputField(Icons.info, "Bio", bioCtrl, maxLines: 3),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: pickVerificationDoc,
          child: Text(
            verificationDoc != null
                ? "Document Selected"
                : "Upload Verification Document",
          ),
        ),
      ],
    );
  }

  /// Profile Card View - Modern Table Card
  Widget buildProfileCard() {
    final rows = [
      ["Name", nameCtrl.text],
      ["Address", addressCtrl.text],
      ["Emergency", emergencyCtrl.text],
      ["Customer Type", customerType],
      ["DOB", dob != null ? intl.DateFormat("yyyy-MM-dd").format(dob!) : ""],
      ["Gender", gender],
      ["Language", languageCtrl.text],
      ["Bio", bioCtrl.text],
      [
        "Verification",
        verificationDocUrl != null ? "Uploaded" : "Not Uploaded",
      ],
    ];

    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      shadowColor: Colors.grey.shade400,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 55,
                backgroundColor: AppColors.primary.withOpacity(.2),
                backgroundImage: imageUrl != null
                    ? NetworkImage(imageUrl!)
                    : null,
                child: imageUrl == null
                    ? const Icon(Icons.person, size: 40)
                    : null,
              ),
            ),
            const SizedBox(height: 20),

            /// Modern Table
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Column(
                children: rows
                    .asMap()
                    .entries
                    .map(
                      (entry) => Container(
                        color: entry.key % 2 == 0
                            ? Colors.grey.shade100
                            : Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 16,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 140,
                              child: Text(
                                entry.value[0],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 20),
                            SizedBox(width: 220, child: Text(entry.value[1])),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.delete, color: Colors.white),
                label: const Text(
                  "Delete Profile",
                  style: TextStyle(color: Colors.white),
                ),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text("Delete Profile"),
                      content: const Text(
                        "Are you sure you want to delete your profile?",
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text("Cancel"),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text("Delete"),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) await deleteProfile();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget inputField(
    IconData icon,
    String label,
    TextEditingController ctrl, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: ctrl,
        maxLines: maxLines,
        decoration: InputDecoration(
          prefixIcon: Icon(icon),
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
    );
  }
}
