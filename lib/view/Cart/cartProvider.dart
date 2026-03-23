import 'package:flutter/material.dart';
import '../../model/foodModel.dart';

class CartProvider extends ChangeNotifier {
  final Map<FoodModel, int> _items = {};

  Map<FoodModel, int> get items => _items;

  // ➕ ADD ITEM
  void addItem(FoodModel food) {
    if (_items.containsKey(food)) {
      _items[food] = _items[food]! + 1;
    } else {
      _items[food] = 1;
    }
    notifyListeners();
  }

  // ➖ REMOVE ITEM
  void removeItem(FoodModel food) {
    if (!_items.containsKey(food)) return;

    if (_items[food]! > 1) {
      _items[food] = _items[food]! - 1;
    } else {
      _items.remove(food);
    }
    notifyListeners();
  }

  // 🧮 TOTAL ITEMS (badge)
  int get totalItems {
    int total = 0;
    _items.forEach((_, qty) => total += qty);
    return total;
  }

  // 💰 TOTAL PRICE
  double get totalAmount {
    double total = 0;
    _items.forEach((food, qty) {
      total += food.price * qty;
    });
    return total;
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
