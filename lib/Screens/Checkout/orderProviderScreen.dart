import 'package:flutter/material.dart';
import '../../model/foodModel.dart';
import '../../model/order.dart';

class OrderProvider with ChangeNotifier {
  final List<Order> _orders = [];

  List<Order> get orders => _orders;

  void addOrder(
    double amount,
    String method,
    List<FoodModel> items,
  ) {
    final order = Order(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      amount: amount,
      items: items,
      date: DateTime.now(),
      paymentMethod: method,
    );
    _orders.insert(0, order);
    notifyListeners();
  }

  void cancelOrder(String orderId) {
    final index = _orders.indexWhere((order) => order.id == orderId);
    if (index != -1) {
      _orders[index].status = OrderStatus.cancelled;
      notifyListeners();
    }
  }

  void clearOrders() {
    _orders.clear();
    notifyListeners();
  }
}
