import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/providers/plant_providers.dart';
import '../../../shared/providers/cart_provider.dart';
import '../../../shared/providers/wishlist_provider.dart';
import '../../../shared/providers/admin_provider.dart';
import '../../../shared/widgets/plant_card.dart';
import '../../../shared/widgets/shimmer_loading.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../features/cart/data/cart_repository.dart';
import '../../../features/plants/domain/plant_model.dart';
import 'filter_sheet.dart';

class PlantListScreen extends ConsumerStatefulWidget {
  const PlantListScreen({super.key});

  @override
  ConsumerState<PlantListScreen> createState() => _PlantListScreenState();
}

class _PlantListScreenState extends ConsumerState<PlantListScreen> {
  String _sortBy = 'name';
  String? _selectedCategory;
  String? _selectedSize;
  String? _selectedCareLevel;
  String? _searchQuery;
  bool _isGridView = true;
  bool _initDone = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initDone) {
      _initDone = true;
      final state = GoRouterState.of(context);
      final search = state.uri.queryParameters['search'];
      final category = state.uri.queryParameters['category'];
      if (search != null && search.isNotEmpty) {
        _searchQuery = search;
      }
      if (category != null && category.isNotEmpty) {
        _selectedCategory = category;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final plantsAsync = ref.watch(allPlantsProvider);
    final wishlist = ref.watch(wishlistProvider);
    final isAdmin = ref.watch(isAdminProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.plants),
        actions: [
          IconButton(
            icon: Icon(_isGridView ? Icons.view_list : Icons.grid_view),
            onPressed: () => setState(() => _isGridView = !_isGridView),
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterSheet(context),
          ),
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.category),
              tooltip: 'Manage Categories',
              onPressed: () => context.push('/admin/categories'),
            ),
        ],
      ),
      body: Column(
        children: [
          // Search/filter banner
          if (_searchQuery != null && _searchQuery!.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: AppColors.primary.withOpacity(0.08),
              child: Row(
                children: [
                  const Icon(Icons.search, size: 18, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Showing results for "$_searchQuery"',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _searchQuery = null),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.close,
                          size: 16, color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
          // Sort bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: AppColors.surface,
            child: Row(
              children: [
                const Text('Sort by: ',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(width: 8),
                _buildSortChip('Name', 'name'),
                _buildSortChip('Price ↑', 'price_asc'),
                _buildSortChip('Price ↓', 'price_desc'),
                _buildSortChip('Rating', 'rating'),
                _buildSortChip('Newest', 'newest'),
              ],
            ),
          ),
          // Plant grid/list
          Expanded(
            child: plantsAsync.when(
              data: (plants) {
                var filtered = _applyFilters(plants);
                filtered = _applySort(filtered);

                if (filtered.isEmpty) {
                  return EmptyState(
                    icon: Icons.eco,
                    title: _searchQuery != null
                        ? 'No plants found for "$_searchQuery"'
                        : 'No plants found',
                    subtitle: _searchQuery != null
                        ? 'Try a different search or clear the filter'
                        : 'Try adjusting your filters',
                  );
                }

                if (_isGridView) {
                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.68,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (_, index) =>
                        _buildCard(context, ref, filtered[index], wishlist, isAdmin),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (_, index) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SizedBox(
                      height: 260,
                      child:
                          _buildCard(context, ref, filtered[index], wishlist, isAdmin),
                    ),
                  ),
                );
              },
              loading: () => ShimmerLoading(isGrid: _isGridView),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
      // Admin: FAB to add a new plant
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/admin/plant/add'),
              icon: const Icon(Icons.add),
              label: const Text('Add Plant'),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            )
          : null,
    );
  }

  Widget _buildSortChip(String label, String value) {
    final isSelected = _sortBy == value;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: () => setState(() => _sortBy = value),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.divider,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  List<PlantModel> _applyFilters(List<PlantModel> plants) {
    var filtered = plants.toList();

    // Apply search query filter (name matching)
    if (_searchQuery != null && _searchQuery!.isNotEmpty) {
      final query = _searchQuery!.toLowerCase();
      final queryWords =
          query.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

      filtered = filtered.where((plant) {
        final name = plant.name.toLowerCase();
        final desc = plant.description.toLowerCase();
        final tags = plant.tags.map((t) => t.toLowerCase()).toList();

        return queryWords.every((word) =>
            name.contains(word) ||
            desc.contains(word) ||
            tags.any((tag) => tag.contains(word)));
      }).toList();
    }

    if (_selectedCategory != null) {
      filtered = filtered
          .where((p) => p.categoryId == _selectedCategory)
          .toList();
    }
    if (_selectedSize != null) {
      filtered = filtered.where((p) => p.size == _selectedSize).toList();
    }
    if (_selectedCareLevel != null) {
      filtered =
          filtered.where((p) => p.careLevel == _selectedCareLevel).toList();
    }
    return filtered;
  }

  List<PlantModel> _applySort(List<PlantModel> plants) {
    switch (_sortBy) {
      case 'price_asc':
        plants.sort((a, b) => a.effectivePrice.compareTo(b.effectivePrice));
        break;
      case 'price_desc':
        plants.sort((a, b) => b.effectivePrice.compareTo(a.effectivePrice));
        break;
      case 'rating':
        plants.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'newest':
        plants.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      default:
        plants.sort((a, b) => a.name.compareTo(b.name));
    }
    return plants;
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => FilterSheet(
        selectedCategory: _selectedCategory,
        selectedSize: _selectedSize,
        selectedCareLevel: _selectedCareLevel,
        onApply: (category, size, careLevel) {
          setState(() {
            _selectedCategory = category;
            _selectedSize = size;
            _selectedCareLevel = careLevel;
          });
        },
      ),
    );
  }

  Widget _buildCard(BuildContext context, WidgetRef ref, PlantModel plant,
      Set<String> wishlist, bool isAdmin) {
    return Stack(
      children: [
        PlantCard(
          plant: plant,
          isWishlisted: wishlist.contains(plant.id),
          onTap: () => context.push('/plant/${plant.id}'),
          onAddToCart: () {
            ref.read(cartProvider.notifier).addItem(CartItem(
                  plantId: plant.id,
                  name: plant.name,
                  image: plant.mainImage,
                  price: plant.effectivePrice,
                ));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${plant.name} added to cart'),
                backgroundColor: AppColors.success,
                duration: const Duration(seconds: 1),
              ),
            );
          },
          onWishlistToggle: () {
            ref.read(wishlistProvider.notifier).toggle(plant.id);
          },
        ),
        // Admin: edit & delete overlay
        if (isAdmin)
          Positioned(
            top: 6,
            left: 6,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () => context.push('/admin/plant/edit/${plant.id}'),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(Icons.edit, size: 16, color: Colors.white),
                    ),
                  ),
                  InkWell(
                    onTap: () => _confirmDelete(context, ref, plant),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(Icons.delete, size: 16, color: AppColors.error),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, PlantModel plant) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete Plant?'),
        content: Text('Are you sure you want to delete "${plant.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              ref.read(plantRepositoryProvider).deletePlant(plant.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${plant.name} deleted'),
                  backgroundColor: AppColors.error,
                ),
              );
            },
            child: const Text('Delete',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

