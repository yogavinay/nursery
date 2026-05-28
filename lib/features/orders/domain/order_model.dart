import 'package:cloud_firestore/cloud_firestore.dart';

class OrderItem {
  final String plantId;
  final String name;
  final String image;
  final double price;
  final int quantity;

  const OrderItem({
    required this.plantId,
    required this.name,
    this.image = '',
    required this.price,
    required this.quantity,
  });

  double get total => price * quantity;

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      plantId: map['plantId'] ?? '',
      name: map['name'] ?? '',
      image: map['image'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      quantity: map['quantity'] ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'plantId': plantId,
      'name': name,
      'image': image,
      'price': price,
      'quantity': quantity,
    };
  }
}

class OrderAddress {
  final String house;
  final String area;
  final String city;
  final String pincode;

  const OrderAddress({
    this.house = '',
    this.area = '',
    this.city = '',
    this.pincode = '',
  });

  String get fullAddress => '$house, $area, $city - $pincode';

  factory OrderAddress.fromMap(Map<String, dynamic> map) {
    return OrderAddress(
      house: map['house'] ?? '',
      area: map['area'] ?? '',
      city: map['city'] ?? '',
      pincode: map['pincode'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'house': house,
      'area': area,
      'city': city,
      'pincode': pincode,
    };
  }
}

class StatusHistoryEntry {
  final String status;
  final DateTime timestamp;
  final String note;

  const StatusHistoryEntry({
    required this.status,
    required this.timestamp,
    this.note = '',
  });

  factory StatusHistoryEntry.fromMap(Map<String, dynamic> map) {
    return StatusHistoryEntry(
      status: map['status'] ?? '',
      timestamp:
          (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      note: map['note'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'status': status,
      'timestamp': Timestamp.fromDate(timestamp),
      'note': note,
    };
  }
}

class OrderModel {
  final String id;
  final String userId;
  final String customerName;
  final String customerPhone;
  final List<OrderItem> items;
  final OrderAddress address;
  final double subtotal;
  final double deliveryCharge;
  final double discount;
  final double total;
  final String paymentMethod;
  final String upiRefNote;
  final String status;
  final List<StatusHistoryEntry> statusHistory;
  final String couponCode;
  final String orderNote;
  final DateTime createdAt;
  final DateTime updatedAt;

  const OrderModel({
    required this.id,
    required this.userId,
    this.customerName = '',
    this.customerPhone = '',
    this.items = const [],
    this.address = const OrderAddress(),
    this.subtotal = 0,
    this.deliveryCharge = 0,
    this.discount = 0,
    this.total = 0,
    this.paymentMethod = '',
    this.upiRefNote = '',
    this.status = 'Pending',
    this.statusHistory = const [],
    this.couponCode = '',
    this.orderNote = '',
    required this.createdAt,
    required this.updatedAt,
  });

  int get itemCount => items.fold(0, (acc, item) => acc + item.quantity);

  factory OrderModel.fromMap(Map<String, dynamic> map, String id) {
    return OrderModel(
      id: id,
      userId: map['userId'] ?? '',
      customerName: map['customerName'] ?? '',
      customerPhone: map['customerPhone'] ?? '',
      items: (map['items'] as List<dynamic>?)
              ?.map((e) => OrderItem.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      address: OrderAddress.fromMap(
          map['address'] as Map<String, dynamic>? ?? {}),
      subtotal: (map['subtotal'] ?? 0).toDouble(),
      deliveryCharge: (map['deliveryCharge'] ?? 0).toDouble(),
      discount: (map['discount'] ?? 0).toDouble(),
      total: (map['total'] ?? 0).toDouble(),
      paymentMethod: map['paymentMethod'] ?? '',
      upiRefNote: map['upiRefNote'] ?? '',
      status: map['status'] ?? 'Pending',
      statusHistory: (map['statusHistory'] as List<dynamic>?)
              ?.map((e) =>
                  StatusHistoryEntry.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      couponCode: map['couponCode'] ?? '',
      orderNote: map['orderNote'] ?? '',
      createdAt:
          (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt:
          (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'items': items.map((e) => e.toMap()).toList(),
      'address': address.toMap(),
      'subtotal': subtotal,
      'deliveryCharge': deliveryCharge,
      'discount': discount,
      'total': total,
      'paymentMethod': paymentMethod,
      'upiRefNote': upiRefNote,
      'status': status,
      'statusHistory': statusHistory.map((e) => e.toMap()).toList(),
      'couponCode': couponCode,
      'orderNote': orderNote,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  OrderModel copyWith({
    String? id,
    String? userId,
    String? customerName,
    String? customerPhone,
    List<OrderItem>? items,
    OrderAddress? address,
    double? subtotal,
    double? deliveryCharge,
    double? discount,
    double? total,
    String? paymentMethod,
    String? upiRefNote,
    String? status,
    List<StatusHistoryEntry>? statusHistory,
    String? couponCode,
    String? orderNote,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      items: items ?? this.items,
      address: address ?? this.address,
      subtotal: subtotal ?? this.subtotal,
      deliveryCharge: deliveryCharge ?? this.deliveryCharge,
      discount: discount ?? this.discount,
      total: total ?? this.total,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      upiRefNote: upiRefNote ?? this.upiRefNote,
      status: status ?? this.status,
      statusHistory: statusHistory ?? this.statusHistory,
      couponCode: couponCode ?? this.couponCode,
      orderNote: orderNote ?? this.orderNote,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
