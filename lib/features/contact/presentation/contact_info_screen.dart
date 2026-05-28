import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/phone_launcher.dart';
import '../../../shared/providers/settings_provider.dart';
import '../../../shared/providers/admin_provider.dart';

class ContactInfoScreen extends ConsumerStatefulWidget {
  const ContactInfoScreen({super.key});

  @override
  ConsumerState<ContactInfoScreen> createState() => _ContactInfoScreenState();
}

class _ContactInfoScreenState extends ConsumerState<ContactInfoScreen> {
  bool _isEditing = false;
  bool _isSaving = false;

  // Controllers for editing
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _whatsappController;
  late TextEditingController _emailController;
  late TextEditingController _upiController;
  late TextEditingController _addressController;
  late TextEditingController _hoursController;
  late TextEditingController _mapsController;
  late TextEditingController _freeAboveController;
  late TextEditingController _deliveryChargeController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _whatsappController = TextEditingController();
    _emailController = TextEditingController();
    _upiController = TextEditingController();
    _addressController = TextEditingController();
    _hoursController = TextEditingController();
    _mapsController = TextEditingController();
    _freeAboveController = TextEditingController();
    _deliveryChargeController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    _emailController.dispose();
    _upiController.dispose();
    _addressController.dispose();
    _hoursController.dispose();
    _mapsController.dispose();
    _freeAboveController.dispose();
    _deliveryChargeController.dispose();
    super.dispose();
  }

  void _loadSettings(AppSettings settings) {
    _nameController.text = settings.nurseryName;
    _phoneController.text = settings.phone;
    _whatsappController.text = settings.whatsapp;
    _emailController.text = settings.email;
    _upiController.text = settings.upiId;
    _addressController.text = settings.address;
    _hoursController.text = settings.businessHours;
    _mapsController.text = settings.mapsLink;
    _freeAboveController.text = settings.deliveryFreeAbove.toString();
    _deliveryChargeController.text = settings.deliveryCharge.toString();
  }

  Future<void> _saveSettings() async {
    setState(() => _isSaving = true);
    try {
      final updated = AppSettings(
        nurseryName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        whatsapp: _whatsappController.text.trim(),
        email: _emailController.text.trim(),
        upiId: _upiController.text.trim(),
        address: _addressController.text.trim(),
        businessHours: _hoursController.text.trim(),
        mapsLink: _mapsController.text.trim(),
        deliveryFreeAbove:
            double.tryParse(_freeAboveController.text) ?? 500,
        deliveryCharge:
            double.tryParse(_deliveryChargeController.text) ?? 50,
      );
      await updateAppSettings(updated);
      if (mounted) {
        setState(() => _isEditing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Contact info saved successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(appSettingsProvider);
    final isAdmin = ref.watch(isAdminProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Contact Us'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (isAdmin && !_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'Edit Contact Info',
              onPressed: () {
                final settings =
                    settingsAsync.valueOrNull ?? const AppSettings();
                _loadSettings(settings);
                setState(() => _isEditing = true);
              },
            ),
          if (isAdmin && _isEditing)
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Cancel',
              onPressed: () => setState(() => _isEditing = false),
            ),
        ],
      ),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (settings) {
          if (_isEditing && isAdmin) {
            return _buildEditMode(settings);
          }
          return _buildViewMode(settings);
        },
      ),
    );
  }

  // ─── Customer / Read-Only View ─────────────────────────
  Widget _buildViewMode(AppSettings settings) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // ─── Header banner ──────────────────────
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(32),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(Icons.eco, size: 45,
                          color: Color(0x26336B45)),
                      Text(
                        'SVN',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primary,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  settings.nurseryName,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (settings.businessHours.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.access_time,
                            size: 16, color: Colors.white70),
                        const SizedBox(width: 6),
                        Text(
                          settings.businessHours,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ─── Contact Cards ──────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                if (settings.phone.isNotEmpty)
                  _contactCard(
                    icon: Icons.phone,
                    iconColor: AppColors.primary,
                    title: 'Call Us',
                    subtitle: '+91 ${settings.phone}',
                    actionLabel: 'Call Now',
                    actionIcon: Icons.phone_in_talk,
                    onTap: () => PhoneLauncher.makeCall(settings.phone),
                  ),
                if (settings.whatsapp.isNotEmpty)
                  _contactCard(
                    icon: Icons.chat_bubble,
                    iconColor: const Color(0xFF25D366),
                    title: 'WhatsApp',
                    subtitle: '+91 ${settings.whatsapp}',
                    actionLabel: 'Message',
                    actionIcon: Icons.send,
                    onTap: () =>
                        PhoneLauncher.openWhatsApp(settings.whatsapp),
                  ),
                if (settings.email.isNotEmpty)
                  _contactCard(
                    icon: Icons.email,
                    iconColor: AppColors.info,
                    title: 'Email',
                    subtitle: settings.email,
                    actionLabel: 'Copy',
                    actionIcon: Icons.copy,
                    onTap: () {
                      Clipboard.setData(
                          ClipboardData(text: settings.email));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Email copied to clipboard'),
                          backgroundColor: AppColors.success,
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                  ),
                if (settings.upiId.isNotEmpty)
                  _contactCard(
                    icon: Icons.payment,
                    iconColor: const Color(0xFF5F259F),
                    title: 'PhonePe / UPI Payment',
                    subtitle: settings.upiId,
                    actionLabel: 'Copy UPI',
                    actionIcon: Icons.copy,
                    onTap: () {
                      Clipboard.setData(
                          ClipboardData(text: settings.upiId));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('UPI ID copied to clipboard'),
                          backgroundColor: AppColors.success,
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                  ),
                if (settings.address.isNotEmpty)
                  _contactCard(
                    icon: Icons.location_on,
                    iconColor: AppColors.error,
                    title: 'Visit Us',
                    subtitle: settings.address,
                    actionLabel: settings.mapsLink.isNotEmpty
                        ? 'Directions'
                        : 'Copy',
                    actionIcon: settings.mapsLink.isNotEmpty
                        ? Icons.directions
                        : Icons.copy,
                    onTap: () {
                      if (settings.mapsLink.isNotEmpty) {
                        PhoneLauncher.openMaps(settings.mapsLink);
                      } else {
                        Clipboard.setData(
                            ClipboardData(text: settings.address));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content:
                                Text('Address copied to clipboard'),
                            backgroundColor: AppColors.success,
                            duration: Duration(seconds: 1),
                          ),
                        );
                      }
                    },
                  ),

                // ─── Delivery Info ────────────────
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.primary.withOpacity(0.15),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.local_shipping,
                              color: AppColors.primary, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Delivery Info',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.check_circle,
                              color: AppColors.success, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            'Free delivery on orders above ₹${settings.deliveryFreeAbove.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.delivery_dining,
                              color: AppColors.warning, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            'Delivery charge: ₹${settings.deliveryCharge.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _contactCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String actionLabel,
    required IconData actionIcon,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: iconColor, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(actionIcon,
                          size: 14, color: iconColor),
                      const SizedBox(width: 4),
                      Text(
                        actionLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: iconColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Admin Edit Mode ───────────────────────────────────
  Widget _buildEditMode(AppSettings settings) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '✏️ Edit Contact & Business Info',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'These details are visible to all customers.',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          _editField(_nameController, 'Nursery Name', Icons.store),
          _editField(_phoneController, 'Phone Number', Icons.phone,
              keyboard: TextInputType.phone),
          _editField(
              _whatsappController, 'WhatsApp Number', Icons.chat,
              keyboard: TextInputType.phone),
          _editField(_emailController, 'Email Address', Icons.email,
              keyboard: TextInputType.emailAddress),
          _editField(_upiController, 'PhonePe UPI ID', Icons.payment,
              hint: 'e.g. 9876543210@ybl'),
          _editField(
              _addressController, 'Nursery Address', Icons.location_on,
              maxLines: 2),
          _editField(
              _hoursController, 'Business Hours', Icons.access_time),
          _editField(
              _mapsController, 'Google Maps Link', Icons.map),
          const SizedBox(height: 8),
          const Text(
            'Delivery Settings',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _editField(_freeAboveController,
                    'Free Delivery Above (₹)', Icons.local_shipping,
                    keyboard: TextInputType.number),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _editField(_deliveryChargeController,
                    'Delivery Charge (₹)', Icons.delivery_dining,
                    keyboard: TextInputType.number),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : _saveSettings,
              icon: _isSaving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.save),
              label: Text(_isSaving ? 'Saving...' : 'Save Changes'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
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
      padding: const EdgeInsets.only(bottom: 14),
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
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}
