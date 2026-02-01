import 'package:customer/services/notification_service.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class NotificationScreen extends StatefulWidget {
  final String profileId;
  const NotificationScreen({super.key, required this.profileId});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  List notifications = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    notifications = await NotificationService.getNotifications(
      widget.profileId,
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
        backgroundColor: AppColors.primary,
      ),
      body: notifications.isEmpty
          ? const Center(child: Text("No notifications"))
          : ListView.builder(
              itemCount: notifications.length,
              itemBuilder: (_, i) {
                final n = notifications[i];
                return ListTile(
                  leading: Icon(
                    n["type"] == "EMERGENCY"
                        ? Icons.warning
                        : Icons.notifications,
                    color: AppColors.primary,
                  ),
                  title: Text(n["title"] ?? ""),
                  subtitle: Text(n["body"] ?? ""),
                  trailing: n["isRead"]
                      ? null
                      : const Icon(Icons.circle, size: 10),
                  onTap: () async {
                    await NotificationService.markRead(n["_id"]);
                    load();
                  },
                );
              },
            ),
    );
  }
}
