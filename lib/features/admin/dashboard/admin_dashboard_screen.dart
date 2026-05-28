import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/providers/order_providers.dart';
import '../../../shared/providers/plant_providers.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/widgets/status_badge.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  static final _currencyFormat =
      NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(allOrdersProvider);
    final plantsAsync = ref.watch(allPlantsAdminProvider);
    final revenueAsync = ref.watch(monthlyRevenueProvider);
    final pendingAsync = ref.watch(pendingOrderCountProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: AppColors.secondary,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authRepositoryProvider).signOut();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Summary Cards ──────────────────
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                _summaryCard(
                  AppStrings.totalPlants,
                  plantsAsync.when(
                    data: (p) => '${p.length}',
                    loading: () => '...',
                    error: (_, __) => '0',
                  ),
                  Icons.eco,
                  AppColors.primary,
                ),
                _summaryCard(
                  AppStrings.totalOrders,
                  ordersAsync.when(
                    data: (o) => '${o.length}',
                    loading: () => '...',
                    error: (_, __) => '0',
                  ),
                  Icons.receipt_long,
                  AppColors.info,
                ),
                _summaryCard(
                  AppStrings.pendingOrders,
                  pendingAsync.when(
                    data: (c) => '$c',
                    loading: () => '...',
                    error: (_, __) => '0',
                  ),
                  Icons.pending_actions,
                  AppColors.warning,
                ),
                _summaryCard(
                  AppStrings.totalRevenue,
                  revenueAsync.when(
                    data: (r) => _currencyFormat.format(r),
                    loading: () => '...',
                    error: (_, __) => '₹0',
                  ),
                  Icons.currency_rupee,
                  AppColors.success,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ─── Quick Actions ──────────────────
            Text('Quick Actions',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Row(
              children: [
                _actionButton(
                  context,
                  Icons.add,
                  AppStrings.addPlant,
                  () => context.push('/admin/plant/add'),
                ),
                const SizedBox(width: 12),
                _actionButton(
                  context,
                  Icons.pending,
                  'Pending Orders',
                  () => context.go('/admin/orders'),
                ),
                const SizedBox(width: 12),
                _actionButton(
                  context,
                  Icons.category,
                  'Categories',
                  () => context.push('/admin/categories'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ─── Orders Chart ───────────────────
            Text('Orders Overview',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            ordersAsync.when(
              data: (orders) {
                if (orders.isEmpty) {
                  return Container(
                    height: 200,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(child: Text('No orders yet')),
                  );
                }

                // Build orders per day for the last 7 days
                final now = DateTime.now();
                final dayLabels = <String>[];
                final dayCounts = <double>[];
                for (int i = 6; i >= 0; i--) {
                  final date = now.subtract(Duration(days: i));
                  dayLabels.add(DateFormat('EE').format(date));
                  final count = orders
                      .where((o) =>
                          o.createdAt.year == date.year &&
                          o.createdAt.month == date.month &&
                          o.createdAt.day == date.day)
                      .length;
                  dayCounts.add(count.toDouble());
                }

                return Container(
                  height: 220,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: (dayCounts.reduce((a, b) => a > b ? a : b) + 2),
                      barTouchData: BarTouchData(enabled: true),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, _) {
                              if (value.toInt() < dayLabels.length) {
                                return Text(dayLabels[value.toInt()],
                                    style: const TextStyle(fontSize: 11));
                              }
                              return const Text('');
                            },
                          ),
                        ),
                        leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      barGroups: dayCounts.asMap().entries.map((e) {
                        return BarChartGroupData(
                          x: e.key,
                          barRods: [
                            BarChartRodData(
                              toY: e.value,
                              color: AppColors.primary,
                              width: 20,
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6)),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                );
              },
              loading: () => const SizedBox(
                  height: 200, child: Center(child: CircularProgressIndicator())),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 24),

            // ─── Recent Orders ──────────────────
            Text('Recent Orders',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            ordersAsync.when(
              data: (orders) {
                final recent = orders.take(5).toList();
                if (recent.isEmpty) {
                  return const Text('No recent orders');
                }
                return Column(
                  children: recent.map((order) {
                    return GestureDetector(
                      onTap: () => context.push('/admin/order/${order.id}'),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    order.customerName.isNotEmpty
                                        ? order.customerName
                                        : 'Customer',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600),
                                  ),
                                  Text(
                                    '${order.itemCount} items • ${_currencyFormat.format(order.total)}',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            StatusBadge(status: order.status),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (_, __) => const Text('Error loading orders'),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 28),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionButton(
      BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.secondary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(icon, color: AppColors.secondary),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
