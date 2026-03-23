import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'fcmProvider.dart';
import 'package:flutter/services.dart';
import 'package:project/utils/colors.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black, // As per user preference for black header
        title: const Text('Notification Settings'),
        centerTitle: true,
      ),
      body: Consumer<FCMProvider>(
        builder: (context, fcmProvider, child) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'FCM Token:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: SelectableText(
                            fcmProvider.fcmToken ?? 'Loading...',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: fcmProvider.isTokenRefreshing 
                                    ? null 
                                    : () => fcmProvider.refreshToken(),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary, // Use AppColors.primary
                                ),
                                child: fcmProvider.isTokenRefreshing
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        ),
                                      )
                                    : const Text('Refresh Token'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            IconButton(
                              onPressed: () {
                                Clipboard.setData(
                                  ClipboardData(text: fcmProvider.fcmToken ?? ''),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Token copied to clipboard')),
                                );
                              },
                              icon: const Icon(Icons.copy),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Notification Topics:',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildTopicToggle(
                  context: context,
                  topic: 'orders',
                  title: 'Order Updates',
                  description: 'Receive updates about your orders',
                  fcmProvider: fcmProvider,
                ),
                const SizedBox(height: 12),
                _buildTopicToggle(
                  context: context,
                  topic: 'promotions',
                  title: 'Promotions & Offers',
                  description: 'Get notified about special deals',
                  fcmProvider: fcmProvider,
                ),
                const SizedBox(height: 12),
                _buildTopicToggle(
                  context: context,
                  topic: 'general',
                  title: 'General Notifications',
                  description: 'Important app updates and news',
                  fcmProvider: fcmProvider,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTopicToggle({
    required BuildContext context,
    required String topic,
    required String title,
    required String description,
    required FCMProvider fcmProvider,
  }) {
    // For simplicity, we'll just show toggles without actual subscription management
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: true, // In a real implementation, this would reflect actual subscription status
              onChanged: (value) {
                if (value) {
                  fcmProvider.subscribeToTopic(topic);
                } else {
                  fcmProvider.unsubscribeFromTopic(topic);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}