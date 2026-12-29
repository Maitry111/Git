import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show Supabase, GoTrueClient, AuthException, UserAttributes, User;
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final _client = Supabase.instance.client;
  GoTrueClient get _auth => _client.auth;
  StreamSubscription<dynamic>? _authSub;

  UserModel? _currentUser;
  String? _profileLoadedForUserId;
  String? lastError;

  AuthProvider() {
    final user = _auth.currentUser;
    _applyUser(user);
    if (user != null) {
      _loadOrCreateProfile(user);
    }
    // Keeps the app in sync when the user logs in, logs out, or the session ends.
    _authSub = _auth.onAuthStateChange.listen((data) {
      final newUser = data.session?.user;
      _applyUser(newUser);
      if (newUser == null) {
        _profileLoadedForUserId = null;
        lastError = null;
      } else if (newUser.id != _profileLoadedForUserId) {
        _loadOrCreateProfile(newUser);
      }
      notifyListeners();
    });
  }

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isInitialized => true;

  void _applyUser(User? user) {
    if (user == null) {
      _currentUser = null;
      return;
    }
    final meta = user.userMetadata ?? <String, dynamic>{};
    _currentUser = UserModel(
      name: (meta['name'] as String?) ?? 'User',
      email: user.email ?? '',
      monthlyBudget: (meta['monthlyBudget'] as num?)?.toDouble(),
    );
  }

  Future<void> _loadOrCreateProfile(User user) async {
    _profileLoadedForUserId = user.id;
    try {
      final row = await _client
          .from('profiles')
          .select('name, email, monthly_budget')
          .eq('id', user.id)
          .maybeSingle();

      // Guard against logout/account switch while the request was in flight.
      if (_auth.currentUser?.id != user.id) return;

      if (row != null) {
        final meta = user.userMetadata ?? <String, dynamic>{};
        _currentUser = UserModel(
          name: (row['name'] as String?) ?? (meta['name'] as String?) ?? 'User',
          email: (row['email'] as String?) ?? user.email ?? '',
          monthlyBudget: (row['monthly_budget'] as num?)?.toDouble() ??
              (meta['monthlyBudget'] as num?)?.toDouble(),
        );
        lastError = null;
        notifyListeners();
      } else {
        await _upsertProfile(
          userId: user.id,
          name: _currentUser?.name ?? 'User',
          email: user.email ?? '',
          monthlyBudget: _currentUser?.monthlyBudget,
        );
      }
    } catch (e) {
      lastError = 'Could not load profile: $e';
      debugPrint(lastError);
      notifyListeners();
    }
  }

  Future<void> _upsertProfile({
    required String userId,
    required String name,
    required String email,
    double? monthlyBudget,
  }) async {
    await _client.from('profiles').upsert({
      'id': userId,
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'monthly_budget': monthlyBudget,
    }, onConflict: 'id');
  }

  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
    double? monthlyBudget,
  }) async {
    try {
      final normalizedEmail = email.trim().toLowerCase();
      final trimmedName = name.trim();
      final res = await _auth.signUp(
        email: normalizedEmail,
        password: password,
        data: {
          'name': trimmedName,
          'monthlyBudget': monthlyBudget,
        },
      );

      // No session means Supabase is waiting for the user to confirm their email.
      if (res.session == null) {
        return 'Account created. Please confirm your email, then log in.';
      }

      _applyUser(res.user);
      final user = res.user;
      if (user != null) {
        _profileLoadedForUserId = user.id;
        try {
          await _upsertProfile(
            userId: user.id,
            name: trimmedName,
            email: normalizedEmail,
            monthlyBudget: monthlyBudget,
          );
          lastError = null;
        } catch (e) {
          lastError = 'Account created, but could not sync profile: $e';
          debugPrint(lastError);
        }
      }
      notifyListeners();
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'Something went wrong. Check your internet connection.';
    }
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _auth.signInWithPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      _applyUser(res.user);
      if (res.user != null) {
        await _loadOrCreateProfile(res.user!);
      }
      notifyListeners();
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'Something went wrong. Check your internet connection.';
    }
  }

  Future<String?> updateProfile({
    required String name,
    double? monthlyBudget,
  }) async {
    final user = _auth.currentUser;
    if (_currentUser == null || user == null) return 'Not signed in.';

    final trimmedName = name.trim();
    final email = user.email ?? _currentUser!.email;

    try {
      final res = await _auth.updateUser(
        UserAttributes(
          data: {
            'name': trimmedName,
            'monthlyBudget': monthlyBudget,
          },
        ),
      );
      await _upsertProfile(
        userId: user.id,
        name: trimmedName,
        email: email,
        monthlyBudget: monthlyBudget,
      );
      _currentUser = UserModel(
        name: trimmedName,
        email: res.user?.email ?? email,
        monthlyBudget: monthlyBudget,
      );
      lastError = null;
      notifyListeners();
      return null;
    } catch (e) {
      lastError = 'Could not update profile: $e';
      debugPrint(lastError);
      notifyListeners();
      return lastError;
    }
  }

  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      debugPrint('logout failed: $e');
    }
    _currentUser = null;
    _profileLoadedForUserId = null;
    lastError = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}