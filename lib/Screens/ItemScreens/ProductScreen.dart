import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../utils/colors.dart';
import '../../view/Cart/cartProvider.dart';
import '../../Screens/Checkout/AccountScreen/wishlistprovider.dart';
import '../../model/foodModel.dart';
import '../../view/Cart/CartScreen.dart';


class ProductScreen extends StatefulWidget {
  final Map<String, dynamic> product;
  const ProductScreen({super.key, required this.product});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();
    final int discount = (((widget.product["mrp"] - widget.product["price"]) / widget.product["mrp"]) * 100).round();

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: Text(widget.product["name"], style: const TextStyle(color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          Consumer<WishlistProvider>(
            builder: (context, wishlist, _) {
              final isInWishlist = wishlist.items.contains(widget.product["name"]);
              return IconButton(
                icon: Icon(
                  isInWishlist ? Icons.favorite : Icons.favorite_border,
                  color: isInWishlist ? AppColors.primary : Colors.black,
                ),
                onPressed: () {
                  if (isInWishlist) {
                    wishlist.removeItem(widget.product["name"]);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("${widget.product["name"]} removed from wishlist"),
                        backgroundColor: Colors.red,
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  } else {
                    wishlist.addItem(widget.product["name"]);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("${widget.product["name"]} added to wishlist"),
                        backgroundColor: AppColors.primary,
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  }
                },
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.share, color: Colors.black),
            onPressed: () {
              Share.share(
                'Check out ${widget.product["name"]} for just ₹${widget.product["price"]}! Amazing $discount% discount. Get it now from Homssey.',
                subject: 'Great Deal on ${widget.product["name"]}',
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset(widget.product["img"], height: 220, width: double.infinity, fit: BoxFit.cover)),
          const SizedBox(height: 20),
          Text(widget.product["name"], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black)),

          const SizedBox(height: 8),
          Row(
            children: [
              Text("₹${widget.product["price"]}", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.primary)),
              const SizedBox(width: 8),
              Text("₹${widget.product["mrp"]}",
                  style: const TextStyle(fontSize: 14, decoration: TextDecoration.lineThrough, color: Colors.grey)),
              const SizedBox(width: 8),
              Text("$discount% OFF", style: TextStyle(fontSize: 14, color: AppColors.primary, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          const Text("• Fresh quality assured", style: TextStyle(color: Colors.black)),
          const Text("• Fast delivery available", style: TextStyle(color: Colors.black)),
          const Spacer(),
        ]),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(12),
        child: SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: () {
              cart.addItem(
                FoodModel(
                  name: widget.product["name"],
                  price: widget.product["price"],
                  image: widget.product["img"],
                  category: widget.product["category"],
                ),
              );
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Added to cart"), duration: Duration(seconds: 1)));
              Future.delayed(const Duration(milliseconds: 600), () {
                if (!context.mounted) return;
                Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen()));
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primary,
              side: BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text("ADD TO CART", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black)),
          ),
        ),
      ),
    );
  }
}
