import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/providers/wishlist_provider.dart';
import '../../../shared/providers/plant_providers.dart';
import '../../../shared/providers/cart_provider.dart';
import '../../../shared/widgets/plant_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../features/cart/data/cart_repository.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlistIds = ref.watch(wishlistProvider);
    final allPlantsAsync = ref.watch(allPlantsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Wishlist')),
      body: allPlantsAsync.when(
        data: (allPlants) {
          final wishlistPlants =
              allPlants.where((p) => wishlistIds.contains(p.id)).toList();

          if (wishlistPlants.isEmpty) {
            return EmptyState(
              icon: Icons.favorite_border,
              title: 'Your wishlist is empty',
              subtitle: 'Save plants you love for later!',
              actionLabel: 'Browse Plants',
              onAction: () => context.go('/plants'),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.68,
            ),
            itemCount: wishlistPlants.length,
            itemBuilder: (_, index) {
              final plant = wishlistPlants[index];
              return PlantCard(
                plant: plant,
                isWishlisted: true,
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
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
