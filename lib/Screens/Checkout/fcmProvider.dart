import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../../utils/notifications.dart';

class FCMProvider with ChangeNotifier {
  String? _fcmToken;
  bool _isTokenRefreshing = false;
  
  String? get fcmToken => _fcmToken;
  bool get isTokenRefreshing => _isTokenRefreshing;

  Future<void> initializeFCM() async {
    try {
      await NotificationService.initialize();
      _fcmToken = await NotificationService.getToken();
      notifyListeners();
      
      // Listen for token refresh
      FirebaseMessaging.instance.onTokenRefresh.listen((token) {
        _fcmToken = token;
        _isTokenRefreshing = false;
        notifyListeners();
      }).onError((err) {
        debugPrint('Error refreshing token: $err');
        _isTokenRefreshing = false;
        notifyListeners();
      });
    } catch (e) {
      debugPrint('Error initializing FCM: $e');
    }
  }

  Future<void> refreshToken() async {
    _isTokenRefreshing = true;
    notifyListeners();
    
    _fcmToken = await NotificationService.getToken();
    _isTokenRefreshing = false;
    notifyListeners();
  }

  void subscribeToTopic(String topic) {
    NotificationService.subscribeToTopic(topic);
  }

  void unsubscribeFromTopic(String topic) {
    NotificationService.unsubscribeFromTopic(topic);
  }
}