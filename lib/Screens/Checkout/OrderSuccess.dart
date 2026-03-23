import 'dart:async';
import 'package:flutter/material.dart';
import '../../utils/colors.dart';
import '../../view/BottomNavigation/BottomNavigationBar.dart';
class OrderSuccessScreen extends StatefulWidget {
  const OrderSuccessScreen({super.key});

  @override
  State<OrderSuccessScreen> createState() => _OrderSuccessScreenState();
}

class _OrderSuccessScreenState extends State<OrderSuccessScreen> {
  @override
  void initState() {
    super.initState();


    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const BottomNavigationFrame(),
        ),
            (route) => false,
      );
    });
  }




  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.check_circle,
                color: AppColors.successGreen, size: 90),

            SizedBox(height: 20),
            Text(
              "Order Placed Successfully!",
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text("Redirecting to home..."),
          ],
        ),
      ),
    );
  }
}
