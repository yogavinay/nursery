import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


// Screen imports - Auth
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/presentation/onboarding_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';

// Screen imports - Customer
import '../../features/home/presentation/customer_shell.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/home/presentation/search_screen.dart';
import '../../features/plants/presentation/plant_list_screen.dart';
import '../../features/plants/presentation/plant_detail_screen.dart';
import '../../features/cart/presentation/cart_screen.dart';
import '../../features/cart/presentation/checkout_screen.dart';
import '../../features/orders/presentation/order_list_screen.dart';
import '../../features/orders/presentation/order_detail_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/wishlist_screen.dart';
import '../../features/profile/presentation/addresses_screen.dart';

// Screen imports - Contact
import '../../features/contact/presentation/contact_info_screen.dart';

// Screen imports - Admin
import '../../features/admin/admin_shell.dart';
import '../../features/admin/dashboard/admin_dashboard_screen.dart';
import '../../features/admin/plant_mgmt/admin_plant_list_screen.dart';
import '../../features/admin/plant_mgmt/admin_plant_form_screen.dart';
import '../../features/admin/plant_mgmt/admin_category_screen.dart';
import '../../features/admin/order_mgmt/admin_order_list_screen.dart';
import '../../features/admin/order_mgmt/admin_order_detail_screen.dart';
import '../../features/admin/customer_mgmt/admin_customer_list_screen.dart';
import '../../features/admin/settings/admin_settings_screen.dart';
import '../../features/admin/settings/coupon_manager_screen.dart';
import '../../features/admin/settings/banner_manager_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _customerShellKey = GlobalKey<NavigatorState>();
final _adminShellKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    routes: [
      // ─── Auth Routes ──────────────────────────
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // ─── Customer Shell ───────────────────────
      ShellRoute(
        navigatorKey: _customerShellKey,
        builder: (context, state, child) => CustomerShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HomeScreen()),
          ),
          GoRoute(
            path: '/plants',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: PlantListScreen()),
          ),
          GoRoute(
            path: '/cart',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: CartScreen()),
          ),
          GoRoute(
            path: '/orders',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: OrderListScreen()),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ProfileScreen()),
          ),
        ],
      ),

      // ─── Customer Detail Routes ───────────────
      GoRoute(
        path: '/plant/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            PlantDetailScreen(plantId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/search',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: '/checkout',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/order/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            OrderDetailScreen(orderId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/edit-profile',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/wishlist',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const WishlistScreen(),
      ),
      GoRoute(
        path: '/addresses',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AddressesScreen(),
      ),
      GoRoute(
        path: '/contact',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ContactInfoScreen(),
      ),

      // ─── Admin Shell ──────────────────────────
      ShellRoute(
        navigatorKey: _adminShellKey,
        builder: (context, state, child) => AdminShell(child: child),
        routes: [
          GoRoute(
            path: '/admin/home',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HomeScreen()),
          ),
          GoRoute(
            path: '/admin',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: AdminDashboardScreen()),
          ),
          GoRoute(
            path: '/admin/plants',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: AdminPlantListScreen()),
          ),
          GoRoute(
            path: '/admin/orders',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: AdminOrderListScreen()),
          ),
          GoRoute(
            path: '/admin/customers',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: AdminCustomerListScreen()),
          ),
          GoRoute(
            path: '/admin/settings',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: AdminSettingsScreen()),
          ),
        ],
      ),

      // ─── Admin Detail Routes ──────────────────
      GoRoute(
        path: '/admin/plant/add',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AdminPlantFormScreen(),
      ),
      GoRoute(
        path: '/admin/plant/edit/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            AdminPlantFormScreen(plantId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/admin/categories',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AdminCategoryScreen(),
      ),
      GoRoute(
        path: '/admin/order/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            AdminOrderDetailScreen(orderId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/admin/coupons',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CouponManagerScreen(),
      ),
      GoRoute(
        path: '/admin/banners',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const BannerManagerScreen(),
      ),
    ],
  );
});
