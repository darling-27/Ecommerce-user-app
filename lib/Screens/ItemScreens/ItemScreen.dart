import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../view/Cart/cartProvider.dart';
import '../../Screens/Checkout/AccountScreen/wishlistprovider.dart';
import '../../model/foodModel.dart';
import 'ProductScreen.dart';
import '../../utils/colors.dart';


class ItemScreen extends StatefulWidget {
  final String category;
  const ItemScreen({super.key, required this.category});

  @override
  State<ItemScreen> createState() => _ItemScreenState();
}

class _ItemScreenState extends State<ItemScreen> {
  final TextEditingController searchController = TextEditingController();

  final List<Map<String, dynamic>> allItems = [
    {"name": "Tomato", "price": 40, "mrp": 60, "img": "assets/img/grocery/vegetables.jpeg", "category": "Vegetables", "fav": false},
    {"name": "Potato", "price": 30, "mrp": 45, "img": "assets/img/grocery/vegetables.jpeg", "category": "Vegetables", "fav": false},
    {"name": "Apple", "price": 120, "mrp": 160, "img": "assets/img/grocery/fruits.jpeg", "category": "Fruits", "fav": false},
    {"name": "Milk Packet", "price": 55, "mrp": 65, "img": "assets/img/grocery/vegetables.jpeg", "category": "Dairy", "fav": false},
  ];

  late List<Map<String, dynamic>> filteredItems;

  @override
  void initState() {
    super.initState();
    filteredItems = allItems.where((e) => e["category"] == widget.category).toList();
  }

  void onSearch(String value) {
    setState(() {
      filteredItems = allItems
          .where((item) =>
      item["category"] == widget.category &&
          item["name"].toLowerCase().contains(value.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(widget.category, style: const TextStyle(color: Colors.black)), centerTitle: true),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              onChanged: onSearch,
              decoration: InputDecoration(
                hintText: "Search ${widget.category}",
                hintStyle: const TextStyle(color: Colors.black54),
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: GridView.builder(
                itemCount: filteredItems.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.68),
                itemBuilder: (context, index) {
                  final product = filteredItems[index];
                  final int discount = (((product["mrp"] - product["price"]) / product["mrp"]) * 100).round();

                  return Container(
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [BoxShadow(color: Colors.black.withAlpha(12), blurRadius: 8, offset: const Offset(0, 4))]),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Stack(
                              children: [
                                InkWell(
                                  onTap: () {
                                    Navigator.push(context, MaterialPageRoute(builder: (_) => ProductScreen(product: product)));
                                  },
                                  child: Center(child: Image.asset(product["img"], fit: BoxFit.contain)),
                                ),
                                Positioned(
                                  right: 0,
                                  top: 0,
                                  child: Consumer<WishlistProvider>(
                                    builder: (context, wishlist, _) {
                                      final isInWishlist = wishlist.items.contains(product["name"]);
                                      return IconButton(
                                        icon: Icon(
                                          isInWishlist ? Icons.favorite : Icons.favorite_border,
                                          color: isInWishlist ? AppColors.primary : Colors.grey,
                                        ),
                                        onPressed: () {
                                          if (isInWishlist) {
                                            wishlist.removeItem(product["name"]);
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text("${product["name"]} removed from wishlist"),
                                                backgroundColor: Colors.red,
                                                behavior: SnackBarBehavior.floating,
                                                duration: const Duration(seconds: 1),
                                              ),
                                            );
                                          } else {
                                            wishlist.addItem(product["name"]);
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text("${product["name"]} added to wishlist"),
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
                                ),
                                Positioned(
                                  left: 0,
                                  top: 0,
                                  child: IconButton(
                                    icon: const Icon(Icons.share, color: Colors.grey, size: 20),
                                    onPressed: () {
                                      Share.share(
                                        'Check out ${product["name"]} for just ₹${product["price"]}! Get it now from Homssey.',
                                        subject: 'Great Deal on ${product["name"]}',
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(product["name"], maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black)),

                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text("₹${product["price"]}", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                              const SizedBox(width: 6),
                              Text("₹${product["mrp"]}",
                                  style: const TextStyle(fontSize: 12, color: Colors.grey, decoration: TextDecoration.lineThrough)),
                            ],
                          ),
                          Text("$discount% OFF", style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),

                          const SizedBox(height: 6),
                          SizedBox(
                            height: 32,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.primary,
                                side: BorderSide(color: AppColors.primary),

                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                              onPressed: () {
                                cart.addItem(FoodModel(
                                  name: product["name"],
                                  price: product["price"],
                                  image: product["img"],
                                  category: product["category"],
                                ));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("${product["name"]} added to cart"), duration: const Duration(seconds: 1)),
                                );
                              },
                              child: const Text("ADD", style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black)),
                              
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
