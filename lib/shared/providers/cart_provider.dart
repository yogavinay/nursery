import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/cart/data/cart_repository.dart';

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  return CartRepository();
});

final cartProvider =
    StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier(ref.read(cartRepositoryProvider));
});

final cartCountProvider = Provider<int>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold<int>(0, (sum, item) => sum + item.quantity);
});

final cartTotalProvider = Provider<double>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold<double>(0, (sum, item) => sum + item.total);
});

class CartNotifier extends StateNotifier<List<CartItem>> {
  final CartRepository _repository;

  CartNotifier(this._repository) : super([]) {
    _loadCart();
  }

  Future<void> _loadCart() async {
    state = await _repository.getCartItems();
  }

  Future<void> addItem(CartItem item) async {
    await _repository.addItem(item);
    state = await _repository.getCartItems();
  }

  Future<void> removeItem(String plantId) async {
    await _repository.removeItem(plantId);
    state = await _repository.getCartItems();
  }

  Future<void> updateQuantity(String plantId, int quantity) async {
    await _repository.updateQuantity(plantId, quantity);
    state = await _repository.getCartItems();
  }

  Future<void> clearCart() async {
    await _repository.clearCart();
    state = [];
  }
}
