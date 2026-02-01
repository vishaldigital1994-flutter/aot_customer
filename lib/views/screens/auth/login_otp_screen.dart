import 'dart:async';
import 'package:customer/views/screens/app_shell.dart';
import 'package:flutter/material.dart';

/// ---------------- LOGIN OTP SCREEN ----------------
class LoginOtpScreen extends StatefulWidget {
  const LoginOtpScreen({super.key});

  @override
  State<LoginOtpScreen> createState() => _LoginOtpScreenState();
}

class _LoginOtpScreenState extends State<LoginOtpScreen> {
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  bool showOtpField = false;
  String fakeOtp = "123456";

  int resendSeconds = 30;
  bool canResend = false;
  Timer? _timer;

  // ---------------- SEND OTP ----------------
  void sendOtp() {
    if (phoneController.text.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter valid mobile number")),
      );
      return;
    }

    setState(() {
      showOtpField = true;
      resendSeconds = 30;
      canResend = false;
    });

    startTimer();

    debugPrint("OTP Sent: $fakeOtp");
  }

  // ---------------- TIMER ----------------
  void startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendSeconds == 0) {
        timer.cancel();
        setState(() => canResend = true);
      } else {
        setState(() => resendSeconds--);
      }
    });
  }

  // ---------------- VERIFY OTP ----------------
  void verifyOtp() {
    if (otpController.text == fakeOtp) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Login Successful 🎉")));

      /// ✅ NAVIGATION ADDED HERE
      Future.delayed(const Duration(milliseconds: 500), () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const AppShell(profileId: "profileId"),
          ),
        );
      });
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Invalid OTP")));
    }
  }

  @override
  void dispose() {
    phoneController.dispose();
    otpController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Welcome to Aot Rider",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: Colors.deepPurple,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  "The fastest app to book a scooty for female near you",
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 40),

                /// PHONE FIELD
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    children: [
                      const Text("+91", style: TextStyle(fontSize: 16)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: phoneController,
                          keyboardType: TextInputType.phone,
                          maxLength: 10,
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            counterText: "",
                            hintText: "Phone number",
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                /// OTP FIELD
                if (showOtpField) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.deepPurple),
                    ),
                    child: TextField(
                      controller: otpController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        counterText: "",
                        hintText: "Enter OTP",
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: canResend
                        ? TextButton(
                            onPressed: sendOtp,
                            child: const Text(
                              "Resend OTP",
                              style: TextStyle(
                                color: Colors.deepPurple,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                        : Text(
                            "Resend OTP in 00:$resendSeconds",
                            style: const TextStyle(color: Colors.grey),
                          ),
                  ),
                ],

                const SizedBox(height: 30),

                /// BUTTON
                GestureDetector(
                  onTap: showOtpField ? verifyOtp : sendOtp,
                  child: Container(
                    height: 56,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient: const LinearGradient(
                        colors: [Color(0xff1f7a6d), Color(0xff2b1a6f)],
                      ),
                    ),
                    child: Center(
                      child: Text(
                        showOtpField ? "Verify OTP" : "Continue",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                const Center(
                  child: Text.rich(
                    TextSpan(
                      text: "By clicking Continue you agree to our ",
                      style: TextStyle(color: Colors.grey),
                      children: [
                        TextSpan(
                          text: "terms of use",
                          style: TextStyle(
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// /// ---------------- DASHBOARD SCREEN ----------------
// class DashboardScreen extends StatelessWidget {
//   const DashboardScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Dashboard"),
//         backgroundColor: Colors.deepPurple,
//       ),
//       body: const Center(
//         child: Text("Welcome to Dashboard 🚀", style: TextStyle(fontSize: 20)),
//       ),
//     );
//   }
// }
