import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_colors.dart';

class _SavedAddress {
  final String id;
  final String house;
  final String area;
  final String city;
  final String pincode;
  final bool isDefault;

  _SavedAddress({
    required this.id,
    required this.house,
    required this.area,
    required this.city,
    required this.pincode,
    this.isDefault = false,
  });

  String get full => '$house, $area, $city - $pincode';

  Map<String, dynamic> toJson() => {
        'id': id,
        'house': house,
        'area': area,
        'city': city,
        'pincode': pincode,
        'isDefault': isDefault,
      };

  factory _SavedAddress.fromJson(Map<String, dynamic> json) => _SavedAddress(
        id: json['id'],
        house: json['house'],
        area: json['area'],
        city: json['city'],
        pincode: json['pincode'],
        isDefault: json['isDefault'] ?? false,
      );
}

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  List<_SavedAddress> _addresses = [];

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString('saved_addresses');
    if (json != null) {
      final list = jsonDecode(json) as List;
      setState(() {
        _addresses = list.map((e) => _SavedAddress.fromJson(e)).toList();
      });
    }
  }

  Future<void> _saveAddresses() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'saved_addresses', jsonEncode(_addresses.map((e) => e.toJson()).toList()));
  }

  void _addAddress() {
    final house = TextEditingController();
    final area = TextEditingController();
    final city = TextEditingController();
    final pincode = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Address'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: house,
                  decoration: const InputDecoration(labelText: 'House / Flat')),
              TextField(
                  controller: area,
                  decoration: const InputDecoration(labelText: 'Area / Street')),
              TextField(
                  controller: city,
                  decoration: const InputDecoration(labelText: 'City')),
              TextField(
                  controller: pincode,
                  decoration: const InputDecoration(labelText: 'Pincode'),
                  keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _addresses.add(_SavedAddress(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  house: house.text,
                  area: area.text,
                  city: city.text,
                  pincode: pincode.text,
                ));
              });
              _saveAddresses();
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Saved Addresses')),
      body: _addresses.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_off, size: 64, color: AppColors.textHint),
                  SizedBox(height: 16),
                  Text('No saved addresses',
                      style: TextStyle(color: AppColors.textSecondary)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _addresses.length,
              itemBuilder: (_, index) {
                final addr = _addresses[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: addr.isDefault
                        ? Border.all(color: AppColors.primary, width: 2)
                        : null,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on,
                          color: AppColors.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(addr.full,
                            style: const TextStyle(height: 1.4)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: AppColors.error),
                        onPressed: () {
                          setState(() => _addresses.removeAt(index));
                          _saveAddresses();
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addAddress,
        child: const Icon(Icons.add),
      ),
    );
  }
}
