import 'package:cloud_firestore/cloud_firestore.dart';

class PlantModel {
  final String id;
  final String name;
  final String scientificName;
  final String categoryId;
  final String description;
  final double price;
  final double discountPrice;
  final List<String> images;
  final int stock;
  final String size;
  final String careLevel;
  final String sunlight;
  final String watering;
  final bool petFriendly;
  final bool airPurifier;
  final List<String> tags;
  final double rating;
  final int reviewCount;
  final bool isActive;
  final DateTime createdAt;

  const PlantModel({
    required this.id,
    required this.name,
    this.scientificName = '',
    required this.categoryId,
    this.description = '',
    required this.price,
    this.discountPrice = 0,
    this.images = const [],
    this.stock = 0,
    this.size = 'Medium',
    this.careLevel = 'Easy',
    this.sunlight = 'Partial Shade',
    this.watering = 'Weekly',
    this.petFriendly = false,
    this.airPurifier = false,
    this.tags = const [],
    this.rating = 0,
    this.reviewCount = 0,
    this.isActive = true,
    required this.createdAt,
  });

  bool get hasDiscount => discountPrice > 0 && discountPrice < price;

  double get effectivePrice => hasDiscount ? discountPrice : price;

  int get discountPercent {
    if (!hasDiscount) return 0;
    return (((price - discountPrice) / price) * 100).round();
  }

  bool get isInStock => stock > 0;

  String get mainImage =>
      images.isNotEmpty ? images.first : 'https://via.placeholder.com/300x300?text=Plant';

  factory PlantModel.fromMap(Map<String, dynamic> map, String id) {
    return PlantModel(
      id: id,
      name: map['name'] ?? '',
      scientificName: map['scientificName'] ?? '',
      categoryId: map['categoryId'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      discountPrice: (map['discountPrice'] ?? 0).toDouble(),
      images: List<String>.from(map['images'] ?? []),
      stock: map['stock'] ?? 0,
      size: map['size'] ?? 'Medium',
      careLevel: map['careLevel'] ?? 'Easy',
      sunlight: map['sunlight'] ?? 'Partial Shade',
      watering: map['watering'] ?? 'Weekly',
      petFriendly: map['petFriendly'] ?? false,
      airPurifier: map['airPurifier'] ?? false,
      tags: List<String>.from(map['tags'] ?? []),
      rating: (map['rating'] ?? 0).toDouble(),
      reviewCount: map['reviewCount'] ?? 0,
      isActive: map['isActive'] ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'scientificName': scientificName,
      'categoryId': categoryId,
      'description': description,
      'price': price,
      'discountPrice': discountPrice,
      'images': images,
      'stock': stock,
      'size': size,
      'careLevel': careLevel,
      'sunlight': sunlight,
      'watering': watering,
      'petFriendly': petFriendly,
      'airPurifier': airPurifier,
      'tags': tags,
      'rating': rating,
      'reviewCount': reviewCount,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  PlantModel copyWith({
    String? id,
    String? name,
    String? scientificName,
    String? categoryId,
    String? description,
    double? price,
    double? discountPrice,
    List<String>? images,
    int? stock,
    String? size,
    String? careLevel,
    String? sunlight,
    String? watering,
    bool? petFriendly,
    bool? airPurifier,
    List<String>? tags,
    double? rating,
    int? reviewCount,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return PlantModel(
      id: id ?? this.id,
      name: name ?? this.name,
      scientificName: scientificName ?? this.scientificName,
      categoryId: categoryId ?? this.categoryId,
      description: description ?? this.description,
      price: price ?? this.price,
      discountPrice: discountPrice ?? this.discountPrice,
      images: images ?? this.images,
      stock: stock ?? this.stock,
      size: size ?? this.size,
      careLevel: careLevel ?? this.careLevel,
      sunlight: sunlight ?? this.sunlight,
      watering: watering ?? this.watering,
      petFriendly: petFriendly ?? this.petFriendly,
      airPurifier: airPurifier ?? this.airPurifier,
      tags: tags ?? this.tags,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
