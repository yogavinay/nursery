import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/providers/plant_providers.dart';

class AdminPlantListScreen extends ConsumerWidget {
  const AdminPlantListScreen({super.key});

  static final _currencyFormat =
      NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plantsAsync = ref.watch(allPlantsAdminProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Plant Management'),
        backgroundColor: AppColors.secondary,
        actions: [
          IconButton(
            icon: const Icon(Icons.category),
            onPressed: () => context.push('/admin/categories'),
            tooltip: 'Manage Categories',
          ),
        ],
      ),
      body: plantsAsync.when(
        data: (plants) {
          if (plants.isEmpty) {
            return const Center(child: Text('No plants added yet'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: plants.length,
            itemBuilder: (_, index) {
              final plant = plants[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: !plant.isActive
                      ? Border.all(color: AppColors.error.withOpacity(0.3))
                      : null,
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: AppColors.surfaceVariant,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: plant.images.isNotEmpty
                        ? Image.network(plant.mainImage, fit: BoxFit.cover)
                        : const Icon(Icons.eco, color: AppColors.primary),
                  ),
                  title: Text(plant.name,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_currencyFormat.format(plant.effectivePrice)} • Stock: ${plant.stock}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      if (!plant.isActive)
                        const Text('INACTIVE',
                            style: TextStyle(
                                color: AppColors.error,
                                fontSize: 11,
                                fontWeight: FontWeight.bold)),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(
                        value: plant.isActive,
                        activeColor: AppColors.primary,
                        onChanged: (val) {
                          ref
                              .read(plantRepositoryProvider)
                              .togglePlantActive(plant.id, val);
                        },
                      ),
                      PopupMenuButton(
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit, size: 18),
                                SizedBox(width: 8),
                                Text('Edit'),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete, size: 18, color: AppColors.error),
                                SizedBox(width: 8),
                                Text('Delete',
                                    style: TextStyle(color: AppColors.error)),
                              ],
                            ),
                          ),
                        ],
                        onSelected: (value) {
                          if (value == 'edit') {
                            context.push('/admin/plant/edit/${plant.id}');
                          } else if (value == 'delete') {
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('Delete Plant?'),
                                content: Text(
                                    'Are you sure you want to delete "${plant.name}"?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      ref
                                          .read(plantRepositoryProvider)
                                          .deletePlant(plant.id);
                                    },
                                    child: const Text('Delete',
                                        style:
                                            TextStyle(color: AppColors.error)),
                                  ),
                                ],
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/admin/plant/add'),
        icon: const Icon(Icons.add),
        label: const Text('Add Plant'),
        backgroundColor: AppColors.secondary,
      ),
    );
  }
}
