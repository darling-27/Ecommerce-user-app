import 'package:flutter/material.dart';
import '../../../utils/colors.dart';

class AccountPrivacyScreen extends StatelessWidget {
  const AccountPrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Account Privacy", style: TextStyle(color: Colors.black)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),

      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          "Manage your privacy settings here.",
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
