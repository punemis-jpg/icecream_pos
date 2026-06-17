import '../services/super_admin_service.dart';
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/subscription_service.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final AuthService _svc = AuthService();
  AuthStatus _status = AuthStatus.initial;
  AppUser? _user;
  String? _error;

  AuthStatus get status => _status;
  AppUser?   get user   => _user;
  String?    get error  => _error;
  bool get isLoggedIn   => _status == AuthStatus.authenticated && _user != null;
  bool get isLoading    => _status == AuthStatus.loading;

  Future<void> checkSession() async {
    _status = AuthStatus.loading; notifyListeners();
    try {
      _user = await _svc.getCurrentAppUser();
      _status = _user != null
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated;
    } catch (_) {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> register({
    required String email,
    required String password,
    required String name,
    required String businessName,
    required String mobile,
    String shopAddress = '',
  }) async {
    _status = AuthStatus.loading; _error = null; notifyListeners();
    try {
      _user = await _svc.registerWithEmail(
        email: email, password: password,
        name: name, businessName: businessName,
        mobile: mobile, shopAddress: shopAddress,
      );
      _status = AuthStatus.authenticated;
      SuperAdminService().registerUser(_user!);
      notifyListeners(); return true;
    } catch (e) {
      _error = e.toString(); _status = AuthStatus.error;
      notifyListeners(); return false;
    }
  }

  Future<bool> login({required String email, required String password}) async {
    _status = AuthStatus.loading; _error = null; notifyListeners();
    try {
      _user = await _svc.loginWithEmail(email: email, password: password);
      _status = AuthStatus.authenticated;
      SuperAdminService().registerUser(_user!);
      notifyListeners(); return true;
    } catch (e) {
      _error = e.toString(); _status = AuthStatus.error;
      notifyListeners(); return false;
    }
  }

  String? _verificationId;
  Future<void> sendOTP({
    required String mobile,
    required Function() onSent,
    required Function(String) onError,
  }) async {
    _status = AuthStatus.loading; notifyListeners();
    await _svc.sendOTP(
      mobile: mobile,
      onCodeSent: (vid) {
        _verificationId = vid;
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        onSent();
      },
      onError: (e) {
        _error = e; _status = AuthStatus.error;
        notifyListeners(); onError(e);
      },
    );
  }

  Future<bool> verifyOTP({
    required String otp,
    required String name,
    required String businessName,
  }) async {
    if (_verificationId == null) return false;
    _status = AuthStatus.loading; notifyListeners();
    try {
      _user = await _svc.verifyOTP(
        verificationId: _verificationId!, smsCode: otp,
        name: name, businessName: businessName,
      );
      _status = AuthStatus.authenticated;
      SuperAdminService().registerUser(_user!);
      notifyListeners(); return true;
    } catch (e) {
      _error = e.toString(); _status = AuthStatus.error;
      notifyListeners(); return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    try { await _svc.resetPassword(email); return true; }
    catch (e) { _error = e.toString(); notifyListeners(); return false; }
  }

  Future<void> logout() async {
    await _svc.signOut();
    _user = null; _status = AuthStatus.unauthenticated; notifyListeners();
  }

  void updateUser(AppUser user) {
    _user = user;
    _svc.updateUser(user);
    notifyListeners();
  }

  bool canUse(String feature) {
    if (_user == null) return false;
    return SubscriptionService.canAccess(
      tier: _user!.subscriptionTier,
      expiry: _user!.subscriptionExpiry,
      feature: feature,
    );
  }
}