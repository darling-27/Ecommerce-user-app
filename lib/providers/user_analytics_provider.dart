import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:geolocator/geolocator.dart';
import '../../model/user_analytics.dart';

class UserAnalyticsProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DeviceInfoPlugin _deviceInfoPlugin = DeviceInfoPlugin();
  
  // Current session tracking
  UserSession? _currentSession;
  String _currentSessionId = '';
  Timer? _sessionTimer;
  int _sessionEventsCount = 0;
  
  // Analytics data
  Map<String, UserAnalyticsProfile> _userProfiles = {};
  List<UserBehaviorEvent> _recentEvents = [];
  Map<String, int> _pageViewCounts = {};
  Map<String, int> _eventCounts = {};
  
  // Configuration
  final int _sessionTimeoutMinutes = 30;
  final int _maxRecentEvents = 100;
  
  // Getters
  UserSession? get currentSession => _currentSession;
  String get currentSessionId => _currentSessionId;
  List<UserBehaviorEvent> get recentEvents => _recentEvents;
  Map<String, int> get pageViewCounts => _pageViewCounts;
  Map<String, int> get eventCounts => _eventCounts;
  
  // Initialize analytics
  void initialize() {
    _startNewSession();
    _setupSessionTimeout();
  }
  
  // Start new user session
  void _startNewSession() async {
    final user = _auth.currentUser;
    if (user == null) return;
    
    // End current session if exists
    if (_currentSession != null) {
      await _endCurrentSession();
    }
    
    // Get device information
    final deviceInfo = await _getDeviceInfo();
    final location = await _getCurrentLocation();
    
    // Create new session
    _currentSessionId = const Uuid().v4();
    _currentSession = UserSession(
      id: _currentSessionId,
      userId: user.uid,
      startTime: DateTime.now(),
      pageViews: 0,
      eventsCount: 0,
      pagesVisited: [],
      productsViewed: [],
      deviceType: deviceInfo['deviceType'] ?? 'Unknown',
      operatingSystem: deviceInfo['os'] ?? 'Unknown',
      browser: deviceInfo['browser'] ?? 'Unknown',
      ipAddress: deviceInfo['ip'] ?? 'Unknown',
      location: location,
      isCompleted: false,
    );
    
    // Save session to Firestore
    await _saveSession(_currentSession!);
    
    // Track session start event
    await trackEvent(
      eventType: 'session',
      eventName: 'session_start',
      eventData: {
        'sessionId': _currentSessionId,
        'deviceInfo': deviceInfo,
        'location': location,
      },
    );
  }
  
  // End current session
  Future<void> _endCurrentSession() async {
    if (_currentSession == null) return;
    
    final completedSession = _currentSession!.copyWith(
      endTime: DateTime.now(),
      isCompleted: true,
    );
    
    _currentSession = null;
    _sessionEventsCount = 0;
    
    // Save completed session
    await _saveSession(completedSession);
    
    // Update user profile
    await _updateUserProfile(completedSession);
    
    // Track session end event
    await trackEvent(
      eventType: 'session',
      eventName: 'session_end',
      eventData: {
        'sessionId': completedSession.id,
        'duration': completedSession.sessionDuration,
        'pageViews': completedSession.pageViews,
      },
    );
  }
  
  // Setup session timeout
  void _setupSessionTimeout() {
    _sessionTimer?.cancel();
    _sessionTimer = Timer.periodic(
      const Duration(minutes: 1),
      (timer) async {
        if (_currentSession != null) {
          final inactiveTime = DateTime.now().difference(_currentSession!.startTime);
          if (inactiveTime.inMinutes >= _sessionTimeoutMinutes) {
            await _endCurrentSession();
            _startNewSession();
          }
        }
      },
    );
  }
  
  // Track user behavior event
  Future<void> trackEvent({
    required String eventType,
    required String eventName,
    required Map<String, dynamic> eventData,
    String? productId,
    String? categoryId,
    String? orderId,
    String? pageUrl,
  }) async {
    final user = _auth.currentUser;
    if (user == null || _currentSession == null) return;
    
    final eventId = const Uuid().v4();
    final event = UserBehaviorEvent(
      id: eventId,
      userId: user.uid,
      eventType: eventType,
      eventName: eventName,
      eventData: eventData,
      productId: productId,
      categoryId: categoryId,
      orderId: orderId,
      timestamp: DateTime.now(),
      sessionId: _currentSessionId,
      deviceInfo: '${_currentSession!.deviceType} - ${_currentSession!.operatingSystem}',
      pageUrl: pageUrl,
    );
    
    // Save event
    await _saveEvent(event);
    
    // Update session
    _sessionEventsCount++;
    _currentSession = _currentSession!.copyWith(eventsCount: _sessionEventsCount);
    
    // Update counts
    _eventCounts[eventName] = (_eventCounts[eventName] ?? 0) + 1;
    
    // Add to recent events
    _recentEvents.insert(0, event);
    if (_recentEvents.length > _maxRecentEvents) {
      _recentEvents.removeLast();
    }
    
    notifyListeners();
  }
  
  // Track page view
  Future<void> trackPageView(String pageName, {String? pageUrl}) async {
    await trackEvent(
      eventType: 'navigation',
      eventName: 'page_view',
      eventData: {
        'pageName': pageName,
        'pageUrl': pageUrl ?? pageName,
      },
      pageUrl: pageUrl,
    );
    
    // Update session page views
    if (_currentSession != null) {
      final updatedPages = List<String>.from(_currentSession!.pagesVisited);
      updatedPages.add(pageName);
      
      _currentSession = _currentSession!.copyWith(
        pageViews: _currentSession!.pageViews + 1,
        pagesVisited: updatedPages,
      );
      
      _pageViewCounts[pageName] = (_pageViewCounts[pageName] ?? 0) + 1;
    }
  }
  
  // Track product view
  Future<void> trackProductView(String productId, String productName) async {
    await trackEvent(
      eventType: 'engagement',
      eventName: 'product_view',
      eventData: {
        'productId': productId,
        'productName': productName,
      },
      productId: productId,
    );
    
    // Update session product views
    if (_currentSession != null) {
      final updatedProducts = List<String>.from(_currentSession!.productsViewed);
      updatedProducts.add(productId);
      
      _currentSession = _currentSession!.copyWith(productsViewed: updatedProducts);
    }
  }
  
  // Track add to cart
  Future<void> trackAddToCart(String productId, double productPrice, int quantity) async {
    await trackEvent(
      eventType: 'engagement',
      eventName: 'add_to_cart',
      eventData: {
        'productId': productId,
        'productPrice': productPrice,
        'quantity': quantity,
        'totalValue': productPrice * quantity,
      },
      productId: productId,
    );
  }
  
  // Track purchase
  Future<void> trackPurchase(String orderId, double orderValue, List<String> productIds) async {
    await trackEvent(
      eventType: 'purchase',
      eventName: 'order_completed',
      eventData: {
        'orderId': orderId,
        'orderValue': orderValue,
        'productCount': productIds.length,
        'productIds': productIds,
      },
      orderId: orderId,
    );
  }
  
  // Track search
  Future<void> trackSearch(String query, int resultCount) async {
    await trackEvent(
      eventType: 'engagement',
      eventName: 'search',
      eventData: {
        'searchQuery': query,
        'resultCount': resultCount,
      },
    );
  }
  
  // Get device information
  Future<Map<String, String>> _getDeviceInfo() async {
    try {
      final deviceInfo = await _deviceInfoPlugin.deviceInfo;
      
      if (deviceInfo is AndroidDeviceInfo) {
        return {
          'deviceType': 'Android',
          'os': 'Android ${deviceInfo.version.release}',
          'browser': 'Mobile App',
          'ip': 'Unknown',
        };
      } else if (deviceInfo is IosDeviceInfo) {
        return {
          'deviceType': 'iOS',
          'os': 'iOS ${deviceInfo.systemVersion}',
          'browser': 'Mobile App',
          'ip': 'Unknown',
        };
      }
    } catch (e) {
      // Error getting device info
    }
    
    return {
      'deviceType': 'Unknown',
      'os': 'Unknown',
      'browser': 'Unknown',
      'ip': 'Unknown',
    };
  }
  
  // Get current location
  Future<String> _getCurrentLocation() async {
    try {
      bool serviceEnabled;
      LocationPermission permission;

      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return 'Location services disabled';

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return 'Location permission denied';
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return 'Location permission permanently denied';
      }

      final position = await Geolocator.getCurrentPosition();
      return '${position.latitude}, ${position.longitude}';
    } catch (e) {
      return 'Location unavailable';
    }
  }
  
  // Save event to Firestore
  Future<void> _saveEvent(UserBehaviorEvent event) async {
    try {
      await _firestore
          .collection('user_behavior_events')
          .doc(event.id)
          .set(event.toMap());
    } catch (e) {
      // Error saving event
    }
  }
  
  // Save session to Firestore
  Future<void> _saveSession(UserSession session) async {
    try {
      await _firestore
          .collection('user_sessions')
          .doc(session.id)
          .set(session.toMap());
    } catch (e) {
      // Error saving session
    }
  }
  
  // Update user profile
  Future<void> _updateUserProfile(UserSession completedSession) async {
    final user = _auth.currentUser;
    if (user == null) return;
    
    try {
      // Get existing profile or create new one
      final profileDoc = await _firestore
          .collection('user_analytics_profiles')
          .doc(user.uid)
          .get();
      
      UserAnalyticsProfile profile;
      
      if (profileDoc.exists) {
        final existingProfile = UserAnalyticsProfile.fromMap(profileDoc.data()!);
        profile = _mergeProfileWithSession(existingProfile, completedSession);
      } else {
        profile = _createNewProfileFromSession(user.uid, completedSession);
      }
      
      // Save updated profile
      await _firestore
          .collection('user_analytics_profiles')
          .doc(user.uid)
          .set(profile.toMap());
      
      _userProfiles[user.uid] = profile;
    } catch (e) {
      // Error updating user profile
    }
  }
  
  // Merge existing profile with session data
  UserAnalyticsProfile _mergeProfileWithSession(
    UserAnalyticsProfile existingProfile,
    UserSession session,
  ) {
    final now = DateTime.now();
    
    return UserAnalyticsProfile(
      userId: existingProfile.userId,
      totalSessions: existingProfile.totalSessions + 1,
      totalPageViews: existingProfile.totalPageViews + session.pageViews,
      totalRevenue: existingProfile.totalRevenue, // Would be updated by purchase events
      totalOrders: existingProfile.totalOrders,
      totalProductsViewed: existingProfile.totalProductsViewed + session.productsViewed.length,
      totalProductsAddedToCart: existingProfile.totalProductsAddedToCart,
      totalProductsPurchased: existingProfile.totalProductsPurchased,
      averageSessionDuration: _calculateAverageSessionDuration(
        existingProfile.averageSessionDuration,
        existingProfile.totalSessions,
        session.sessionDuration,
      ),
      averageOrderValue: existingProfile.averageOrderValue,
      favoriteCategories: existingProfile.favoriteCategories,
      favoriteProducts: existingProfile.favoriteProducts,
      firstVisit: existingProfile.firstVisit,
      lastVisit: now,
      lastPurchase: existingProfile.lastPurchase,
      userSegment: _calculateUserSegment(existingProfile, session),
      customAttributes: existingProfile.customAttributes,
    );
  }
  
  // Create new profile from session
  UserAnalyticsProfile _createNewProfileFromSession(String userId, UserSession session) {
    final now = DateTime.now();
    
    return UserAnalyticsProfile(
      userId: userId,
      totalSessions: 1,
      totalPageViews: session.pageViews,
      totalRevenue: 0.0,
      totalOrders: 0,
      totalProductsViewed: session.productsViewed.length,
      totalProductsAddedToCart: 0,
      totalProductsPurchased: 0,
      averageSessionDuration: session.sessionDuration.toDouble(),
      averageOrderValue: 0.0,
      favoriteCategories: [],
      favoriteProducts: [],
      firstVisit: now,
      lastVisit: now,
      lastPurchase: now,
      userSegment: 'new',
      customAttributes: {},
    );
  }
  
  // Calculate average session duration
  double _calculateAverageSessionDuration(
    double currentAverage,
    int currentSessions,
    int newSessionDuration,
  ) {
    final totalDuration = (currentAverage * currentSessions) + newSessionDuration;
    return totalDuration / (currentSessions + 1);
  }
  
  // Calculate user segment
  String _calculateUserSegment(UserAnalyticsProfile profile, UserSession session) {
    final daysSinceLastVisit = DateTime.now().difference(profile.lastVisit).inDays;
    
    if (profile.totalSessions == 1) return 'new';
    if (daysSinceLastVisit <= 7) return 'active';
    if (daysSinceLastVisit <= 30) return 'returning';
    return 'churned';
  }
  
  // Get user analytics profile
  Future<UserAnalyticsProfile?> getUserProfile(String userId) async {
    if (_userProfiles.containsKey(userId)) {
      return _userProfiles[userId];
    }
    
    try {
      final doc = await _firestore
          .collection('user_analytics_profiles')
          .doc(userId)
          .get();
      
      if (doc.exists) {
        final profile = UserAnalyticsProfile.fromMap(doc.data()!);
        _userProfiles[userId] = profile;
        return profile;
      }
    } catch (e) {
      print('Error getting user profile: $e');
    }
    
    return null;
  }
  
  // Get analytics report
  Future<Map<String, dynamic>> getAnalyticsReport({
    DateTime? startDate,
    DateTime? endDate,
    String? reportType = 'summary',
  }) async {
    final start = startDate ?? DateTime.now().subtract(const Duration(days: 30));
    final end = endDate ?? DateTime.now();
    
    try {
      // Get events in date range
      final eventsSnapshot = await _firestore
          .collection('user_behavior_events')
          .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
          .where('timestamp', isLessThanOrEqualTo: Timestamp.fromDate(end))
          .get();
      
      final events = eventsSnapshot.docs
          .map((doc) => UserBehaviorEvent.fromMap(doc.data()))
          .toList();
      
      // Calculate metrics
      final totalEvents = events.length;
      final uniqueUsers = events.map((e) => e.userId).toSet().length;
      final pageViews = events.where((e) => e.eventName == 'page_view').length;
      final productViews = events.where((e) => e.eventName == 'product_view').length;
      final addToCarts = events.where((e) => e.eventName == 'add_to_cart').length;
      final purchases = events.where((e) => e.eventName == 'order_completed').length;
      
      // Calculate conversion rates
      final cartConversionRate = addToCarts > 0 
          ? (purchases / addToCarts) * 100 
          : 0.0;
      final productViewConversionRate = productViews > 0 
          ? (purchases / productViews) * 100 
          : 0.0;
      
      return {
        'totalEvents': totalEvents,
        'uniqueUsers': uniqueUsers,
        'pageViews': pageViews,
        'productViews': productViews,
        'addToCarts': addToCarts,
        'purchases': purchases,
        'cartConversionRate': cartConversionRate,
        'productViewConversionRate': productViewConversionRate,
        'startDate': start,
        'endDate': end,
      };
    } catch (e) {
      print('Error generating analytics report: $e');
      return {};
    }
  }
  
  // Dispose
  @override
  void dispose() {
    _sessionTimer?.cancel();
    _endCurrentSession();
    super.dispose();
  }
}

// Extension to add copyWith method to UserSession
extension UserSessionCopyWith on UserSession {
  UserSession copyWith({
    DateTime? endTime,
    int? pageViews,
    int? eventsCount,
    List<String>? pagesVisited,
    List<String>? productsViewed,
    bool? isCompleted,
  }) {
    return UserSession(
      id: id,
      userId: userId,
      startTime: startTime,
      endTime: endTime ?? this.endTime,
      pageViews: pageViews ?? this.pageViews,
      eventsCount: eventsCount ?? this.eventsCount,
      pagesVisited: pagesVisited ?? this.pagesVisited,
      productsViewed: productsViewed ?? this.productsViewed,
      deviceType: deviceType,
      operatingSystem: operatingSystem,
      browser: browser,
      ipAddress: ipAddress,
      location: location,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}