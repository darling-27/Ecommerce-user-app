import 'foodModel.dart';

enum OrderStatus { pending, delivered, cancelled }

class Order {
  final String id;
  final double amount;
  OrderStatus status;
  final DateTime date;
  final String paymentMethod;
  final List<FoodModel> items;

  Order({
    required this.id,
    required this.amount,
    this.status = OrderStatus.pending,
    required this.date,
    this.paymentMethod = "COD",
    this.items = const [],
  });
}
