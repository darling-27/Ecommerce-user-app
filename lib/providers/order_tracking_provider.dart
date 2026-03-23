import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../model/order_tracking.dart';

class OrderTrackingProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Active tracking subscriptions
  final Map<String, StreamSubscription> _subscriptions = {};
  
  // Current tracking data
  final Map<String, OrderTracking> _trackingData = {};
  
  // Get tracking data for an order
  OrderTracking? getTrackingData(String orderId) => _trackingData[orderId];
  
  // Check if tracking is active for an order
  bool isTrackingActive(String orderId) => _subscriptions.containsKey(orderId);
  
  // Start tracking an order
  void startTracking(String orderId) {
    if (_subscriptions.containsKey(orderId)) return;
    
    final subscription = _firestore
        .collection('order_tracking')
        .doc(orderId)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.exists) {
        final tracking = OrderTracking.fromMap(snapshot.data()!);
        _trackingData[orderId] = tracking;
        notifyListeners();
      }
    });
    
    _subscriptions[orderId] = subscription;
  }
  
  // Stop tracking an order
  void stopTracking(String orderId) {
    _subscriptions[orderId]?.cancel();
    _subscriptions.remove(orderId);
    _trackingData.remove(orderId);
    notifyListeners();
  }
  
  // Stop all tracking
  void stopAllTracking() {
    _subscriptions.values.forEach((sub) => sub.cancel());
    _subscriptions.clear();
    _trackingData.clear();
    notifyListeners();
  }
  
  // Update order status (for admin/delivery use)
  Future<void> updateOrderStatus({
    required String orderId,
    required OrderStatus status,
    String? statusMessage,
    GeoPoint? deliveryLocation,
    double? estimatedDeliveryTime,
    String? deliveryPersonName,
    String? deliveryPersonPhone,
    String? deliveryPersonImage,
  }) async {
    final tracking = OrderTracking(
      orderId: orderId,
      status: status,
      statusMessage: statusMessage ?? '',
      timestamp: DateTime.now(),
      deliveryLocation: deliveryLocation,
      estimatedDeliveryTime: estimatedDeliveryTime,
      deliveryPersonName: deliveryPersonName,
      deliveryPersonPhone: deliveryPersonPhone,
      deliveryPersonImage: deliveryPersonImage,
    );
    
    await _firestore
        .collection('order_tracking')
        .doc(orderId)
        .set(tracking.toMap());
  }
  
  // Simulate order progression (for testing)
  void simulateOrderProgression(String orderId) {
    final statuses = [
      OrderStatus.placed,
      OrderStatus.confirmed,
      OrderStatus.preparing,
      OrderStatus.outForDelivery,
      OrderStatus.delivered,
    ];
    
    int currentIndex = 0;
    
    Timer.periodic(const Duration(seconds: 10), (timer) {
      if (currentIndex >= statuses.length) {
        timer.cancel();
        return;
      }
      
      final status = statuses[currentIndex];
      String message = '';
      
      switch (status) {
        case OrderStatus.placed:
          message = 'Your order has been placed successfully';
          break;
        case OrderStatus.confirmed:
          message = 'Restaurant has confirmed your order';
          break;
        case OrderStatus.preparing:
          message = 'Your food is being prepared';
          break;
        case OrderStatus.outForDelivery:
          message = 'Your order is out for delivery';
          break;
        case OrderStatus.delivered:
          message = 'Order delivered successfully!';
          break;
        case OrderStatus.cancelled:
          message = 'Order has been cancelled';
          break;
      }
      
      updateOrderStatus(
        orderId: orderId,
        status: status,
        statusMessage: message,
        estimatedDeliveryTime: status == OrderStatus.outForDelivery ? 15.0 : null,
        deliveryPersonName: status == OrderStatus.outForDelivery ? 'John Delivery' : null,
        deliveryPersonPhone: status == OrderStatus.outForDelivery ? '+1234567890' : null,
      );
      
      currentIndex++;
    });
  }
  
  @override
  void dispose() {
    stopAllTracking();
    super.dispose();
  }
}