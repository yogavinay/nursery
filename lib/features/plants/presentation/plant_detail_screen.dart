import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/phone_launcher.dart';
import '../../../shared/providers/plant_providers.dart';
import '../../../shared/providers/cart_provider.dart';
import '../../../shared/providers/wishlist_provider.dart';
import '../../../shared/providers/settings_provider.dart';
import '../../../shared/providers/admin_provider.dart';
import '../../../shared/widgets/call_banner.dart';
import '../../../features/cart/data/cart_repository.dart';

class PlantDetailScreen extends ConsumerStatefulWidget {
  final String plantId;
  const PlantDetailScreen({super.key, required this.plantId});

  @override
  ConsumerState<PlantDetailScreen> createState() => _PlantDetailScreenState();
}

class _PlantDetailScreenState extends ConsumerState<PlantDetailScreen>
    with SingleTickerProviderStateMixin {
  int _currentImageIndex = 0;
  int _quantity = 1;
  late TabController _tabController;

  static final _currencyFormat =
      NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final plantAsync = ref.watch(plantByIdProvider(widget.plantId));
    final wishlist = ref.watch(wishlistProvider);
    final settingsAsync = ref.watch(appSettingsProvider);
    final isAdmin = ref.watch(isAdminProvider);

    return plantAsync.when(
      data: (plant) {
        if (plant == null) {
          return const Scaffold(
            body: Center(child: Text('Plant not found')),
          );
        }

        final isWishlisted = wishlist.contains(plant.id);
        final images = plant.images.isNotEmpty
            ? plant.images
            : ['https://via.placeholder.com/400x400?text=Plant'];

        return Scaffold(
          backgroundColor: AppColors.background,
          body: CustomScrollView(
            slivers: [
              // ─── Image Gallery ────────────────────
              SliverAppBar(
                expandedHeight: 350,
                pinned: true,
                backgroundColor: AppColors.primary,
                actions: [
                  if (isAdmin) ...[
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.white),
                      tooltip: 'Edit Plant',
                      onPressed: () => context.push('/admin/plant/edit/${plant.id}'),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: AppColors.error),
                      tooltip: 'Delete Plant',
                      onPressed: () => _confirmDelete(context, ref, plant.id, plant.name),
                    ),
                  ],
                  IconButton(
                    icon: Icon(
                      isWishlisted ? Icons.favorite : Icons.favorite_border,
                      color: isWishlisted ? AppColors.wishlistRed : Colors.white,
                    ),
                    onPressed: () {
                      ref.read(wishlistProvider.notifier).toggle(plant.id);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.share),
                    onPressed: () {
                      PhoneLauncher.shareText(
                          'Check out ${plant.name} at Sri Venkateswara Nursery!');
                    },
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    children: [
                      PageView.builder(
                        itemCount: images.length,
                        onPageChanged: (i) =>
                            setState(() => _currentImageIndex = i),
                        itemBuilder: (_, index) => GestureDetector(
                          onTap: () => _showFullImage(context, images, index),
                          child: CachedNetworkImage(
                            imageUrl: images[index],
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                        ),
                      ),
                      // Image indicators
                      if (images.length > 1)
                        Positioned(
                          bottom: 16,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              images.length,
                              (i) => Container(
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                width: _currentImageIndex == i ? 24 : 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: _currentImageIndex == i
                                      ? Colors.white
                                      : Colors.white54,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                      // Discount badge
                      if (plant.hasDiscount)
                        Positioned(
                          top: 100,
                          left: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.discount,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${plant.discountPercent}% OFF',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ─── Name & Price ─────────────────
                      Text(
                        plant.name,
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      if (plant.scientificName.isNotEmpty)
                        Text(
                          plant.scientificName,
                          style: const TextStyle(
                            color: AppColors.textHint,
                            fontStyle: FontStyle.italic,
                            fontSize: 14,
                          ),
                        ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _currencyFormat.format(plant.effectivePrice),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          if (plant.hasDiscount) ...[
                            const SizedBox(width: 8),
                            Text(
                              _currencyFormat.format(plant.price),
                              style: const TextStyle(
                                fontSize: 16,
                                color: AppColors.textHint,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Stock status
                      Row(
                        children: [
                          Icon(
                            plant.isInStock
                                ? Icons.check_circle
                                : Icons.cancel,
                            color: plant.isInStock
                                ? AppColors.success
                                : AppColors.error,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            plant.isInStock
                                ? '${AppStrings.inStock} (${plant.stock})'
                                : AppStrings.outOfStock,
                            style: TextStyle(
                              color: plant.isInStock
                                  ? AppColors.success
                                  : AppColors.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (plant.rating > 0) ...[
                            const Spacer(),
                            const Icon(Icons.star,
                                color: AppColors.star, size: 18),
                            const SizedBox(width: 4),
                            Text(
                              '${plant.rating.toStringAsFixed(1)} (${plant.reviewCount} reviews)',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),

                      // ─── Care Info Chips ──────────────
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _infoChip(Icons.wb_sunny_outlined, plant.sunlight),
                          _infoChip(Icons.water_drop_outlined, plant.watering),
                          _infoChip(Icons.psychology_outlined, plant.careLevel),
                          _infoChip(Icons.straighten, plant.size),
                          if (plant.petFriendly)
                            _infoChip(
                                Icons.pets, AppStrings.petFriendly,
                                color: AppColors.success),
                          if (plant.airPurifier)
                            _infoChip(Icons.air, AppStrings.airPurifier,
                                color: AppColors.info),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // ─── Tabs ─────────────────────────
                      TabBar(
                        controller: _tabController,
                        labelColor: AppColors.primary,
                        unselectedLabelColor: AppColors.textSecondary,
                        indicatorColor: AppColors.primary,
                        tabs: const [
                          Tab(text: AppStrings.description),
                          Tab(text: AppStrings.careGuide),
                          Tab(text: AppStrings.reviews),
                        ],
                      ),
                      SizedBox(
                        height: 200,
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            // Description
                            SingleChildScrollView(
                              padding: const EdgeInsets.only(top: 16),
                              child: Text(
                                plant.description.isNotEmpty
                                    ? plant.description
                                    : 'No description available.',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  height: 1.6,
                                ),
                              ),
                            ),
                            // Care Guide
                            SingleChildScrollView(
                              padding: const EdgeInsets.only(top: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _careRow(
                                      Icons.wb_sunny, 'Sunlight', plant.sunlight),
                                  _careRow(Icons.water_drop, 'Watering',
                                      plant.watering),
                                  _careRow(Icons.psychology, 'Care Level',
                                      plant.careLevel),
                                  _careRow(
                                      Icons.straighten, 'Size', plant.size),
                                ],
                              ),
                            ),
                            // Reviews placeholder
                            const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.rate_review_outlined,
                                      size: 48, color: AppColors.textHint),
                                  SizedBox(height: 8),
                                  Text('No reviews yet',
                                      style: TextStyle(
                                          color: AppColors.textSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ─── Call Banner ──────────────────
                      settingsAsync.when(
                        data: (settings) => CallBanner(
                          onCall: () {
                            if (settings.phone.isNotEmpty) {
                              PhoneLauncher.makeCall(settings.phone);
                            }
                          },
                        ),
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // ─── Bottom Bar ───────────────────────────
          bottomNavigationBar: plant.isInStock
              ? Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Quantity selector
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.divider),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove, size: 18),
                              onPressed: _quantity > 1
                                  ? () => setState(() => _quantity--)
                                  : null,
                            ),
                            Text('$_quantity',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16)),
                            IconButton(
                              icon: const Icon(Icons.add, size: 18),
                              onPressed: _quantity < plant.stock
                                  ? () => setState(() => _quantity++)
                                  : null,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Add to Cart
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            ref.read(cartProvider.notifier).addItem(CartItem(
                                  plantId: plant.id,
                                  name: plant.name,
                                  image: plant.mainImage,
                                  price: plant.effectivePrice,
                                  quantity: _quantity,
                                ));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${plant.name} added to cart'),
                                backgroundColor: AppColors.success,
                              ),
                            );
                          },
                          icon: const Icon(Icons.shopping_cart),
                          label: const Text(AppStrings.addToCart),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Buy Now
                      OutlinedButton(
                        onPressed: () {
                          ref.read(cartProvider.notifier).addItem(CartItem(
                                plantId: plant.id,
                                name: plant.name,
                                image: plant.mainImage,
                                price: plant.effectivePrice,
                                quantity: _quantity,
                              ));
                          context.push('/checkout');
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 52),
                        ),
                        child: const Text(AppStrings.buyNow),
                      ),
                    ],
                  ),
                )
              : null,
        );
      },
      loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
          body: Center(child: Text('Error: $e'))),
    );
  }

  Widget _infoChip(IconData icon, String label, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: (color ?? AppColors.primary).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color ?? AppColors.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color ?? AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _careRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 24),
          const SizedBox(width: 12),
          Text(label,
              style: const TextStyle(
                  fontWeight: FontWeight.w600, fontSize: 14)),
          const Spacer(),
          Text(value,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 14)),
        ],
      ),
    );
  }

  void _showFullImage(
      BuildContext context, List<String> images, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
          ),
          body: PhotoViewGallery.builder(
            itemCount: images.length,
            pageController: PageController(initialPage: initialIndex),
            builder: (_, index) => PhotoViewGalleryPageOptions(
              imageProvider: NetworkImage(images[index]),
              minScale: PhotoViewComputedScale.contained,
              maxScale: PhotoViewComputedScale.covered * 2,
            ),
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String plantId, String plantName) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Plant?'),
        content: Text('Are you sure you want to delete "$plantName"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(plantRepositoryProvider).deletePlant(plantId);
              context.pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$plantName deleted'),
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
