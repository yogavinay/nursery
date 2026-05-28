import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/providers/settings_provider.dart';

class AdminSettingsScreen extends ConsumerStatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  ConsumerState<AdminSettingsScreen> createState() =>
      _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends ConsumerState<AdminSettingsScreen> {
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _upiController = TextEditingController();
  final _freeAboveController = TextEditingController();
  final _deliveryChargeController = TextEditingController();
  final _hoursController = TextEditingController();
  final _mapsController = TextEditingController();
  bool _isLoading = false;
  bool _loaded = false;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    _upiController.dispose();
    _freeAboveController.dispose();
    _deliveryChargeController.dispose();
    _hoursController.dispose();
    _mapsController.dispose();
    super.dispose();
  }

  void _loadSettings(AppSettings settings) {
    if (_loaded) return;
    _nameController.text = settings.nurseryName;
    _addressController.text = settings.address;
    _phoneController.text = settings.phone;
    _whatsappController.text = settings.whatsapp;
    _upiController.text = settings.upiId;
    _freeAboveController.text = settings.deliveryFreeAbove.toString();
    _deliveryChargeController.text = settings.deliveryCharge.toString();
    _hoursController.text = settings.businessHours;
    _mapsController.text = settings.mapsLink;
    _loaded = true;
  }

  Future<void> _save() async {
    setState(() => _isLoading = true);
    try {
      final settings = AppSettings(
        nurseryName: _nameController.text.trim(),
        address: _addressController.text.trim(),
        phone: _phoneController.text.trim(),
        whatsapp: _whatsappController.text.trim(),
        upiId: _upiController.text.trim(),
        deliveryFreeAbove:
            double.tryParse(_freeAboveController.text) ?? 500,
        deliveryCharge:
            double.tryParse(_deliveryChargeController.text) ?? 50,
        businessHours: _hoursController.text.trim(),
        mapsLink: _mapsController.text.trim(),
      );
      await updateAppSettings(settings);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Settings saved!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(appSettingsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppColors.secondary,
      ),
      body: settingsAsync.when(
        data: (settings) {
          _loadSettings(settings);
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle('🏪 Nursery Info'),
                _field(_nameController, 'Nursery Name'),
                _field(_addressController, 'Address', maxLines: 2),
                _field(_phoneController, 'Phone Number',
                    keyboard: TextInputType.phone),
                _field(_whatsappController, 'WhatsApp Number',
                    keyboard: TextInputType.phone),
                _field(_hoursController, 'Business Hours'),
                _field(_mapsController, 'Google Maps Link'),
                const SizedBox(height: 20),

                _sectionTitle('💳 Payment'),
                _field(_upiController, 'Owner UPI ID (PhonePe)',
                    hint: 'e.g. 9876543210@ybl'),
                const SizedBox(height: 20),

                _sectionTitle('🚚 Delivery'),
                Row(
                  children: [
                    Expanded(
                      child: _field(
                          _freeAboveController, 'Free Delivery Above (₹)',
                          keyboard: TextInputType.number),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _field(
                          _deliveryChargeController, 'Delivery Charge (₹)',
                          keyboard: TextInputType.number),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Quick links
                _sectionTitle('🔧 Tools'),
                _toolItem(
                  Icons.local_offer,
                  'Manage Coupons',
                  () => context.push('/admin/coupons'),
                ),
                _toolItem(
                  Icons.photo_library,
                  'Manage Banners',
                  () => context.push('/admin/banners'),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _save,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.secondary),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Save Settings'),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    'App v1.0.0',
                    style: TextStyle(
                        color: AppColors.textHint, fontSize: 12),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 4),
      child: Text(title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
    );
  }

  Widget _field(TextEditingController controller, String label,
      {TextInputType? keyboard, String? hint, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
        ),
      ),
    );
  }

  Widget _toolItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppColors.secondary),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios,
          size: 16, color: AppColors.textHint),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }
}
