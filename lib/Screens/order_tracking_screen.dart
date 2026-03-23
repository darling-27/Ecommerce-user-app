import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../model/order_tracking.dart';
import '../../providers/order_tracking_provider.dart';
import '../../utils/colors.dart';

class OrderTrackingScreen extends StatefulWidget {
  final String orderId;
  final double orderAmount;
  final String orderDate;

  const OrderTrackingScreen({
    super.key,
    required this.orderId,
    required this.orderAmount,
    required this.orderDate,
  });

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  @override
  void initState() {
    super.initState();
    // Start tracking when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderTrackingProvider>().startTracking(widget.orderId);
    });
  }

  @override
  void dispose() {
    // Stop tracking when screen closes
    context.read<OrderTrackingProvider>().stopTracking(widget.orderId);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Tracking'),
        backgroundColor: AppColors.greenColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer<OrderTrackingProvider>(
        builder: (context, trackingProvider, _) {
          final tracking = trackingProvider.getTrackingData(widget.orderId);
          
          if (tracking == null) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading tracking information...'),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Order Summary Card
                _buildOrderSummaryCard(),
                const SizedBox(height: 20),
                
                // Progress Tracker
                _buildProgressTracker(tracking),
                const SizedBox(height: 20),
                
                // Current Status
                _buildCurrentStatusCard(tracking),
                const SizedBox(height: 20),
                
                // Estimated Delivery
                if (tracking.estimatedDeliveryText.isNotEmpty)
                  _buildEstimatedDeliveryCard(tracking),
                
                // Delivery Person Info
                if (tracking.deliveryPersonName != null)
                  _buildDeliveryPersonCard(tracking),
                
                const SizedBox(height: 20),
                
                // Timeline
                _buildTimeline(tracking),
                
                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderSummaryCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Order Summary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Order ID:'),
                Text(
                  '#${widget.orderId.substring(0, 8)}',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Order Date:'),
                Text(
                  widget.orderDate,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Amount:'),
                Text(
                  '₹${widget.orderAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.greenColor,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressTracker(OrderTracking tracking) {
    final statuses = [
      OrderStatus.placed,
      OrderStatus.confirmed,
      OrderStatus.preparing,
      OrderStatus.outForDelivery,
      OrderStatus.delivered,
    ];

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Order Progress',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            
            // Progress bar
            LinearProgressIndicator(
              value: tracking.progressPercentage / 100,
              backgroundColor: Colors.grey.shade200,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.greenColor),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 16),
            
            // Status indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(statuses.length, (index) {
                final status = statuses[index];
                final isCompleted = _getStatusIndex(status) <= _getStatusIndex(tracking.status);
                final isCurrent = status == tracking.status;
                
                return Column(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isCompleted 
                            ? AppColors.greenColor 
                            : Colors.grey.shade300,
                        border: isCurrent 
                            ? Border.all(color: AppColors.greenColor, width: 3)
                            : null,
                      ),
                      child: isCompleted
                          ? const Icon(Icons.check, color: Colors.white, size: 18)
                          : null,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getStatusShortText(status),
                      style: TextStyle(
                        fontSize: 10,
                        color: isCompleted ? AppColors.greenColor : Colors.grey,
                        fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentStatusCard(OrderTracking tracking) {
    return Card(
      elevation: 2,
      color: tracking.status == OrderStatus.delivered 
          ? Colors.green.shade50 
          : tracking.status == OrderStatus.cancelled 
              ? Colors.red.shade50 
              : Colors.orange.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getStatusIcon(tracking.status),
                  color: _getStatusColor(tracking.status),
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  tracking.statusDisplayText,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _getStatusColor(tracking.status),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              tracking.statusDescription,
              style: const TextStyle(fontSize: 14),
            ),
            if (tracking.statusMessage.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Text(
                  tracking.statusMessage,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEstimatedDeliveryCard(OrderTracking tracking) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(
              Icons.access_time,
              color: AppColors.greenColor,
              size: 24,
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Estimated Delivery',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  tracking.estimatedDeliveryText,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.greenColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryPersonCard(OrderTracking tracking) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Delivery Person',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey.shade200,
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: const Icon(
                    FontAwesomeIcons.user,
                    color: Colors.grey,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tracking.deliveryPersonName ?? 'Delivery Person',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.phone,
                          size: 16,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          tracking.deliveryPersonPhone ?? 'N/A',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.greenColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'CALL',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeline(OrderTracking tracking) {
    final timelineItems = [
      _TimelineItem(
        status: OrderStatus.placed,
        title: 'Order Placed',
        description: 'We have received your order',
        time: widget.orderDate,
        icon: Icons.check_circle,
      ),
      _TimelineItem(
        status: OrderStatus.confirmed,
        title: 'Order Confirmed',
        description: 'Restaurant has confirmed your order',
        time: '2:30 PM',
        icon: Icons.restaurant,
      ),
      _TimelineItem(
        status: OrderStatus.preparing,
        title: 'Preparing Order',
        description: 'Your food is being prepared',
        time: '2:45 PM',
        icon: Icons.restaurant_menu,
      ),
      _TimelineItem(
        status: OrderStatus.outForDelivery,
        title: 'Out for Delivery',
        description: 'Your order is on the way',
        time: '3:15 PM',
        icon: Icons.delivery_dining,
      ),
      _TimelineItem(
        status: OrderStatus.delivered,
        title: 'Delivered',
        description: 'Order successfully delivered',
        time: '3:30 PM',
        icon: Icons.check_circle_outline,
      ),
    ];

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Order Timeline',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...List.generate(timelineItems.length, (index) {
              final item = timelineItems[index];
              final isCompleted = _getStatusIndex(item.status) <= _getStatusIndex(tracking.status);
              final isCurrent = item.status == tracking.status;
              
              return _buildTimelineItem(item, isCompleted, isCurrent, index == timelineItems.length - 1);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem(_TimelineItem item, bool isCompleted, bool isCurrent, bool isLast) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted 
                    ? AppColors.greenColor 
                    : Colors.grey.shade300,
              ),
              child: Icon(
                isCompleted ? Icons.check : null,
                size: 16,
                color: Colors.white,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: isCompleted ? AppColors.greenColor : Colors.grey.shade300,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: TextStyle(
                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                    color: isCompleted ? Colors.black : Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.description,
                  style: TextStyle(
                    fontSize: 13,
                    color: isCompleted ? Colors.grey.shade700 : Colors.grey.shade500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.time,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Helper methods
  int _getStatusIndex(OrderStatus status) {
    switch (status) {
      case OrderStatus.placed: return 0;
      case OrderStatus.confirmed: return 1;
      case OrderStatus.preparing: return 2;
      case OrderStatus.outForDelivery: return 3;
      case OrderStatus.delivered: return 4;
      case OrderStatus.cancelled: return 5;
    }
  }

  String _getStatusShortText(OrderStatus status) {
    switch (status) {
      case OrderStatus.placed: return 'Placed';
      case OrderStatus.confirmed: return 'Confirmed';
      case OrderStatus.preparing: return 'Preparing';
      case OrderStatus.outForDelivery: return 'Delivery';
      case OrderStatus.delivered: return 'Delivered';
      case OrderStatus.cancelled: return 'Cancelled';
    }
  }

  IconData _getStatusIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.placed: return Icons.check_circle;
      case OrderStatus.confirmed: return Icons.restaurant;
      case OrderStatus.preparing: return Icons.restaurant_menu;
      case OrderStatus.outForDelivery: return Icons.delivery_dining;
      case OrderStatus.delivered: return Icons.check_circle_outline;
      case OrderStatus.cancelled: return Icons.cancel;
    }
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.placed: return Colors.orange;
      case OrderStatus.confirmed: return Colors.blue;
      case OrderStatus.preparing: return Colors.purple;
      case OrderStatus.outForDelivery: return AppColors.greenColor;
      case OrderStatus.delivered: return Colors.green;
      case OrderStatus.cancelled: return Colors.red;
    }
  }
}

class _TimelineItem {
  final OrderStatus status;
  final String title;
  final String description;
  final String time;
  final IconData icon;

  _TimelineItem({
    required this.status,
    required this.title,
    required this.description,
    required this.time,
    required this.icon,
  });
}