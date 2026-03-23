import 'package:flutter/material.dart';
import '../../Screens/Checkout/AccountScreen/account_screen.dart';
import '../../Screens/ItemScreens/ItemScreen.dart';
import '../../utils/colors.dart';


class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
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
    {
      "img": "assets/img/grocery/chips.jpeg",
      "text": "Atta, Dal & Rice",
      "category": "Grains"
    },
    {
      "img": "assets/img/grocery/eggs.jpeg",
      "text": "Dairy & Milk",
      "category": "Dairy"
    },
    {
      "img": "assets/img/grocery/biscuits.jpeg",
      "text": "Oil & Ghee",
      "category": "Oils"
    },
    {
      "img": "assets/img/grocery/chips.jpeg",
      "text": "Sauces",
      "category": "Sauces"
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
    {
      "img": "assets/img/grocery/chips.jpeg",
      "text": "Noodles",
      "category": "Snacks"
    },
    {
      "img": "assets/img/grocery/fruits.jpeg",
      "text": "Juices",
      "category": "Drinks"
    },
    {
      "img": "assets/img/grocery/biscuits.jpeg",
      "text": "Chocolates",
      "category": "Snacks"
    },
    {
      "img": "assets/img/grocery/eggs.jpeg",
      "text": "Ice Cream",
      "category": "Dairy"
    },
  ];

  final List<Map<String, String>> beautyAndPersonalCare = [
    {
      "img": "assets/img/grocery/biscuits.jpeg",
      "text": "Shampoo",
      "category": "Hair Care"
    },
    {
      "img": "assets/img/grocery/biscuits.jpeg",
      "text": "Soap",
      "category": "Body Care"
    },
    {
      "img": "assets/img/grocery/biscuits.jpeg",
      "text": "Face Wash",
      "category": "Skin Care"
    },
    {
      "img": "assets/img/grocery/biscuits.jpeg",
      "text": "Lotion",
      "category": "Skin Care"
    },
  ];

  final List<Map<String, String>> householdEssentials = [
    {
      "img": "assets/img/grocery/eggs.jpeg",
      "text": "Detergent",
      "category": "Laundry"
    },
    {
      "img": "assets/img/grocery/eggs.jpeg",
      "text": "Floor Cleaner",
      "category": "Cleaning"
    },
    {
      "img": "assets/img/grocery/eggs.jpeg",
      "text": "Dishwash Soap",
      "category": "Kitchen"
    },
    {
      "img": "assets/img/grocery/eggs.jpeg",
      "text": "Tissues",
      "category": "Paper Goods"
    },
  ];

  late List<Map<String, String>> filteredGrocerys;
  late List<Map<String, String>> filteredSnacksAndDrinks;
  late List<Map<String, String>> filteredBeautyAndPersonalCare;
  late List<Map<String, String>> filteredHouseholdEssentials;

  @override
  void initState() {
    super.initState();
    filteredGrocerys = grocerys;
    filteredSnacksAndDrinks = snacksAndDrinks;
    filteredBeautyAndPersonalCare = beautyAndPersonalCare;
    filteredHouseholdEssentials = householdEssentials;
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
      filteredBeautyAndPersonalCare = beautyAndPersonalCare
          .where((item) => item["text"]!.toLowerCase().contains(query))
          .toList();
      filteredHouseholdEssentials = householdEssentials
          .where((item) => item["text"]!.toLowerCase().contains(query))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,

      /// ✅ APP BAR WITH SEARCH + ACCOUNT
      appBar: AppBar(
        backgroundColor: AppColors.blackColor,

        elevation: 0,
        title: TextField(
          controller: searchController,
          onChanged: onSearch,
          decoration: InputDecoration(
            hintText: "Search products",
            hintStyle: const TextStyle(color: AppColors.whiteColor),
            prefixIcon: const Icon(Icons.search, color: AppColors.whiteColor),

            filled: true,
            fillColor: AppColors.whiteColor,
            contentPadding: EdgeInsets.zero,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            color: AppColors.blackColor,
            onPressed: () {


              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AccountMainScreen()),
              );
            },
          )
        ],
      ),

      /// ✅ BODY
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
            if (filteredBeautyAndPersonalCare.isNotEmpty) ...[
              const SizedBox(height: 25),
              sectionTitle("Beauty and Personal Care"),
              categoryGrid(filteredBeautyAndPersonalCare),
            ],
            if (filteredHouseholdEssentials.isNotEmpty) ...[
              const SizedBox(height: 25),
              sectionTitle("Household Essentials"),
              categoryGrid(filteredHouseholdEssentials),
            ],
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
                    color: AppColors.greenColor,

                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Image.asset(
                    list[index]["img"]!,
                    fit: BoxFit.cover,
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
