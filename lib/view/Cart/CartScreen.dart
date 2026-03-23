import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../Screens/Checkout/AccountScreen/addrassProvider.dart';
import '../../Screens/Checkout/PaymentScreen.dart';
import '../../model/foodModel.dart';
import '../../utils/colors.dart';
import 'cartProvider.dart';



class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final addressProvider = context.watch<AddressProvider>();
    const double deliveryCharge = 8.0; // Fixed delivery charge

    final cartItems = cart.items.entries.toList();

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,

      appBar: AppBar(
        title: const Text("My Cart", style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.blackColor)),

        centerTitle: true,
        backgroundColor: AppColors.whiteColor,
        elevation: 0,
      ),

      body: cart.items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 100, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text(
                    "Your Cart is Empty",
                    style: TextStyle(fontSize: 20, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Looks like you haven't added anything to your cart yet.",
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final FoodModel item = cartItems[index].key;
                      final int quantity = cartItems[index].value;

                      return Card(
                        elevation: 1,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.asset(
                                  item.image,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black)),
                                    
                                    const SizedBox(height: 4),
                                    Text("₹${item.price}", style: TextStyle(fontSize: 14, color: AppColors.primary, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove, color: AppColors.primary, size: 20),
                                    onPressed: () => cart.removeItem(item),
                                  ),
                                  Text("$quantity", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black)),
                                  
                                  IconButton(
                                    icon: const Icon(Icons.add, color: AppColors.primary, size: 20),
                                    onPressed: () => cart.addItem(item),
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                    boxShadow: [BoxShadow(color: Colors.grey.withAlpha(26), blurRadius: 10, spreadRadius: 5)],

                  ),
                  child: Column(
                    children: [
                      billRow("Item Total", cart.totalAmount),
                      billRow("Delivery (1km)", deliveryCharge),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "GST",
                              style: TextStyle(fontSize: 16, color: Colors.black, fontWeight: FontWeight.w500),
                            ),
                            
                            const Text(
                              "Included",
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.primary),
                            ),
                          ],
                        ),
                      ),
                      const Divider(thickness: 1, height: 24),
                      billRow("Grand Total", cart.totalAmount + deliveryCharge, bold: true),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PaymentScreen(address: addressProvider.address),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.greenColor,
                            side: BorderSide(color: AppColors.greenColor),

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),

                          child: const Text(
                            "Proceed to Checkout",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                          ),

                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget billRow(String title, double value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 16, color: Colors.black, fontWeight: bold ? FontWeight.bold : FontWeight.w500),
          ),
          
          Text(
            "₹${value.toStringAsFixed(2)}",
            style: TextStyle(fontSize: 17, fontWeight: bold ? FontWeight.bold : FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
