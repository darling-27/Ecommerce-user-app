import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../orderProviderScreen.dart';
import '../../../model/order.dart';
import '../../../utils/colors.dart';


class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderProvider>().orders;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,

      appBar: AppBar(
        title: const Text("My Orders", style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.whiteColor)),

        elevation: 0,
        backgroundColor: AppColors.blackColor,
        foregroundColor: AppColors.whiteColor,
      ),


      body: orders.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_bag_outlined, size: 100, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text(
                    "No Orders Yet",
                    style: TextStyle(fontSize: 20, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Start shopping and place your first order!",
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final Order order = orders[index];
                final isDelivered = order.status == OrderStatus.delivered;
                final isCancelled = order.status == OrderStatus.cancelled;
                final isPending = order.status == OrderStatus.pending;

                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        colors: [
                          Colors.white,
                          isDelivered
                              ? Colors.green.shade50
                              : isCancelled
                                  ? Colors.red.shade50
                                  : Colors.orange.shade50,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withAlpha(77),

                                      borderRadius: BorderRadius.circular(10),
                                      image: order.items.isNotEmpty
                                          ? DecorationImage(
                                              image: AssetImage(order.items.first.image),
                                              fit: BoxFit.cover,
                                            )
                                          : null,
                                    ),
                                    child: order.items.isEmpty
                                        ? Icon(Icons.shopping_bag, color: AppColors.primary, size: 30)
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Order #${order.id.substring(0, 8)}",
                                        style: const TextStyle(fontSize: 12, color: Colors.black54),
                                      ),

                                      const SizedBox(height: 4),
                                      Text(
                                        "₹${order.amount.toStringAsFixed(0)}",
                                        style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),

                                      if (order.items.isNotEmpty)
                                        Text(
                                          "${order.items.length} ${order.items.length == 1 ? 'item' : 'items'}",
                                          style: const TextStyle(fontSize: 11, color: Colors.black54),
                                        ),

                                    ],
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: isDelivered
                                      ? AppColors.primary
                                      : isCancelled
                                          ? Colors.red
                                          : Colors.orange,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  order.status.name.toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Icon(Icons.access_time, size: 14, color: Colors.grey.shade600),
                              const SizedBox(width: 6),
                              Text(
                                order.date.toLocal().toString().substring(0, 16),
                                style: const TextStyle(fontSize: 12, color: Colors.black54),
                              ),

                              const SizedBox(width: 16),
                              Icon(Icons.payment, size: 14, color: Colors.grey.shade600),
                              const SizedBox(width: 6),
                              Text(
                                order.paymentMethod,
                                style: const TextStyle(fontSize: 12, color: Colors.black54),
                              ),

                            ],
                          ),
                          if (isPending) ...[
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () => _cancelOrder(context, order.id),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.shade50,
                                  foregroundColor: Colors.red,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    side: BorderSide(color: Colors.red.shade200),
                                  ),
                                ),
                                icon: const Icon(Icons.cancel_outlined, size: 18),
                                label: const Text("Cancel Order", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),

                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _cancelOrder(BuildContext context, String orderId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Cancel Order?"),
        content: const Text("Are you sure you want to cancel this order?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("No"),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<OrderProvider>().cancelOrder(orderId);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Order cancelled successfully"),
                  backgroundColor: Colors.red,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Yes, Cancel"),
          ),
        ],
      ),
    );
  }
}
