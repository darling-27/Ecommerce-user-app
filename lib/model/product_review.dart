import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProductReview {
  final String id;
  final String productId;
  final String userId;
  final String userName;
  final String? userImage;
  final int rating; // 1-5 stars
  final String reviewText;
  final List<String> images; // Review images
  final bool isVerifiedPurchase;
  final int helpfulCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProductReview({
    required this.id,
    required this.productId,
    required this.userId,
    required this.userName,
    this.userImage,
    required this.rating,
    required this.reviewText,
    this.images = const [],
    this.isVerifiedPurchase = false,
    this.helpfulCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProductReview.fromMap(Map<String, dynamic> map) {
    return ProductReview(
      id: map['id'] ?? '',
      productId: map['productId'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userImage: map['userImage'],
      rating: map['rating'] ?? 0,
      reviewText: map['reviewText'] ?? '',
      images: List<String>.from(map['images'] ?? []),
      isVerifiedPurchase: map['isVerifiedPurchase'] ?? false,
      helpfulCount: map['helpfulCount'] ?? 0,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'userId': userId,
      'userName': userName,
      'userImage': userImage,
      'rating': rating,
      'reviewText': reviewText,
      'images': images,
      'isVerifiedPurchase': isVerifiedPurchase,
      'helpfulCount': helpfulCount,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Get rating display text
  String get ratingDisplayText {
    switch (rating) {
      case 1: return 'Poor';
      case 2: return 'Fair';
      case 3: return 'Good';
      case 4: return 'Very Good';
      case 5: return 'Excellent';
      default: return 'Unknown';
    }
  }

  // Get rating color
  String get ratingColor {
    switch (rating) {
      case 1: return '#FF6B6B'; // Red
      case 2: return '#FFA500'; // Orange
      case 3: return '#FFD93D'; // Yellow
      case 4: return '#6BCF7F'; // Light Green
      case 5: return '#4CAF50'; // Green (original)
      default: return '#9E9E9E'; // Grey
    }
  }

  // Check if review is from current user
  bool isCurrentUser() {
    final currentUser = FirebaseAuth.instance.currentUser;
    return currentUser != null && userId == currentUser.uid;
  }
}

class ProductReviewStats {
  final String productId;
  final double averageRating;
  final int totalReviews;
  final Map<int, int> ratingDistribution; // rating -> count
  final int verifiedPurchases;
  final DateTime lastUpdated;

  ProductReviewStats({
    required this.productId,
    required this.averageRating,
    required this.totalReviews,
    required this.ratingDistribution,
    required this.verifiedPurchases,
    required this.lastUpdated,
  });

  factory ProductReviewStats.fromMap(Map<String, dynamic> map) {
    return ProductReviewStats(
      productId: map['productId'] ?? '',
      averageRating: map['averageRating']?.toDouble() ?? 0.0,
      totalReviews: map['totalReviews'] ?? 0,
      ratingDistribution: (map['ratingDistribution'] as Map<String, dynamic>?)
          ?.map((key, value) => MapEntry(int.parse(key), value as int)) ?? {},
      verifiedPurchases: map['verifiedPurchases'] ?? 0,
      lastUpdated: (map['lastUpdated'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'averageRating': averageRating,
      'totalReviews': totalReviews,
      'ratingDistribution': ratingDistribution,
      'verifiedPurchases': verifiedPurchases,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
    };
  }

  // Get percentage for a specific rating
  double getRatingPercentage(int rating) {
    if (totalReviews == 0) return 0;
    return (ratingDistribution[rating] ?? 0) / totalReviews * 100;
  }

  // Get rating distribution list
  List<RatingDistributionItem> getRatingDistributionList() {
    return List.generate(5, (index) {
      final rating = 5 - index; // 5, 4, 3, 2, 1
      return RatingDistributionItem(
        rating: rating,
        count: ratingDistribution[rating] ?? 0,
        percentage: getRatingPercentage(rating),
      );
    });
  }
}

class RatingDistributionItem {
  final int rating;
  final int count;
  final double percentage;

  RatingDistributionItem({
    required this.rating,
    required this.count,
    required this.percentage,
  });
}

class ReviewHelpful {
  final String reviewId;
  final String userId;
  final bool isHelpful;
  final DateTime createdAt;

  ReviewHelpful({
    required this.reviewId,
    required this.userId,
    required this.isHelpful,
    required this.createdAt,
  });

  factory ReviewHelpful.fromMap(Map<String, dynamic> map) {
    return ReviewHelpful(
      reviewId: map['reviewId'] ?? '',
      userId: map['userId'] ?? '',
      isHelpful: map['isHelpful'] ?? false,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'reviewId': reviewId,
      'userId': userId,
      'isHelpful': isHelpful,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}