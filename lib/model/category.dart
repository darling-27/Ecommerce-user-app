import 'package:cloud_firestore/cloud_firestore.dart';

class Category {
  final String id;
  final String name;
  final String slug;
  final String description;
  final String imageUrl;
  final String parentId;
  final int displayOrder;
  final bool isActive;
  final bool isFeatured;
  final List<String> subcategoryIds;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;
  final DateTime updatedAt;

  Category({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.imageUrl,
    required this.parentId,
    required this.displayOrder,
    required this.isActive,
    required this.isFeatured,
    required this.subcategoryIds,
    required this.metadata,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      slug: map['slug'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      parentId: map['parentId'] ?? '',
      displayOrder: map['displayOrder'] ?? 0,
      isActive: map['isActive'] ?? true,
      isFeatured: map['isFeatured'] ?? false,
      subcategoryIds: List<String>.from(map['subcategoryIds'] ?? []),
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'description': description,
      'imageUrl': imageUrl,
      'parentId': parentId,
      'displayOrder': displayOrder,
      'isActive': isActive,
      'isFeatured': isFeatured,
      'subcategoryIds': subcategoryIds,
      'metadata': metadata,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Category copyWith({
    String? id,
    String? name,
    String? slug,
    String? description,
    String? imageUrl,
    String? parentId,
    int? displayOrder,
    bool? isActive,
    bool? isFeatured,
    List<String>? subcategoryIds,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      parentId: parentId ?? this.parentId,
      displayOrder: displayOrder ?? this.displayOrder,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
      subcategoryIds: subcategoryIds ?? this.subcategoryIds,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isRootCategory => parentId.isEmpty;
}

class CategoryBanner {
  final String id;
  final String categoryId;
  final String title;
  final String subtitle;
  final String imageUrl;
  final String targetUrl;
  final int displayOrder;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final bool isFeatured;
  final DateTime createdAt;

  CategoryBanner({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.targetUrl,
    required this.displayOrder,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    required this.isFeatured,
    required this.createdAt,
  });

  factory CategoryBanner.fromMap(Map<String, dynamic> map) {
    return CategoryBanner(
      id: map['id'] ?? '',
      categoryId: map['categoryId'] ?? '',
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      targetUrl: map['targetUrl'] ?? '',
      displayOrder: map['displayOrder'] ?? 0,
      startDate: (map['startDate'] as Timestamp).toDate(),
      endDate: (map['endDate'] as Timestamp).toDate(),
      isActive: map['isActive'] ?? true,
      isFeatured: map['isFeatured'] ?? false,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'categoryId': categoryId,
      'title': title,
      'subtitle': subtitle,
      'imageUrl': imageUrl,
      'targetUrl': targetUrl,
      'displayOrder': displayOrder,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'isActive': isActive,
      'isFeatured': isFeatured,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  bool get isCurrentlyActive {
    final now = DateTime.now();
    return isActive && now.isAfter(startDate) && now.isBefore(endDate);
  }

  CategoryBanner copyWith({
    String? id,
    String? categoryId,
    String? title,
    String? subtitle,
    String? imageUrl,
    String? targetUrl,
    int? displayOrder,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
    bool? isFeatured,
    DateTime? createdAt,
  }) {
    return CategoryBanner(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      imageUrl: imageUrl ?? this.imageUrl,
      targetUrl: targetUrl ?? this.targetUrl,
      displayOrder: displayOrder ?? this.displayOrder,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class CategoryPromotion {
  final String id;
  final String categoryId;
  final String title;
  final String description;
  final String bannerImageUrl;
  final String targetUrl;
  final double discountPercentage;
  final double minOrderAmount;
  final DateTime startDate;
  final DateTime endDate;
  final int maxUsage;
  final int currentUsage;
  final bool isActive;
  final DateTime createdAt;

  CategoryPromotion({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.description,
    required this.bannerImageUrl,
    required this.targetUrl,
    required this.discountPercentage,
    required this.minOrderAmount,
    required this.startDate,
    required this.endDate,
    required this.maxUsage,
    required this.currentUsage,
    required this.isActive,
    required this.createdAt,
  });

  factory CategoryPromotion.fromMap(Map<String, dynamic> map) {
    return CategoryPromotion(
      id: map['id'] ?? '',
      categoryId: map['categoryId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      bannerImageUrl: map['bannerImageUrl'] ?? '',
      targetUrl: map['targetUrl'] ?? '',
      discountPercentage: map['discountPercentage']?.toDouble() ?? 0.0,
      minOrderAmount: map['minOrderAmount']?.toDouble() ?? 0.0,
      startDate: (map['startDate'] as Timestamp).toDate(),
      endDate: (map['endDate'] as Timestamp).toDate(),
      maxUsage: map['maxUsage'] ?? 0,
      currentUsage: map['currentUsage'] ?? 0,
      isActive: map['isActive'] ?? true,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'categoryId': categoryId,
      'title': title,
      'description': description,
      'bannerImageUrl': bannerImageUrl,
      'targetUrl': targetUrl,
      'discountPercentage': discountPercentage,
      'minOrderAmount': minOrderAmount,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'maxUsage': maxUsage,
      'currentUsage': currentUsage,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  bool get isCurrentlyActive {
    final now = DateTime.now();
    return isActive && 
           now.isAfter(startDate) && 
           now.isBefore(endDate) && 
           currentUsage < maxUsage;
  }

  CategoryPromotion copyWith({
    String? id,
    String? categoryId,
    String? title,
    String? description,
    String? bannerImageUrl,
    String? targetUrl,
    double? discountPercentage,
    double? minOrderAmount,
    DateTime? startDate,
    DateTime? endDate,
    int? maxUsage,
    int? currentUsage,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return CategoryPromotion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      description: description ?? this.description,
      bannerImageUrl: bannerImageUrl ?? this.bannerImageUrl,
      targetUrl: targetUrl ?? this.targetUrl,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      minOrderAmount: minOrderAmount ?? this.minOrderAmount,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      maxUsage: maxUsage ?? this.maxUsage,
      currentUsage: currentUsage ?? this.currentUsage,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class CategoryAnalytics {
  final String categoryId;
  final int totalViews;
  final int totalOrders;
  final double totalRevenue;
  final int totalProducts;
  final double averageRating;
  final DateTime lastUpdated;

  CategoryAnalytics({
    required this.categoryId,
    required this.totalViews,
    required this.totalOrders,
    required this.totalRevenue,
    required this.totalProducts,
    required this.averageRating,
    required this.lastUpdated,
  });

  factory CategoryAnalytics.fromMap(Map<String, dynamic> map) {
    return CategoryAnalytics(
      categoryId: map['categoryId'] ?? '',
      totalViews: map['totalViews'] ?? 0,
      totalOrders: map['totalOrders'] ?? 0,
      totalRevenue: map['totalRevenue']?.toDouble() ?? 0.0,
      totalProducts: map['totalProducts'] ?? 0,
      averageRating: map['averageRating']?.toDouble() ?? 0.0,
      lastUpdated: (map['lastUpdated'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'categoryId': categoryId,
      'totalViews': totalViews,
      'totalOrders': totalOrders,
      'totalRevenue': totalRevenue,
      'totalProducts': totalProducts,
      'averageRating': averageRating,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
    };
  }
}
