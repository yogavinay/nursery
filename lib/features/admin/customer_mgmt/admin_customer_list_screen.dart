import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/phone_launcher.dart';
import '../../../shared/providers/auth_provider.dart';

class AdminCustomerListScreen extends ConsumerWidget {
  const AdminCustomerListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customersAsync = ref.watch(allCustomersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Customer Management'),
        backgroundColor: AppColors.secondary,
      ),
      body: customersAsync.when(
        data: (customers) {
          if (customers.isEmpty) {
            return const Center(child: Text('No customers registered'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: customers.length,
            itemBuilder: (_, index) {
              final customer = customers[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: customer.isBlocked
                      ? Border.all(color: AppColors.error.withOpacity(0.5))
                      : null,
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    backgroundImage: customer.photoUrl.isNotEmpty
                        ? NetworkImage(customer.photoUrl)
                        : null,
                    child: customer.photoUrl.isEmpty
                        ? Text(
                            customer.name.isNotEmpty
                                ? customer.name[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          )
                        : null,
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(customer.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      if (customer.isBlocked)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'BLOCKED',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppColors.error,
                            ),
                          ),
                        ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(customer.email,
                          style: const TextStyle(fontSize: 12)),
                      if (customer.phone.isNotEmpty)
                        Text('+91 ${customer.phone}',
                            style: const TextStyle(fontSize: 12)),
                      Text(
                        'Joined: ${DateFormat('dd MMM yyyy').format(customer.createdAt)}',
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textHint),
                      ),
                    ],
                  ),
                  trailing: PopupMenuButton(
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'call',
                        child: Row(
                          children: [
                            const Icon(Icons.phone, size: 18),
                            const SizedBox(width: 8),
                            const Text('Call'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'block',
                        child: Row(
                          children: [
                            Icon(
                              customer.isBlocked
                                  ? Icons.check_circle
                                  : Icons.block,
                              size: 18,
                              color: customer.isBlocked
                                  ? AppColors.success
                                  : AppColors.error,
                            ),
                            const SizedBox(width: 8),
                            Text(customer.isBlocked ? 'Unblock' : 'Block'),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) {
                      if (value == 'call' && customer.phone.isNotEmpty) {
                        PhoneLauncher.makeCall(customer.phone);
                      } else if (value == 'block') {
                        ref
                            .read(authRepositoryProvider)
                            .toggleBlockUser(
                                customer.uid, !customer.isBlocked);
                        ref.invalidate(allCustomersProvider);
                      }
                    },
                  ),
                ),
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
