import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../models/app_user.dart';
import '../../repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({required AuthRepository authRepository})
    : _authRepository = authRepository;

  final AuthRepository _authRepository;

  StreamSubscription? _authSubscription;
  AppUser? _profile;
  String? _errorMessage;
  bool _isInitializing = false;
  bool _isBusy = false;

  AppUser? get profile => _profile;

  String? get currentUserId => _authRepository.currentUserId;

  String? get errorMessage => _errorMessage;

  bool get isInitializing => _isInitializing;

  bool get isBusy => _isBusy;

  bool get isAuthenticated => _authRepository.hasSession;

  void initialize() {
    if (_isInitializing) {
      return;
    }

    _isInitializing = true;
    notifyListeners();

    _authSubscription ??= _authRepository.authChanges.listen(
      (state) => _onAuthStateChange(),
    );

    unawaited(_loadProfile());
  }

  Future<bool> signIn({required String email, required String password}) async {
    return _runBusyAction(() async {
      await _authRepository.signIn(email: email, password: password);
      await _onAuthStateChange();
    });
  }

  Future<bool> signUp({required String email, required String password}) async {
    return _runBusyAction(() async {
      await _authRepository.signUp(email: email, password: password);
      await _onAuthStateChange();
    });
  }

  Future<bool> signOut() async {
    return _runBusyAction(() async {
      await _authRepository.signOut();
      _profile = null;
    });
  }

  Future<void> _loadProfile() async {
    try {
      _profile = await _authRepository.fetchCurrentProfile();
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<void> _onAuthStateChange() async {
    try {
      _profile = await _authRepository.fetchCurrentProfile();
      _errorMessage = null;
    } catch (error) {
      _errorMessage = error.toString();
    }

    notifyListeners();
  }

  Future<bool> _runBusyAction(Future<void> Function() action) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await action();
      return true;
    } catch (error) {
      _errorMessage = error.toString();
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
