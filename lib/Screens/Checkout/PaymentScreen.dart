import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../view/Cart/cartProvider.dart';
import 'OrderSuccess.dart';
import 'orderProviderScreen.dart';
import '../../utils/colors.dart';

class PaymentScreen extends StatefulWidget {
  final String address;
  const PaymentScreen({super.key, required this.address});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String paymentMethod = "ONLINE";
  final double deliveryCharge = 8;

  void openCheckout(double amount) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Online payment temporarily disabled. Using COD instead.")),
    );

    final orderProvider = context.read<OrderProvider>();
    final cart = context.read<CartProvider>();
    final totalPay = cart.totalAmount + deliveryCharge;

    orderProvider.addOrder(
      totalPay,
      "COD",
      cart.items.keys.toList(),
    );

    cart.clearCart();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const OrderSuccessScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final totalPay = cart.totalAmount + deliveryCharge;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text("Payment", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.black12, height: 1),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Bill Details",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black12),
              ),
              child: Column(
                children: [
                  billRow("Items Total", cart.totalAmount),
                  const SizedBox(height: 8),
                  billRow("Delivery (1 km)", deliveryCharge),
                  const Divider(height: 24, color: Colors.black26),
                  billRow("To Pay", totalPay, bold: true),
                ],
              ),
            ),

            const SizedBox(height: 32),

            const Text(
              "Payment Method",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black),
            ),
            const SizedBox(height: 16),

            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: paymentMethod == "ONLINE" ? AppColors.primary : Colors.black12,
                  width: 1.5
                ),
              ),
              child: RadioListTile<String>(
                value: "ONLINE",
                activeColor: AppColors.primary,
                groupValue: paymentMethod,
                onChanged: (String? value) {
                  if (value != null) setState(() => paymentMethod = value);
                },
                title: const Text("Online Payment", style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text("UPI / Card / Netbanking"),
                secondary: const Icon(Icons.payment, color: Colors.black),
              ),
            ),

            const SizedBox(height: 12),

            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: paymentMethod == "COD" ? AppColors.primary : Colors.black12,
                  width: 1.5
                ),
              ),
              child: RadioListTile<String>(
                value: "COD",
                activeColor: AppColors.primary,
                groupValue: paymentMethod,
                onChanged: (String? value) {
                  if (value != null) setState(() => paymentMethod = value);
                },
                title: const Text("Cash on Delivery", style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text("Pay when order arrives"),
                secondary: const Icon(Icons.money, color: Colors.black),
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  if (paymentMethod == "ONLINE") {
                    openCheckout(totalPay);
                  } else {
                    final orderProvider = context.read<OrderProvider>();
                    final cart = context.read<CartProvider>();
                    orderProvider.addOrder(totalPay, "COD", cart.items.keys.toList());
                    cart.clearCart();
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const OrderSuccessScreen()));
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                ),
                child: Text(
                  paymentMethod == "ONLINE"
                      ? "PAY ₹${totalPay.toStringAsFixed(0)}"
                      : "PLACE ORDER",
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget billRow(String title, double value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: TextStyle(fontSize: 16, color: Colors.black87, fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
        Text(
          "₹${value.toStringAsFixed(0)}",
          style: TextStyle(
            fontSize: 16,
            color: Colors.black,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
