import 'dart:convert';

import 'package:customer/config/api_config.dart';
import 'package:customer/views/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ChatScreen extends StatefulWidget {
  final Map ticket;
  const ChatScreen({super.key, required this.ticket});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ctrl = TextEditingController();
  List messages = [];

  @override
  void initState() {
    super.initState();
    messages = widget.ticket["messages"] ?? [];
  }

  Future<void> sendMessage() async {
    if (ctrl.text.isEmpty) return;

    final res = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/support/${widget.ticket["_id"]}/message"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"sender": "USER", "message": ctrl.text}),
    );

    if (res.statusCode == 200) {
      setState(() {
        messages = jsonDecode(res.body)["messages"];
        ctrl.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Support Chat"),
        backgroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: messages.map((m) {
                final isUser = m["sender"] == "USER";
                return Align(
                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: isUser ? AppColors.primary : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      m["message"],
                      style: TextStyle(
                        color: isUser ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: ctrl,
                  decoration: const InputDecoration(
                    hintText: "Type message...",
                    contentPadding: EdgeInsets.all(12),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send, color: AppColors.primary),
                onPressed: sendMessage,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
