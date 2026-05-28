import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/providers/plant_providers.dart';

class FilterSheet extends ConsumerWidget {
  final String? selectedCategory;
  final String? selectedSize;
  final String? selectedCareLevel;
  final void Function(String? category, String? size, String? careLevel) onApply;

  const FilterSheet({
    super.key,
    this.selectedCategory,
    this.selectedSize,
    this.selectedCareLevel,
    required this.onApply,
  });

  static const _sizes = ['Small', 'Medium', 'Large', 'XL'];
  static const _careLevels = ['Easy', 'Moderate', 'Expert'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    String? category = selectedCategory;
    String? size = selectedSize;
    String? careLevel = selectedCareLevel;
    final categoriesAsync = ref.watch(categoriesProvider);

    return StatefulBuilder(
      builder: (context, setState) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Filter', style: Theme.of(context).textTheme.headlineSmall),
                  TextButton(
                    onPressed: () {
                      category = null;
                      size = null;
                      careLevel = null;
                      onApply(null, null, null);
                      Navigator.pop(context);
                    },
                    child: const Text('Clear All'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Category
              const Text('Category',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              const SizedBox(height: 8),
              categoriesAsync.when(
                data: (categories) => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: categories.map((cat) {
                    final isSelected = category == cat.id;
                    return FilterChip(
                      label: Text(cat.name),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() => category = selected ? cat.id : null);
                      },
                      selectedColor: AppColors.primary,
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                          color: isSelected ? Colors.white : AppColors.textPrimary),
                    );
                  }).toList(),
                ),
                loading: () => const CircularProgressIndicator(),
                error: (_, __) => const Text('Failed to load categories'),
              ),
              const SizedBox(height: 20),

              // Size
              const Text('Size',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _sizes.map((s) {
                  final isSelected = size == s;
                  return FilterChip(
                    label: Text(s),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() => size = selected ? s : null);
                    },
                    selectedColor: AppColors.primary,
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppColors.textPrimary),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Care Level
              const Text('Care Level',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _careLevels.map((l) {
                  final isSelected = careLevel == l;
                  return FilterChip(
                    label: Text(l),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() => careLevel = selected ? l : null);
                    },
                    selectedColor: AppColors.primary,
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppColors.textPrimary),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    onApply(category, size, careLevel);
                    Navigator.pop(context);
                  },
                  child: const Text('Apply Filters'),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}
