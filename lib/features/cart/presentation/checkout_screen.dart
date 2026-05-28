import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/upi_launcher.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/providers/cart_provider.dart';
import '../../../shared/providers/settings_provider.dart';
import '../../../shared/providers/order_providers.dart';
import '../../orders/domain/order_model.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _houseController = TextEditingController();
  final _areaController = TextEditingController();
  final _cityController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _couponController = TextEditingController();
  final _noteController = TextEditingController();
  String _paymentMethod = 'UPI';
  bool _isLoading = false;
  double _discount = 0;
  String? _appliedCoupon;

  static final _currencyFormat =
      NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  @override
  void dispose() {
    _houseController.dispose();
    _areaController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    _couponController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartItems = ref.watch(cartProvider);
    final cartTotal = ref.watch(cartTotalProvider);
    final settingsAsync = ref.watch(appSettingsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Checkout')),
      body: settingsAsync.when(
        data: (settings) {
          final deliveryCharge =
              cartTotal >= settings.deliveryFreeAbove ? 0.0 : settings.deliveryCharge;
          final total = cartTotal + deliveryCharge - _discount;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── Delivery Address ───────────────
                _sectionTitle('📍 ${AppStrings.deliveryAddress}'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _houseController,
                  decoration: const InputDecoration(
                    labelText: 'House / Flat No.',
                    prefixIcon: Icon(Icons.home_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _areaController,
                  decoration: const InputDecoration(
                    labelText: 'Area / Street',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _cityController,
                        decoration: const InputDecoration(
                          labelText: 'City',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _pincodeController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Pincode',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ─── Order Notes ────────────────────
                _sectionTitle('📝 ${AppStrings.orderNotes}'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _noteController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'Any special instructions...',
                  ),
                ),
                const SizedBox(height: 24),

                // ─── Coupon ─────────────────────────
                _sectionTitle('🏷️ ${AppStrings.applyCoupon}'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _couponController,
                        decoration: const InputDecoration(
                          hintText: 'Enter coupon code',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _applyCoupon,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 52),
                      ),
                      child: const Text('Apply'),
                    ),
                  ],
                ),
                if (_appliedCoupon != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle,
                            color: AppColors.success, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          'Coupon "$_appliedCoupon" applied! Save ${_currencyFormat.format(_discount)}',
                          style: const TextStyle(
                              color: AppColors.success, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 24),

                // ─── Payment Method ─────────────────
                _sectionTitle('💳 Payment Method'),
                const SizedBox(height: 8),
                _paymentOption(
                  'UPI',
                  AppStrings.payViaUpi,
                  Icons.account_balance,
                  'Pay using PhonePe, GPay, or any UPI app',
                ),
                const SizedBox(height: 8),
                _paymentOption(
                  'COD',
                  AppStrings.cashOnDelivery,
                  Icons.money,
                  'Pay when your order arrives',
                ),
                const SizedBox(height: 24),

                // ─── Order Summary ──────────────────
                _sectionTitle('📦 Order Summary'),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      _summaryRow(
                          '${AppStrings.subtotal} (${cartItems.length} items)',
                          cartTotal),
                      _summaryRow(
                        AppStrings.deliveryCharge,
                        deliveryCharge,
                        extra: deliveryCharge == 0 ? 'FREE' : null,
                      ),
                      if (_discount > 0)
                        _summaryRow(AppStrings.discount, -_discount),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(AppStrings.total,
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 18)),
                          Text(
                            _currencyFormat.format(total),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ─── Place Order Button ─────────────
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : () => _placeOrder(settings, total, deliveryCharge),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : Text(_paymentMethod == 'UPI'
                            ? 'Pay ${_currencyFormat.format(total)}'
                            : 'Place Order (COD)'),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
    );
  }

  Widget _paymentOption(
      String value, String title, IconData icon, String subtitle) {
    final isSelected = _paymentMethod == value;
    return GestureDetector(
      onTap: () => setState(() => _paymentMethod = value),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.divider,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon,
                color: isSelected ? AppColors.primary : AppColors.textHint),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            ),
            Radio<String>(
              value: value,
              groupValue: _paymentMethod,
              onChanged: (v) => setState(() => _paymentMethod = v!),
              activeColor: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, double amount, {String? extra}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 14)),
          Text(
            extra ?? _currencyFormat.format(amount),
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: amount < 0 ? AppColors.success : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _applyCoupon() async {
    final code = _couponController.text.trim();
    if (code.isEmpty) return;
    try {
      final coupon =
          await ref.read(orderRepositoryProvider).getCoupon(code);
      if (coupon == null || !coupon.isValid) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Invalid or expired coupon'),
              backgroundColor: AppColors.error),
        );
        return;
      }
      final cartTotal = ref.read(cartTotalProvider);
      final discountAmount = coupon.calculateDiscount(cartTotal);
      setState(() {
        _discount = discountAmount;
        _appliedCoupon = code;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
      );
    }
  }

  Future<void> _placeOrder(
      AppSettings settings, double total, double deliveryCharge) async {
    if (_houseController.text.isEmpty ||
        _cityController.text.isEmpty ||
        _pincodeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please fill in the delivery address'),
            backgroundColor: AppColors.error),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userModel = await ref.read(currentUserProvider.future);
      final cartItems = ref.read(cartProvider);
      final orderId = const Uuid().v4().substring(0, 8).toUpperCase();

      if (_paymentMethod == 'UPI') {
        final launched = await UpiLauncher.launchPayment(
          upiId: settings.upiId,
          payeeName: settings.nurseryName,
          amount: total,
          orderId: orderId,
        );

        if (!mounted) return;

        if (launched) {
          final confirmed = await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (_) => AlertDialog(
              title: const Text('Payment Confirmation'),
              content:
                  const Text('Did your payment go through successfully?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('No - Retry'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Yes - Confirm'),
                ),
              ],
            ),
          );

          if (confirmed != true) {
            setState(() => _isLoading = false);
            return;
          }
        }
      }

      // Create order
      final order = OrderModel(
        id: '',
        userId: userModel?.uid ?? '',
        customerName: userModel?.name ?? '',
        customerPhone: userModel?.phone ?? '',
        items: cartItems
            .map((c) => OrderItem(
                  plantId: c.plantId,
                  name: c.name,
                  image: c.image,
                  price: c.price,
                  quantity: c.quantity,
                ))
            .toList(),
        address: OrderAddress(
          house: _houseController.text.trim(),
          area: _areaController.text.trim(),
          city: _cityController.text.trim(),
          pincode: _pincodeController.text.trim(),
        ),
        subtotal: ref.read(cartTotalProvider),
        deliveryCharge: deliveryCharge,
        discount: _discount,
        total: total,
        paymentMethod: _paymentMethod == 'UPI' ? 'UPI' : 'COD',
        status: _paymentMethod == 'UPI'
            ? 'Payment Pending Verification'
            : 'COD - Pending',
        statusHistory: [
          StatusHistoryEntry(
            status: _paymentMethod == 'UPI'
                ? 'Payment Pending Verification'
                : 'COD - Pending',
            timestamp: DateTime.now(),
          ),
        ],
        couponCode: _appliedCoupon ?? '',
        orderNote: _noteController.text.trim(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await ref.read(orderRepositoryProvider).createOrder(order);

      // Increment coupon usage
      if (_appliedCoupon != null) {
        await ref
            .read(orderRepositoryProvider)
            .incrementCouponUsage(_appliedCoupon!);
      }

      // Clear cart
      await ref.read(cartProvider.notifier).clearCart();

      if (!mounted) return;

      // Show success
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.success, size: 28),
              SizedBox(width: 8),
              Text(AppStrings.orderPlaced),
            ],
          ),
          content: Text(
              'Your order #$orderId has been placed successfully!\n\nWe\'ll notify you when it\'s confirmed.'),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                context.go('/orders');
              },
              child: const Text('View Orders'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
