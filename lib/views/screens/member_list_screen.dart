import 'package:flutter/material.dart';
import '../../services/member_service.dart';
import '../theme/app_colors.dart';
import 'add_member_screen.dart';
import 'edit_member_screen.dart';

class MemberListScreen extends StatefulWidget {
  final String adminId;

  const MemberListScreen({super.key, required this.adminId});

  @override
  State<MemberListScreen> createState() => _MemberListScreenState();
}

class _MemberListScreenState extends State<MemberListScreen> {
  late Future<List> membersFuture;

  @override
  void initState() {
    super.initState();
    loadMembers();
  }

  void loadMembers() {
    membersFuture = MemberService.getMembers(widget.adminId);
  }

  Map<String, List> groupByCategory(List members) {
    final Map<String, List> grouped = {};
    for (var m in members) {
      final cat = m['category'] ?? 'Custom';
      grouped.putIfAbsent(cat, () => []).add(m);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FB),
      appBar: AppBar(
        title: const Text("Trusted Members"),
        backgroundColor: AppColors.primary,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddMemberScreen(adminId: widget.adminId),
            ),
          );
          loadMembers();
          setState(() {});
        },
      ),
      body: FutureBuilder<List>(
        future: membersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No members found"));
          }

          final groupedMembers = groupByCategory(snapshot.data!);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: groupedMembers.entries.map((entry) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.key,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...entry.value.map((m) => _memberCard(m)).toList(),
                  const SizedBox(height: 24),
                ],
              );
            }).toList(),
          );
        },
      ),
    );
  }

  Widget _memberCard(Map m) {
    final bool verified = m['isVerified'] == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          const CircleAvatar(radius: 26, child: Icon(Icons.person)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m['name'],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  m['mobile'] ?? "",
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: verified
                  ? Colors.green.withOpacity(0.15)
                  : Colors.red.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              verified ? "Mobile Verified" : "Not Verified",
              style: TextStyle(
                color: verified ? Colors.green : Colors.red,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          PopupMenuButton(
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text("Edit")),
              PopupMenuItem(value: 'delete', child: Text("Delete")),
            ],
            onSelected: (value) async {
              if (value == 'edit') {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EditMemberScreen(member: m),
                  ),
                );
                if (result == true) {
                  loadMembers();
                  setState(() {});
                }
              }

              if (value == 'delete') {
                await MemberService.deleteMember(m['_id']);
                loadMembers();
                setState(() {});
              }
            },
          ),
        ],
      ),
    );
  }
}
