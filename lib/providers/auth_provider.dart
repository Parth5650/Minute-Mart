import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';
import '../models/user_model.dart';

// Firebase service provider
final firebaseServiceProvider = Provider<FirebaseService>((ref) {
  return FirebaseService();
});

// Auth state provider
final authStateProvider = StreamProvider<User?>((ref) {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return firebaseService.authStateChanges;
});

// User data provider
final userDataProvider = FutureProvider.family<UserModel?, String>((ref, userId) async {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return await firebaseService.getUserData(userId);
});

// Auth provider
class AuthNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  final FirebaseService _firebaseService;

  AuthNotifier(this._firebaseService) : super(const AsyncValue.loading()) {
    _initializeAuth();
  }

  void _initializeAuth() {
    final user = _firebaseService.currentUser;
    if (user != null) {
      _loadUserData(user.uid);
    } else {
      state = const AsyncValue.data(null);
    }
  }

  Future<void> _loadUserData(String userId) async {
    try {
      state = const AsyncValue.loading();
      final userData = await _firebaseService.getUserData(userId);
      state = AsyncValue.data(userData);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      state = const AsyncValue.loading();
      final userCredential = await _firebaseService.signUpWithEmailAndPassword(
        email: email,
        password: password,
        fullName: fullName,
      );
      
      if (userCredential.user != null) {
        await _loadUserData(userCredential.user!.uid);
      }
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      state = const AsyncValue.loading();
      final userCredential = await _firebaseService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (userCredential.user != null) {
        await _loadUserData(userCredential.user!.uid);
      }
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      state = const AsyncValue.loading();
      final userCredential = await _firebaseService.signInWithGoogle();
      if (userCredential.user != null) {
        await _loadUserData(userCredential.user!.uid);
      } else {
        state = const AsyncValue.data(null);
      }
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      await _firebaseService.signOut();
      state = const AsyncValue.data(null);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> updateUserData(Map<String, dynamic> data) async {
    try {
      final currentUser = _firebaseService.currentUser;
      if (currentUser != null) {
        await _firebaseService.updateUserData(currentUser.uid, data);
        await _loadUserData(currentUser.uid);
      }
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> deleteAccount() async {
    try {
      await _firebaseService.deleteUserAccount();
      state = const AsyncValue.data(null);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AsyncValue<UserModel?>>((ref) {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return AuthNotifier(firebaseService);
});

// Convenience providers
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) => user != null,
    loading: () => false,
    error: (_, __) => false,
  );
});

final currentUserProvider = Provider<UserModel?>((ref) {
  final authState = ref.watch(authProvider);
  return authState.when(
    data: (user) => user,
    loading: () => null,
    error: (_, __) => null,
  );
});

// Role-based providers
final isAdminProvider = Provider<bool>((ref) {
  final currentUser = ref.watch(currentUserProvider);
  return currentUser?.isAdmin ?? false;
});

final isUserProvider = Provider<bool>((ref) {
  final currentUser = ref.watch(currentUserProvider);
  return currentUser?.isUser ?? true;
});

final userRoleProvider = Provider<UserRole>((ref) {
  final currentUser = ref.watch(currentUserProvider);
  return currentUser?.role ?? UserRole.user;
});

