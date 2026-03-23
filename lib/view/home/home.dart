import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:provider/provider.dart';
import '../../Screens/Checkout/AccountScreen/account_screen.dart';
import '../../Screens/Checkout/AccountScreen/addrassProvider.dart';
import '../../Screens/ItemScreens/ItemScreen.dart';
import '../../Screens/ItemScreens/ProductScreen.dart';
import '../../model/foodModel.dart';
import '../../utils/colors.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController = TextEditingController();

  final List<Map<String, String>> grocerys = [
    {
      "img": "assets/img/grocery/vegetables.jpeg",
      "text": "Vegetables",
      "category": "Vegetables"
    },
    {
      "img": "assets/img/grocery/fruits.jpeg",
      "text": "Fruits",
      "category": "Fruits"
    },
    {
      "img": "assets/img/grocery/chicken.jpeg",
      "text": "Meat",
      "category": "Meat"
    },
    {
      "img": "assets/img/grocery/dryfruits.jpeg",
      "text": "Spices",
      "category": "Spices"
    },
  ];

  final List<Map<String, String>> snacksAndDrinks = [
    {
      "img": "assets/img/grocery/chips.jpeg",
      "text": "Chips & Wafers",
      "category": "Snacks"
    },
    {
      "img": "assets/img/grocery/biscuits.jpeg",
      "text": "Biscuits",
      "category": "Snacks"
    },
    {
      "img": "assets/img/grocery/dryfruits.jpeg",
      "text": "Dry Fruits",
      "category": "Snacks"
    },
    {
      "img": "assets/img/grocery/chicken.jpeg",
      "text": "Cold Drinks",
      "category": "Drinks"
    },
  ];

  final List<FoodModel> foods = [
    FoodModel(name: 'Biryani', image: 'assets/img/biryani.jpg', price: 250, category: 'Food', rating: 4.5, type: 'Non-Veg'),
    FoodModel(name: 'Pizza', image: 'assets/img/pizza.jpg', price: 350, category: 'Food', rating: 4.2, type: 'Veg'),
    FoodModel(name: 'Burger', image: 'assets/img/burger.jpg', price: 150, category: 'Food', rating: 4.3, type: 'Veg'),
    FoodModel(name: 'Dosa', image: 'assets/img/dosa.jpg', price: 120, category: 'Food', rating: 4.7, type: 'Veg'),
  ];

  final List<String> banners = const [
    "assets/img/biryani.jpg",
    "assets/img/Does-Biryani.png",
  ];

  late List<Map<String, String>> filteredGrocerys;
  late List<Map<String, String>> filteredSnacksAndDrinks;
  late List<FoodModel> filteredFoods;

  @override
  void initState() {
    super.initState();
    filteredGrocerys = grocerys;
    filteredSnacksAndDrinks = snacksAndDrinks;
    filteredFoods = foods;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void onSearch(String value) {
    final query = value.toLowerCase();
    setState(() {
      filteredGrocerys = grocerys
          .where((item) => item["text"]!.toLowerCase().contains(query))
          .toList();
      filteredSnacksAndDrinks = snacksAndDrinks
          .where((item) => item["text"]!.toLowerCase().contains(query))
          .toList();
      filteredFoods = foods
          .where((item) => item.name.toLowerCase().contains(query))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final addressProvider = context.watch<AddressProvider>();

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Homssey",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 4),
            Text(
              addressProvider.address.isEmpty
                  ? "Add your address"
                  : addressProvider.address,
              style: const TextStyle(fontSize: 12, color: Colors.white70),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.location_on_outlined, color: Colors.white),
            onPressed: () => _showAddressDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AccountMainScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🔍 SEARCH
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: searchController,
                onChanged: onSearch,
                decoration: InputDecoration(
                  hintText: "Search groceries & food",
                  prefixIcon: const Icon(Icons.search, color: Colors.black),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.black, width: 1.5),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.black, width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.primary, width: 2),
                  ),
                ),
              ),
            ),

            /// 🎯 BANNER
            CarouselSlider(
              items: banners.map((img) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    image: DecorationImage(
                      image: AssetImage(img),
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              }).toList(),
              options: CarouselOptions(
                height: 160,
                autoPlay: true,
                enlargeCenterPage: true,
              ),
            ),

            if (filteredGrocerys.isNotEmpty) ...[
              const SizedBox(height: 25),
              sectionTitle("Grocery's"),
              categoryGrid(filteredGrocerys),
            ],
            if (filteredSnacksAndDrinks.isNotEmpty) ...[
              const SizedBox(height: 25),
              sectionTitle("Snacks & Drinks"),
              categoryGrid(filteredSnacksAndDrinks),
            ],
            if (filteredFoods.isNotEmpty) ...[
              const SizedBox(height: 25),
              sectionTitle("Food"),
              foodGrid(filteredFoods),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  /// 🔹 SECTION TITLE
  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
      ),
    );
  }

  /// 🔹 CATEGORY GRID
  Widget categoryGrid(List<Map<String, String>> list) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: () => openCategory(
            context,
            list[index]["category"]!,
          ),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9), // Light green background for categories
                    borderRadius: BorderRadius.circular(8),
                    image: DecorationImage(
                      image: AssetImage(list[index]["img"]!),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                list[index]["text"]!,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.black),
              ),
            ],
          ),
        );
      },
    );
  }

  /// 🔹 FOOD GRID
  Widget foodGrid(List<FoodModel> list) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemBuilder: (context, index) {
        final food = list[index];
        return GestureDetector(
          onTap: () {
            final productMap = {
              "name": food.name,
              "price": food.price,
              "mrp": food.price, 
              "img": food.image,
              "category": food.category,
            };
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductScreen(product: productMap),
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    food.image,
                    fit: BoxFit.cover,
                    width: double.infinity,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                food.name,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
              ),
              Text(
                "₹${food.price}",
                style: TextStyle(fontSize: 14, color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        );
      },
    );
  }

  /// 🏠 ADDRESS DIALOG
  void _showAddressDialog(BuildContext context) {
    final controller = TextEditingController(
      text: context.read<AddressProvider>().address,
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Enter Address", style: TextStyle(color: Colors.black)),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: "House no, Street, Area",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.black)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.black)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.black54)),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AddressProvider>().setAddress(controller.text);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text("Save", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  /// 🔹 OPEN ITEM SCREEN (Vegetables, Fruits, etc.)
  void openCategory(BuildContext context, String category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ItemScreen(category: category),
      ),
    );
  }
}
