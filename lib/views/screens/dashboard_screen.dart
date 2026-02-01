import 'package:customer/views/screens/Live%20Booking%20Screen.dart';
import 'package:customer/views/screens/booking_history_screen.dart';
import 'package:customer/views/screens/member_list_screen.dart';
import 'package:customer/views/screens/notification_screen.dart';
import 'package:customer/views/screens/pickup_drop_screen.dart';
import 'package:customer/views/screens/scheduler_calendar_view.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class DashboardScreen extends StatefulWidget {
  final String profileId;
  const DashboardScreen({super.key, required this.profileId});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _animation = Tween<double>(
      begin: 260,
      end: 60,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.linear));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.accent,

      /// 🔹 APP BAR
      appBar: AppBar(
        backgroundColor: AppColors.accent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              "Good morning 👋",
              style: TextStyle(fontSize: 14, color: AppColors.textLight),
            ),
            Text(
              "Welcome, Sister",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            color: AppColors.secondary,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const NotificationScreen(profileId: "profileId"),
                ),
              );
            },
          ),
        ],
      ),

      /// 🔹 BODY
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [
                Image.asset(
                  "assets/images/fake_map.png",
                  height: 320,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                const Positioned(
                  top: 140,
                  left: 180,
                  child: Icon(Icons.location_pin, color: Colors.red, size: 40),
                ),
                AnimatedBuilder(
                  animation: _animation,
                  builder: (_, child) {
                    return Positioned(
                      left: _animation.value,
                      top: _animation.value,
                      child: Image.asset(
                        "assets/icons/scooty_rider.png",
                        height: 40,
                      ),
                    );
                  },
                ),
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 16,
                  child: pickupDropCard(context),
                ),
              ],
            ),
            const SizedBox(height: 20),

            /// 🔥 OFFER CARD
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 160,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.secondary],
                  ),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Ride safe with women riders",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Get 50% off on your\nfirst ride",
                        style: TextStyle(color: Colors.white70),
                      ),
                      SizedBox(height: 12),
                      Text(
                        "Book now →",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),

            /// 🔹 DASHBOARD ICONS
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Dashboard",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 85,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        RideImageCard(
                          image: "assets/icons/book_ride.png",
                          title: "Booking",
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => LiveBookingScreen(
                                  adminId: widget.profileId,
                                ),
                              ),
                            );
                          },
                        ),
                        RideImageCard(
                          image: "assets/icons/add_member.png",
                          title: "Add Member",
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    MemberListScreen(adminId: widget.profileId),
                              ),
                            );
                          },
                        ),
                        RideImageCard(
                          image: "assets/icons/history.png",
                          title: "History",
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BookingHistoryScreen(
                                  adminId: widget.profileId,
                                ),
                              ),
                            );
                          },
                        ),
                        RideImageCard(
                          image: "assets/icons/shedule.png",
                          title: "Schedule",
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SchedulerCalendarView(
                                  memberId: widget.profileId,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget pickupDropCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 12),
        ],
      ),
      child: Column(
        children: [
          rowTile(icon: Icons.my_location, text: "Pickup location"),
          const Divider(),
          rowTile(icon: Icons.location_on, text: "Where do you want to go?"),
          const SizedBox(height: 14),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PickupDropScreen()),
              );
            },
            child: const Text(
              "Book Scooty Ride",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  static Widget rowTile({required IconData icon, required String text}) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
        const Icon(Icons.arrow_forward_ios, size: 14),
      ],
    );
  }
}

/// 🧩 CLICKABLE DASHBOARD CARD
class RideImageCard extends StatelessWidget {
  final String image;
  final String title;
  final VoidCallback onTap;

  const RideImageCard({
    super.key,
    required this.image,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF4F5FF),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(image, height: 40),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
