import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/orders/data/order_repository.dart';
import '../../features/orders/domain/order_model.dart';
import '../../features/orders/domain/coupon_model.dart';
import 'auth_provider.dart';

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository();
});

final userOrdersProvider = StreamProvider<List<OrderModel>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value([]);
      return ref.read(orderRepositoryProvider).watchUserOrders(user.uid);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

final allOrdersProvider = StreamProvider<List<OrderModel>>((ref) {
  return ref.read(orderRepositoryProvider).watchAllOrders();
});

final orderByIdProvider =
    FutureProvider.family<OrderModel?, String>((ref, orderId) {
  return ref.read(orderRepositoryProvider).getOrderById(orderId);
});

final pendingOrderCountProvider = FutureProvider<int>((ref) {
  return ref.read(orderRepositoryProvider).getPendingOrderCount();
});

final monthlyRevenueProvider = FutureProvider<double>((ref) {
  return ref.read(orderRepositoryProvider).getMonthlyRevenue();
});

final allCouponsProvider = FutureProvider<List<CouponModel>>((ref) {
  return ref.read(orderRepositoryProvider).getAllCoupons();
});
