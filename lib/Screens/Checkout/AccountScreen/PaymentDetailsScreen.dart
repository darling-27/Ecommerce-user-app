import 'package:flutter/material.dart';
import '../../../utils/colors.dart';

class PaymentDetailsScreen extends StatelessWidget {
  const PaymentDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Payment Details", style: TextStyle(color: Colors.black)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),

      body: const Center(
        child: Text("No payment methods added yet"),
      ),
    );
  }
}
