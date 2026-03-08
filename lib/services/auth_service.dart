import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/app_user.dart';
import 'supabase_service.dart';

class AuthService {
  User? get currentUser {
    if (!SupabaseService.isConfigured) {
      return null;
    }

    return SupabaseService.client.auth.currentUser;
  }

  Stream<AuthState> authStateChanges() {
    return SupabaseService.client.auth.onAuthStateChange;
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return SupabaseService.client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) {
    return SupabaseService.client.auth.signUp(email: email, password: password);
  }

  Future<void> signOut() {
    return SupabaseService.client.auth.signOut();
  }

  Future<AppUser?> fetchCurrentProfile() async {
    final user = currentUser;
    if (user == null) {
      return null;
    }

    final data = await SupabaseService.client
        .from('users')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (data == null) {
      return AppUser(
        id: user.id,
        email: user.email ?? '',
        createdAt: DateTime.parse(user.createdAt),
      );
    }

    return AppUser.fromMap(data);
  }
}
