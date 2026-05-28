import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/phone_launcher.dart';
import '../../../core/utils/cloudinary_service.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/providers/settings_provider.dart';
import '../../../shared/providers/admin_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final settingsAsync = ref.watch(appSettingsProvider);
    final isAdmin = ref.watch(isAdminProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: userAsync.when(
          data: (user) {
            if (user == null) {
              return const Center(child: Text('Not logged in'));
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // ─── User Header ────────────────────
                  const SizedBox(height: 16),
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    backgroundImage: user.photoUrl.isNotEmpty
                        ? NetworkImage(user.photoUrl)
                        : null,
                    child: user.photoUrl.isEmpty
                        ? Text(
                            user.name.isNotEmpty
                                ? user.name[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user.name,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  Text(
                    user.email,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 14),
                  ),
                  if (user.phone.isNotEmpty)
                    Text(
                      '+91 ${user.phone}',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 13),
                    ),
                  if (isAdmin)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        '👑 Admin',
                        style: TextStyle(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),

                  // ─── Menu Items ─────────────────────
                  _menuItem(
                    icon: Icons.edit_outlined,
                    title: AppStrings.editProfile,
                    onTap: () => context.push('/edit-profile'),
                  ),
                  _menuItem(
                    icon: Icons.location_on_outlined,
                    title: AppStrings.savedAddresses,
                    onTap: () => context.push('/addresses'),
                  ),
                  _menuItem(
                    icon: Icons.favorite_outlined,
                    title: AppStrings.wishlist,
                    onTap: () => context.push('/wishlist'),
                    color: AppColors.wishlistRed,
                  ),
                  _menuItem(
                    icon: Icons.rate_review_outlined,
                    title: AppStrings.myReviews,
                    onTap: () {},
                  ),
                  _menuItem(
                    icon: Icons.share_outlined,
                    title: AppStrings.referFriend,
                    onTap: () {
                      PhoneLauncher.shareText(
                        'Check out Sri Venkateswara Nursery - the best plants delivered to your doorstep! 🌿',
                      );
                    },
                  ),

                  // ─── Admin Quick Tools ───────────────
                  if (isAdmin) ...[
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 8),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '🔧 Admin Tools',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _menuItem(
                      icon: Icons.add_circle,
                      title: 'Add New Plant',
                      onTap: () => context.push('/admin/plant/add'),
                      color: AppColors.primary,
                    ),
                    _menuItem(
                      icon: Icons.eco,
                      title: 'Manage Plants',
                      onTap: () => context.push('/admin/plants'),
                      color: AppColors.primary,
                    ),
                    _menuItem(
                      icon: Icons.receipt_long,
                      title: 'Manage Orders',
                      onTap: () => context.push('/admin/orders'),
                      color: AppColors.secondary,
                    ),
                    _menuItem(
                      icon: Icons.people,
                      title: 'Manage Customers',
                      onTap: () => context.push('/admin/customers'),
                      color: AppColors.secondary,
                    ),
                    _menuItem(
                      icon: Icons.photo_library,
                      title: 'Manage Banners',
                      onTap: () => context.push('/admin/banners'),
                      color: AppColors.info,
                    ),
                    _menuItem(
                      icon: Icons.local_offer,
                      title: 'Manage Coupons',
                      onTap: () => context.push('/admin/coupons'),
                      color: AppColors.info,
                    ),
                  ],

                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          AppStrings.contactUs,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        if (isAdmin)
                          TextButton.icon(
                            onPressed: () => _showContactEditor(context, ref),
                            icon: const Icon(Icons.edit, size: 16),
                            label: const Text('Edit'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.secondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // ─── Contact Section ────────────────
                  settingsAsync.when(
                    data: (settings) => Column(
                      children: [
                        if (settings.phone.isNotEmpty)
                          _menuItem(
                            icon: Icons.phone,
                            title: '📞 Call: ${settings.phone}',
                            onTap: () =>
                                PhoneLauncher.makeCall(settings.phone),
                            color: AppColors.primary,
                          ),
                        if (settings.whatsapp.isNotEmpty)
                          _menuItem(
                            icon: Icons.chat,
                            title: '💬 WhatsApp: ${settings.whatsapp}',
                            onTap: () =>
                                PhoneLauncher.openWhatsApp(settings.whatsapp),
                            color: const Color(0xFF25D366),
                          ),
                        if (settings.upiId.isNotEmpty)
                          _menuItem(
                            icon: Icons.payment,
                            title: '💳 PhonePe UPI: ${settings.upiId}',
                            onTap: () {},
                            color: const Color(0xFF5F259F),
                          ),
                        if (settings.address.isNotEmpty)
                          _menuItem(
                            icon: Icons.map_outlined,
                            title: '📍 ${AppStrings.visitUs}',
                            subtitle: settings.address,
                            onTap: () {
                              if (settings.mapsLink.isNotEmpty) {
                                PhoneLauncher.openMaps(settings.mapsLink);
                              }
                            },
                          ),
                        if (settings.businessHours.isNotEmpty)
                          _menuItem(
                            icon: Icons.access_time,
                            title: '🕐 ${settings.businessHours}',
                            onTap: () {},
                          ),
                      ],
                    ),
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),

                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),

                  // ─── Logout ─────────────────────────
                  _menuItem(
                    icon: Icons.logout,
                    title: AppStrings.logout,
                    color: AppColors.error,
                    onTap: () => _showLogoutDialog(context, ref),
                  ),
                  _menuItem(
                    icon: Icons.delete_forever_outlined,
                    title: AppStrings.deleteAccount,
                    color: AppColors.error,
                    onTap: () => _showDeleteDialog(context, ref),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
        ),
      ),
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppColors.primary),
      title: Text(title),
      subtitle: subtitle != null
          ? Text(subtitle,
              style: const TextStyle(fontSize: 12, color: AppColors.textHint))
          : null,
      trailing:
          const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textHint),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }

  // ─── Admin Contact Editor ────────────────────
  void _showContactEditor(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.read(appSettingsProvider);
    final settings = settingsAsync.valueOrNull ?? const AppSettings();

    final nameController = TextEditingController(text: settings.nurseryName);
    final phoneController = TextEditingController(text: settings.phone);
    final whatsappController = TextEditingController(text: settings.whatsapp);
    final emailController = TextEditingController(text: settings.email);
    final upiController = TextEditingController(text: settings.upiId);
    final addressController = TextEditingController(text: settings.address);
    final hoursController = TextEditingController(text: settings.businessHours);
    final mapsController = TextEditingController(text: settings.mapsLink);
    final freeAboveController =
        TextEditingController(text: settings.deliveryFreeAbove.toString());
    final deliveryChargeController =
        TextEditingController(text: settings.deliveryCharge.toString());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        bool isSaving = false;
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          '✏️ Edit Contact & Business Info',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _editField(nameController, 'Nursery Name', Icons.store),
                    _editField(phoneController, 'Phone Number', Icons.phone,
                        keyboard: TextInputType.phone),
                    _editField(whatsappController, 'WhatsApp Number', Icons.chat,
                        keyboard: TextInputType.phone),
                    _editField(emailController, 'Email Address', Icons.email,
                        keyboard: TextInputType.emailAddress),
                    _editField(upiController, 'PhonePe UPI ID', Icons.payment,
                        hint: 'e.g. 9876543210@ybl'),
                    _editField(addressController, 'Address', Icons.location_on,
                        maxLines: 2),
                    _editField(hoursController, 'Business Hours', Icons.access_time),
                    _editField(mapsController, 'Google Maps Link', Icons.map),
                    Row(
                      children: [
                        Expanded(
                          child: _editField(freeAboveController,
                              'Free Delivery Above (₹)', Icons.local_shipping,
                              keyboard: TextInputType.number),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _editField(deliveryChargeController,
                              'Delivery Charge (₹)', Icons.delivery_dining,
                              keyboard: TextInputType.number),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: isSaving
                            ? null
                            : () async {
                                setState(() => isSaving = true);
                                try {
                                  final updated = AppSettings(
                                    nurseryName: nameController.text.trim(),
                                    phone: phoneController.text.trim(),
                                    whatsapp: whatsappController.text.trim(),
                                    email: emailController.text.trim(),
                                    upiId: upiController.text.trim(),
                                    address: addressController.text.trim(),
                                    businessHours: hoursController.text.trim(),
                                    mapsLink: mapsController.text.trim(),
                                    deliveryFreeAbove: double.tryParse(
                                            freeAboveController.text) ??
                                        500,
                                    deliveryCharge: double.tryParse(
                                            deliveryChargeController.text) ??
                                        50,
                                  );
                                  await updateAppSettings(updated);
                                  if (ctx.mounted) {
                                    Navigator.pop(ctx);
                                    ScaffoldMessenger.of(ctx).showSnackBar(
                                      const SnackBar(
                                        content: Text('Contact info updated!'),
                                        backgroundColor: AppColors.success,
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (ctx.mounted) {
                                    ScaffoldMessenger.of(ctx).showSnackBar(
                                      SnackBar(
                                        content: Text('Error: $e'),
                                        backgroundColor: AppColors.error,
                                      ),
                                    );
                                  }
                                } finally {
                                  if (ctx.mounted) {
                                    setState(() => isSaving = false);
                                  }
                                }
                              },
                        icon: isSaving
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.save),
                        label: Text(isSaving ? 'Saving...' : 'Save Changes'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _editField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType? keyboard,
    String? hint,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, size: 20),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Logout?'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogCtx);
              await ref.read(authRepositoryProvider).signOut();
              if (context.mounted) context.go('/login');
            },
            child: const Text('Logout',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete Account?'),
        content: const Text(
            'This action is permanent and cannot be undone. All your data will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogCtx);
              await ref.read(authRepositoryProvider).deleteAccount();
              if (context.mounted) context.go('/login');
            },
            child: const Text('Delete',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
