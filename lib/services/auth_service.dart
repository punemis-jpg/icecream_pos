import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/models.dart';

class AuthService {
  static AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;

  Future<AppUser> registerWithEmail({
    required String email,
    required String password,
    required String name,
    required String businessName,
    required String mobile,
    String shopAddress = '',
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final user = AppUser(
      uid: DateTime.now().millisecondsSinceEpoch.toString(),
      email: email,
      name: name,
      businessName: businessName,
      mobile: mobile,
      shopAddress: shopAddress,
      subscriptionTier: SubscriptionTier.pro,
      subscriptionExpiry: DateTime.now().add(const Duration(days: 14)),
      isYearly: false,
      role: 'owner',
      createdAt: DateTime.now(),
    );
    _currentUser = user;
    await _persist(user);
    return user;
  }

  Future<AppUser> loginWithEmail({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));
    // Try returning saved user if email matches
    final saved = await _loadSaved();
    if (saved != null && saved.email == email) {
      _currentUser = saved;
      return saved;
    }
    final user = AppUser(
      uid: 'user_${email.hashCode.abs()}',
      email: email,
      name: 'Owner',
      businessName: 'My Shop',
      mobile: '9999999999',
      shopAddress: '',
      subscriptionTier: SubscriptionTier.pro,
      subscriptionExpiry: DateTime.now().add(const Duration(days: 14)),
      isYearly: false,
      role: 'owner',
      createdAt: DateTime.now(),
    );
    _currentUser = user;
    await _persist(user);
    return user;
  }

  Future<AppUser?> getCurrentAppUser() async {
    if (_currentUser != null) return _currentUser;
    return _loadSaved();
  }

  Future<void> updateUser(AppUser user) async {
    _currentUser = user;
    await _persist(user);
  }

  Future<void> resetPassword(String email) async {
    await Future.delayed(const Duration(milliseconds: 400));
  }

  Future<void> signOut() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user');
  }

  Future<void> sendOTP({
    required String mobile,
    required Function(String) onCodeSent,
    required Function(String) onError,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    onCodeSent('dummy-verification-id');
  }

  Future<AppUser> verifyOTP({
    required String verificationId,
    required String smsCode,
    required String name,
    required String businessName,
  }) async {
    final user = AppUser(
      uid: DateTime.now().millisecondsSinceEpoch.toString(),
      email: '',
      name: name,
      businessName: businessName,
      mobile: '',
      shopAddress: '',
      subscriptionTier: SubscriptionTier.pro,
      subscriptionExpiry: DateTime.now().add(const Duration(days: 14)),
      isYearly: false,
      role: 'owner',
      createdAt: DateTime.now(),
    );
    _currentUser = user;
    await _persist(user);
    return user;
  }

  Future<void> updateSubscription({
    required String uid,
    required SubscriptionTier tier,
    required bool isYearly,
    required DateTime expiry,
  }) async {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(
        subscriptionTier: tier,
        subscriptionExpiry: expiry,
        isYearly: isYearly,
      );
      await _persist(_currentUser!);
    }
  }

  Future<void> _persist(AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user', jsonEncode(user.toMap()));
  }

  Future<AppUser?> _loadSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('current_user');
      if (raw == null) return null;
      return AppUser.fromMap(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}