import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'confirm_pickup_screen.dart';

class SearchRideScreen extends StatelessWidget {
  const SearchRideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Searching Ride"),
        backgroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          Container(
            height: 300,
            color: Colors.grey.shade300,
            child: const Center(child: Text("Searching nearby scooters...")),
          ),

          const Spacer(),

          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ConfirmPickupScreen(),
                    ),
                  );
                },
                child: const Text("Scooty Found → Continue"),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
