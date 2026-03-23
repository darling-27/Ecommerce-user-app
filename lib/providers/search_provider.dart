import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../../model/search_filter.dart';
import '../../model/foodModel.dart';

class SearchProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // Search state
  SearchQuery _currentSearchQuery = SearchQuery();
  List<FoodModel> _searchResults = [];
  bool _isLoading = false;
  bool _hasMoreResults = true;
  
  // Filter configuration
  List<SearchFilter> _availableFilters = [];
  List<SortOption> _sortOptions = [];
  
  // Search history
  List<SearchHistoryItem> _searchHistory = [];
  List<SavedSearch> _savedSearches = [];
  
  // Getters
  SearchQuery get currentSearchQuery => _currentSearchQuery;
  List<FoodModel> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  bool get hasMoreResults => _hasMoreResults;
  List<SearchFilter> get availableFilters => _availableFilters;
  List<SortOption> get sortOptions => _sortOptions;
  List<SearchHistoryItem> get searchHistory => _searchHistory;
  List<SavedSearch> get savedSearches => _savedSearches;
  
  // Initialize search provider
  void initialize() {
    _setupDefaultFilters();
    _setupDefaultSortOptions();
    _loadSearchHistory();
    _loadSavedSearches();
  }
  
  // Setup default filters
  void _setupDefaultFilters() {
    _availableFilters = [
      SearchFilter(
        id: 'price_range',
        name: 'Price Range',
        type: FilterType.range,
        minValue: 0,
        maxValue: 1000,
      ),
      SearchFilter(
        id: 'category',
        name: 'Category',
        type: FilterType.multiSelect,
        options: [
          'Vegetables',
          'Fruits',
          'Meat',
          'Spices',
          'Snacks',
          'Drinks',
          'Dairy',
        ],
      ),
      SearchFilter(
        id: 'rating',
        name: 'Minimum Rating',
        type: FilterType.rating,
        minValue: 1,
        maxValue: 5,
      ),
      SearchFilter(
        id: 'veg_only',
        name: 'Vegetarian Only',
        type: FilterType.boolean,
        value: false,
      ),
      SearchFilter(
        id: 'discount_only',
        name: 'On Discount',
        type: FilterType.boolean,
        value: false,
      ),
    ];
  }
  
  // Setup default sort options
  void _setupDefaultSortOptions() {
    _sortOptions = [
      SortOption(
        id: 'relevance',
        name: 'Relevance',
        field: 'relevance',
        ascending: true,
      ),
      SortOption(
        id: 'price_low',
        name: 'Price: Low to High',
        field: 'price',
        ascending: true,
      ),
      SortOption(
        id: 'price_high',
        name: 'Price: High to Low',
        field: 'price',
        ascending: false,
      ),
      SortOption(
        id: 'rating',
        name: 'Customer Rating',
        field: 'rating',
        ascending: false,
      ),
      SortOption(
        id: 'popularity',
        name: 'Popularity',
        field: 'popularity',
        ascending: false,
      ),
      SortOption(
        id: 'newest',
        name: 'Newest First',
        field: 'createdAt',
        ascending: false,
      ),
    ];
  }
  
  // Perform search
  Future<void> performSearch(String query) async {
    final searchQuery = _currentSearchQuery.copyWith(query: query);
    await _executeSearch(searchQuery);
    
    // Save to history
    if (query.isNotEmpty) {
      _saveSearchToHistory(query, _searchResults.length);
    }
  }
  
  // Search with filters
  Future<void> searchWithFilters(SearchQuery searchQuery) async {
    _currentSearchQuery = searchQuery;
    await _executeSearch(searchQuery);
    
    // Save to history if has query
    if (searchQuery.query.isNotEmpty) {
      _saveSearchToHistory(searchQuery.query, _searchResults.length);
    }
  }
  
  // Execute search
  Future<void> _executeSearch(SearchQuery searchQuery) async {
    if (_isLoading) return;
    
    _isLoading = true;
    notifyListeners();
    
    try {
      // Simulate search results (replace with actual data fetching)
      await Future.delayed(const Duration(milliseconds: 800));
      
      // In a real implementation, this would fetch from Firestore
      final results = await _fetchSearchResults(searchQuery);
      
      _searchResults = results;
      _hasMoreResults = results.length >= searchQuery.limit;
      
    } catch (e) {
      _searchResults = [];
      _hasMoreResults = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Fetch search results (mock implementation)
  Future<List<FoodModel>> _fetchSearchResults(SearchQuery searchQuery) async {
    // This is a mock implementation - replace with actual Firestore queries
    final mockProducts = [
      FoodModel(
        name: 'Fresh Tomatoes',
        price: 40,
        image: 'assets/img/grocery/vegetables.jpeg',
        category: 'Vegetables',
        type: 'Veg',
        rating: 4.5,
      ),
      FoodModel(
        name: 'Organic Apples',
        price: 120,
        image: 'assets/img/grocery/fruits.jpeg',
        category: 'Fruits',
        type: 'Veg',
        rating: 4.2,
      ),
      FoodModel(
        name: 'Chicken Breast',
        price: 250,
        image: 'assets/img/grocery/chicken.jpeg',
        category: 'Meat',
        type: 'Non-Veg',
        rating: 4.0,
      ),
      FoodModel(
        name: 'Mixed Spices',
        price: 85,
        image: 'assets/img/grocery/masala.jpeg',
        category: 'Spices',
        type: 'Veg',
        rating: 4.7,
      ),
    ];
    
    // Apply filters
    var filteredResults = mockProducts.where((product) {
      // Text search
      if (searchQuery.query.isNotEmpty) {
        final query = searchQuery.query.toLowerCase();
        if (!product.name.toLowerCase().contains(query) &&
            !product.category.toLowerCase().contains(query)) {
          return false;
        }
      }
      
      // Apply filters
      for (final filter in searchQuery.filters.where((f) => f.isActive)) {
        switch (filter.id) {
          case 'price_range':
            if (filter.minValue != null && product.price < filter.minValue) {
              return false;
            }
            if (filter.maxValue != null && product.price > filter.maxValue) {
              return false;
            }
            break;
          case 'category':
            if (filter.value is List && filter.value.isNotEmpty) {
              if (!filter.value.contains(product.category)) {
                return false;
              }
            }
            break;
          case 'rating':
            if (filter.minValue != null && product.rating < filter.minValue) {
              return false;
            }
            break;
          case 'veg_only':
            if (filter.value == true && product.type != 'Veg') {
              return false;
            }
            break;
        }
      }
      
      return true;
    }).toList();
    
    // Apply sorting
    if (searchQuery.sortOption != null) {
      filteredResults.sort((a, b) {
        final sortOption = searchQuery.sortOption!;
        int comparison = 0;
        
        switch (sortOption.field) {
          case 'price':
            comparison = a.price.compareTo(b.price);
            break;
          case 'rating':
            comparison = a.rating.compareTo(b.rating);
            break;
          default:
            comparison = 0;
        }
        
        return sortOption.ascending ? comparison : -comparison;
      });
    }
    
    return filteredResults.take(searchQuery.limit).toList();
  }
  
  // Load more results
  Future<void> loadMoreResults() async {
    if (_isLoading || !_hasMoreResults) return;
    
    final newOffset = _currentSearchQuery.offset + _currentSearchQuery.limit;
    final newSearchQuery = _currentSearchQuery.copyWith(offset: newOffset);
    
    await searchWithFilters(newSearchQuery);
  }
  
  // Clear search results
  void clearSearchResults() {
    _searchResults = [];
    _hasMoreResults = true;
    _currentSearchQuery = SearchQuery();
    notifyListeners();
  }
  
  // Update filter
  void updateFilter(SearchFilter updatedFilter) {
    final index = _availableFilters.indexWhere((f) => f.id == updatedFilter.id);
    if (index != -1) {
      _availableFilters[index] = updatedFilter;
      notifyListeners();
    }
  }
  
  // Reset all filters
  void resetFilters() {
    _availableFilters = _availableFilters.map((filter) {
      return filter.copyWith(
        value: filter.type == FilterType.boolean ? false : null,
        minValue: null,
        maxValue: null,
        isActive: false,
      );
    }).toList();
    
    _currentSearchQuery = _currentSearchQuery.copyWith(filters: _availableFilters);
    notifyListeners();
  }
  
  // Apply current filters
  void applyFilters() {
    final activeFilters = _availableFilters.where((f) => f.isActive).toList();
    final searchQuery = _currentSearchQuery.copyWith(filters: activeFilters);
    searchWithFilters(searchQuery);
  }
  
  // Search history management
  void _saveSearchToHistory(String query, int resultCount) {
    final historyItem = SearchHistoryItem(
      id: const Uuid().v4(),
      query: query,
      timestamp: DateTime.now(),
      resultCount: resultCount,
    );
    
    // Add to beginning of history
    _searchHistory.insert(0, historyItem);
    
    // Keep only last 20 searches
    if (_searchHistory.length > 20) {
      _searchHistory.removeRange(20, _searchHistory.length);
    }
    
    // Save to Firestore
    _saveSearchHistoryToFirestore();
    notifyListeners();
  }
  
  Future<void> _loadSearchHistory() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;
      
      final snapshot = await _firestore
          .collection('user_search_history')
          .doc(user.uid)
          .collection('history')
          .orderBy('timestamp', descending: true)
          .limit(20)
          .get();
      
      _searchHistory = snapshot.docs
          .map((doc) => SearchHistoryItem.fromMap(doc.data()))
          .toList();
      
      notifyListeners();
    } catch (e) {
      // Error loading search history
    }
  }
  
  Future<void> _saveSearchHistoryToFirestore() async {
    try {
      final user = _auth.currentUser;
      if (user == null || _searchHistory.isEmpty) return;
      
      final historyItem = _searchHistory.first;
      await _firestore
          .collection('user_search_history')
          .doc(user.uid)
          .collection('history')
          .doc(historyItem.id)
          .set(historyItem.toMap());
    } catch (e) {
      // Error saving search history
    }
  }
  
  void clearSearchHistory() {
    _searchHistory.clear();
    notifyListeners();
  }
  
  // Saved searches management
  Future<void> _loadSavedSearches() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;
      
      final snapshot = await _firestore
          .collection('user_saved_searches')
          .doc(user.uid)
          .collection('searches')
          .get();
      
      _savedSearches = snapshot.docs
          .map((doc) => SavedSearch.fromMap(doc.data()))
          .toList();
      
      notifyListeners();
    } catch (e) {
      // Error loading saved searches
    }
  }
  
  Future<void> saveCurrentSearch(String name) async {
    final savedSearch = SavedSearch(
      id: const Uuid().v4(),
      name: name,
      searchQuery: _currentSearchQuery,
      createdAt: DateTime.now(),
    );
    
    _savedSearches.add(savedSearch);
    await _saveSavedSearchToFirestore(savedSearch);
    notifyListeners();
  }
  
  Future<void> _saveSavedSearchToFirestore(SavedSearch savedSearch) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;
      
      await _firestore
          .collection('user_saved_searches')
          .doc(user.uid)
          .collection('searches')
          .doc(savedSearch.id)
          .set(savedSearch.toMap());
    } catch (e) {
      // Error saving search
    }
  }
  
  Future<void> deleteSavedSearch(String searchId) async {
    _savedSearches.removeWhere((search) => search.id == searchId);
    await _deleteSavedSearchFromFirestore(searchId);
    notifyListeners();
  }
  
  Future<void> _deleteSavedSearchFromFirestore(String searchId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;
      
      await _firestore
          .collection('user_saved_searches')
          .doc(user.uid)
          .collection('searches')
          .doc(searchId)
          .delete();
    } catch (e) {
      // Error deleting saved search
    }
  }
  
  void applySavedSearch(SavedSearch savedSearch) {
    _currentSearchQuery = savedSearch.searchQuery;
    searchWithFilters(savedSearch.searchQuery);
  }
}