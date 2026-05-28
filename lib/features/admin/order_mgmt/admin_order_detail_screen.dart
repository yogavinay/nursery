import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/phone_launcher.dart';
import '../../../shared/providers/order_providers.dart';
import '../../../shared/widgets/status_badge.dart';

class AdminOrderDetailScreen extends ConsumerStatefulWidget {
  final String orderId;
  const AdminOrderDetailScreen({super.key, required this.orderId});

  @override
  ConsumerState<AdminOrderDetailScreen> createState() =>
      _AdminOrderDetailScreenState();
}

class _AdminOrderDetailScreenState
    extends ConsumerState<AdminOrderDetailScreen> {
  final _noteController = TextEditingController();

  static final _currencyFormat =
      NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  static const _statusFlow = [
    'Pending',
    'Confirmed',
    'Packed',
    'Out for Delivery',
    'Delivered',
  ];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orderAsync = ref.watch(orderByIdProvider(widget.orderId));

    return orderAsync.when(
      data: (order) {
        if (order == null) {
          return const Scaffold(body: Center(child: Text('Order not found')));
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text('Order #${order.id.substring(0, 8).toUpperCase()}'),
            backgroundColor: AppColors.secondary,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status
                Center(child: StatusBadge(status: order.status)),
                const SizedBox(height: 16),

                // Customer Info
                _section('👤 Customer Info'),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.customerName,
                          style:
                              const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      GestureDetector(
                        onTap: () => PhoneLauncher.makeCall(order.customerPhone),
                        child: Row(
                          children: [
                            const Icon(Icons.phone,
                                size: 16, color: AppColors.primary),
                            const SizedBox(width: 4),
                            Text(order.customerPhone,
                                style:
                                    const TextStyle(color: AppColors.primary)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('📍 ${order.address.fullAddress}',
                          style: const TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Items
                _section('📦 Items (${order.itemCount})'),
                ...order.items.map((item) => Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: CachedNetworkImage(
                              imageUrl: item.image,
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                              errorWidget: (_, __, ___) => Container(
                                width: 48,
                                height: 48,
                                color: AppColors.surfaceVariant,
                                child: const Icon(Icons.eco, size: 20),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(item.name,
                                style: const TextStyle(fontSize: 13)),
                          ),
                          Text(
                            '${item.quantity} × ${_currencyFormat.format(item.price)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    )),
                const SizedBox(height: 8),

                // Payment
                Container(
                  padding: const EdgeInsets.all(14),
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
                      if (order.couponCode.isNotEmpty)
                        _row('Coupon', order.couponCode),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                if (order.orderNote.isNotEmpty) ...[
                  _section('📝 Customer Note'),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(order.orderNote),
                  ),
                  const SizedBox(height: 16),
                ],

                // ─── Update Status ─────────────────
                if (order.status != 'Delivered' &&
                    order.status != 'Cancelled') ...[
                  _section('🔄 Update Status'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _noteController,
                    decoration: const InputDecoration(
                      hintText: 'Internal note (optional)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _statusFlow.map((status) {
                      final isCurrent = order.status == status;
                      return ElevatedButton(
                        onPressed: isCurrent
                            ? null
                            : () async {
                                await ref
                                    .read(orderRepositoryProvider)
                                    .updateOrderStatus(
                                      widget.orderId,
                                      status,
                                      note: _noteController.text.trim(),
                                    );
                                _noteController.clear();
                                ref.invalidate(
                                    orderByIdProvider(widget.orderId));
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isCurrent
                              ? AppColors.textHint
                              : AppColors.secondary,
                          minimumSize: const Size(0, 40),
                        ),
                        child: Text(status, style: const TextStyle(fontSize: 12)),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Cancel Order?'),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(context, false),
                                child: const Text('No'),
                              ),
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(context, true),
                                child: const Text('Yes',
                                    style:
                                        TextStyle(color: AppColors.error)),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          await ref
                              .read(orderRepositoryProvider)
                              .updateOrderStatus(
                                  widget.orderId, 'Cancelled',
                                  note: 'Cancelled by admin');
                          ref.invalidate(
                              orderByIdProvider(widget.orderId));
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.error),
                      ),
                      child: const Text('Cancel Order',
                          style: TextStyle(color: AppColors.error)),
                    ),
                  ),
                ],
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13)),
          Text(value,
              style: TextStyle(
                fontWeight: bold ? FontWeight.bold : FontWeight.w600,
                color: bold ? AppColors.primary : null,
                fontSize: 13,
              )),
        ],
      ),
    );
  }
}
