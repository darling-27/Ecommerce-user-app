import 'package:flutter/material.dart';
import '../../../utils/colors.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("About Us", style: TextStyle(color: Colors.black)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),

      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          "Welcome to our Food App! \n\nWe deliver fresh groceries and food to your doorstep.",
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
