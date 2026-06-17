
# =================================================================
#  POS MANAGEMENT SYSTEM — COMPLETE UPDATE SCRIPT
#  Save as: C:\projects\icecream_pos\update_all.ps1
#  Run: cd C:\projects\icecream_pos ; .\update_all.ps1
# =================================================================
Set-Location "C:\projects\icecream_pos"

function W([string]$path, [string]$content) {
    $dir = Split-Path $path
    if ($dir -and !(Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
    [System.IO.File]::WriteAllText($path, $content, [System.Text.UTF8Encoding]::new($false))
    Write-Host "  OK  $path"
}

Write-Host ""; Write-Host "Starting POS Management System update..."; Write-Host ""

# =================================================================
# FILE 1: lib/main.dart — rename title
# =================================================================
W "lib\main.dart" @'
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/pos_provider.dart';
import 'providers/language_provider.dart';
import 'config/app_theme.dart';
import 'screens/splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => PosProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: const POSApp(),
    ),
  );
}

class POSApp extends StatelessWidget {
  const POSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'POS Management System',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      home: const SplashScreen(),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
          child: child!,
        );
      },
    );
  }
}
'@

# =================================================================
# FILE 2: android/app/src/main/AndroidManifest.xml — rename label
# =================================================================
$mf = Get-Content "android\app\src\main\AndroidManifest.xml" -Raw
$mf = $mf -replace 'android:label="[^"]*"', 'android:label="POS Management"'
W "android\app\src\main\AndroidManifest.xml" $mf

# =================================================================
# FILE 3: lib/models/models.dart — complete rewrite
#   Changes: AppUser gets shopAddress + logoPath fields + copyWith
#            MenuItem gets gstRate
#            MenuCategory added
#            OrderItem gets itemGstRate
# =================================================================
W "lib\models\models.dart" @'
import 'package:flutter/material.dart';

// ─── Enums ──────────────────────────────────────────────────────
enum ItemSize     { full, half }
enum DiscountType { percent, flat }
enum OrderStatus  { pending, preparing, ready, served }
enum SubscriptionTier { free, basic, pro, enterprise }

// ─── MenuCategory ────────────────────────────────────────────────
class MenuCategory {
  final String id;
  String name, emoji;
  int colorValue;

  MenuCategory({
    required this.id,
    required this.name,
    required this.emoji,
    this.colorValue = 0xFFE8943A,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'name': name, 'emoji': emoji, 'colorValue': colorValue,
  };

  factory MenuCategory.fromMap(Map<String, dynamic> m) => MenuCategory(
    id: m['id'] as String,
    name: m['name'] as String,
    emoji: m['emoji'] as String,
    colorValue: (m['colorValue'] as int?) ?? 0xFFE8943A,
  );
}

// ─── MenuItem ─────────────────────────────────────────────────────
class MenuItem {
  final String id;
  String name, description, category, emoji;
  double priceF, priceH, gstRate;
  bool isAvailable;

  MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.priceF,
    required this.priceH,
    required this.category,
    required this.emoji,
    required this.isAvailable,
    this.gstRate = 5.0,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'name': name, 'description': description,
    'priceF': priceF, 'priceH': priceH, 'category': category,
    'emoji': emoji, 'isAvailable': isAvailable, 'gstRate': gstRate,
  };

  factory MenuItem.fromMap(Map<String, dynamic> m) => MenuItem(
    id: m['id'] as String,
    name: m['name'] as String,
    description: m['description'] as String,
    priceF: (m['priceF'] as num).toDouble(),
    priceH: (m['priceH'] as num).toDouble(),
    category: m['category'] as String,
    emoji: m['emoji'] as String,
    isAvailable: (m['isAvailable'] as bool?) ?? true,
    gstRate: (m['gstRate'] as num?)?.toDouble() ?? 5.0,
  );
}

// ─── AppUser ──────────────────────────────────────────────────────
// All fields match auth_service.dart exactly
class AppUser {
  final String uid;
  final String email;
  final String name;
  final String businessName;
  final String mobile;
  final String shopAddress;   // ← new: entered at registration
  final String? logoPath;     // ← new: set from admin panel
  SubscriptionTier subscriptionTier;
  DateTime? subscriptionExpiry;
  final bool isYearly;
  final String role;
  final DateTime createdAt;

  AppUser({
    required this.uid,
    required this.email,
    required this.name,
    required this.businessName,
    required this.mobile,
    this.shopAddress = '',
    this.logoPath,
    this.subscriptionTier = SubscriptionTier.free,
    this.subscriptionExpiry,
    this.isYearly = false,
    this.role = 'owner',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Alias used by existing code
  String get id => uid;
  SubscriptionTier get plan => subscriptionTier;

  AppUser copyWith({
    String? name,
    String? businessName,
    String? email,
    String? mobile,
    String? shopAddress,
    String? logoPath,
    SubscriptionTier? subscriptionTier,
    DateTime? subscriptionExpiry,
    bool? isYearly,
    String? role,
  }) => AppUser(
    uid: uid,
    email: email ?? this.email,
    name: name ?? this.name,
    businessName: businessName ?? this.businessName,
    mobile: mobile ?? this.mobile,
    shopAddress: shopAddress ?? this.shopAddress,
    logoPath: logoPath ?? this.logoPath,
    subscriptionTier: subscriptionTier ?? this.subscriptionTier,
    subscriptionExpiry: subscriptionExpiry ?? this.subscriptionExpiry,
    isYearly: isYearly ?? this.isYearly,
    role: role ?? this.role,
    createdAt: createdAt,
  );

  Map<String, dynamic> toMap() => {
    'uid': uid, 'email': email, 'name': name,
    'businessName': businessName, 'mobile': mobile,
    'shopAddress': shopAddress, 'logoPath': logoPath,
    'subscriptionTier': subscriptionTier.name,
    'subscriptionExpiry': subscriptionExpiry?.toIso8601String(),
    'isYearly': isYearly, 'role': role,
    'createdAt': createdAt.toIso8601String(),
  };

  factory AppUser.fromMap(Map<String, dynamic> m) => AppUser(
    uid: (m['uid'] ?? m['id'] ?? '') as String,
    email: (m['email'] ?? '') as String,
    name: (m['name'] ?? '') as String,
    businessName: (m['businessName'] ?? '') as String,
    mobile: (m['mobile'] ?? '') as String,
    shopAddress: (m['shopAddress'] ?? '') as String,
    logoPath: m['logoPath'] as String?,
    subscriptionTier: SubscriptionTier.values.firstWhere(
      (t) => t.name == m['subscriptionTier'],
      orElse: () => SubscriptionTier.free,
    ),
    subscriptionExpiry: m['subscriptionExpiry'] != null
        ? DateTime.tryParse(m['subscriptionExpiry'] as String)
        : null,
    isYearly: (m['isYearly'] as bool?) ?? false,
    role: (m['role'] ?? 'owner') as String,
    createdAt: m['createdAt'] != null
        ? (DateTime.tryParse(m['createdAt'] as String) ?? DateTime.now())
        : DateTime.now(),
  );
}

// ─── OrderItem ────────────────────────────────────────────────────
class OrderItem {
  final String menuItemId;
  final String name;
  final String emoji;
  final ItemSize size;
  final double price;
  final double itemGstRate;
  int qty;
  String? note;

  OrderItem({
    required this.menuItemId,
    required this.name,
    required this.emoji,
    required this.size,
    required this.price,
    required this.qty,
    this.itemGstRate = 5.0,
    this.note,
  });

  double get total => price * qty;
  String get sizeLabel => size == ItemSize.full ? 'Full' : 'Half';

  Map<String, dynamic> toMap() => {
    'menuItemId': menuItemId, 'name': name, 'emoji': emoji,
    'size': size.name, 'price': price, 'qty': qty,
    'itemGstRate': itemGstRate, 'note': note,
  };

  factory OrderItem.fromMap(Map<String, dynamic> m) => OrderItem(
    menuItemId: m['menuItemId'] as String,
    name: m['name'] as String,
    emoji: m['emoji'] as String,
    size: m['size'] == 'full' ? ItemSize.full : ItemSize.half,
    price: (m['price'] as num).toDouble(),
    qty: m['qty'] as int,
    itemGstRate: (m['itemGstRate'] as num?)?.toDouble() ?? 5.0,
    note: m['note'] as String?,
  );
}

// ─── Discount ─────────────────────────────────────────────────────
class Discount {
  final double value;
  final DiscountType type;
  const Discount({required this.value, required this.type});

  double calculate(double subtotal) {
    if (type == DiscountType.percent) return subtotal * (value / 100);
    return value.clamp(0, subtotal);
  }

  String get label => type == DiscountType.percent ? '$value%' : '₹$value flat';
  Map<String, dynamic> toMap() => {'value': value, 'type': type.name};
}

// ─── PosOrder ─────────────────────────────────────────────────────
class PosOrder {
  final String id;
  final String tableNo;
  final String? custName;
  final String? custMobile;
  final List<OrderItem> items;
  final Discount? discount;
  final double subtotal;
  final double discountAmt;
  final double gst;
  final double grandTotal;
  OrderStatus status;
  final DateTime createdAt;
  String? placedAt;

  PosOrder({
    required this.id, required this.tableNo,
    this.custName, this.custMobile,
    required this.items, this.discount,
    required this.subtotal, required this.discountAmt,
    required this.gst, required this.grandTotal,
    required this.status, required this.createdAt, this.placedAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'tableNo': tableNo,
    'custName': custName, 'custMobile': custMobile,
    'items': items.map((i) => i.toMap()).toList(),
    'discount': discount?.toMap(),
    'subtotal': subtotal, 'discountAmt': discountAmt,
    'gst': gst, 'grandTotal': grandTotal,
    'status': status.name,
    'createdAt': createdAt.toIso8601String(),
    'placedAt': placedAt,
  };
}

// ─── Customer ─────────────────────────────────────────────────────
class Customer {
  final String id;
  String name;
  final String mobile;
  int orderCount;
  double totalSpend;
  DateTime lastVisit;
  List<String> orderIds;

  Customer({
    required this.id, required this.name, required this.mobile,
    required this.orderCount, required this.totalSpend,
    required this.lastVisit, required this.orderIds,
  });

  factory Customer.fromMap(Map<String, dynamic> m) => Customer(
    id: m['id'] as String,
    name: m['name'] as String,
    mobile: m['mobile'] as String,
    orderCount: (m['orderCount'] as int?) ?? 0,
    totalSpend: (m['totalSpend'] as num?)?.toDouble() ?? 0,
    lastVisit: DateTime.parse(
      (m['lastVisit'] as String?) ?? DateTime.now().toIso8601String()),
    orderIds: List<String>.from((m['orderIds'] as List?) ?? []),
  );

  Map<String, dynamic> toMap() => {
    'id': id, 'name': name, 'mobile': mobile,
    'orderCount': orderCount, 'totalSpend': totalSpend,
    'lastVisit': lastVisit.toIso8601String(),
    'orderIds': orderIds,
  };
}
'@

# =================================================================
# FILE 4: lib/services/auth_service.dart — add shopAddress, persist
# =================================================================
W "lib\services\auth_service.dart" @'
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
'@

# =================================================================
# FILE 5: lib/providers/auth_provider.dart — add shopAddress to register
# =================================================================
W "lib\providers\auth_provider.dart" @'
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
      _status = AuthStatus.authenticated; notifyListeners(); return true;
    } catch (e) {
      _error = e.toString(); _status = AuthStatus.error;
      notifyListeners(); return false;
    }
  }

  Future<bool> login({required String email, required String password}) async {
    _status = AuthStatus.loading; _error = null; notifyListeners();
    try {
      _user = await _svc.loginWithEmail(email: email, password: password);
      _status = AuthStatus.authenticated; notifyListeners(); return true;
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
      _status = AuthStatus.authenticated; notifyListeners(); return true;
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
'@

# =================================================================
# FILE 6: lib/providers/pos_provider.dart — gstRate per item, custom cats, admin pin, logo
# =================================================================
W "lib\providers\pos_provider.dart" @'
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/models.dart';

class PosProvider extends ChangeNotifier {

  // ── Menu items ───────────────────────────────────────────────
  final List<MenuItem> _menuItems = _defaultMenu();
  List<MenuItem> get menuItems => _menuItems;
  List<MenuItem> get availableItems =>
      _menuItems.where((i) => i.isAvailable).toList();

  // ── Custom categories ────────────────────────────────────────
  final List<MenuCategory> _customCats = [];
  List<MenuCategory> get customCategories => _customCats;

  void addCategory(MenuCategory c) {
    _customCats.add(c); _save(); notifyListeners();
  }
  void updateCategory(MenuCategory c) {
    final i = _customCats.indexWhere((x) => x.id == c.id);
    if (i >= 0) { _customCats[i] = c; _save(); notifyListeners(); }
  }
  void deleteCategory(String id) {
    _customCats.removeWhere((c) => c.id == id); _save(); notifyListeners();
  }

  // ── Cart ─────────────────────────────────────────────────────
  final Map<String, OrderItem> _cart = {};
  List<OrderItem> get cartItems => _cart.values.toList();
  int get cartCount => _cart.values.fold(0, (s, i) => s + i.qty);

  String _selectedTable = 'T1';
  String? _custName, _custMobile;
  Discount? _discount;

  String? get custName    => _custName;
  String? get custMobile  => _custMobile;
  String  get selectedTable => _selectedTable;
  Discount? get discount  => _discount;

  // ── Orders ───────────────────────────────────────────────────
  final List<PosOrder> _newOrders        = [];
  final List<PosOrder> _preparingOrders  = [];
  final List<PosOrder> _readyOrders      = [];
  final List<PosOrder> _allOrders        = [];
  final List<Customer> _customers        = [];

  List<PosOrder> get newOrders        => _newOrders;
  List<PosOrder> get preparingOrders  => _preparingOrders;
  List<PosOrder> get readyOrders      => _readyOrders;
  List<PosOrder> get allOrders        => _allOrders;
  List<Customer> get customers        => _customers;
  int get kitchenPending => _newOrders.length + _preparingOrders.length;

  // ── Admin settings ───────────────────────────────────────────
  String _adminPin = '1234';
  String get adminPin => _adminPin;
  bool verifyAdminPin(String pin) => pin == _adminPin;
  void setAdminPin(String pin) { _adminPin = pin; _save(); notifyListeners(); }

  String? _logoPath;
  String? get logoPath => _logoPath;
  void setLogoPath(String? p) { _logoPath = p; _save(); notifyListeners(); }

  // ── Persistence ──────────────────────────────────────────────
  Future<void> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _adminPin = prefs.getString('admin_pin') ?? '1234';
      _logoPath = prefs.getString('logo_path');

      final cj = prefs.getString('custom_cats');
      if (cj != null) {
        final list = jsonDecode(cj) as List;
        _customCats
          ..clear()
          ..addAll(list.map(
            (x) => MenuCategory.fromMap(Map<String, dynamic>.from(x as Map))));
      }

      final mj = prefs.getString('menu_items');
      if (mj != null) {
        final list = jsonDecode(mj) as List;
        _menuItems
          ..clear()
          ..addAll(list.map(
            (x) => MenuItem.fromMap(Map<String, dynamic>.from(x as Map))));
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('admin_pin', _adminPin);
      if (_logoPath != null) await prefs.setString('logo_path', _logoPath!);
      await prefs.setString('custom_cats',
        jsonEncode(_customCats.map((c) => c.toMap()).toList()));
      await prefs.setString('menu_items',
        jsonEncode(_menuItems.map((i) => i.toMap()).toList()));
    } catch (_) {}
  }

  // ── Menu CRUD ────────────────────────────────────────────────
  void addMenuItem(MenuItem item) {
    _menuItems.add(item); _save(); notifyListeners();
  }
  void updateMenuItem(MenuItem item) {
    final i = _menuItems.indexWhere((m) => m.id == item.id);
    if (i >= 0) { _menuItems[i] = item; _save(); notifyListeners(); }
  }
  void deleteMenuItem(String id) {
    _menuItems.removeWhere((m) => m.id == id); _save(); notifyListeners();
  }

  // ── Cart ops ─────────────────────────────────────────────────
  void addToCart(MenuItem item, ItemSize size) {
    final key = '${item.id}_${size.name}';
    final price = size == ItemSize.full ? item.priceF : item.priceH;
    if (_cart.containsKey(key)) {
      _cart[key]!.qty++;
    } else {
      _cart[key] = OrderItem(
        menuItemId: item.id, name: item.name, emoji: item.emoji,
        size: size, price: price, qty: 1, itemGstRate: item.gstRate,
      );
    }
    notifyListeners();
  }

  void changeQty(String key, int delta) {
    if (!_cart.containsKey(key)) return;
    _cart[key]!.qty += delta;
    if (_cart[key]!.qty <= 0) _cart.remove(key);
    notifyListeners();
  }

  void clearCart()                                        { _cart.clear(); _discount = null; notifyListeners(); }
  void setCustomer({String? name, String? mobile})       { _custName = name; _custMobile = mobile; notifyListeners(); }
  void setTable(String t)                                { _selectedTable = t; notifyListeners(); }
  void setDiscount(double v, DiscountType t)             { _discount = Discount(value: v, type: t); notifyListeners(); }
  void clearDiscount()                                   { _discount = null; notifyListeners(); }

  // ── Totals — per-item weighted GST ──────────────────────────
  double get subtotal    => _cart.values.fold(0, (s, i) => s + i.total);
  double get discountAmt => _discount?.calculate(subtotal) ?? 0;
  double get taxable     => subtotal - discountAmt;

  double get gst {
    if (subtotal == 0) return 0;
    double total = 0;
    for (final item in _cart.values) {
      final share = subtotal > 0 ? discountAmt * (item.total / subtotal) : 0;
      total += (item.total - share) * (item.itemGstRate / 100);
    }
    return total;
  }

  double get grandTotal => taxable + gst;

  // ── Place order ──────────────────────────────────────────────
  PosOrder placeOrder() {
    final now = DateTime.now();
    final ts = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final order = PosOrder(
      id: '#${1000 + _allOrders.length + 1}',
      tableNo: _selectedTable,
      custName: _custName,
      custMobile: (_custMobile?.isNotEmpty == true) ? _custMobile : null,
      items: List.from(_cart.values),
      discount: _discount,
      subtotal: subtotal, discountAmt: discountAmt,
      gst: gst, grandTotal: grandTotal,
      status: OrderStatus.pending,
      createdAt: DateTime.now(), placedAt: ts,
    );
    _newOrders.insert(0, order);
    _allOrders.insert(0, order);
    if (order.custMobile != null && order.custMobile!.length == 10) {
      _registerCustomer(order);
    }
    clearCart();
    _custName = null; _custMobile = null;
    notifyListeners();
    return order;
  }

  void moveToPrep(String id) {
    final i = _newOrders.indexWhere((o) => o.id == id);
    if (i < 0) return;
    final o = _newOrders.removeAt(i)..status = OrderStatus.preparing;
    _preparingOrders.insert(0, o); notifyListeners();
  }

  void moveToReady(String id) {
    final i = _preparingOrders.indexWhere((o) => o.id == id);
    if (i < 0) return;
    final o = _preparingOrders.removeAt(i)..status = OrderStatus.ready;
    _readyOrders.insert(0, o); notifyListeners();
  }

  void serveOrder(String id) {
    final i = _readyOrders.indexWhere((o) => o.id == id);
    if (i < 0) return;
    _readyOrders[i].status = OrderStatus.served;
    _readyOrders.removeAt(i); notifyListeners();
  }

  void loadOrderForRevision(PosOrder order) {
    _cart.clear();
    for (final item in order.items) {
      final key = '${item.menuItemId}_${item.size.name}';
      _cart[key] = OrderItem(
        menuItemId: item.menuItemId, name: item.name, emoji: item.emoji,
        size: item.size, price: item.price, qty: item.qty,
        itemGstRate: item.itemGstRate, note: item.note,
      );
    }
    _selectedTable = order.tableNo;
    _custName = order.custName; _custMobile = order.custMobile;
    _discount = order.discount;
    _newOrders.removeWhere((o)       => o.id == order.id);
    _preparingOrders.removeWhere((o) => o.id == order.id);
    _allOrders.removeWhere((o)       => o.id == order.id);
    notifyListeners();
  }

  void _registerCustomer(PosOrder order) {
    final ei = _customers.indexWhere((c) => c.mobile == order.custMobile);
    if (ei >= 0) {
      _customers[ei].orderCount++;
      _customers[ei].totalSpend += order.grandTotal;
      _customers[ei].lastVisit = DateTime.now();
      _customers[ei].orderIds.add(order.id);
    } else {
      _customers.add(Customer(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: order.custName ?? 'Guest',
        mobile: order.custMobile!,
        orderCount: 1, totalSpend: order.grandTotal,
        lastVisit: DateTime.now(), orderIds: [order.id],
      ));
    }
  }

  PosOrder? orderForTable(String table) {
    final all = [..._newOrders, ..._preparingOrders, ..._readyOrders];
    try { return all.firstWhere((o) => o.tableNo == table); }
    catch (_) { return null; }
  }

  static List<MenuItem> _defaultMenu() => [
    MenuItem(id:'1', name:'Classic Vanilla',    description:'Rich Madagascar vanilla cream',      priceF:89,  priceH:55,  category:'scoop',   emoji:'🍦', isAvailable:true,  gstRate:5),
    MenuItem(id:'2', name:'Choco Fudge',         description:'Dark Belgian chocolate, velvety',    priceF:99,  priceH:60,  category:'scoop',   emoji:'🍫', isAvailable:true,  gstRate:5),
    MenuItem(id:'3', name:'Mango Tango',         description:'Alphonso mango, fresh and tropical', priceF:109, priceH:65,  category:'scoop',   emoji:'🥭', isAvailable:true,  gstRate:5),
    MenuItem(id:'4', name:'Strawberry Dream',    description:'Real strawberry chunks',             priceF:99,  priceH:60,  category:'scoop',   emoji:'🍓', isAvailable:true,  gstRate:5),
    MenuItem(id:'5', name:'Blueberry Bliss',     description:'Wild blueberry swirl',               priceF:115, priceH:70,  category:'scoop',   emoji:'🫐', isAvailable:true,  gstRate:5),
    MenuItem(id:'6', name:'Royal Sundae',        description:'3 scoops, hot fudge, whipped cream', priceF:229, priceH:145, category:'sundae',  emoji:'🍧', isAvailable:true,  gstRate:5),
    MenuItem(id:'7', name:'Berry Blast Sundae',  description:'Mixed berry compote and granola',    priceF:199, priceH:125, category:'sundae',  emoji:'🍓', isAvailable:true,  gstRate:5),
    MenuItem(id:'8', name:'Choco Shake',         description:'Thick Belgian chocolate milkshake',  priceF:159, priceH:99,  category:'shake',   emoji:'🥤', isAvailable:true,  gstRate:5),
    MenuItem(id:'9', name:'Vanilla Shake',       description:'Classic creamy vanilla milkshake',   priceF:149, priceH:89,  category:'shake',   emoji:'🍦', isAvailable:false, gstRate:5),
    MenuItem(id:'10',name:'Mango Shake',         description:'Fresh Alphonso mango smoothie',      priceF:169, priceH:105, category:'shake',   emoji:'🥭', isAvailable:true,  gstRate:5),
    MenuItem(id:'11',name:'Waffle Cone Delight', description:'Crispy waffle plus 2 scoops',        priceF:179, priceH:110, category:'waffle',  emoji:'🧇', isAvailable:true,  gstRate:5),
    MenuItem(id:'12',name:'Hot Fudge Sauce',     description:'Warm Belgian chocolate sauce',       priceF:49,  priceH:30,  category:'topping', emoji:'🍫', isAvailable:true,  gstRate:5),
    MenuItem(id:'13',name:'Rainbow Sprinkles',   description:'Colorful sugar sprinkles',           priceF:29,  priceH:20,  category:'topping', emoji:'🌈', isAvailable:true,  gstRate:5),
    MenuItem(id:'14',name:'Blueberry Compote',   description:'Fresh blueberry drizzle',            priceF:59,  priceH:35,  category:'topping', emoji:'🫐', isAvailable:true,  gstRate:5),
  ];
}
'@

# =================================================================
# FILE 7: lib/widgets/invoice_widget.dart — remove email, show shop address
# =================================================================
W "lib\widgets\invoice_widget.dart" @'
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../config/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/pos_provider.dart';
import '../services/whatsapp_service.dart';
import '../services/bluetooth_print_service.dart';

class InvoiceWidget {
  static void show(BuildContext context, PosOrder order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _InvoiceSheet(order: order),
    );
  }
}

class _InvoiceSheet extends StatelessWidget {
  final PosOrder order;
  const _InvoiceSheet({required this.order});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(children: [
        Container(
          width: 40, height: 4,
          margin: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.border, borderRadius: BorderRadius.circular(2)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: Row(children: [
            Text('🧾  Invoice ${order.id}',
              style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.chocolate)),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
          ]),
        ),
        Expanded(child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _InvoicePaper(order: order),
        )),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          decoration: BoxDecoration(
            color: Colors.white,
            border: const Border(top: BorderSide(color: AppColors.border)),
            boxShadow: [BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10, offset: const Offset(0, -3))],
          ),
          child: Row(children: [
            Expanded(child: _ActionBtn(
              icon: Icons.print_outlined, label: 'Thermal',
              color: AppColors.sky,
              onTap: () => BluetoothPrintService.instance.printInvoice(order, context),
            )),
            const SizedBox(width: 8),
            Expanded(child: _ActionBtn(
              icon: Icons.picture_as_pdf_outlined, label: 'PDF/Print',
              color: AppColors.muted,
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Use PDF plugin in production'))),
            )),
            const SizedBox(width: 8),
            Expanded(child: _ActionBtn(
              icon: Icons.chat_outlined, label: 'WhatsApp',
              color: const Color(0xFF25D366),
              onTap: () {
                if (order.custMobile == null || order.custMobile!.length != 10) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('No valid mobile for this order'),
                    backgroundColor: AppColors.danger));
                  return;
                }
                WhatsAppService.sendInvoice(order: order);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Opening WhatsApp…'),
                  backgroundColor: Color(0xFF25D366)));
              },
            )),
          ]),
        ),
      ]),
    );
  }
}

class _InvoicePaper extends StatelessWidget {
  final PosOrder order;
  const _InvoicePaper({required this.order});

  @override
  Widget build(BuildContext context) {
    // Read business info from auth — show shop address, NO email
    final user    = context.read<AuthProvider>().user;
    final pos     = context.read<PosProvider>();
    final now     = DateTime.now();
    final bizName  = user?.businessName ?? 'POS Management';
    final shopAddr = (user?.shopAddress ?? '').trim();
    final logoPath = user?.logoPath?.isNotEmpty == true
        ? user!.logoPath
        : pos.logoPath?.isNotEmpty == true
            ? pos.logoPath
            : null;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // ── Shop header ───────────────────────────────────────
        Center(child: Column(children: [
          if (logoPath != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Image.asset(logoPath, height: 60,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.store, size: 48, color: AppColors.caramel)))
          else
            const Text('🏪', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 4),
          Text(
            bizName.toUpperCase(),
            style: const TextStyle(
              fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 1.2),
          ),
          if (shopAddr.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              shopAddr,
              style: const TextStyle(color: AppColors.muted, fontSize: 10),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ])),

        const SizedBox(height: 12),
        _Div(),

        // ── Order meta ────────────────────────────────────────
        _Row('Bill No:', order.id, bold: true),
        _Row('Table:', order.tableNo),
        _Row('Date:', '${now.day}/${now.month}/${now.year}'),
        _Row('Time:',
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}'),
        if (order.custName?.isNotEmpty == true)
          _Row('Customer:', order.custName!, bold: true),
        if (order.custMobile?.isNotEmpty == true)
          _Row('Mobile:', order.custMobile!),

        _Div(),

        // ── Column headers ────────────────────────────────────
        const Row(children: [
          Expanded(flex: 4, child: Text('Item',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11))),
          Expanded(child: Text('Qty',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11))),
          Expanded(child: Text('Rate',
            textAlign: TextAlign.right,
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11))),
          Expanded(child: Text('Amt',
            textAlign: TextAlign.right,
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11))),
        ]),
        _Div(),

        // ── Line items ────────────────────────────────────────
        ...order.items.map((it) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            Expanded(flex: 4, child: Text(
              '${it.emoji} ${it.name} (${it.sizeLabel})',
              style: const TextStyle(fontSize: 12, color: AppColors.chocolate))),
            Expanded(child: Text('${it.qty}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
            Expanded(child: Text('₹${it.price.toStringAsFixed(0)}',
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 12, color: AppColors.muted))),
            Expanded(child: Text('₹${it.total.toStringAsFixed(0)}',
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
          ]),
        )),
        _Div(),

        // ── Totals ────────────────────────────────────────────
        _Row('Subtotal:', '₹${order.subtotal.toStringAsFixed(2)}'),
        if (order.discountAmt > 0)
          _Row('Discount (${order.discount?.label ?? ""}):', '-₹${order.discountAmt.toStringAsFixed(2)}',
            color: AppColors.danger),
        _Row('GST:', '₹${order.gst.toStringAsFixed(2)}'),
        _Div(),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('TOTAL',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          Text('₹${order.grandTotal.toStringAsFixed(2)}',
            style: const TextStyle(
              fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.caramel)),
        ]),
        _Div(),

        // ── Footer — NO email ─────────────────────────────────
        const Center(child: Column(children: [
          SizedBox(height: 8),
          Text(''Thank you for visiting!'! 🙏',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          SizedBox(height: 4),
          Text('Please visit again!',
            style: TextStyle(color: AppColors.muted, fontSize: 11)),
          SizedBox(height: 4),
          Text('Powered by POS Management System',
            style: TextStyle(color: AppColors.border, fontSize: 9)),
        ])),
      ]),
    );
  }
}

class _Div extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(children: List.generate(40, (i) => Expanded(
      child: Container(
        height: 1,
        color: i % 2 == 0 ? AppColors.border : Colors.transparent)))));
}

class _Row extends StatelessWidget {
  final String l, r; final bool bold; final Color? color;
  const _Row(this.l, this.r, {this.bold = false, this.color});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(l, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
      Text(r, style: TextStyle(
        fontSize: 12,
        fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
        color: color ?? AppColors.chocolate)),
    ]));
}

class _ActionBtn extends StatelessWidget {
  final IconData icon; final String label; final Color color; final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.label, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(label,
          style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
      ]),
    ),
  );
}
'@

# =================================================================
# FILE 8: lib/screens/auth/register_screen.dart — add shopAddress step
# =================================================================
W "lib\screens\auth\register_screen.dart" @'
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../config/app_theme.dart';
import '../main_scaffold.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey        = GlobalKey<FormState>();
  final _nameCtrl       = TextEditingController();
  final _bizCtrl        = TextEditingController();
  final _addrCtrl       = TextEditingController(); // ← shop address
  final _mobileCtrl     = TextEditingController();
  final _emailCtrl      = TextEditingController();
  final _passCtrl       = TextEditingController();
  final _confPassCtrl   = TextEditingController();
  bool _obscure         = true;
  bool _obscureConf     = true;
  bool _agreedTerms     = false;
  int _step             = 0; // 0=personal 1=business 2=account

  static const _stepLabels = ['Personal', 'Business', 'Account'];

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.sidebarBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context)),
        title: Text('Create Account',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(children: [

            // Step indicator
            Row(children: List.generate(3, (i) => Expanded(child: Column(children: [
              Container(
                height: 4,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: i <= _step ? AppColors.caramel : Colors.white24,
                  borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 4),
              Text(_stepLabels[i],
                style: TextStyle(
                  fontSize: 9, fontWeight: FontWeight.w700,
                  color: i <= _step ? AppColors.caramel : Colors.white38)),
            ])))),
            const SizedBox(height: 24),

            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2), blurRadius: 24)],
              ),
              child: Form(
                key: _formKey,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

                  Text(
                    _step == 0 ? 'Personal Details'
                      : _step == 1 ? 'Business Info'
                      : 'Create Account',
                    style: Theme.of(context).textTheme.displaySmall),
                  Text(
                    _step == 0 ? 'Tell us about yourself'
                      : _step == 1 ? 'Your business details'
                      : 'Set up your login',
                    style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                  const SizedBox(height: 22),

                  // ── Step 0: Personal ──────────────────────
                  if (_step == 0) ...[
                    _field(lang.t('name'), _nameCtrl,
                      icon: Icons.person_outline,
                      validator: (v) => v!.length >= 2 ? null : 'Enter your name'),
                    const SizedBox(height: 12),
                    _field(lang.t('mobile'), _mobileCtrl,
                      icon: Icons.phone_outlined,
                      type: TextInputType.phone, prefixText: '+91 ',
                      validator: (v) => v!.length == 10 ? null : '10-digit number required'),
                  ]

                  // ── Step 1: Business ──────────────────────
                  else if (_step == 1) ...[
                    _field(lang.t('business_name'), _bizCtrl,
                      icon: Icons.store_outlined,
                      validator: (v) => v!.length >= 2 ? null : 'Enter business name'),
                    const SizedBox(height: 12),
                    // Shop address — shown on invoice
                    _field('Shop Address', _addrCtrl,
                      icon: Icons.location_on_outlined,
                      maxLines: 2,
                      hint: 'e.g. 12, MG Road, Pune - 411001',
                      validator: (v) => v!.length >= 5
                          ? null : 'Enter your full shop address (shown on bills)'),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Business Type',
                        prefixIcon: Icon(Icons.category_outlined, size: 20)),
                      items: [
                        'Ice Cream Parlour', 'Café', 'Restaurant',
                        'Food Truck', 'Kiosk', 'Other',
                      ].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                      onChanged: (_) {},
                      validator: (v) => v != null ? null : 'Select type',
                    ),
                  ]

                  // ── Step 2: Account ───────────────────────
                  else ...[
                    _field(lang.t('email'), _emailCtrl,
                      icon: Icons.email_outlined,
                      type: TextInputType.emailAddress,
                      validator: (v) => v!.contains('@') ? null : 'Valid email required'),
                    const SizedBox(height: 12),
                    _field(lang.t('password'), _passCtrl,
                      icon: Icons.lock_outline, obscure: _obscure,
                      suffix: IconButton(
                        icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, size: 20),
                        onPressed: () => setState(() => _obscure = !_obscure)),
                      validator: (v) => v!.length >= 6 ? null : 'Min 6 characters'),
                    const SizedBox(height: 12),
                    _field(lang.t('confirm_password'), _confPassCtrl,
                      icon: Icons.lock_outline, obscure: _obscureConf,
                      suffix: IconButton(
                        icon: Icon(_obscureConf ? Icons.visibility_off : Icons.visibility, size: 20),
                        onPressed: () => setState(() => _obscureConf = !_obscureConf)),
                      validator: (v) => v == _passCtrl.text ? null : 'Passwords do not match'),
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: () => setState(() => _agreedTerms = !_agreedTerms),
                      child: Row(children: [
                        Container(
                          width: 20, height: 20,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: _agreedTerms ? AppColors.caramel : AppColors.border,
                              width: 2),
                            borderRadius: BorderRadius.circular(5),
                            color: _agreedTerms ? AppColors.caramel : Colors.transparent),
                          child: _agreedTerms
                              ? const Icon(Icons.check, color: Colors.white, size: 13)
                              : null,
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: RichText(text: const TextSpan(
                          style: TextStyle(color: AppColors.muted, fontSize: 12),
                          children: [
                            TextSpan(text: 'I agree to the '),
                            TextSpan(text: 'Terms of Service',
                              style: TextStyle(
                                color: AppColors.caramel, fontWeight: FontWeight.w700)),
                            TextSpan(text: ' and '),
                            TextSpan(text: 'Privacy Policy',
                              style: TextStyle(
                                color: AppColors.caramel, fontWeight: FontWeight.w700)),
                          ],
                        ))),
                      ]),
                    ),
                  ],

                  if (auth.error != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10)),
                      child: Text(auth.error!,
                        style: const TextStyle(color: AppColors.danger, fontSize: 12)),
                    ),
                  ],

                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: auth.isLoading ? null : _next,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14)),
                    child: auth.isLoading
                        ? const SizedBox(width: 20, height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                        : Text(
                            _step < 2
                                ? 'Continue →'
                                : 'Create Account — Start Free Trial',
                            style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700)),
                  ),

                  if (_step > 0) ...[
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () => setState(() => _step--),
                      child: const Text('← Back',
                        style: TextStyle(color: AppColors.muted))),
                  ],
                ]),
              ),
            ),

            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16)),
              child: Column(children: [
                const Text('🎁  FREE 14-Day Pro Trial',
                  style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                const SizedBox(height: 6),
                Text('All Pro features unlocked — no credit card needed',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
                  textAlign: TextAlign.center),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController ctrl, {
    IconData? icon,
    bool obscure = false,
    Widget? suffix,
    TextInputType? type,
    String? prefixText,
    String? hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      obscureText: obscure,
      keyboardType: type,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon, color: AppColors.muted, size: 20) : null,
        prefixText: prefixText,
        suffixIcon: suffix,
      ),
    );
  }

  void _next() async {
    if (!_formKey.currentState!.validate()) return;
    if (_step < 2) { setState(() => _step++); return; }
    if (!_agreedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please agree to Terms & Privacy Policy')));
      return;
    }
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      email:        _emailCtrl.text.trim(),
      password:     _passCtrl.text,
      name:         _nameCtrl.text.trim(),
      businessName: _bizCtrl.text.trim(),
      mobile:       _mobileCtrl.text.trim(),
      shopAddress:  _addrCtrl.text.trim(),
    );
    if (ok && mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainScaffold()),
        (_) => false,
      );
    }
  }
}
'@

# =================================================================
# FILE 9: lib/screens/admin/admin_screen.dart — PIN gate + 4-tab panel
# =================================================================
New-Item -ItemType Directory -Force "lib\screens\admin" | Out-Null
W "lib\screens\admin\admin_screen.dart" @'
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/pos_provider.dart';
import '../subscription/subscription_screen.dart';
import 'id_management_screen.dart';

// ─── PIN Gate ─────────────────────────────────────────────────────
class AdminPinGate extends StatefulWidget {
  const AdminPinGate({super.key});
  @override State<AdminPinGate> createState() => _AdminPinGateState();
}
class _AdminPinGateState extends State<AdminPinGate> {
  final _ctrl = TextEditingController();
  String? _err;

  @override
  Widget build(BuildContext context) {
    final pos = context.read<PosProvider>();
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('Admin Access'), centerTitle: true,
        backgroundColor: AppColors.chocolate, foregroundColor: Colors.white),
      body: Center(child: Container(
        width: 340,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(
            color: Colors.black.withValues(alpha: 0.08), blurRadius: 20)]),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('🔐', style: TextStyle(fontSize: 52)),
          const SizedBox(height: 12),
          const Text('Admin PIN',
            style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.chocolate)),
          const SizedBox(height: 4),
          const Text('Default PIN: 1234',
            style: TextStyle(fontSize: 11, color: AppColors.muted)),
          const SizedBox(height: 20),
          TextField(
            controller: _ctrl, obscureText: true,
            keyboardType: TextInputType.number, maxLength: 6,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: 16),
            decoration: InputDecoration(
              counterText: '', errorText: _err,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.caramel, width: 2))),
          ),
          const SizedBox(height: 18),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () {
              if (pos.verifyAdminPin(_ctrl.text.trim())) {
                Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const AdminScreen()));
              } else {
                setState(() => _err = 'Incorrect PIN');
              }
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14)),
            child: const Text('Unlock',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          )),
        ]),
      )),
    );
  }
}

// ─── Admin Screen ─────────────────────────────────────────────────
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override State<AdminScreen> createState() => _AdminScreenState();
}
class _AdminScreenState extends State<AdminScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  @override void initState() {
    super.initState(); _tab = TabController(length: 4, vsync: this);
  }
  @override void dispose() { _tab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('⚙️  Admin Panel'),
      backgroundColor: AppColors.chocolate, foregroundColor: Colors.white,
      bottom: TabBar(
        controller: _tab,
        labelColor: Colors.white, unselectedLabelColor: Colors.white54,
        indicatorColor: AppColors.caramel,
        tabs: const [
          Tab(icon: Icon(Icons.person_outline,       size: 18), text: 'Profile'),
          Tab(icon: Icon(Icons.card_membership,       size: 18), text: 'Subscription'),
          Tab(icon: Icon(Icons.receipt_long,          size: 18), text: 'GST/Logo'),
          Tab(icon: Icon(Icons.lock_outline,          size: 18), text: 'Security'),
        ]),
    ),
    body: TabBarView(controller: _tab, children: [
      _ProfileTab(), _SubscriptionTab(), _GstLogoTab(), _SecurityTab(),
    ]),
  );
}

// ─── Shared helpers ───────────────────────────────────────────────
Widget _sec(String t) => Padding(
  padding: const EdgeInsets.only(top: 4, bottom: 10),
  child: Text(t, style: const TextStyle(
    fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.chocolate)));

Widget _info(String l, String v, IconData ic) => ListTile(
  dense: true,
  leading: Icon(ic, color: AppColors.caramel, size: 20),
  title: Text(l, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
  subtitle: Text(v, style: const TextStyle(
    fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.chocolate)));

// ─── Profile Tab ──────────────────────────────────────────────────
class _ProfileTab extends StatelessWidget {
  @override Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const Center(child: Text('Not logged in'));
    return ListView(padding: const EdgeInsets.all(20), children: [
      _sec('Business Info'),
      _info('Name', user.name, Icons.person_outline),
      _info('Business', user.businessName, Icons.store_outlined),
      _info('Email', user.email.isNotEmpty ? user.email : '—', Icons.email_outlined),
      _info('Mobile', user.mobile, Icons.phone_outlined),
      _info('Shop Address',
        user.shopAddress.isNotEmpty ? user.shopAddress : 'Not set',
        Icons.location_on_outlined),
      const SizedBox(height: 16),
      _sec('System IDs'),
      ListTile(
        leading: const Icon(Icons.badge_outlined, color: AppColors.caramel),
        title: const Text('ID Management',
          style: TextStyle(fontWeight: FontWeight.w700)),
        subtitle: const Text('View all account, order, item & customer IDs'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.muted),
        onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const IdManagementScreen())),
      ),
    ]);
  }
}

// ─── Subscription Tab ─────────────────────────────────────────────
class _SubscriptionTab extends StatefulWidget {
  @override State<_SubscriptionTab> createState() => _SubscriptionTabState();
}
class _SubscriptionTabState extends State<_SubscriptionTab> {
  int _days = 30;
  SubscriptionTier _tier = SubscriptionTier.pro;

  @override Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    return ListView(padding: const EdgeInsets.all(20), children: [
      _sec('Current Plan'),
      if (user != null) ...[
        _info('Plan', user.plan.name.toUpperCase(), Icons.star_outline),
        _info('Expires',
          user.subscriptionExpiry != null
              ? '${user.subscriptionExpiry!.day}/${user.subscriptionExpiry!.month}/${user.subscriptionExpiry!.year}'
              : 'N/A',
          Icons.calendar_today_outlined),
        const SizedBox(height: 20),
        _sec('Extend Subscription (Admin Override)'),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Text('Plan:', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(width: 12),
              DropdownButton<SubscriptionTier>(
                value: _tier,
                items: SubscriptionTier.values.map((t) => DropdownMenuItem(
                  value: t,
                  child: Text(t.name.toUpperCase()))).toList(),
                onChanged: (t) => setState(() => _tier = t!),
              ),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              const Text('Extend by:', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(width: 12),
              DropdownButton<int>(
                value: _days,
                items: [7, 30, 90, 180, 365].map((d) => DropdownMenuItem(
                  value: d, child: Text('$d days'))).toList(),
                onChanged: (d) => setState(() => _days = d!),
              ),
            ]),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: () {
                final base = user.subscriptionExpiry ?? DateTime.now();
                final newExp = base.isBefore(DateTime.now())
                    ? DateTime.now().add(Duration(days: _days))
                    : base.add(Duration(days: _days));
                auth.updateUser(user.copyWith(
                  subscriptionTier: _tier, subscriptionExpiry: newExp));
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(
                    '✓ Extended to ${newExp.day}/${newExp.month}/${newExp.year}'),
                  backgroundColor: AppColors.mint));
              },
              child: const Text('Apply Extension',
                style: TextStyle(fontWeight: FontWeight.w800)),
            )),
          ]),
        ),
      ],
      const SizedBox(height: 20),
      OutlinedButton.icon(
        icon: const Icon(Icons.upgrade),
        label: const Text('View Plans & Subscribe'),
        onPressed: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const SubscriptionScreen())),
      ),
    ]);
  }
}

// ─── GST + Logo Tab ───────────────────────────────────────────────
class _GstLogoTab extends StatefulWidget {
  @override State<_GstLogoTab> createState() => _GstLogoTabState();
}
class _GstLogoTabState extends State<_GstLogoTab> {
  late TextEditingController _logo;

  @override void initState() {
    super.initState();
    final pos = context.read<PosProvider>();
    _logo = TextEditingController(text: pos.logoPath ?? '');
  }

  @override Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();
    return ListView(padding: const EdgeInsets.all(20), children: [
      _sec('Company Logo'),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text(
            'Enter asset path (e.g. assets/logo.png). '
            'This logo appears on printed bills.',
            style: TextStyle(fontSize: 12, color: AppColors.muted)),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: TextField(
              controller: _logo,
              decoration: InputDecoration(
                hintText: 'assets/logo.png or leave blank',
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10))),
            )),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () {
                pos.setLogoPath(
                  _logo.text.trim().isEmpty ? null : _logo.text.trim());
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Logo path saved'),
                  backgroundColor: AppColors.mint));
              },
              child: const Text('Save')),
          ]),
        ]),
      ),
      const SizedBox(height: 24),
      _sec('GST Rate per Menu Item'),
      const Text(
        'Tap a row to change the GST% for that item. '
        'Changes apply automatically to new orders.',
        style: TextStyle(fontSize: 12, color: AppColors.muted)),
      const SizedBox(height: 12),
      ...pos.menuItems.map((item) => _GstRow(item: item, pos: pos)),
    ]);
  }
}

class _GstRow extends StatelessWidget {
  final MenuItem item; final PosProvider pos;
  const _GstRow({required this.item, required this.pos});

  @override Widget build(BuildContext context) => GestureDetector(
    onTap: () {
      final ctrl =
          TextEditingController(text: item.gstRate.toStringAsFixed(0));
      showDialog(context: context, builder: (_) => AlertDialog(
        title: Text('GST for ${item.name}'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'GST %', suffixText: '%',
            border: OutlineInputBorder())),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final v = double.tryParse(ctrl.text);
              if (v == null || v < 0 || v > 100) return;
              pos.updateMenuItem(MenuItem(
                id: item.id, name: item.name,
                description: item.description,
                priceF: item.priceF, priceH: item.priceH,
                category: item.category, emoji: item.emoji,
                isAvailable: item.isAvailable, gstRate: v));
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('${item.name}: GST = $v%'),
                backgroundColor: AppColors.mint));
            },
            child: const Text('Save')),
        ],
      ));
    },
    child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border)),
      child: Row(children: [
        Text(item.emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(width: 10),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.name,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          Text('Full ₹${item.priceF.toStringAsFixed(0)} · Half ₹${item.priceH.toStringAsFixed(0)}',
            style: const TextStyle(fontSize: 11, color: AppColors.muted)),
        ])),
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.caramel.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.caramel.withValues(alpha: 0.4))),
          child: Text('GST ${item.gstRate.toStringAsFixed(0)}%',
            style: const TextStyle(
              color: AppColors.caramel,
              fontWeight: FontWeight.w800, fontSize: 12))),
        const SizedBox(width: 6),
        const Icon(Icons.edit_outlined, size: 13, color: AppColors.muted),
      ]),
    ),
  );
}

// ─── Security Tab ─────────────────────────────────────────────────
class _SecurityTab extends StatefulWidget {
  @override State<_SecurityTab> createState() => _SecurityTabState();
}
class _SecurityTabState extends State<_SecurityTab> {
  final _old  = TextEditingController();
  final _new  = TextEditingController();
  final _conf = TextEditingController();
  String? _err, _ok;

  @override Widget build(BuildContext context) {
    final pos = context.read<PosProvider>();
    return ListView(padding: const EdgeInsets.all(20), children: [
      _sec('Change Admin PIN'),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _pin(_old,  'Current PIN'),  const SizedBox(height: 12),
          _pin(_new,  'New PIN (min 4 digits)'), const SizedBox(height: 12),
          _pin(_conf, 'Confirm New PIN'), const SizedBox(height: 16),
          if (_err != null) Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(_err!,
              style: const TextStyle(color: AppColors.danger, fontSize: 13))),
          if (_ok != null) Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(_ok!,
              style: const TextStyle(color: AppColors.mint, fontSize: 13))),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () {
              setState(() { _err = null; _ok = null; });
              if (!pos.verifyAdminPin(_old.text)) {
                setState(() => _err = 'Current PIN incorrect'); return;
              }
              if (_new.text.length < 4) {
                setState(() => _err = 'Minimum 4 digits'); return;
              }
              if (_new.text != _conf.text) {
                setState(() => _err = 'PINs do not match'); return;
              }
              pos.setAdminPin(_new.text);
              _old.clear(); _new.clear(); _conf.clear();
              setState(() => _ok = '✓ PIN changed successfully');
            },
            child: const Text('Change PIN',
              style: TextStyle(fontWeight: FontWeight.w800)),
          )),
        ]),
      ),
    ]);
  }

  Widget _pin(TextEditingController c, String label) => TextField(
    controller: c, obscureText: true,
    keyboardType: TextInputType.number, maxLength: 6,
    decoration: InputDecoration(
      labelText: label, counterText: '',
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))));
}
'@

# =================================================================
# FILE 10: lib/screens/admin/id_management_screen.dart — NEW
# =================================================================
W "lib\screens\admin\id_management_screen.dart" @'
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/pos_provider.dart';

class IdManagementScreen extends StatelessWidget {
  const IdManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final pos  = context.watch<PosProvider>();
    final user = auth.user;

    // Build grouped ID map
    final groups = <String, List<_IdEntry>>{};

    if (user != null) {
      groups.putIfAbsent('Account', () => []).add(
        _IdEntry(user.uid, '${user.name} · ${user.businessName}',
          Icons.business_outlined, AppColors.caramel));
    }
    for (final c in pos.customers) {
      groups.putIfAbsent('Customers', () => []).add(
        _IdEntry(c.id, '${c.name} · ${c.mobile}',
          Icons.person_outline, AppColors.sky));
    }
    for (final o in pos.allOrders) {
      groups.putIfAbsent('Orders', () => []).add(
        _IdEntry(o.id,
          '${o.tableNo} · ₹${o.grandTotal.toStringAsFixed(0)} · ${o.placedAt ?? ""}',
          Icons.receipt_long_outlined, AppColors.mint));
    }
    for (final item in pos.menuItems) {
      groups.putIfAbsent('Menu Items', () => []).add(
        _IdEntry(item.id, '${item.emoji} ${item.name}',
          Icons.fastfood_outlined, AppColors.blueberry));
    }
    for (final cat in pos.customCategories) {
      groups.putIfAbsent('Categories', () => []).add(
        _IdEntry(cat.id, '${cat.emoji} ${cat.name}',
          Icons.category_outlined, AppColors.amber));
    }

    final totalIds = groups.values.fold(0, (s, l) => s + l.length);

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('🪪  ID Management'),
        backgroundColor: AppColors.chocolate,
        foregroundColor: Colors.white,
      ),
      body: Column(children: [

        // ── Summary ────────────────────────────────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('$totalIds', style: const TextStyle(
                fontSize: 32, fontWeight: FontWeight.w900, color: AppColors.caramel)),
              const SizedBox(width: 8),
              const Text('Total IDs',
                style: TextStyle(fontSize: 14, color: AppColors.muted,
                  fontWeight: FontWeight.w600)),
            ]),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: groups.entries.map((e) => Container(
                margin: const EdgeInsets.only(right: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: e.value.first.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: e.value.first.color.withValues(alpha: 0.3))),
                child: Row(children: [
                  Icon(e.value.first.icon,
                    size: 14, color: e.value.first.color),
                  const SizedBox(width: 5),
                  Text('${e.key}: ${e.value.length}',
                    style: TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w700,
                      color: e.value.first.color)),
                ]),
              )).toList()),
            ),
          ]),
        ),

        // ── List ───────────────────────────────────────────────
        Expanded(child: ListView(
          padding: const EdgeInsets.all(16),
          children: groups.entries.map((entry) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 6),
                child: Row(children: [
                  Container(
                    width: 3, height: 16,
                    color: entry.value.first.color,
                    margin: const EdgeInsets.only(right: 8)),
                  Text('${entry.key}  (${entry.value.length})',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 14,
                      color: AppColors.chocolate)),
                ])),
              ...entry.value.map((e) => _IdCard(entry: e)),
            ],
          )).toList(),
        )),
      ]),
    );
  }
}

class _IdEntry {
  final String id, subtitle; final IconData icon; final Color color;
  const _IdEntry(this.id, this.subtitle, this.icon, this.color);
}

class _IdCard extends StatelessWidget {
  final _IdEntry entry;
  const _IdCard({required this.entry});

  @override Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 6),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: Colors.white, borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.border)),
    child: Row(children: [
      Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: entry.color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8)),
        child: Icon(entry.icon, color: entry.color, size: 18)),
      const SizedBox(width: 10),
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(entry.id,
          style: const TextStyle(
            fontWeight: FontWeight.w800, fontSize: 11,
            color: AppColors.chocolate,
            fontFamily: 'monospace')),
        const SizedBox(height: 2),
        Text(entry.subtitle,
          style: const TextStyle(fontSize: 11, color: AppColors.muted),
          maxLines: 1, overflow: TextOverflow.ellipsis),
      ])),
      // Copy to clipboard
      GestureDetector(
        onTap: () {
          Clipboard.setData(ClipboardData(text: entry.id));
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Copied: ${entry.id}'),
            duration: const Duration(seconds: 1),
            backgroundColor: AppColors.mint));
        },
        child: const Icon(Icons.copy_outlined,
          size: 16, color: AppColors.muted),
      ),
    ]),
  );
}
'@

# =================================================================
# FILE 11: lib/screens/menu/bulk_import_screen.dart — NEW
# =================================================================
W "lib\screens\menu\bulk_import_screen.dart" @'
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../config/app_theme.dart';
import '../../providers/pos_provider.dart';
import '../../models/models.dart';

// ─── Bulk Import Screen ───────────────────────────────────────────
class BulkImportScreen extends StatefulWidget {
  const BulkImportScreen({super.key});
  @override State<BulkImportScreen> createState() => _BulkImportScreenState();
}

class _BulkImportScreenState extends State<BulkImportScreen> {
  static const _builtInCats = [
    ('scoop',   '🍦', 'Scoops'),
    ('sundae',  '🍧', 'Sundaes'),
    ('shake',   '🥤', 'Shakes'),
    ('waffle',  '🧇', 'Waffles'),
    ('topping', '🍫', 'Toppings'),
  ];

  static const _itemEmojis = [
    '🍦','🍧','🍨','🍡','🧁','🎂','🍩','🍪','🍫','🍬',
    '🧇','🥤','🍓','🥭','🫐','🌈','☕','🧊','🍰','🫙',
    '🍮','🥧','🍭','🍡','🥜','🫒','🌽','🥕',
  ];

  String _selectedCat = 'scoop';
  double _defaultGst  = 5.0;
  bool   _importing   = false;

  final List<_Row> _rows = [_Row(), _Row(), _Row()];
  final _csvCtrl = TextEditingController();

  @override Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();
    final allCats = [
      ..._builtInCats.map((c) => (c.$1, c.$2, c.$3)),
      ...pos.customCategories.map((c) => (c.id, c.emoji, c.name)),
    ];
    final validCount = _rows.where((r) => r.name.trim().isNotEmpty && r.priceF > 0).length;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('📥  Bulk Import Items'),
        backgroundColor: AppColors.chocolate, foregroundColor: Colors.white,
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.help_outline, color: Colors.white, size: 16),
            label: const Text('Format', style: TextStyle(color: Colors.white)),
            onPressed: _showFormat),
        ],
      ),
      body: Column(children: [

        // ── Settings bar ───────────────────────────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(children: [
            const Text('Category:',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(width: 8),
            Expanded(child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedCat,
                isExpanded: true,
                items: allCats.map((c) => DropdownMenuItem(
                  value: c.$1,
                  child: Text('${c.$2} ${c.$3}',
                    overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (v) { if (v != null) setState(() => _selectedCat = v); },
              ))),
            const SizedBox(width: 10),
            const Text('GST:', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(width: 4),
            DropdownButtonHideUnderline(child: DropdownButton<double>(
              value: _defaultGst,
              items: [0, 5, 12, 18, 28].map((g) => DropdownMenuItem(
                value: g.toDouble(), child: Text('$g%'))).toList(),
              onChanged: (v) { if (v != null) setState(() => _defaultGst = v); },
            )),
          ]),
        ),

        // ── CSV paste area ─────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
          child: Column(children: [
            TextField(
              controller: _csvCtrl, maxLines: 3,
              style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
              decoration: InputDecoration(
                hintText: 'Paste CSV here: Name | Desc | FullPrice | HalfPrice | Emoji | GST%\n'
                    'Classic Vanilla | Madagascar cream | 89 | 55 | 🍦 | 5\n'
                    'Choco Fudge | Dark chocolate | 99 | 60 | 🍫 | 5',
                hintStyle:
                    const TextStyle(fontSize: 10, color: AppColors.muted),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10)),
                contentPadding: const EdgeInsets.all(10),
              ),
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.upload_file, size: 14),
                label: const Text('Parse CSV'),
                onPressed: _parseCsv,
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  textStyle: const TextStyle(fontSize: 12)),
              ),
            ),
            Row(children: const [
              Expanded(child: Divider()),
              Padding(padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text('or fill manually',
                  style: TextStyle(fontSize: 11, color: AppColors.muted))),
              Expanded(child: Divider()),
            ]),
          ]),
        ),

        // ── Manual rows ────────────────────────────────────────
        Expanded(child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          itemCount: _rows.length + 1,
          itemBuilder: (ctx, i) {
            if (i == _rows.length) return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: OutlinedButton.icon(
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add Row'),
                onPressed: () => setState(() => _rows.add(_Row()))));
            return _RowWidget(
              key: ValueKey(i), row: _rows[i], index: i + 1,
              emojis: _itemEmojis,
              onDelete: () => setState(() {
                if (_rows.length > 1) _rows.removeAt(i);
              }),
            );
          },
        )),

        // ── Footer ────────────────────────────────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
          child: Row(children: [
            Expanded(child: OutlinedButton(
              onPressed: validCount > 0 ? () => _preview(pos) : null,
              child: const Text('Preview'))),
            const SizedBox(width: 10),
            Expanded(flex: 2, child: ElevatedButton.icon(
              icon: _importing
                  ? const SizedBox(width: 14, height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.upload, size: 16),
              label: Text(_importing
                  ? 'Importing…'
                  : 'Import $validCount Item${validCount == 1 ? "" : "s"}'),
              onPressed: _importing || validCount == 0
                  ? null
                  : () => _doImport(pos),
            )),
          ]),
        ),
      ]),
    );
  }

  void _parseCsv() {
    final lines = _csvCtrl.text
        .trim()
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .toList();
    if (lines.isEmpty) return;

    final parsed = <_Row>[];
    for (final line in lines) {
      final parts = line.split('|').map((p) => p.trim()).toList();
      if (parts.isEmpty || parts[0].isEmpty) continue;
      final r = _Row()
        ..name   = parts.length > 0 ? parts[0] : ''
        ..desc   = parts.length > 1 ? parts[1] : ''
        ..priceF = parts.length > 2 ? (double.tryParse(parts[2]) ?? 0) : 0
        ..priceH = parts.length > 3 ? (double.tryParse(parts[3]) ?? 0) : 0
        ..emoji  = parts.length > 4 ? parts[4] : ''
        ..gst    = parts.length > 5 ? (double.tryParse(parts[5]) ?? _defaultGst) : _defaultGst;
      parsed.add(r);
    }
    if (parsed.isNotEmpty) {
      setState(() { _rows.clear(); _rows.addAll(parsed); });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${parsed.length} rows parsed'),
        backgroundColor: AppColors.mint));
    }
  }

  void _preview(PosProvider pos) {
    final valid = _validRows();
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PreviewSheet(
        items: valid.map((r) => _toMenuItem(r)).toList(),
        category: _catName(pos),
        onConfirm: () => _doImport(pos),
      ),
    );
  }

  Future<void> _doImport(PosProvider pos) async {
    final valid = _validRows();
    setState(() => _importing = true);
    await Future.delayed(const Duration(milliseconds: 200));
    for (final r in valid) {
      pos.addMenuItem(_toMenuItem(r));
    }
    if (mounted) {
      setState(() => _importing = false);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('✓ ${valid.length} items imported to ${_catName(pos)}'),
        backgroundColor: AppColors.mint));
    }
  }

  List<_Row> _validRows() =>
      _rows.where((r) => r.name.trim().isNotEmpty && r.priceF > 0).toList();

  MenuItem _toMenuItem(_Row r) => MenuItem(
    id: const Uuid().v4(),
    name: r.name.trim(),
    description: r.desc.trim(),
    priceF: r.priceF,
    priceH: r.priceH > 0 ? r.priceH : (r.priceF * 0.6).roundToDouble(),
    category: _selectedCat,
    emoji: r.emoji.isNotEmpty ? r.emoji : '🍦',
    isAvailable: true,
    gstRate: r.gst > 0 ? r.gst : _defaultGst,
  );

  String _catName(PosProvider pos) {
    for (final c in _builtInCats) {
      if (c.$1 == _selectedCat) return c.$3;
    }
    try {
      return pos.customCategories.firstWhere((c) => c.id == _selectedCat).name;
    } catch (_) {
      return _selectedCat;
    }
  }

  void _showFormat() {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('CSV Format'),
      content: SingleChildScrollView(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('One item per line, pipe-separated:',
            style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(8)),
            child: const SelectableText(
              'Name | Description | Full Price | Half Price | Emoji | GST%\n\n'
              'Classic Vanilla | Madagascar cream | 89 | 55 | 🍦 | 5\n'
              'Choco Fudge | Dark chocolate | 99 | 60 | 🍫 | 5\n'
              'Mango Tango | Fresh mango | 109 | 65 | 🥭 | 5',
              style: TextStyle(fontFamily: 'monospace', fontSize: 11))),
          const SizedBox(height: 8),
          const Text(
            '• Name and Full Price are required\n'
            '• Half Price defaults to 60% of Full if blank\n'
            '• Emoji defaults to 🍦 if blank\n'
            '• GST defaults to selected rate if blank',
            style: TextStyle(fontSize: 11, color: AppColors.muted, height: 1.6)),
        ])),
      actions: [TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Got it'))],
    ));
  }
}

// ─── Row data model ───────────────────────────────────────────────
class _Row {
  String name = '', desc = '', emoji = '';
  double priceF = 0, priceH = 0, gst = 5;
}

// ─── Row widget ───────────────────────────────────────────────────
class _RowWidget extends StatefulWidget {
  final _Row row; final int index;
  final List<String> emojis; final VoidCallback onDelete;
  const _RowWidget({super.key, required this.row, required this.index,
    required this.emojis, required this.onDelete});
  @override State<_RowWidget> createState() => _RowWidgetState();
}
class _RowWidgetState extends State<_RowWidget> {
  late final TextEditingController _name, _desc, _pF, _pH;

  @override void initState() {
    super.initState();
    _name = TextEditingController(text: widget.row.name);
    _desc = TextEditingController(text: widget.row.desc);
    _pF   = TextEditingController(
      text: widget.row.priceF > 0
          ? widget.row.priceF.toStringAsFixed(0) : '');
    _pH   = TextEditingController(
      text: widget.row.priceH > 0
          ? widget.row.priceH.toStringAsFixed(0) : '');
  }

  @override Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white, borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border)),
    child: Column(children: [
      Row(children: [
        // Row number
        Container(
          width: 22, height: 22,
          decoration: BoxDecoration(
            color: AppColors.caramel.withValues(alpha: 0.1),
            shape: BoxShape.circle),
          child: Center(child: Text('${widget.index}',
            style: const TextStyle(
              fontSize: 10, fontWeight: FontWeight.w800,
              color: AppColors.caramel)))),
        const SizedBox(width: 6),
        // Emoji
        GestureDetector(
          onTap: () => showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Pick Emoji'),
              content: Wrap(spacing: 6, runSpacing: 6,
                children: widget.emojis.map((e) => GestureDetector(
                  onTap: () {
                    setState(() => widget.row.emoji = e);
                    Navigator.pop(context);
                  },
                  child: Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.cream,
                      borderRadius: BorderRadius.circular(8)),
                    child: Center(child: Text(e,
                      style: const TextStyle(fontSize: 24)))))).toList()),
            )),
          child: Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: AppColors.cream, borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border)),
            child: Center(child: Text(
              widget.row.emoji.isNotEmpty ? widget.row.emoji : '🍦',
              style: const TextStyle(fontSize: 22))))),
        const SizedBox(width: 8),
        // Name
        Expanded(child: TextField(
          controller: _name,
          onChanged: (v) => widget.row.name = v,
          decoration: const InputDecoration(
            hintText: 'Item name *', isDense: true,
            contentPadding:
                EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            border: OutlineInputBorder()))),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: widget.onDelete,
          child: Container(
            width: 28, height: 28,
            decoration: BoxDecoration(
              color: AppColors.danger.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(7)),
            child: const Icon(Icons.close,
              size: 15, color: AppColors.danger))),
      ]),
      const SizedBox(height: 6),
      Row(children: [
        // Description
        Expanded(flex: 3, child: TextField(
          controller: _desc,
          onChanged: (v) => widget.row.desc = v,
          decoration: const InputDecoration(
            hintText: 'Description', isDense: true,
            contentPadding:
                EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            border: OutlineInputBorder()))),
        const SizedBox(width: 6),
        // Full price
        SizedBox(width: 76, child: TextField(
          controller: _pF, keyboardType: TextInputType.number,
          onChanged: (v) => widget.row.priceF = double.tryParse(v) ?? 0,
          decoration: const InputDecoration(
            hintText: 'Full ₹ *', isDense: true,
            contentPadding:
                EdgeInsets.symmetric(horizontal: 8, vertical: 9),
            border: OutlineInputBorder()))),
        const SizedBox(width: 6),
        // Half price
        SizedBox(width: 76, child: TextField(
          controller: _pH, keyboardType: TextInputType.number,
          onChanged: (v) => widget.row.priceH = double.tryParse(v) ?? 0,
          decoration: const InputDecoration(
            hintText: 'Half ₹', isDense: true,
            contentPadding:
                EdgeInsets.symmetric(horizontal: 8, vertical: 9),
            border: OutlineInputBorder()))),
      ]),
    ]),
  );
}

// ─── Preview Sheet ────────────────────────────────────────────────
class _PreviewSheet extends StatelessWidget {
  final List<MenuItem> items; final String category; final VoidCallback onConfirm;
  const _PreviewSheet({required this.items, required this.category, required this.onConfirm});

  @override Widget build(BuildContext context) => Container(
    height: MediaQuery.of(context).size.height * 0.65,
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    child: Column(children: [
      Container(width: 40, height: 4,
        margin: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.border, borderRadius: BorderRadius.circular(2))),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(children: [
          Expanded(child: Text(
            'Preview — ${items.length} items → $category',
            style: const TextStyle(
              fontSize: 15, fontWeight: FontWeight.w800,
              color: AppColors.chocolate))),
          ElevatedButton(
            onPressed: () { Navigator.pop(context); onConfirm(); },
            child: const Text('Confirm Import',
              style: TextStyle(fontWeight: FontWeight.w700))),
        ])),
      const Divider(height: 16),
      Expanded(child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        itemBuilder: (_, i) {
          final it = items[i];
          return ListTile(
            dense: true,
            leading: Text(it.emoji,
              style: const TextStyle(fontSize: 24)),
            title: Text(it.name,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            subtitle: Text(it.description,
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11)),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('₹${it.priceF.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 13,
                  color: AppColors.caramel)),
              Text('H:₹${it.priceH.toStringAsFixed(0)} · GST ${it.gstRate.toStringAsFixed(0)}%',
                style: const TextStyle(fontSize: 10, color: AppColors.muted)),
            ]),
          );
        },
      )),
    ]),
  );
}
'@

# =================================================================
# FILE 12: lib/screens/menu/menu_screen.dart — add Bulk Import button
#          We patch just the action bar section minimally
# =================================================================
$menu = Get-Content "lib\screens\menu\menu_screen.dart" -Raw
# Add import at top if not there
if ($menu -notmatch "bulk_import_screen") {
    $menu = "import 'bulk_import_screen.dart';`n" + $menu
}
# Add Bulk Import button next to Add Item
$menu = $menu -replace "(AppButton\(\s*\n?\s*label: ['""][\+\+] \`$\{lang\.t\(['""]add_item['""]\)\}['""],\s*\n?\s*icon: Icons\.add,\s*\n?\s*onTap: \(\) => _openItemSheet\(context\),\s*\n?\s*\),)",
@'
$1
              const SizedBox(width: 8),
              AppButton(
                label: '📥 Bulk Import',
                icon: Icons.upload_file_outlined,
                onTap: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => const BulkImportScreen())),
                color: AppColors.sky,
                small: true,
              ),
'@
[System.IO.File]::WriteAllText("lib\screens\menu\menu_screen.dart", $menu, [System.Text.UTF8Encoding]::new($false))
Write-Host "  OK  lib\screens\menu\menu_screen.dart"

# =================================================================
# FILE 13: lib/screens/order/tables_screen.dart
#          Fix blank screen: navigate to MainScaffold(initialIndex:1)
# =================================================================
$ts = Get-Content "lib\screens\order\tables_screen.dart" -Raw
# Fix onNewOrder to navigate properly
if ($ts -notmatch "MainScaffold\(initialIndex") {
    $ts = $ts -replace "(onNewOrder: \(\) \{[^}]*Navigator\.pop\(context\);[^}]*\},)",
@'
onNewOrder: () {
                pos.setTable(t);
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const MainScaffold(initialIndex: 1)),
                  (route) => false,
                );
              },
'@
    [System.IO.File]::WriteAllText("lib\screens\order\tables_screen.dart", $ts, [System.Text.UTF8Encoding]::new($false))
    Write-Host "  OK  lib\screens\order\tables_screen.dart"
} else {
    Write-Host "  --  lib\screens\order\tables_screen.dart (already patched)"
}

# =================================================================
# FILE 14: lib/screens/main_scaffold.dart
#          Add initialIndex param + Admin Panel in settings + bigger lang chips
# =================================================================
$ms = Get-Content "lib\screens\main_scaffold.dart" -Raw

# Add admin import
if ($ms -notmatch "admin_screen") {
    $ms = "import 'admin/admin_screen.dart';`n" + $ms
}
# Add initialIndex parameter
if ($ms -notmatch "initialIndex") {
    $ms = $ms -replace '(const MainScaffold\(\{super\.key\}\);)',
    'final int initialIndex;' + "`n" + '  const MainScaffold({super.key, this.initialIndex = 0});'
    $ms = $ms -replace '(int _selectedIndex = 0;)',
    'late int _selectedIndex;' + "`n  " +
    '@override' + "`n  " +
    'void initState() { super.initState(); _selectedIndex = widget.initialIndex; }'
}
# Bigger language chips
$ms = $ms -replace 'width: 24, height: 20, margin: const EdgeInsets\.symmetric\(horizontal: 1\)',
    'width: 34, height: 24, margin: const EdgeInsets.symmetric(horizontal: 2)'
# Add Admin Panel in settings sheet
if ($ms -notmatch "Admin Panel") {
    $ms = $ms -replace "(ListTile\(leading: const Icon\(Icons\.subscriptions\))",
@'
ListTile(
              leading: const Icon(Icons.admin_panel_settings_outlined,
                color: AppColors.chocolate),
              title: const Text('Admin Panel',
                style: TextStyle(fontWeight: FontWeight.w700,
                  color: AppColors.chocolate)),
              subtitle: const Text('PIN, GST, Logo, IDs, Subscription'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(ctx,
                  MaterialPageRoute(builder: (_) => const AdminPinGate()));
              }),
          $1
'@
}
[System.IO.File]::WriteAllText("lib\screens\main_scaffold.dart", $ms, [System.Text.UTF8Encoding]::new($false))
Write-Host "  OK  lib\screens\main_scaffold.dart"

# =================================================================
# DONE
# =================================================================
Write-Host ""
Write-Host "════════════════════════════════════════════════════"
Write-Host "  ALL CHANGES APPLIED SUCCESSFULLY"
Write-Host "════════════════════════════════════════════════════"
Write-Host ""
Write-Host "  Changes summary:"
Write-Host "  1. App renamed   → POS Management System"
Write-Host "  2. Invoice       → shop address only, no email"
Write-Host "  3. Registration  → shop address field added"
Write-Host "  4. Admin Panel   → PIN:1234, GST/Logo/Security"
Write-Host "  5. Subscription  → admin override + extend"
Write-Host "  6. ID Management → live count of all IDs"
Write-Host "  7. Bulk Import   → CSV paste + manual rows"
Write-Host "  8. Menu          → Bulk Import button added"
Write-Host "  9. Tables        → New Order no longer blank"
Write-Host " 10. Language      → chips wider, more visible"
Write-Host ""
Write-Host "  Run the app:"
Write-Host "  flutter run --android-skip-build-dependency-validation"
Write-Host ""
