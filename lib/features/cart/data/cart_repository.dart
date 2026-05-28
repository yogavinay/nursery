import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class CartItem {
  final String plantId;
  final String name;
  final String image;
  final double price;
  int quantity;

  CartItem({
    required this.plantId,
    required this.name,
    this.image = '',
    required this.price,
    this.quantity = 1,
  });

  double get total => price * quantity;

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      plantId: json['plantId'] ?? '',
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      quantity: json['quantity'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'plantId': plantId,
      'name': name,
      'image': image,
      'price': price,
      'quantity': quantity,
    };
  }
}

class CartRepository {
  static const String _cartKey = 'cart_items';

  Future<List<CartItem>> getCartItems() async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = prefs.getString(_cartKey);
    if (cartJson == null) return [];
    final List<dynamic> decoded = jsonDecode(cartJson);
    return decoded
        .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveCartItems(List<CartItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_cartKey, encoded);
  }

  Future<void> addItem(CartItem item) async {
    final items = await getCartItems();
    final existingIndex =
        items.indexWhere((e) => e.plantId == item.plantId);
    if (existingIndex >= 0) {
      items[existingIndex].quantity += item.quantity;
    } else {
      items.add(item);
    }
    await saveCartItems(items);
  }

  Future<void> removeItem(String plantId) async {
    final items = await getCartItems();
    items.removeWhere((e) => e.plantId == plantId);
    await saveCartItems(items);
  }

  Future<void> updateQuantity(String plantId, int quantity) async {
    final items = await getCartItems();
    final index = items.indexWhere((e) => e.plantId == plantId);
    if (index >= 0) {
      if (quantity <= 0) {
        items.removeAt(index);
      } else {
        items[index].quantity = quantity;
      }
      await saveCartItems(items);
    }
  }

  Future<void> clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cartKey);
  }

  Future<int> getCartCount() async {
    final items = await getCartItems();
    return items.fold<int>(0, (sum, item) => sum + item.quantity);
  }
}
