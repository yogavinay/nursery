import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/domain/user_model.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authStateProvider = StreamProvider<User?>((ref) {
  try {
    if (Firebase.app().options.projectId == 'YOUR_PROJECT_ID') {
      return Stream.value(null);
    }
  } catch (_) {}
  return ref.read(authRepositoryProvider).authStateChanges;
});

final currentUserProvider = FutureProvider<UserModel?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Future.value(null);
      return ref.read(authRepositoryProvider).getCurrentUserModel();
    },
    loading: () => Future.value(null),
    error: (_, __) => Future.value(null),
  );
});

final userRoleProvider = FutureProvider<String>((ref) async {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) async {
      if (user == null) return 'none';
      return ref.read(authRepositoryProvider).getUserRole(user.uid);
    },
    loading: () => 'loading',
    error: (_, __) => 'none',
  );
});

final allCustomersProvider = FutureProvider<List<UserModel>>((ref) {
  return ref.read(authRepositoryProvider).getAllCustomers();
});
