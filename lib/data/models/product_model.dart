import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

enum ProductCondition {
  brandNew,
  likeNew,
  used;

  static ProductCondition fromLabel(String label) {
    try {
      return ProductCondition.values.firstWhere(
        (e) => e.name == label || e.label == label,
      );
    } catch (_) {
      return ProductCondition.used;
    }
  }

  String get label {
    switch (this) {
      case ProductCondition.brandNew:
        return 'جديد';
      case ProductCondition.likeNew:
        return 'شبه جديد';
      case ProductCondition.used:
        return 'مستعمل';
    }
  }
}

enum ProductCategory {
  electronics,
  cars,
  realEstate,
  fashion,
  home,
  phones,
  sports,
  other;

  static ProductCategory fromLabel(String label) {
    try {
      return ProductCategory.values.firstWhere(
        (e) => e.name == label || e.label == label,
      );
    } catch (_) {
      return ProductCategory.other;
    }
  }

  String get label {
    switch (this) {
      case ProductCategory.electronics:
        return 'إلكترونيات';
      case ProductCategory.cars:
        return 'سيارات';
      case ProductCategory.realEstate:
        return 'عقارات';
      case ProductCategory.fashion:
        return 'ملابس';
      case ProductCategory.home:
        return 'أثاث';
      case ProductCategory.phones:
        return 'هواتف';
      case ProductCategory.sports:
        return 'رياضة';
      case ProductCategory.other:
        return 'أخرى';
    }
  }

  String get emoji {
    switch (this) {
      case ProductCategory.electronics:
        return '💻';
      case ProductCategory.cars:
        return '🚗';
      case ProductCategory.realEstate:
        return '🏠';
      case ProductCategory.fashion:
        return '👕';
      case ProductCategory.home:
        return '🪑';
      case ProductCategory.phones:
        return '📱';
      case ProductCategory.sports:
        return '⚽';
      case ProductCategory.other:
        return '📦';
    }
  }
}

class ProductModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final double price;
  final String governorate;
  final ProductCategory category;
  final ProductCondition condition;
  final List<String> images;
  final bool isActive;
  final bool isFeatured;
  final DateTime createdAt;
  final String userId;
  final String phoneNumber;

  const ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.governorate,
    required this.category,
    required this.condition,
    required this.images,
    required this.isActive,
    required this.isFeatured,
    required this.createdAt,
    required this.userId,
    required this.phoneNumber,
  });

  String get formattedPrice {
    if (price >= 1000000) {
      return '${(price / 1000000).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')} مليون ل.س';
    } else if (price >= 1000) {
      return '${(price / 1000).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')} ألف ل.س';
    } else {
      return '${price.toStringAsFixed(0)} ل.س';
    }
  }

  String? get firstImage => images.isNotEmpty ? images.first : null;

  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> data =
        (doc.data() as Map<String, dynamic>?) ?? {};

    final createdAtData = data['created_at'] ?? data['createdAt'];
    DateTime createdAt;
    if (createdAtData is Timestamp) {
      createdAt = createdAtData.toDate();
    } else if (createdAtData is String) {
      createdAt = DateTime.tryParse(createdAtData) ?? DateTime(0);
    } else {
      createdAt = DateTime(0);
    }

    return ProductModel(
      id: doc.id,
      title: (data['title'] as String?) ?? '',
      description: (data['description'] as String?) ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      governorate: (data['governorate'] as String?) ?? '',
      category: ProductCategory.fromLabel((data['category'] as String?) ?? ''),
      condition: ProductCondition.fromLabel((data['condition'] as String?) ?? ''),
      images: List<String>.from(
          (data['image_urls'] as Iterable?) ?? (data['images'] as Iterable?) ?? []),
      isActive: (data['is_active'] as bool?) ?? (data['isActive'] as bool?) ?? true,
      isFeatured: (data['is_featured'] as bool?) ?? (data['isFeatured'] as bool?) ?? false,
      createdAt: createdAt,
      userId: (data['user_id'] as String?) ?? (data['userId'] as String?) ?? '',
      phoneNumber: (data['phone_number'] as String?) ?? (data['phoneNumber'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'price': price,
      'governorate': governorate,
      'category': category.name,
      'condition': condition.name,
      'image_urls': images,
      'is_active': isActive,
      'is_featured': isFeatured,
      'created_at': Timestamp.fromDate(createdAt),
      'user_id': userId,
      'phone_number': phoneNumber,
    };
  }

  ProductModel copyWith({
    String? id,
    String? title,
    String? description,
    double? price,
    String? governorate,
    ProductCategory? category,
    ProductCondition? condition,
    List<String>? images,
    bool? isActive,
    bool? isFeatured,
    DateTime? createdAt,
    String? userId,
    String? phoneNumber,
  }) {
    return ProductModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      governorate: governorate ?? this.governorate,
      category: category ?? this.category,
      condition: condition ?? this.condition,
      images: images ?? this.images,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
      createdAt: createdAt ?? this.createdAt,
      userId: userId ?? this.userId,
      phoneNumber: phoneNumber ?? this.phoneNumber,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        price,
        governorate,
        category,
        condition,
        images,
        isActive,
        isFeatured,
        createdAt,
        userId,
        phoneNumber,
      ];
}
