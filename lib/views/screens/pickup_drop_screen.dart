import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'search_ride_screen.dart';

class PickupDropScreen extends StatelessWidget {
  const PickupDropScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Book Ride"),
        backgroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          /// MAP PLACEHOLDER
          Container(
            height: 300,
            width: double.infinity,
            color: Colors.grey.shade300,
            child: const Center(
              child: Text("Map Preview", style: TextStyle(fontSize: 18)),
            ),
          ),

          /// PICKUP & DROP
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _locationTile(Icons.my_location, "Pickup location"),
                _locationTile(Icons.location_on, "Where do you want to go?"),
                const SizedBox(height: 16),

                SizedBox(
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
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SearchRideScreen(),
                        ),
                      );
                    },
                    child: const Text("Search Ride"),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _locationTile(IconData icon, String text) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(text),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
    );
  }
}
