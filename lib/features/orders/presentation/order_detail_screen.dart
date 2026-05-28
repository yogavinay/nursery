import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/pdf_generator.dart';
import '../../../shared/providers/order_providers.dart';
import '../../../shared/providers/cart_provider.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../features/cart/data/cart_repository.dart';

class OrderDetailScreen extends ConsumerWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  static final _dateFormat = DateFormat('dd MMM yyyy, hh:mm a');
  static final _currencyFormat =
      NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderByIdProvider(orderId));

    return orderAsync.when(
      data: (order) {
        if (order == null) {
          return const Scaffold(body: Center(child: Text('Order not found')));
        }

        final canCancel = order.status == 'Pending' ||
            order.status == 'COD - Pending' ||
            order.status == 'Payment Pending Verification';

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text('Order #${order.id.substring(0, 8).toUpperCase()}'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status
                Center(child: StatusBadge(status: order.status)),
                const SizedBox(height: 16),

                // ─── Timeline ───────────────────────
                if (order.statusHistory.isNotEmpty) ...[
                  _sectionTitle('📍 Status Timeline'),
                  const SizedBox(height: 8),
                  ...order.statusHistory.map((entry) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Container(
                                  width: 2,
                                  height: 30,
                                  color: AppColors.divider,
                                ),
                              ],
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(entry.status,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600)),
                                  Text(
                                    _dateFormat.format(entry.timestamp),
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary),
                                  ),
                                  if (entry.note.isNotEmpty)
                                    Text(entry.note,
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textHint)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )),
                  const SizedBox(height: 16),
                ],

                // ─── Items ──────────────────────────
                _sectionTitle('📦 Items (${order.itemCount})'),
                const SizedBox(height: 8),
                ...order.items.map((item) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: CachedNetworkImage(
                              imageUrl: item.image,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorWidget: (_, __, ___) => Container(
                                width: 60,
                                height: 60,
                                color: AppColors.surfaceVariant,
                                child: const Icon(Icons.eco,
                                    color: AppColors.primary),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                                Text(
                                  '${_currencyFormat.format(item.price)} × ${item.quantity}',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            _currencyFormat.format(item.total),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    )),
                const SizedBox(height: 16),

                // ─── Address ────────────────────────
                _sectionTitle('🏠 Delivery Address'),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    order.address.fullAddress,
                    style: const TextStyle(height: 1.5),
                  ),
                ),
                const SizedBox(height: 16),

                // ─── Payment Summary ────────────────
                _sectionTitle('💰 Payment Summary'),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      _row('Subtotal', _currencyFormat.format(order.subtotal)),
                      _row('Delivery',
                          _currencyFormat.format(order.deliveryCharge)),
                      if (order.discount > 0)
                        _row('Discount',
                            '-${_currencyFormat.format(order.discount)}'),
                      const Divider(),
                      _row('Total', _currencyFormat.format(order.total),
                          bold: true),
                      _row('Method', order.paymentMethod),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ─── Actions ────────────────────────
                Row(
                  children: [
                    if (canCancel)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _cancelOrder(context, ref),
                          icon: const Icon(Icons.cancel_outlined,
                              color: AppColors.error),
                          label: const Text(AppStrings.cancelOrder,
                              style: TextStyle(color: AppColors.error)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.error),
                          ),
                        ),
                      ),
                    if (canCancel) const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => PdfGenerator.generateInvoice(order),
                        icon: const Icon(Icons.receipt),
                        label: const Text(AppStrings.downloadInvoice),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (order.status == 'Delivered')
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        for (final item in order.items) {
                          ref.read(cartProvider.notifier).addItem(CartItem(
                                plantId: item.plantId,
                                name: item.name,
                                image: item.image,
                                price: item.price,
                                quantity: item.quantity,
                              ));
                        }
                        context.go('/cart');
                      },
                      icon: const Icon(Icons.replay),
                      label: const Text(AppStrings.reorder),
                    ),
                  ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) =>
          Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              )),
          Text(value,
              style: TextStyle(
                fontWeight: bold ? FontWeight.bold : FontWeight.w600,
                color: bold ? AppColors.primary : AppColors.textPrimary,
              )),
        ],
      ),
    );
  }

  void _cancelOrder(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancel Order?'),
        content: const Text('Are you sure you want to cancel this order?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref
                  .read(orderRepositoryProvider)
                  .cancelOrder(orderId);
              ref.invalidate(orderByIdProvider(orderId));
            },
            child: const Text('Yes, Cancel',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
