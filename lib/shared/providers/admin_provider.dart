import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';

/// Provider that returns true if the currently logged-in user is an admin.
/// Use this across customer-facing screens to conditionally show
/// admin controls (add, edit, delete buttons).
final isAdminProvider = Provider<bool>((ref) {
  final userAsync = ref.watch(currentUserProvider);
  return userAsync.whenOrNull(data: (user) => user?.isAdmin ?? false) ?? false;
});
