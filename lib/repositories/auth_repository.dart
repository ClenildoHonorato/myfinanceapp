import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';

class AuthRepository {
  AuthRepository({required AuthService authService})
    : _authService = authService;

  final AuthService _authService;

  String? get currentUserId => _authService.currentUser?.id;

  bool get hasSession => _authService.currentUser != null;

  Stream<AuthState> get authChanges => _authService.authStateChanges();

  Future<void> signIn({required String email, required String password}) async {
    await _authService.signIn(email: email, password: password);
  }

  Future<void> signUp({required String email, required String password}) async {
    await _authService.signUp(email: email, password: password);
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }

  Future<AppUser?> fetchCurrentProfile() async {
    return _authService.fetchCurrentProfile();
  }
}
