import 'dart:convert';
import 'package:customer/config/api_config.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../theme/app_colors.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  double walletBalance = 0;
  String selectedPaymentOption = "Wallet";
  bool splitExpense = false;
  List<Map<String, dynamic>> recentTransactions = [];
  TextEditingController rechargeCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadWallet();
  }

  /// Load wallet info from backend
  Future<void> loadWallet() async {
    try {
      final res = await http.get(Uri.parse("${ApiConfig.profileUrl}/wallet"));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          walletBalance = (data["walletBalance"] ?? 0).toDouble();
          splitExpense = data["splitExpenseEnabled"] ?? false;
          recentTransactions = List<Map<String, dynamic>>.from(
            data["recentTransactions"] ?? [],
          );
        });
      }
    } catch (e) {
      debugPrint("Wallet load error: $e");
    }
  }

  /// Recharge wallet in ₹
  Future<void> rechargeWallet(String amountText) async {
    try {
      final amount =
          double.tryParse(amountText.replaceAll(RegExp(r'[₹, ]'), '')) ?? 0;
      if (amount <= 0) return;

      final res = await http.post(
        Uri.parse("${ApiConfig.profileUrl}/wallet/recharge"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"amount": amount}),
      );

      if (res.statusCode == 200) {
        await loadWallet();
        debugPrint("Wallet recharged ₹$amount successfully");
      } else {
        debugPrint("Recharge failed: ${res.statusCode}");
      }
    } catch (e) {
      debugPrint("Recharge error: $e");
    }
  }

  /// Toggle split expense
  Future<void> toggleSplitExpense(bool enabled) async {
    try {
      final res = await http.post(
        Uri.parse("${ApiConfig.profileUrl}/wallet/split"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"enabled": enabled}),
      );
      if (res.statusCode == 200) {
        setState(() => splitExpense = enabled);
      }
    } catch (e) {
      debugPrint("Split expense error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.accent,
      appBar: AppBar(
        title: const Text("Wallet"),
        backgroundColor: AppColors.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Wallet Balance
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Wallet Balance",
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "₹${walletBalance.toStringAsFixed(2)}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: showRechargeDialog,
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text("Recharge Wallet"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Payment Options
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Payment Options",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Column(
                      children: ["Cash", "Wallet", "UPI", "Cards"]
                          .map(
                            (option) => RadioListTile<String>(
                              value: option,
                              groupValue: selectedPaymentOption,
                              onChanged: (v) =>
                                  setState(() => selectedPaymentOption = v!),
                              title: Text(option),
                              secondary: getPaymentIcon(option),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Split Expense
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: SwitchListTile(
                title: const Text("Split Expense"),
                subtitle: const Text("Split ride/payment with friends"),
                value: splitExpense,
                onChanged: toggleSplitExpense,
                secondary: const Icon(Icons.call_split),
              ),
            ),
            const SizedBox(height: 20),
            // Recent Transactions
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Recent Transactions",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (recentTransactions.isEmpty)
                      const Text(
                        "No transactions yet",
                        style: TextStyle(color: Colors.grey),
                      )
                    else
                      ...recentTransactions.map(
                        (tx) => ListTile(
                          leading: const Icon(
                            Icons.payment,
                            color: AppColors.primary,
                          ),
                          title: Text(tx["type"] ?? "Transaction"),
                          subtitle: Text(tx["date"] ?? ""),
                          trailing: Text(
                            "₹${(tx["amount"] ?? 0).toStringAsFixed(2)}",
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Icon getPaymentIcon(String option) {
    switch (option) {
      case "Cash":
        return const Icon(Icons.money, color: AppColors.primary);
      case "Wallet":
        return const Icon(
          Icons.account_balance_wallet,
          color: AppColors.primary,
        );
      case "UPI":
        return const Icon(Icons.payments, color: AppColors.primary);
      case "Cards":
        return const Icon(Icons.credit_card, color: AppColors.primary);
      default:
        return const Icon(Icons.payment, color: AppColors.primary);
    }
  }

  void showRechargeDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Recharge Wallet"),
        content: TextField(
          controller: rechargeCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: "Enter amount in ₹",
            prefixIcon: Icon(Icons.currency_rupee),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (rechargeCtrl.text.isNotEmpty) {
                rechargeWallet(rechargeCtrl.text);
                rechargeCtrl.clear();
                Navigator.pop(ctx);
              }
            },
            child: const Text("Recharge"),
          ),
        ],
      ),
    );
  }
}
