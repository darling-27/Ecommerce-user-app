class SearchFilter {
  final String id;
  final String name;
  final FilterType type;
  final dynamic value;
  final dynamic minValue;
  final dynamic maxValue;
  final List<String> options;
  final bool isActive;

  SearchFilter({
    required this.id,
    required this.name,
    required this.type,
    this.value,
    this.minValue,
    this.maxValue,
    this.options = const [],
    this.isActive = false,
  });

  SearchFilter copyWith({
    String? id,
    String? name,
    FilterType? type,
    dynamic value,
    dynamic minValue,
    dynamic maxValue,
    List<String>? options,
    bool? isActive,
  }) {
    return SearchFilter(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      value: value ?? this.value,
      minValue: minValue ?? this.minValue,
      maxValue: maxValue ?? this.maxValue,
      options: options ?? this.options,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'value': value,
      'minValue': minValue,
      'maxValue': maxValue,
      'options': options,
      'isActive': isActive,
    };
  }

  factory SearchFilter.fromMap(Map<String, dynamic> map) {
    return SearchFilter(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      type: FilterType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => FilterType.text,
      ),
      value: map['value'],
      minValue: map['minValue'],
      maxValue: map['maxValue'],
      options: List<String>.from(map['options'] ?? []),
      isActive: map['isActive'] ?? false,
    );
  }
}

enum FilterType {
  text,
  range,
  category,
  boolean,
  multiSelect,
  rating,
}

class SortOption {
  final String id;
  final String name;
  final String field;
  final bool ascending;

  SortOption({
    required this.id,
    required this.name,
    required this.field,
    this.ascending = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'field': field,
      'ascending': ascending,
    };
  }

  factory SortOption.fromMap(Map<String, dynamic> map) {
    return SortOption(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      field: map['field'] ?? '',
      ascending: map['ascending'] ?? true,
    );
  }
}

class SearchQuery {
  final String query;
  final List<SearchFilter> filters;
  final SortOption? sortOption;
  final int limit;
  final int offset;

  SearchQuery({
    this.query = '',
    this.filters = const [],
    this.sortOption,
    this.limit = 20,
    this.offset = 0,
  });

  factory SearchQuery.fromMap(Map<String, dynamic> map) {
    return SearchQuery(
      query: map['query'] ?? '',
      filters: (map['filters'] as List<dynamic>?)
          ?.map((f) => SearchFilter.fromMap(f as Map<String, dynamic>))
          .toList() ?? [],
      sortOption: map['sortOption'] != null 
          ? SortOption.fromMap(map['sortOption'] as Map<String, dynamic>) 
          : null,
      limit: map['limit'] ?? 20,
      offset: map['offset'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'query': query,
      'filters': filters.map((f) => f.toMap()).toList(),
      'sortOption': sortOption?.toMap(),
      'limit': limit,
      'offset': offset,
    };
  }

  SearchQuery copyWith({
    String? query,
    List<SearchFilter>? filters,
    SortOption? sortOption,
    int? limit,
    int? offset,
  }) {
    return SearchQuery(
      query: query ?? this.query,
      filters: filters ?? this.filters,
      sortOption: sortOption ?? this.sortOption,
      limit: limit ?? this.limit,
      offset: offset ?? this.offset,
    );
  }
}

class SearchHistoryItem {
  final String id;
  final String query;
  final DateTime timestamp;
  final int resultCount;

  SearchHistoryItem({
    required this.id,
    required this.query,
    required this.timestamp,
    this.resultCount = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'query': query,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'resultCount': resultCount,
    };
  }

  factory SearchHistoryItem.fromMap(Map<String, dynamic> map) {
    return SearchHistoryItem(
      id: map['id'] ?? '',
      query: map['query'] ?? '',
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] ?? 0),
      resultCount: map['resultCount'] ?? 0,
    );
  }
}

class SavedSearch {
  final String id;
  final String name;
  final SearchQuery searchQuery;
  final DateTime createdAt;
  final bool isDefault;

  SavedSearch({
    required this.id,
    required this.name,
    required this.searchQuery,
    required this.createdAt,
    this.isDefault = false,
  });

  SavedSearch copyWith({
    String? id,
    String? name,
    SearchQuery? searchQuery,
    DateTime? createdAt,
    bool? isDefault,
  }) {
    return SavedSearch(
      id: id ?? this.id,
      name: name ?? this.name,
      searchQuery: searchQuery ?? this.searchQuery,
      createdAt: createdAt ?? this.createdAt,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'searchQuery': searchQuery.toMap(),
      'createdAt': createdAt.millisecondsSinceEpoch,
      'isDefault': isDefault,
    };
  }

  factory SavedSearch.fromMap(Map<String, dynamic> map) {
    return SavedSearch(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      searchQuery: SearchQuery.fromMap(map['searchQuery'] as Map<String, dynamic>),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      isDefault: map['isDefault'] ?? false,
    );
  }
}
