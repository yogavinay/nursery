import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/cloudinary_service.dart';
import '../../../shared/providers/plant_providers.dart';
import '../../../features/plants/domain/plant_model.dart';

class AdminPlantFormScreen extends ConsumerStatefulWidget {
  final String? plantId;
  const AdminPlantFormScreen({super.key, this.plantId});

  @override
  ConsumerState<AdminPlantFormScreen> createState() =>
      _AdminPlantFormScreenState();
}

class _AdminPlantFormScreenState extends ConsumerState<AdminPlantFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _sciNameController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _discountController = TextEditingController();
  final _stockController = TextEditingController();
  final _tagController = TextEditingController();

  String _categoryId = '';
  String _size = 'Medium';
  String _careLevel = 'Easy';
  String _sunlight = 'Partial Shade';
  String _watering = 'Weekly';
  bool _petFriendly = false;
  bool _airPurifier = false;
  List<String> _tags = [];
  List<String> _imageUrls = [];
  List<XFile> _newImages = [];
  bool _isLoading = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    if (widget.plantId != null) {
      _isEditing = true;
      _loadPlant();
    }
  }

  Future<void> _loadPlant() async {
    final plant = await ref
        .read(plantRepositoryProvider)
        .getPlantById(widget.plantId!);
    if (plant != null && mounted) {
      setState(() {
        _nameController.text = plant.name;
        _sciNameController.text = plant.scientificName;
        _descController.text = plant.description;
        _priceController.text = plant.price.toString();
        _discountController.text =
            plant.discountPrice > 0 ? plant.discountPrice.toString() : '';
        _stockController.text = plant.stock.toString();
        _categoryId = plant.categoryId;
        _size = plant.size;
        _careLevel = plant.careLevel;
        _sunlight = plant.sunlight;
        _watering = plant.watering;
        _petFriendly = plant.petFriendly;
        _airPurifier = plant.airPurifier;
        _tags = List.from(plant.tags);
        _imageUrls = List.from(plant.images);
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _sciNameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _discountController.dispose();
    _stockController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final images = await picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _newImages.addAll(images);
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoryId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Upload new images
      if (_newImages.isNotEmpty) {
        final urls = await CloudinaryService.uploadImages(_newImages);
        _imageUrls.addAll(urls);
      }

      final plant = PlantModel(
        id: widget.plantId ?? '',
        name: _nameController.text.trim(),
        scientificName: _sciNameController.text.trim(),
        categoryId: _categoryId,
        description: _descController.text.trim(),
        price: double.tryParse(_priceController.text) ?? 0,
        discountPrice: double.tryParse(_discountController.text) ?? 0,
        images: _imageUrls,
        stock: int.tryParse(_stockController.text) ?? 0,
        size: _size,
        careLevel: _careLevel,
        sunlight: _sunlight,
        watering: _watering,
        petFriendly: _petFriendly,
        airPurifier: _airPurifier,
        tags: _tags,
        createdAt: DateTime.now(),
      );

      if (_isEditing) {
        await ref.read(plantRepositoryProvider).updatePlant(plant);
      } else {
        await ref.read(plantRepositoryProvider).addPlant(plant);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('Plant ${_isEditing ? 'updated' : 'added'} successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
        context.pop();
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
    final categoriesAsync = ref.watch(allCategoriesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Plant' : 'Add Plant'),
        backgroundColor: AppColors.secondary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Images ──────────────────────────
              const Text('Images',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              const SizedBox(height: 8),
              SizedBox(
                height: 100,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    ..._imageUrls.map((url) => Container(
                          width: 100,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            image: DecorationImage(
                                image: NetworkImage(url), fit: BoxFit.cover),
                          ),
                          child: Align(
                            alignment: Alignment.topRight,
                            child: GestureDetector(
                              onTap: () => setState(() => _imageUrls.remove(url)),
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: const BoxDecoration(
                                  color: AppColors.error,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close,
                                    size: 14, color: Colors.white),
                              ),
                            ),
                          ),
                        )),
                    ..._newImages.map((file) => Container(
                          width: 100,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            image: DecorationImage(
                                image: kIsWeb
                                    ? NetworkImage(file.path) as ImageProvider
                                    : FileImage(File(file.path)),
                                fit: BoxFit.cover),
                          ),
                        )),
                    GestureDetector(
                      onTap: _pickImages,
                      child: Container(
                        width: 100,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: AppColors.divider, style: BorderStyle.solid),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate,
                                color: AppColors.textHint),
                            Text('Add',
                                style: TextStyle(
                                    fontSize: 12, color: AppColors.textHint)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ─── Name & Scientific Name ──────────
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Plant Name *'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _sciNameController,
                decoration:
                    const InputDecoration(labelText: 'Scientific Name'),
              ),
              const SizedBox(height: 12),

              // ─── Category ────────────────────────
              categoriesAsync.when(
                data: (categories) => DropdownButtonFormField<String>(
                  value: _categoryId.isNotEmpty ? _categoryId : null,
                  decoration: const InputDecoration(labelText: 'Category *'),
                  items: categories
                      .map((c) => DropdownMenuItem(
                          value: c.id, child: Text(c.name)))
                      .toList(),
                  onChanged: (v) => setState(() => _categoryId = v ?? ''),
                ),
                loading: () => const CircularProgressIndicator(),
                error: (_, __) => const Text('Failed to load categories'),
              ),
              const SizedBox(height: 12),

              // ─── Description ─────────────────────
              TextFormField(
                controller: _descController,
                maxLines: 4,
                decoration:
                    const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 12),

              // ─── Price & Discount ────────────────
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Price (₹) *'),
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _discountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Discount Price (₹)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ─── Stock ───────────────────────────
              TextFormField(
                controller: _stockController,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Stock Quantity *'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              // ─── Dropdowns ───────────────────────
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _size,
                      decoration: const InputDecoration(labelText: 'Size'),
                      items: ['Small', 'Medium', 'Large', 'XL']
                          .map((s) =>
                              DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (v) => setState(() => _size = v!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _careLevel,
                      decoration:
                          const InputDecoration(labelText: 'Care Level'),
                      items: ['Easy', 'Moderate', 'Expert']
                          .map((s) =>
                              DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (v) => setState(() => _careLevel = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _sunlight,
                      decoration:
                          const InputDecoration(labelText: 'Sunlight'),
                      items: ['Full Sun', 'Partial Shade', 'Indoor']
                          .map((s) =>
                              DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (v) => setState(() => _sunlight = v!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _watering,
                      decoration:
                          const InputDecoration(labelText: 'Watering'),
                      items: ['Daily', 'Weekly', 'Monthly']
                          .map((s) =>
                              DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (v) => setState(() => _watering = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ─── Toggles ─────────────────────────
              SwitchListTile(
                title: const Text('Pet Friendly'),
                value: _petFriendly,
                onChanged: (v) => setState(() => _petFriendly = v),
                activeColor: AppColors.primary,
              ),
              SwitchListTile(
                title: const Text('Air Purifier'),
                value: _airPurifier,
                onChanged: (v) => setState(() => _airPurifier = v),
                activeColor: AppColors.primary,
              ),
              const SizedBox(height: 12),

              // ─── Tags ────────────────────────────
              const Text('Tags',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ..._tags.map((tag) => Chip(
                        label: Text(tag),
                        onDeleted: () =>
                            setState(() => _tags.remove(tag)),
                      )),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _tagController,
                      decoration:
                          const InputDecoration(hintText: 'Add tag...'),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle,
                        color: AppColors.primary),
                    onPressed: () {
                      final tag = _tagController.text.trim();
                      if (tag.isNotEmpty && !_tags.contains(tag)) {
                        setState(() => _tags.add(tag));
                        _tagController.clear();
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // ─── Save Button ─────────────────────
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
                      : Text(_isEditing ? 'Update Plant' : 'Add Plant'),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
