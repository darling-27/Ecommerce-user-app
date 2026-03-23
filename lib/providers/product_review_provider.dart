import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../model/product_review.dart';

class ProductReviewProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // Cache for review stats
  final Map<String, ProductReviewStats> _reviewStatsCache = {};
  
  // Get reviews for a product
  Stream<List<ProductReview>> getReviewsStream(String productId) {
    return _firestore
        .collection('product_reviews')
        .where('productId', isEqualTo: productId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => 
            snapshot.docs.map((doc) => ProductReview.fromMap(doc.data())).toList());
  }
  
  // Get review stats for a product
  Future<ProductReviewStats> getReviewStats(String productId) async {
    // Check cache first
    if (_reviewStatsCache.containsKey(productId)) {
      return _reviewStatsCache[productId]!;
    }
    
    try {
      final snapshot = await _firestore
          .collection('product_review_stats')
          .doc(productId)
          .get();
      
      final data = snapshot.data();
      if (snapshot.exists && data != null) {
        final stats = ProductReviewStats.fromMap(data);
        _reviewStatsCache[productId] = stats;
        return stats;
      } else {
        // Create default stats if none exist
        final defaultStats = ProductReviewStats(
          productId: productId,
          averageRating: 0.0,
          totalReviews: 0,
          ratingDistribution: {1: 0, 2: 0, 3: 0, 4: 0, 5: 0},
          verifiedPurchases: 0,
          lastUpdated: DateTime.now(),
        );
        return defaultStats;
      }
    } catch (e) {
      // Return default stats on error
      return ProductReviewStats(
        productId: productId,
        averageRating: 0.0,
        totalReviews: 0,
        ratingDistribution: {1: 0, 2: 0, 3: 0, 4: 0, 5: 0},
        verifiedPurchases: 0,
        lastUpdated: DateTime.now(),
      );
    }
  }
  
  // Submit a new review
  Future<void> submitReview({
    required String productId,
    required int rating,
    required String reviewText,
    List<String> images = const [],
    bool isVerifiedPurchase = false,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');
    
    final reviewId = const Uuid().v4();
    final now = DateTime.now();
    
    final review = ProductReview(
      id: reviewId,
      productId: productId,
      userId: user.uid,
      userName: user.displayName ?? 'Anonymous User',
      userImage: user.photoURL,
      rating: rating,
      reviewText: reviewText,
      images: images,
      isVerifiedPurchase: isVerifiedPurchase,
      helpfulCount: 0,
      createdAt: now,
      updatedAt: now,
    );
    
    // Save review
    await _firestore.collection('product_reviews').doc(reviewId).set(review.toMap());
    
    // Update review stats
    await _updateReviewStats(productId);
    
    notifyListeners();
  }
  
  // Update review stats
  Future<void> _updateReviewStats(String productId) async {
    try {
      // Get all reviews for this product
      final snapshot = await _firestore
          .collection('product_reviews')
          .where('productId', isEqualTo: productId)
          .get();
      
      if (snapshot.docs.isEmpty) {
        // Delete stats if no reviews
        await _firestore.collection('product_review_stats').doc(productId).delete();
        _reviewStatsCache.remove(productId);
        return;
      }
      
      final reviews = snapshot.docs.map((doc) => ProductReview.fromMap(doc.data())).toList();
      
      // Calculate stats
      final totalReviews = reviews.length;
      final totalRating = reviews.fold(0, (acc, review) => acc + review.rating);
      final averageRating = totalReviews > 0 ? totalRating / totalReviews : 0.0;
      
      final ratingDistribution = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
      int verifiedPurchases = 0;
      
      for (final review in reviews) {
        ratingDistribution[review.rating] = (ratingDistribution[review.rating] ?? 0) + 1;
        if (review.isVerifiedPurchase) {
          verifiedPurchases++;
        }
      }
      
      final stats = ProductReviewStats(
        productId: productId,
        averageRating: averageRating,
        totalReviews: totalReviews,
        ratingDistribution: ratingDistribution,
        verifiedPurchases: verifiedPurchases,
        lastUpdated: DateTime.now(),
      );
      
      // Save stats
      await _firestore.collection('product_review_stats').doc(productId).set(stats.toMap());
      _reviewStatsCache[productId] = stats;
      
    } catch (e) {
      // Error updating review stats
    }
  }
  
  // Update helpful count for a review
  Future<void> updateHelpfulCount(String reviewId, bool isHelpful) async {
    final user = _auth.currentUser;
    if (user == null) return;
    
    final userId = user.uid;
    
    try {
      // Check if user already voted
      final existingVote = await _firestore
          .collection('review_helpful_votes')
          .where('reviewId', isEqualTo: reviewId)
          .where('userId', isEqualTo: userId)
          .limit(1)
          .get();
      
      if (existingVote.docs.isNotEmpty) {
        // Update existing vote
        final voteId = existingVote.docs.first.id;
        await _firestore.collection('review_helpful_votes').doc(voteId).update({
          'isHelpful': isHelpful,
          'updatedAt': Timestamp.now(),
        });
      } else {
        // Create new vote
        final vote = ReviewHelpful(
          reviewId: reviewId,
          userId: userId,
          isHelpful: isHelpful,
          createdAt: DateTime.now(),
        );
        await _firestore.collection('review_helpful_votes').add(vote.toMap());
      }
      
      // Update review helpful count
      await _updateReviewHelpfulCount(reviewId);
      
    } catch (e) {
      // Error updating helpful count
    }
  }
  
  // Update review helpful count
  Future<void> _updateReviewHelpfulCount(String reviewId) async {
    try {
      final helpfulVotes = await _firestore
          .collection('review_helpful_votes')
          .where('reviewId', isEqualTo: reviewId)
          .where('isHelpful', isEqualTo: true)
          .get();
      
      final helpfulCount = helpfulVotes.docs.length;
      
      await _firestore.collection('product_reviews').doc(reviewId).update({
        'helpfulCount': helpfulCount,
      });
      
    } catch (e) {
      // Error updating review helpful count
    }
  }
  
  // Delete a review
  Future<void> deleteReview(String reviewId, String productId) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');
    
    try {
      // Check if review belongs to user
      final reviewDoc = await _firestore.collection('product_reviews').doc(reviewId).get();
      final data = reviewDoc.data();
      if (!reviewDoc.exists || data == null) throw Exception('Review not found');
      
      final review = ProductReview.fromMap(data);
      if (review.userId != user.uid) throw Exception('Not authorized to delete this review');
      
      // Delete review
      await _firestore.collection('product_reviews').doc(reviewId).delete();
      
      // Delete helpful votes
      final votes = await _firestore
          .collection('review_helpful_votes')
          .where('reviewId', isEqualTo: reviewId)
          .get();
      
      for (final doc in votes.docs) {
        await doc.reference.delete();
      }
      
      // Update review stats
      await _updateReviewStats(productId);
      
      notifyListeners();
      
    } catch (e) {
      rethrow;
    }
  }
  
  // Check if user has reviewed a product
  Future<bool> hasUserReviewedProduct(String productId) async {
    final user = _auth.currentUser;
    if (user == null) return false;
    
    try {
      final snapshot = await _firestore
          .collection('product_reviews')
          .where('productId', isEqualTo: productId)
          .where('userId', isEqualTo: user.uid)
          .limit(1)
          .get();
      
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
  
  // Get user's review for a product
  Future<ProductReview?> getUserReview(String productId) async {
    final user = _auth.currentUser;
    if (user == null) return null;
    
    try {
      final snapshot = await _firestore
          .collection('product_reviews')
          .where('productId', isEqualTo: productId)
          .where('userId', isEqualTo: user.uid)
          .limit(1)
          .get();
      
      if (snapshot.docs.isNotEmpty) {
        return ProductReview.fromMap(snapshot.docs.first.data());
      }
      return null;
    } catch (e) {
      return null;
    }
  }
  
  // Clear cache
  void clearCache() {
    _reviewStatsCache.clear();
  }
  
  // Get reviews with filters
  Stream<List<ProductReview>> getFilteredReviewsStream({
    required String productId,
    int? minRating,
    int? maxRating,
    bool? hasPhotos,
    bool? isVerified,
    String? sortBy = 'createdAt', // createdAt, rating, helpfulCount
    bool descending = true,
  }) {
    Query<Map<String, dynamic>> query = _firestore
        .collection('product_reviews')
        .where('productId', isEqualTo: productId);
    
    // Apply filters
    if (minRating != null) {
      query = query.where('rating', isGreaterThanOrEqualTo: minRating);
    }
    if (maxRating != null) {
      query = query.where('rating', isLessThanOrEqualTo: maxRating);
    }
    if (hasPhotos == true) {
      query = query.where('images', isNotEqualTo: []);
    }
    if (isVerified != null) {
      query = query.where('isVerifiedPurchase', isEqualTo: isVerified);
    }
    
    // Apply sorting
    query = query.orderBy(sortBy ?? 'createdAt', descending: descending);
    
    return query.snapshots().map((snapshot) => 
        snapshot.docs.map((doc) => ProductReview.fromMap(doc.data())).toList());
  }
}
