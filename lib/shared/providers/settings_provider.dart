import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppSettings {
  final String nurseryName;
  final String address;
  final String phone;
  final String whatsapp;
  final String email;
  final String upiId;
  final double deliveryFreeAbove;
  final double deliveryCharge;
  final String businessHours;
  final String mapsLink;

  const AppSettings({
    this.nurseryName = 'Sri Venkateswara Nursery',
    this.address = '',
    this.phone = '',
    this.whatsapp = '',
    this.email = '',
    this.upiId = '',
    this.deliveryFreeAbove = 500,
    this.deliveryCharge = 50,
    this.businessHours = '9:00 AM - 6:00 PM',
    this.mapsLink = '',
  });

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      nurseryName: map['nurseryName'] ?? 'Sri Venkateswara Nursery',
      address: map['address'] ?? '',
      phone: map['phone'] ?? '',
      whatsapp: map['whatsapp'] ?? '',
      email: map['email'] ?? '',
      upiId: map['upiId'] ?? '',
      deliveryFreeAbove: (map['deliveryFreeAbove'] ?? 500).toDouble(),
      deliveryCharge: (map['deliveryCharge'] ?? 50).toDouble(),
      businessHours: map['businessHours'] ?? '9:00 AM - 6:00 PM',
      mapsLink: map['mapsLink'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nurseryName': nurseryName,
      'address': address,
      'phone': phone,
      'whatsapp': whatsapp,
      'email': email,
      'upiId': upiId,
      'deliveryFreeAbove': deliveryFreeAbove,
      'deliveryCharge': deliveryCharge,
      'businessHours': businessHours,
      'mapsLink': mapsLink,
    };
  }

  AppSettings copyWith({
    String? nurseryName,
    String? address,
    String? phone,
    String? whatsapp,
    String? email,
    String? upiId,
    double? deliveryFreeAbove,
    double? deliveryCharge,
    String? businessHours,
    String? mapsLink,
  }) {
    return AppSettings(
      nurseryName: nurseryName ?? this.nurseryName,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      whatsapp: whatsapp ?? this.whatsapp,
      email: email ?? this.email,
      upiId: upiId ?? this.upiId,
      deliveryFreeAbove: deliveryFreeAbove ?? this.deliveryFreeAbove,
      deliveryCharge: deliveryCharge ?? this.deliveryCharge,
      businessHours: businessHours ?? this.businessHours,
      mapsLink: mapsLink ?? this.mapsLink,
    );
  }
}

final appSettingsProvider = StreamProvider<AppSettings>((ref) {
  return FirebaseFirestore.instance
      .collection('settings')
      .doc('app')
      .snapshots()
      .map((doc) {
    if (!doc.exists) return const AppSettings();
    return AppSettings.fromMap(doc.data()!);
  });
});

Future<void> updateAppSettings(AppSettings settings) async {
  await FirebaseFirestore.instance
      .collection('settings')
      .doc('app')
      .set(settings.toMap());
}
