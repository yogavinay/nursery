import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/providers/order_providers.dart';
import '../../../features/orders/domain/coupon_model.dart';

class CouponManagerScreen extends ConsumerStatefulWidget {
  const CouponManagerScreen({super.key});

  @override
  ConsumerState<CouponManagerScreen> createState() =>
      _CouponManagerScreenState();
}

class _CouponManagerScreenState extends ConsumerState<CouponManagerScreen> {
  void _showCouponDialog({CouponModel? existing}) {
    final codeController =
        TextEditingController(text: existing?.code ?? '');
    final valueController = TextEditingController(
        text: existing?.discountValue.toString() ?? '');
    final minOrderController = TextEditingController(
        text: existing?.minOrderValue.toString() ?? '0');
    final maxUsesController =
        TextEditingController(text: existing?.maxUses.toString() ?? '0');
    String discountType = existing?.discountType ?? 'percent';
    DateTime expiresAt =
        existing?.expiresAt ?? DateTime.now().add(const Duration(days: 30));

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(existing != null ? 'Edit Coupon' : 'Create Coupon'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: codeController,
                  decoration: const InputDecoration(labelText: 'Coupon Code'),
                  textCapitalization: TextCapitalization.characters,
                  enabled: existing == null,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: discountType,
                  decoration:
                      const InputDecoration(labelText: 'Discount Type'),
                  items: const [
                    DropdownMenuItem(
                        value: 'percent', child: Text('Percentage')),
                    DropdownMenuItem(
                        value: 'flat', child: Text('Flat Amount')),
                  ],
                  onChanged: (v) =>
                      setDialogState(() => discountType = v!),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: valueController,
                  decoration: InputDecoration(
                    labelText: discountType == 'percent'
                        ? 'Discount (%)'
                        : 'Discount Amount (₹)',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: minOrderController,
                  decoration: const InputDecoration(
                      labelText: 'Min Order Value (₹)'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: maxUsesController,
                  decoration: const InputDecoration(
                      labelText: 'Max Uses (0 = unlimited)'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Expires'),
                  subtitle:
                      Text(DateFormat('dd MMM yyyy').format(expiresAt)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: expiresAt,
                      firstDate: DateTime.now(),
                      lastDate:
                          DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setDialogState(() => expiresAt = date);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final code = codeController.text.trim().toUpperCase();
                if (code.isEmpty) return;

                final coupon = CouponModel(
                  code: code,
                  discountType: discountType,
                  discountValue:
                      double.tryParse(valueController.text) ?? 0,
                  minOrderValue:
                      double.tryParse(minOrderController.text) ?? 0,
                  maxUses:
                      int.tryParse(maxUsesController.text) ?? 0,
                  usedCount: existing?.usedCount ?? 0,
                  expiresAt: expiresAt,
                );

                final navigator = Navigator.of(context);

                if (existing != null) {
                  await ref
                      .read(orderRepositoryProvider)
                      .updateCoupon(coupon);
                } else {
                  await ref
                      .read(orderRepositoryProvider)
                      .createCoupon(coupon);
                }
                ref.invalidate(allCouponsProvider);
                navigator.pop();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final couponsAsync = ref.watch(allCouponsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Coupon Manager'),
        backgroundColor: AppColors.secondary,
      ),
      body: couponsAsync.when(
        data: (coupons) {
          if (coupons.isEmpty) {
            return const Center(child: Text('No coupons created'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: coupons.length,
            itemBuilder: (_, index) {
              final coupon = coupons[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: !coupon.isValid
                      ? Border.all(color: AppColors.error.withOpacity(0.3))
                      : null,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        coupon.code,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            coupon.discountType == 'percent'
                                ? '${coupon.discountValue.toInt()}% off'
                                : '₹${coupon.discountValue.toInt()} off',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600),
                          ),
                          Text(
                            'Used ${coupon.usedCount}/${coupon.maxUses > 0 ? coupon.maxUses : '∞'} • Expires ${DateFormat('dd MMM').format(coupon.expiresAt)}',
                            style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit, size: 20),
                      onPressed: () =>
                          _showCouponDialog(existing: coupon),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete,
                          size: 20, color: AppColors.error),
                      onPressed: () async {
                        await ref
                            .read(orderRepositoryProvider)
                            .deleteCoupon(coupon.code);
                        ref.invalidate(allCouponsProvider);
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCouponDialog(),
        backgroundColor: AppColors.secondary,
        child: const Icon(Icons.add),
      ),
    );
  }
}
