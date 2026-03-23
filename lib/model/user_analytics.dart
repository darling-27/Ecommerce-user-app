import 'package:cloud_firestore/cloud_firestore.dart';

class UserBehaviorEvent {
  final String id;
  final String userId;
  final String eventType;
  final String eventName;
  final Map<String, dynamic> eventData;
  final String? productId;
  final String? categoryId;
  final String? orderId;
  final DateTime timestamp;
  final String sessionId;
  final String deviceInfo;
  final String? pageUrl;

  UserBehaviorEvent({
    required this.id,
    required this.userId,
    required this.eventType,
    required this.eventName,
    required this.eventData,
    this.productId,
    this.categoryId,
    this.orderId,
    required this.timestamp,
    required this.sessionId,
    required this.deviceInfo,
    this.pageUrl,
  });

  factory UserBehaviorEvent.fromMap(Map<String, dynamic> map) {
    return UserBehaviorEvent(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      eventType: map['eventType'] ?? '',
      eventName: map['eventName'] ?? '',
      eventData: Map<String, dynamic>.from(map['eventData'] ?? {}),
      productId: map['productId'],
      categoryId: map['categoryId'],
      orderId: map['orderId'],
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      sessionId: map['sessionId'] ?? '',
      deviceInfo: map['deviceInfo'] ?? '',
      pageUrl: map['pageUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'eventType': eventType,
      'eventName': eventName,
      'eventData': eventData,
      'productId': productId,
      'categoryId': categoryId,
      'orderId': orderId,
      'timestamp': Timestamp.fromDate(timestamp),
      'sessionId': sessionId,
      'deviceInfo': deviceInfo,
      'pageUrl': pageUrl,
    };
  }

  // Get event value for analytics
  double get eventValue {
    switch (eventType) {
      case 'purchase':
        return eventData['orderValue']?.toDouble() ?? 0.0;
      case 'add_to_cart':
        return eventData['productPrice']?.toDouble() ?? 0.0;
      default:
        return 1.0;
    }
  }
}

class UserAnalyticsProfile {
  final String userId;
  final int totalSessions;
  final int totalPageViews;
  final double totalRevenue;
  final int totalOrders;
  final int totalProductsViewed;
  final int totalProductsAddedToCart;
  final int totalProductsPurchased;
  final double averageSessionDuration;
  final double averageOrderValue;
  final List<String> favoriteCategories;
  final List<String> favoriteProducts;
  final DateTime firstVisit;
  final DateTime lastVisit;
  final DateTime lastPurchase;
  final String userSegment; // new, active, returning, churned
  final Map<String, dynamic> customAttributes;

  UserAnalyticsProfile({
    required this.userId,
    required this.totalSessions,
    required this.totalPageViews,
    required this.totalRevenue,
    required this.totalOrders,
    required this.totalProductsViewed,
    required this.totalProductsAddedToCart,
    required this.totalProductsPurchased,
    required this.averageSessionDuration,
    required this.averageOrderValue,
    required this.favoriteCategories,
    required this.favoriteProducts,
    required this.firstVisit,
    required this.lastVisit,
    required this.lastPurchase,
    required this.userSegment,
    required this.customAttributes,
  });

  factory UserAnalyticsProfile.fromMap(Map<String, dynamic> map) {
    return UserAnalyticsProfile(
      userId: map['userId'] ?? '',
      totalSessions: map['totalSessions'] ?? 0,
      totalPageViews: map['totalPageViews'] ?? 0,
      totalRevenue: map['totalRevenue']?.toDouble() ?? 0.0,
      totalOrders: map['totalOrders'] ?? 0,
      totalProductsViewed: map['totalProductsViewed'] ?? 0,
      totalProductsAddedToCart: map['totalProductsAddedToCart'] ?? 0,
      totalProductsPurchased: map['totalProductsPurchased'] ?? 0,
      averageSessionDuration: map['averageSessionDuration']?.toDouble() ?? 0.0,
      averageOrderValue: map['averageOrderValue']?.toDouble() ?? 0.0,
      favoriteCategories: List<String>.from(map['favoriteCategories'] ?? []),
      favoriteProducts: List<String>.from(map['favoriteProducts'] ?? []),
      firstVisit: (map['firstVisit'] as Timestamp).toDate(),
      lastVisit: (map['lastVisit'] as Timestamp).toDate(),
      lastPurchase: (map['lastPurchase'] as Timestamp).toDate(),
      userSegment: map['userSegment'] ?? 'new',
      customAttributes: Map<String, dynamic>.from(map['customAttributes'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'totalSessions': totalSessions,
      'totalPageViews': totalPageViews,
      'totalRevenue': totalRevenue,
      'totalOrders': totalOrders,
      'totalProductsViewed': totalProductsViewed,
      'totalProductsAddedToCart': totalProductsAddedToCart,
      'totalProductsPurchased': totalProductsPurchased,
      'averageSessionDuration': averageSessionDuration,
      'averageOrderValue': averageOrderValue,
      'favoriteCategories': favoriteCategories,
      'favoriteProducts': favoriteProducts,
      'firstVisit': Timestamp.fromDate(firstVisit),
      'lastVisit': Timestamp.fromDate(lastVisit),
      'lastPurchase': Timestamp.fromDate(lastPurchase),
      'userSegment': userSegment,
      'customAttributes': customAttributes,
    };
  }

  // Get customer lifetime value
  double get customerLifetimeValue => totalRevenue;

  // Get purchase frequency
  double get purchaseFrequency {
    if (totalOrders == 0) return 0.0;
    final daysSinceFirstVisit = DateTime.now().difference(firstVisit).inDays;
    if (daysSinceFirstVisit == 0) return 0.0;
    return totalOrders / (daysSinceFirstVisit / 30); // Orders per month
  }

  // Get days since last purchase
  int get daysSinceLastPurchase {
    return DateTime.now().difference(lastPurchase).inDays;
  }

  // Get recency score (1-5)
  int get recencyScore {
    final days = daysSinceLastPurchase;
    if (days <= 30) return 5;
    if (days <= 60) return 4;
    if (days <= 90) return 3;
    if (days <= 180) return 2;
    return 1;
  }

  // Get frequency score (1-5)
  int get frequencyScore {
    if (totalOrders >= 10) return 5;
    if (totalOrders >= 5) return 4;
    if (totalOrders >= 3) return 3;
    if (totalOrders >= 2) return 2;
    return 1;
  }

  // Get monetary score (1-5)
  int get monetaryScore {
    if (totalRevenue >= 5000) return 5;
    if (totalRevenue >= 2000) return 4;
    if (totalRevenue >= 1000) return 3;
    if (totalRevenue >= 500) return 2;
    return 1;
  }

  // Get RFM score (Recency, Frequency, Monetary)
  int get rfmScore => recencyScore + frequencyScore + monetaryScore;

  // Get customer value segment
  String get customerValueSegment {
    final score = rfmScore;
    if (score >= 12) return 'Champions';
    if (score >= 10) return 'Loyal Customers';
    if (score >= 8) return 'Potential Loyalists';
    if (score >= 6) return 'New Customers';
    if (score >= 4) return 'Promising';
    if (score >= 2) return 'Needs Attention';
    return 'At Risk';
  }
}

class UserSession {
  final String id;
  final String userId;
  final DateTime startTime;
  final DateTime? endTime;
  final int pageViews;
  final int eventsCount;
  final List<String> pagesVisited;
  final List<String> productsViewed;
  final String deviceType;
  final String operatingSystem;
  final String browser;
  final String ipAddress;
  final String location;
  final bool isCompleted;

  UserSession({
    required this.id,
    required this.userId,
    required this.startTime,
    this.endTime,
    required this.pageViews,
    required this.eventsCount,
    required this.pagesVisited,
    required this.productsViewed,
    required this.deviceType,
    required this.operatingSystem,
    required this.browser,
    required this.ipAddress,
    required this.location,
    required this.isCompleted,
  });

  factory UserSession.fromMap(Map<String, dynamic> map) {
    return UserSession(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      startTime: (map['startTime'] as Timestamp).toDate(),
      endTime: map['endTime'] != null ? (map['endTime'] as Timestamp).toDate() : null,
      pageViews: map['pageViews'] ?? 0,
      eventsCount: map['eventsCount'] ?? 0,
      pagesVisited: List<String>.from(map['pagesVisited'] ?? []),
      productsViewed: List<String>.from(map['productsViewed'] ?? []),
      deviceType: map['deviceType'] ?? '',
      operatingSystem: map['operatingSystem'] ?? '',
      browser: map['browser'] ?? '',
      ipAddress: map['ipAddress'] ?? '',
      location: map['location'] ?? '',
      isCompleted: map['isCompleted'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': endTime != null ? Timestamp.fromDate(endTime!) : null,
      'pageViews': pageViews,
      'eventsCount': eventsCount,
      'pagesVisited': pagesVisited,
      'productsViewed': productsViewed,
      'deviceType': deviceType,
      'operatingSystem': operatingSystem,
      'browser': browser,
      'ipAddress': ipAddress,
      'location': location,
      'isCompleted': isCompleted,
    };
  }

  // Get session duration in seconds
  int get sessionDuration {
    if (endTime == null) return 0;
    return endTime!.difference(startTime).inSeconds;
  }

  // Get bounce rate (single page visit)
  bool get isBounce => pageViews <= 1;

  // Get pages per session
  double get pagesPerSession => pageViews > 0 ? 1.0 : 0.0;
}

class AnalyticsReport {
  final String id;
  final String title;
  final String reportType;
  final DateTime startDate;
  final DateTime endDate;
  final Map<String, dynamic> data;
  final String createdBy;
  final DateTime createdAt;
  final bool isPublic;

  AnalyticsReport({
    required this.id,
    required this.title,
    required this.reportType,
    required this.startDate,
    required this.endDate,
    required this.data,
    required this.createdBy,
    required this.createdAt,
    required this.isPublic,
  });

  factory AnalyticsReport.fromMap(Map<String, dynamic> map) {
    return AnalyticsReport(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      reportType: map['reportType'] ?? '',
      startDate: (map['startDate'] as Timestamp).toDate(),
      endDate: (map['endDate'] as Timestamp).toDate(),
      data: Map<String, dynamic>.from(map['data'] ?? {}),
      createdBy: map['createdBy'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      isPublic: map['isPublic'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'reportType': reportType,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'data': data,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'isPublic': isPublic,
    };
  }
}