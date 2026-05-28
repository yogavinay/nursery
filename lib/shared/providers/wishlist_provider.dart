import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final wishlistProvider =
    StateNotifierProvider<WishlistNotifier, Set<String>>((ref) {
  return WishlistNotifier();
});

class WishlistNotifier extends StateNotifier<Set<String>> {
  static const String _wishlistKey = 'wishlist_items';

  WishlistNotifier() : super({}) {
    _loadWishlist();
  }

  Future<void> _loadWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final wishlistJson = prefs.getString(_wishlistKey);
    if (wishlistJson != null) {
      final List<dynamic> decoded = jsonDecode(wishlistJson);
      state = decoded.cast<String>().toSet();
    }
  }

  Future<void> _saveWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_wishlistKey, jsonEncode(state.toList()));
  }

  Future<void> toggle(String plantId) async {
    if (state.contains(plantId)) {
      state = {...state}..remove(plantId);
    } else {
      state = {...state, plantId};
    }
    await _saveWishlist();
  }

  bool isWishlisted(String plantId) => state.contains(plantId);
}
