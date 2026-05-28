import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';

import '../../../core/utils/phone_launcher.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/providers/plant_providers.dart';
import '../../../shared/providers/settings_provider.dart';
import '../../../shared/providers/cart_provider.dart';
import '../../../shared/providers/wishlist_provider.dart';
import '../../../shared/providers/admin_provider.dart';
import '../../../shared/widgets/plant_card.dart';
import '../../../shared/widgets/category_chip.dart';

import '../../../features/cart/data/cart_repository.dart';
import '../../../features/plants/domain/plant_model.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final PageController _heroController = PageController();
  int _currentHeroPage = 0;

  // Hero carousel images (p1-p6)
  static const List<String> _heroImages = [
    'assets/images/p1.jpg',
    'assets/images/p2.jpg',
    'assets/images/p3.jpg',
    'assets/images/p4.webp',
    'assets/images/p5.jpg',
    'assets/images/p6.jpg',
  ];

  static const List<String> _heroTitles = [
    'Beautiful Hanging Gardens',
    'Premium Indoor Plants',
    'Elegant Home Décor Plants',
    'Succulent Collection',
    'Nursery Fresh Plants',
    'Vibrant Flowers',
  ];

  static const List<String> _heroSubtitles = [
    'Transform your space with lush greenery',
    'Hand-picked for your home & office',
    'Add life to every corner',
    'Low maintenance, high beauty',
    'Directly from our greenhouse',
    'Color your world naturally',
  ];



  static const _categoryIcons = <String, IconData>{
    'Indoor Plants': Icons.house,
    'Outdoor Plants': Icons.park,
    'Promoters': Icons.trending_up,
    'Ornamentals': Icons.local_florist,
    'Seaside Plants': Icons.waves,
    'Bonsai': Icons.spa,
    'Aged Plants': Icons.history,
    'fruites': Icons.apple,
    'fruits': Icons.apple,
    'flowers': Icons.local_florist,
  };

  @override
  void dispose() {
    _heroController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final featuredAsync = ref.watch(featuredPlantsProvider);
    final newArrivalsAsync = ref.watch(newArrivalsProvider);
    final specialOffersAsync = ref.watch(specialOffersProvider);
    final settingsAsync = ref.watch(appSettingsProvider);
    final screenWidth = MediaQuery.of(context).size.width;
    final isAdmin = ref.watch(isAdminProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(featuredPlantsProvider);
            ref.invalidate(newArrivalsProvider);
            ref.invalidate(specialOffersProvider);
          },
          child: CustomScrollView(
            slivers: [
              // ─── App Bar with Greeting ────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            userAsync.when(
                              data: (user) => Text(
                                '${AppStrings.greeting}, ${user?.name.split(' ').first ?? 'Friend'} 🌿',
                                style: Theme.of(context).textTheme.headlineMedium,
                              ),
                              loading: () => const Text('Hello 🌿'),
                              error: (_, __) => const Text('Hello 🌿'),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              AppStrings.appTagline,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Notification icon
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.notifications_outlined),
                          onPressed: () {},
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ─── Search Bar ───────────────────────────
              SliverToBoxAdapter(
                child: GestureDetector(
                  onTap: () => context.push('/search'),
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.search, color: AppColors.textHint),
                        SizedBox(width: 12),
                        Text(
                          AppStrings.searchHint,
                          style: TextStyle(
                              color: AppColors.textHint, fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ─── Hero Carousel ─────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          SizedBox(
                            height: 200,
                            child: PageView.builder(
                              controller: _heroController,
                              itemCount: _heroImages.length,
                              onPageChanged: (index) {
                                setState(() => _currentHeroPage = index);
                              },
                              itemBuilder: (context, index) {
                                return _buildHeroSlide(
                                  context,
                                  _heroImages[index],
                                  _heroTitles[index],
                                  _heroSubtitles[index],
                                );
                              },
                            ),
                          ),
                          // Admin: Edit banners button
                          if (isAdmin)
                            Positioned(
                              top: 8,
                              right: 8,
                              child: GestureDetector(
                                onTap: () => context.push('/admin/banners'),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.7),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.edit, size: 14, color: Colors.white),
                                      SizedBox(width: 4),
                                      Text(
                                        'Edit Banners',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SmoothPageIndicator(
                        controller: _heroController,
                        count: _heroImages.length,
                        effect: ExpandingDotsEffect(
                          activeDotColor: AppColors.primary,
                          dotColor: AppColors.primary.withValues(alpha: 0.2),
                          dotHeight: 8,
                          dotWidth: 8,
                          expansionFactor: 3,
                          spacing: 6,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ─── Category Chips ───────────────────────
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 56,
                  child: categoriesAsync.when(
                    data: (categories) => ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final cat = categories[index];
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: CategoryChip(
                            label: cat.name,
                            icon: _categoryIcons[cat.name] ??
                                Icons.local_florist,
                            onTap: () => context.push('/plants?category=${cat.id}'),
                          ),
                        );
                      },
                    ),
                    loading: () => const Center(
                        child: CircularProgressIndicator()),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ),
              ),


              // ─── Featured Plants (from Firestore) ─────
              _buildSectionHeader(
                context,
                AppStrings.featuredPlants,
                onViewAll: () => context.push('/plants'),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 260,
                  child: featuredAsync.when(
                    data: (plants) => plants.isEmpty
                        ? Center(
                            child: isAdmin
                                ? IconButton(
                                    onPressed: () => context.push('/admin/plant/add'),
                                    icon: const Icon(Icons.add_circle, size: 48, color: AppColors.primary),
                                  )
                                : const Text('No featured plants yet'),
                          )
                        : ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: plants.length,
                            itemBuilder: (context, index) {
                              final plant = plants[index];
                              return Container(
                                width: 170,
                                margin: const EdgeInsets.only(right: 12),
                                child: _buildPlantCard(context, ref, plant),
                              );
                            },
                          ),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (_, __) => const Center(child: Text('Failed to load')),
                  ),
                ),
              ),

              // ─── Special Offers ───────────────────────
              _buildSectionHeader(
                context,
                AppStrings.specialOffers,
                onViewAll: () => context.push('/plants'),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 260,
                  child: specialOffersAsync.when(
                    data: (plants) => plants.isEmpty
                        ? Center(
                            child: isAdmin
                                ? GestureDetector(
                                    onTap: () => context.push('/admin/plant/add'),
                                    child: Container(
                                      width: double.infinity,
                                      height: 200,
                                      margin: const EdgeInsets.symmetric(horizontal: 16),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(color: AppColors.primary, width: 2),
                                      ),
                                      child: const Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.add_circle_outline, size: 48, color: AppColors.primary),
                                          SizedBox(height: 8),
                                          Text(
                                            'Add Special Offer',
                                            style: TextStyle(
                                                color: AppColors.primary,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : const Text('No special offers'),
                          )
                        : ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: plants.length,
                            itemBuilder: (context, index) {
                              final plant = plants[index];
                              return Container(
                                width: 170,
                                margin: const EdgeInsets.only(right: 12),
                                child: _buildPlantCard(context, ref, plant),
                              );
                            },
                          ),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (_, __) => const Center(child: Text('Failed to load')),
                  ),
                ),
              ),

              // ─── New Arrivals ─────────────────────────
              _buildSectionHeader(
                context,
                AppStrings.newArrivals,
                onViewAll: () => context.push('/plants'),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 260,
                  child: newArrivalsAsync.when(
                    data: (plants) => plants.isEmpty
                        ? const Center(child: Text('No new arrivals'))
                        : ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: plants.length,
                            itemBuilder: (context, index) {
                              final plant = plants[index];
                              return Container(
                                width: 170,
                                margin: const EdgeInsets.only(right: 12),
                                child: _buildPlantCard(context, ref, plant),
                              );
                            },
                          ),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (_, __) => const Center(child: Text('Failed to load')),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
      // ─── FAB ────────────────────────────────────
      floatingActionButton: isAdmin
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Admin: Add Plant FAB
                FloatingActionButton.small(
                  heroTag: 'addPlant',
                  onPressed: () => context.push('/admin/plant/add'),
                  backgroundColor: AppColors.secondary,
                  foregroundColor: Colors.white,
                  child: const Icon(Icons.add),
                ),
                const SizedBox(height: 8),
                // Admin: Settings FAB
                FloatingActionButton.small(
                  heroTag: 'adminSettings',
                  onPressed: () => context.push('/admin/settings'),
                  backgroundColor: AppColors.secondary,
                  foregroundColor: Colors.white,
                  child: const Icon(Icons.settings),
                ),
                const SizedBox(height: 8),
                // Call button
                FloatingActionButton.extended(
                  heroTag: 'callUs',
                  onPressed: () => context.push('/contact'),
                  icon: const Icon(Icons.phone),
                  label: const Text(AppStrings.callUs),
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
              ],
            )
          : FloatingActionButton.extended(
              onPressed: () => context.push('/contact'),
              icon: const Icon(Icons.phone),
              label: const Text(AppStrings.callUs),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
    );
  }

  // ─── Hero Slide Builder ────────────────────────
  Widget _buildHeroSlide(
    BuildContext context,
    String imagePath,
    String title,
    String subtitle,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background image
            Image.asset(
              imagePath,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: AppColors.primary.withValues(alpha: 0.1),
                child: const Icon(Icons.image, size: 60, color: AppColors.primary),
              ),
            ),
            // Gradient overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.65),
                  ],
                  stops: const [0.3, 1.0],
                ),
              ),
            ),
            // Text overlay
            Positioned(
              left: 20,
              right: 20,
              bottom: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          blurRadius: 8,
                          color: Colors.black54,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 14,
                      shadows: const [
                        Shadow(
                          blurRadius: 6,
                          color: Colors.black45,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Nursery branding badge
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.eco, color: Colors.white, size: 16),
                    SizedBox(width: 4),
                    Text(
                      'SV Nursery',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }



  Widget _buildPlantCard(
      BuildContext context, WidgetRef ref, PlantModel plant) {
    final wishlist = ref.watch(wishlistProvider);
    final isWishlisted = wishlist.contains(plant.id);

    return PlantCard(
      plant: plant,
      isWishlisted: isWishlisted,
      onTap: () => context.push('/plant/${plant.id}'),
      onAddToCart: () {
        ref.read(cartProvider.notifier).addItem(
              CartItem(
                plantId: plant.id,
                name: plant.name,
                image: plant.mainImage,
                price: plant.effectivePrice,
              ),
            );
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
  }

  SliverToBoxAdapter _buildSectionHeader(
    BuildContext context,
    String title, {
    VoidCallback? onViewAll,
  }) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 12, 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            if (onViewAll != null)
              TextButton(
                onPressed: onViewAll,
                child: const Text(AppStrings.viewAll),
              ),
          ],
        ),
      ),
    );
  }
}
