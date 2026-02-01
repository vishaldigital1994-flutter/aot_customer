import 'package:flutter/material.dart';
import 'package:customer/services/booking_service.dart';
import 'package:customer/views/theme/app_colors.dart';

class BookingHistoryScreen extends StatelessWidget {
  final String adminId;

  const BookingHistoryScreen({super.key, required this.adminId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Booking History"),
        backgroundColor: AppColors.primary,
      ),
      body: FutureBuilder<List>(
        future: BookingService.bookingHistory(adminId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final bookings = snapshot.data ?? [];

          if (bookings.isEmpty) {
            return const Center(child: Text("No Booking History"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: bookings.length,
            itemBuilder: (_, i) {
              final b = bookings[i];

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  title: Text(
                    b['pickup']['address'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Drop: ${b['drop']['address']}"),
                      Text(
                        "Status: ${b['status']}",
                        style: TextStyle(
                          color: b['status'] == "COMPLETED"
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                    ],
                  ),
                  trailing: const Icon(Icons.history),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
