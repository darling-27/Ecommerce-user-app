import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../model/category.dart';

class CategoryProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Category data
  List<Category> _categories = [];
  List<Category> _featuredCategories = [];
  final Map<String, CategoryBanner> _categoryBanners = {};
  final Map<String, CategoryPromotion> _categoryPromotions = {};
  final Map<String, CategoryAnalytics> _categoryAnalytics = {};
  
  // Loading states
  bool _isLoading = false;
  
  // Getters
  List<Category> get categories => _categories;
  List<Category> get featuredCategories => _featuredCategories;
  bool get isLoading => _isLoading;
  
  // Initialize provider
  void initialize() {
    loadCategories();
    loadFeaturedCategories();
  }
  
  // Load all categories
  Future<void> loadCategories() async {
    if (_isLoading) return;
    
    _isLoading = true;
    notifyListeners();
    
    try {
      final snapshot = await _firestore
          .collection('categories')
          .where('isActive', isEqualTo: true)
          .orderBy('displayOrder')
          .get();
      
      _categories = snapshot.docs
          .map((doc) => Category.fromMap(doc.data()))
          .toList();
      
      // Load related data
      await Future.wait([
        loadCategoryBanners(),
        loadCategoryPromotions(),
        loadCategoryAnalytics(),
      ]);
      
    } catch (e) {
      debugPrint('Error loading categories: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Load featured categories
  Future<void> loadFeaturedCategories() async {
    try {
      final snapshot = await _firestore
          .collection('categories')
          .where('isFeatured', isEqualTo: true)
          .where('isActive', isEqualTo: true)
          .orderBy('displayOrder')
          .limit(10)
          .get();
      
      _featuredCategories = snapshot.docs
          .map((doc) => Category.fromMap(doc.data()))
          .toList();
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading featured categories: $e');
    }
  }
  
  // Get category by ID
  Category? getCategoryById(String categoryId) {
    try {
      return _categories.firstWhere((cat) => cat.id == categoryId);
    } catch (e) {
      return null;
    }
  }
  
  // Get root categories
  List<Category> getRootCategories() {
    return _categories.where((cat) => cat.parentId.isEmpty).toList();
  }
  
  // Get subcategories for a category
  List<Category> getSubcategories(String categoryId) {
    try {
      return _categories
          .where((cat) => cat.parentId == categoryId)
          .toList();
    } catch (e) {
      return [];
    }
  }
  
  // Category management methods
  Future<void> createCategory(Category category) async {
    try {
      final categoryId = const Uuid().v4();
      final newCategory = category.copyWith(
        id: categoryId,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      await _firestore.collection('categories').doc(categoryId).set(newCategory.toMap());
      
      _categories.add(newCategory);
      if (newCategory.isFeatured) {
        _featuredCategories.add(newCategory);
      }
      
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
  
  Future<void> updateCategory(Category category) async {
    try {
      final updatedCategory = category.copyWith(updatedAt: DateTime.now());
      
      await _firestore.collection('categories').doc(category.id).update(updatedCategory.toMap());
      
      // Update in local lists
      final index = _categories.indexWhere((cat) => cat.id == category.id);
      if (index != -1) {
        _categories[index] = updatedCategory;
      }
      
      final featuredIndex = _featuredCategories.indexWhere((cat) => cat.id == category.id);
      if (featuredIndex != -1) {
        if (updatedCategory.isFeatured) {
          _featuredCategories[featuredIndex] = updatedCategory;
        } else {
          _featuredCategories.removeAt(featuredIndex);
        }
      } else if (updatedCategory.isFeatured) {
        _featuredCategories.add(updatedCategory);
      }
      
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
  
  Future<void> deleteCategory(String categoryId) async {
    try {
      await _firestore.collection('categories').doc(categoryId).delete();
      
      // Remove from local lists
      _categories.removeWhere((cat) => cat.id == categoryId);
      _featuredCategories.removeWhere((cat) => cat.id == categoryId);
      
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
  
  // Category banners
  Future<void> loadCategoryBanners() async {
    try {
      final snapshot = await _firestore
          .collection('category_banners')
          .where('isActive', isEqualTo: true)
          .get();
      
      _categoryBanners.clear();
      for (final doc in snapshot.docs) {
        final banner = CategoryBanner.fromMap(doc.data());
        if (banner.isCurrentlyActive) {
          _categoryBanners[banner.categoryId] = banner;
        }
      }
    } catch (e) {
      debugPrint('Error loading category banners: $e');
    }
  }
  
  CategoryBanner? getCategoryBanner(String categoryId) {
    return _categoryBanners[categoryId];
  }
  
  Future<void> createCategoryBanner(CategoryBanner banner) async {
    try {
      final bannerId = const Uuid().v4();
      final newBanner = banner.copyWith(
        id: bannerId, 
        createdAt: DateTime.now()
      );
      
      await _firestore.collection('category_banners').doc(bannerId).set(newBanner.toMap());
      
      if (newBanner.isCurrentlyActive) {
        _categoryBanners[newBanner.categoryId] = newBanner;
      }
      
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
  
  // Category promotions
  Future<void> loadCategoryPromotions() async {
    try {
      final snapshot = await _firestore
          .collection('category_promotions')
          .where('isActive', isEqualTo: true)
          .get();
      
      _categoryPromotions.clear();
      for (final doc in snapshot.docs) {
        final promotion = CategoryPromotion.fromMap(doc.data());
        if (promotion.isCurrentlyActive) {
          _categoryPromotions[promotion.categoryId] = promotion;
        }
      }
    } catch (e) {
      debugPrint('Error loading category promotions: $e');
    }
  }
  
  CategoryPromotion? getCategoryPromotion(String categoryId) {
    return _categoryPromotions[categoryId];
  }
  
  Future<void> createCategoryPromotion(CategoryPromotion promotion) async {
    try {
      final promotionId = const Uuid().v4();
      final newPromotion = promotion.copyWith(
        id: promotionId, 
        createdAt: DateTime.now()
      );
      
      await _firestore.collection('category_promotions').doc(promotionId).set(newPromotion.toMap());
      
      if (newPromotion.isCurrentlyActive) {
        _categoryPromotions[newPromotion.categoryId] = newPromotion;
      }
      
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
  
  // Category analytics
  Future<void> loadCategoryAnalytics() async {
    try {
      final snapshot = await _firestore.collection('category_analytics').get();
      
      _categoryAnalytics.clear();
      for (final doc in snapshot.docs) {
        final analytics = CategoryAnalytics.fromMap(doc.data());
        _categoryAnalytics[analytics.categoryId] = analytics;
      }
    } catch (e) {
      debugPrint('Error loading category analytics: $e');
    }
  }
  
  CategoryAnalytics? getCategoryAnalytics(String categoryId) {
    return _categoryAnalytics[categoryId];
  }
}
