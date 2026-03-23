import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../model/foodModel.dart';
import '../../utils/colors.dart';
import '../Cart/cartProvider.dart';


class FoodScreen extends StatefulWidget {
  const FoodScreen({super.key});

  @override
  State<FoodScreen> createState() => _FoodScreenState();
}

class _FoodScreenState extends State<FoodScreen> {
  String selectedType = "All";
  String searchText = "";

  final foods = [
    FoodModel(
      name: "Chicken Dum Biryani",
      price: 180,
      image: "assets/img/grocery/biryani.jpg",
      type: "Non-Veg",
      rating: 4.5,
      category: 'Food',
    ),
    FoodModel(
      name: "Veg Biryani",
      price: 140,
      image: "assets/img/grocery/biryani.jpg",
      type: "Veg",
      rating: 4.2,
      category: 'Food',
    ),
    FoodModel(
      name: "Chicken Tikka Masala",
      price: 220,
      image: "assets/img/grocery/chicken.jpeg",
      type: "Non-Veg",
      rating: 4.6,
      category: 'Food',
    ),
    FoodModel(
      name: "Paneer Butter Masala",
      price: 180,
      image: "assets/img/grocery/biryani.jpg",
      type: "Veg",
      rating: 4.4,
      category: 'Food',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final filteredFoods = foods.where((food) {
      final matchesType =
          selectedType == "All" || food.type == selectedType;
      final matchesSearch = food.name
          .toLowerCase()
          .contains(searchText.toLowerCase());
      return matchesType && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,

      appBar: AppBar(
        backgroundColor: AppColors.blackColor,
        title: const Text("Food Menu", style: TextStyle(color: AppColors.whiteColor, fontWeight: FontWeight.bold)),


        automaticallyImplyLeading: false,

      ),
      body: Column(
        children: [
          // 🔍 SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search food...",
                hintStyle: const TextStyle(color: Colors.white),

                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: AppColors.whiteColor,



                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
            ),
          ),

          // 🧭 FILTER BUTTONS
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                navButton("All"),
                navButton("Veg"),
                navButton("Non-Veg"),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // 🍽 FOOD LIST
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: filteredFoods.length,
              itemBuilder: (_, i) => foodCard(filteredFoods[i]),
            ),
          ),
        ],
      ),
    );
  }

  Widget navButton(String title) {
    final isSelected = selectedType == title;
    return OutlinedButton(
      onPressed: () => setState(() => selectedType = title),
      style: OutlinedButton.styleFrom(
        backgroundColor: isSelected ? AppColors.greenColor : AppColors.whiteColor,
        foregroundColor: isSelected ? AppColors.whiteColor : AppColors.greenColor,
        side: const BorderSide(color: AppColors.greenColor),
      ),



      child: Text(title, style: const TextStyle(color: Colors.black)),
    );

  }

  Widget foodCard(FoodModel food) {
    final cart = context.read<CartProvider>();

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      elevation: 3,
      child: SizedBox(
        height: 140,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  food.image,
                  width: 110,
                  height: 120,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      food.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text("₹${food.price}",
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.black)),
                    
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.star,
                            size: 16, color: Colors.orange),
                        const SizedBox(width: 4),
                        Text("${food.rating}", style: const TextStyle(color: Colors.black)),

                        const SizedBox(width: 10),
                        Text(
                          food.type,
                          style: TextStyle(
                            color: food.type == "Veg"
                                ? Color(0xCD8B50C3)
                                : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                      ],
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  cart.addItem(food);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("${food.name} added to cart"),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.whiteColor,
                  foregroundColor: AppColors.greenColor,
                  side: const BorderSide(color: AppColors.greenColor),
                ),



                child: const Text("ADD", style: TextStyle(color: Colors.black)),

              ),
            ],
          ),
        ),
      ),
    );
  }
}
