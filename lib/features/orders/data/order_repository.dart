import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/order_model.dart';
import '../domain/coupon_model.dart';

class OrderRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _ordersRef => _firestore.collection('orders');
  CollectionReference get _couponsRef => _firestore.collection('coupons');

  // ─── Orders ───────────────────────────────────────────

  Future<String> createOrder(OrderModel order) async {
    final doc = await _ordersRef.add(order.toMap());
    return doc.id;
  }

  Stream<List<OrderModel>> watchUserOrders(String userId) {
    return _ordersRef
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  Stream<List<OrderModel>> watchAllOrders() {
    return _ordersRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  Future<OrderModel?> getOrderById(String id) async {
    final doc = await _ordersRef.doc(id).get();
    if (!doc.exists) return null;
    return OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  Future<List<OrderModel>> getUserOrders(String userId) async {
    final snapshot = await _ordersRef
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) =>
            OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<List<OrderModel>> getAllOrders() async {
    final snapshot =
        await _ordersRef.orderBy('createdAt', descending: true).get();
    return snapshot.docs
        .map((doc) =>
            OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<void> updateOrderStatus(
    String orderId,
    String status, {
    String note = '',
  }) async {
    await _ordersRef.doc(orderId).update({
      'status': status,
      'updatedAt': Timestamp.now(),
      'statusHistory': FieldValue.arrayUnion([
        StatusHistoryEntry(
          status: status,
          timestamp: DateTime.now(),
          note: note,
        ).toMap(),
      ]),
    });
  }

  Future<void> cancelOrder(String orderId) async {
    await updateOrderStatus(orderId, 'Cancelled', note: 'Cancelled by user');
  }

  Future<List<OrderModel>> getOrdersByStatus(String status) async {
    final snapshot = await _ordersRef
        .where('status', isEqualTo: status)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) =>
            OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<int> getPendingOrderCount() async {
    final snapshot =
        await _ordersRef.where('status', isEqualTo: 'Pending').get();
    return snapshot.docs.length;
  }

  Future<double> getMonthlyRevenue() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final snapshot = await _ordersRef
        .where('status', isEqualTo: 'Delivered')
        .where('createdAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
        .get();
    return snapshot.docs.fold<double>(0, (acc, doc) {
      final data = doc.data() as Map<String, dynamic>;
      return acc + (data['total'] ?? 0).toDouble();
    });
  }

  // ─── Coupons ──────────────────────────────────────────

  Future<CouponModel?> getCoupon(String code) async {
    final doc = await _couponsRef.doc(code).get();
    if (!doc.exists) return null;
    return CouponModel.fromMap(doc.data() as Map<String, dynamic>, code);
  }

  Future<List<CouponModel>> getAllCoupons() async {
    final snapshot = await _couponsRef.get();
    return snapshot.docs
        .map((doc) =>
            CouponModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<void> createCoupon(CouponModel coupon) async {
    await _couponsRef.doc(coupon.code).set(coupon.toMap());
  }

  Future<void> updateCoupon(CouponModel coupon) async {
    await _couponsRef.doc(coupon.code).update(coupon.toMap());
  }

  Future<void> deleteCoupon(String code) async {
    await _couponsRef.doc(code).delete();
  }

  Future<void> incrementCouponUsage(String code) async {
    await _couponsRef.doc(code).update({
      'usedCount': FieldValue.increment(1),
    });
  }
}
