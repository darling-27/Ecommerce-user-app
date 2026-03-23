import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:project/Screens/Checkout/AccountScreen/OrderHistoryScreen.dart';
import 'package:project/utils/colors.dart';
import 'package:project/view/Categories/Categorie.dart';
import 'package:project/view/Food/FoodScreen.dart';
import 'package:project/view/home/home.dart';
import '../Cart/CartScreen.dart';

class BottomNavigationFrame extends StatefulWidget {
  const BottomNavigationFrame({super.key});

  @override
  State<BottomNavigationFrame> createState() => _BottomNavigationFrameState();
}

class _BottomNavigationFrameState extends State<BottomNavigationFrame> {
  int _currentIndex = 0;

  List<Widget> get _screens => [
    const HomeScreen(),
    const FoodScreen(),
    const CategoryScreen(),
    const OrderHistoryScreen(),
    const CartScreen(),
  ];

  void _onTap(int index) => setState(() => _currentIndex = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Container(
          height: 72,
          decoration: BoxDecoration(
            color: AppColors.white, // nav bg white
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.black,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(13),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: _onTap,
              type: BottomNavigationBarType.fixed,
              backgroundColor: AppColors.white,
              selectedItemColor: AppColors.primary,
              unselectedItemColor: Colors.black,
              showUnselectedLabels: true,
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
              unselectedLabelStyle: const TextStyle(fontSize: 10),
              items: const [
                BottomNavigationBarItem(
                  icon: FaIcon(FontAwesomeIcons.house, size: 22),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: FaIcon(FontAwesomeIcons.bowlFood, size: 22),
                  label: 'Food',
                ),
                BottomNavigationBarItem(
                  icon: FaIcon(FontAwesomeIcons.basketShopping, size: 22),
                  label: 'Categories',
                ),
                BottomNavigationBarItem(
                  icon: FaIcon(FontAwesomeIcons.clockRotateLeft, size: 22),
                  label: 'Orders',
                ),
                BottomNavigationBarItem(
                  icon: FaIcon(FontAwesomeIcons.cartShopping, size: 22),
                  label: 'Cart',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
