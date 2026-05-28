import 'package:cloud_firestore/cloud_firestore.dart';

class CouponModel {
  final String code;
  final String discountType; // "percent" or "flat"
  final double discountValue;
  final double minOrderValue;
  final int maxUses;
  final int usedCount;
  final DateTime expiresAt;
  final bool isActive;

  const CouponModel({
    required this.code,
    required this.discountType,
    required this.discountValue,
    this.minOrderValue = 0,
    this.maxUses = 0,
    this.usedCount = 0,
    required this.expiresAt,
    this.isActive = true,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  bool get isUsedUp => maxUses > 0 && usedCount >= maxUses;
  bool get isValid => isActive && !isExpired && !isUsedUp;

  double calculateDiscount(double orderTotal) {
    if (!isValid) return 0;
    if (orderTotal < minOrderValue) return 0;
    if (discountType == 'percent') {
      return (orderTotal * discountValue / 100);
    }
    return discountValue;
  }

  factory CouponModel.fromMap(Map<String, dynamic> map, String code) {
    return CouponModel(
      code: code,
      discountType: map['discountType'] ?? 'percent',
      discountValue: (map['discountValue'] ?? 0).toDouble(),
      minOrderValue: (map['minOrderValue'] ?? 0).toDouble(),
      maxUses: map['maxUses'] ?? 0,
      usedCount: map['usedCount'] ?? 0,
      expiresAt:
          (map['expiresAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: map['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'discountType': discountType,
      'discountValue': discountValue,
      'minOrderValue': minOrderValue,
      'maxUses': maxUses,
      'usedCount': usedCount,
      'expiresAt': Timestamp.fromDate(expiresAt),
      'isActive': isActive,
    };
  }

  CouponModel copyWith({
    String? code,
    String? discountType,
    double? discountValue,
    double? minOrderValue,
    int? maxUses,
    int? usedCount,
    DateTime? expiresAt,
    bool? isActive,
  }) {
    return CouponModel(
      code: code ?? this.code,
      discountType: discountType ?? this.discountType,
      discountValue: discountValue ?? this.discountValue,
      minOrderValue: minOrderValue ?? this.minOrderValue,
      maxUses: maxUses ?? this.maxUses,
      usedCount: usedCount ?? this.usedCount,
      expiresAt: expiresAt ?? this.expiresAt,
      isActive: isActive ?? this.isActive,
    );
  }
}
