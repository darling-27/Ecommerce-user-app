import 'package:cloud_firestore/cloud_firestore.dart';

enum OrderStatus {
  placed,
  confirmed,
  preparing,
  outForDelivery,
  delivered,
  cancelled
}

class OrderTracking {
  final String orderId;
  final OrderStatus status;
  final String statusMessage;
  final DateTime timestamp;
  final GeoPoint? deliveryLocation;
  final double? estimatedDeliveryTime;
  final String? deliveryPersonName;
  final String? deliveryPersonPhone;
  final String? deliveryPersonImage;

  OrderTracking({
    required this.orderId,
    required this.status,
    required this.statusMessage,
    required this.timestamp,
    this.deliveryLocation,
    this.estimatedDeliveryTime,
    this.deliveryPersonName,
    this.deliveryPersonPhone,
    this.deliveryPersonImage,
  });

  factory OrderTracking.fromMap(Map<String, dynamic> map) {
    return OrderTracking(
      orderId: map['orderId'] ?? '',
      status: OrderStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => OrderStatus.placed,
      ),
      statusMessage: map['statusMessage'] ?? '',
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      deliveryLocation: map['deliveryLocation'],
      estimatedDeliveryTime: map['estimatedDeliveryTime'],
      deliveryPersonName: map['deliveryPersonName'],
      deliveryPersonPhone: map['deliveryPersonPhone'],
      deliveryPersonImage: map['deliveryPersonImage'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'status': status.name,
      'statusMessage': statusMessage,
      'timestamp': Timestamp.fromDate(timestamp),
      'deliveryLocation': deliveryLocation,
      'estimatedDeliveryTime': estimatedDeliveryTime,
      'deliveryPersonName': deliveryPersonName,
      'deliveryPersonPhone': deliveryPersonPhone,
      'deliveryPersonImage': deliveryPersonImage,
    };
  }

  // Get status display text
  String get statusDisplayText {
    switch (status) {
      case OrderStatus.placed:
        return 'Order Placed';
      case OrderStatus.confirmed:
        return 'Order Confirmed';
      case OrderStatus.preparing:
        return 'Preparing Your Order';
      case OrderStatus.outForDelivery:
        return 'Out for Delivery';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  // Get status description
  String get statusDescription {
    switch (status) {
      case OrderStatus.placed:
        return 'We have received your order';
      case OrderStatus.confirmed:
        return 'Your order has been confirmed';
      case OrderStatus.preparing:
        return 'Our team is preparing your order';
      case OrderStatus.outForDelivery:
        return 'Your order is on the way to you';
      case OrderStatus.delivered:
        return 'Order successfully delivered';
      case OrderStatus.cancelled:
        return 'Order has been cancelled';
    }
  }

  // Get progress percentage (0-100)
  int get progressPercentage {
    switch (status) {
      case OrderStatus.placed:
        return 20;
      case OrderStatus.confirmed:
        return 40;
      case OrderStatus.preparing:
        return 60;
      case OrderStatus.outForDelivery:
        return 80;
      case OrderStatus.delivered:
        return 100;
      case OrderStatus.cancelled:
        return 0;
    }
  }

  // Check if order is active
  bool get isActive =>
      status != OrderStatus.delivered && status != OrderStatus.cancelled;

  // Get estimated delivery time text
  String get estimatedDeliveryText {
    if (estimatedDeliveryTime == null) return '';
    final minutes = estimatedDeliveryTime!.round();
    if (minutes < 60) {
      return '$minutes minutes';
    } else {
      final hours = (minutes / 60).floor();
      final remainingMinutes = minutes % 60;
      if (remainingMinutes == 0) {
        return '$hours hour${hours > 1 ? 's' : ''}';
      } else {
        return '$hours hour${hours > 1 ? 's' : ''} $remainingMinutes min';
      }
    }
  }
}