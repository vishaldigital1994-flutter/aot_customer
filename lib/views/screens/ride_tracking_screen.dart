import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class RideTrackingScreen extends StatelessWidget {
  const RideTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            height: 350,
            color: Colors.grey.shade300,
            child: const Center(child: Text("Live Ride Tracking")),
          ),

          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Driver is on the way",
                    style: TextStyle(fontSize: 18),
                  ),

                  const SizedBox(height: 12),

                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.grey,
                      child: Icon(Icons.person),
                    ),
                    title: const Text("Abdulmigos Takeoff"),
                    subtitle: const Text("Your Driver"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.call),
                        SizedBox(width: 12),
                        Icon(Icons.message),
                      ],
                    ),
                  ),

                  const Divider(),

                  const Text("Pickup: Odunsi Junction - Kiosk Lane"),
                  const SizedBox(height: 6),
                  const Text("Drop: Bariga Market"),

                  const Spacer(),

                  const Text(
                    "Payment: Card •••• 7846   ₹2400",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
