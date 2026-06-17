import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/models.dart';

class PosProvider extends ChangeNotifier {
  // ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚� Menu items ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚�
  final List<MenuItem> _menuItems = _defaultMenu();
  List<MenuItem> get menuItems => _menuItems;
  List<MenuItem> get availableItems =>
      _menuItems.where((i) => i.isAvailable).toList();
      void setGstPercent(double value) {
  _gstPercent = value;
  _save();
  notifyListeners();
}

  // ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚� Custom categories ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚�
  final List<MenuCategory> _customCats = [];
  List<MenuCategory> get customCategories => _customCats;

  void addCategory(MenuCategory c) {
    _customCats.add(c);
    _save();
    notifyListeners();
  }

  void updateCategory(MenuCategory c) {
    final i = _customCats.indexWhere((x) => x.id == c.id);
    if (i >= 0) {
      _customCats[i] = c;
      _save();
      notifyListeners();
    }
  }

  void deleteCategory(String id) {
    _customCats.removeWhere((c) => c.id == id);
    _save();
    notifyListeners();
  }

  // ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚� Cart ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚�
  final Map<String, OrderItem> _cart = {};
  List<OrderItem> get cartItems => _cart.values.toList();
  int get cartCount => _cart.values.fold(0, (s, i) => s + i.qty);

  String _selectedTable = 'T1';
  String? _custName, _custMobile;
  Discount? _discount;

  String? get custName => _custName;
  String? get custMobile => _custMobile;
  String get selectedTable => _selectedTable;
  Discount? get discount => _discount;

  // ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚� Orders ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚�
  final List<PosOrder> _newOrders = [];
  final List<PosOrder> _preparingOrders = [];
  final List<PosOrder> _readyOrders = [];
  final List<PosOrder> _allOrders = [];
  final List<Customer> _customers = [];

  List<PosOrder> get newOrders => _newOrders;
  List<PosOrder> get preparingOrders => _preparingOrders;
  List<PosOrder> get readyOrders => _readyOrders;
  List<PosOrder> get allOrders => _allOrders;
  List<Customer> get customers => _customers;
  int get kitchenPending => _newOrders.length + _preparingOrders.length;

  // ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚� Admin settings ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚�
  String _adminPin = '1234';
  String get adminPin => _adminPin;

bool verifyAdminPin(String pin) {
  return pin == _adminPin;
}

void setAdminPin(String pin) {
  _adminPin = pin;
  _save();
  notifyListeners();
}

double _gstPercent = 5.0;
double get gstPercent => _gstPercent;


  String? _logoPath;
  String? get logoPath => _logoPath;
  void setLogoPath(String? p) {
    _logoPath = p;
    _save();
    notifyListeners();
  }

  // ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚� Persistence ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚�
  Future<void> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _adminPin = prefs.getString('admin_pin') ?? '1234';
      _logoPath = prefs.getString('logo_path');
      _gstPercent = prefs.getDouble('gst_percent') ?? 5.0;

      final cj = prefs.getString('custom_cats');
      if (cj != null) {
        final list = jsonDecode(cj) as List;
        _customCats
          ..clear()
          ..addAll(list.map((x) =>
              MenuCategory.fromMap(Map<String, dynamic>.from(x as Map))));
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
      await prefs.setDouble('gst_percent', _gstPercent);
      if (_logoPath != null) await prefs.setString('logo_path', _logoPath!);
      await prefs.setString('custom_cats',
          jsonEncode(_customCats.map((c) => c.toMap()).toList()));
      await prefs.setString(
          'menu_items', jsonEncode(_menuItems.map((i) => i.toMap()).toList()));
    } catch (_) {}
  }

  // ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚� Menu CRUD ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚�
  void addMenuItem(MenuItem item) {
    _menuItems.add(item);
    _save();
    notifyListeners();
  }

  void updateMenuItem(MenuItem item) {
    final i = _menuItems.indexWhere((m) => m.id == item.id);
    if (i >= 0) {
      _menuItems[i] = item;
      _save();
      notifyListeners();
    }
  }

  void deleteMenuItem(String id) {
    _menuItems.removeWhere((m) => m.id == id);
    _save();
    notifyListeners();
  }

  // ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚� Cart ops ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚�
  void addToCart(MenuItem item, ItemSize size) {
    final key = '${item.id}_${size.name}';
    final price = size == ItemSize.full ? item.priceF : item.priceH;
    if (_cart.containsKey(key)) {
      _cart[key]!.qty++;
    } else {
      _cart[key] = OrderItem(
        menuItemId: item.id,
        name: item.name,
        emoji: item.emoji,
        size: size,
        price: price,
        qty: 1,
        itemGstRate: item.gstRate,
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

  void clearCart() {
    _cart.clear();
    _discount = null;
    notifyListeners();
  }

  void setCustomer({String? name, String? mobile}) {
    _custName = name;
    _custMobile = mobile;
    notifyListeners();
  }

  void setTable(String t) {
    _selectedTable = t;
    notifyListeners();
  }

  void setDiscount(double v, DiscountType t) {
    _discount = Discount(value: v, type: t);
    notifyListeners();
  }

  void clearDiscount() {
    _discount = null;
    notifyListeners();
  }

  // ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚� Totals ��‚����‚���‚���‚��‚� per-item weighted GST ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚�
  double get subtotal => _cart.values.fold(0, (s, i) => s + i.total);
  double get discountAmt => _discount?.calculate(subtotal) ?? 0;
  double get taxable => subtotal - discountAmt;

  

double get gst {
  return taxable * _gstPercent / 100;
}

  double get grandTotal => taxable + gst;

  // ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚� Place order ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚�
  PosOrder placeOrder() {
    final now = DateTime.now();
    final ts =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final order = PosOrder(
      id: '#${1000 + _allOrders.length + 1}',
      tableNo: _selectedTable,
      custName: _custName,
      custMobile: (_custMobile?.isNotEmpty == true) ? _custMobile : null,
      items: List.from(_cart.values),
      discount: _discount,
      subtotal: subtotal,
      discountAmt: discountAmt,
      gst: gst,
      grandTotal: grandTotal,
      status: OrderStatus.pending,
      createdAt: DateTime.now(),
      placedAt: ts,
    );
    _newOrders.insert(0, order);
    _allOrders.insert(0, order);
    if (order.custMobile != null && order.custMobile!.length == 10) {
      _registerCustomer(order);
    }
    clearCart();
    _custName = null;
    _custMobile = null;
    notifyListeners();
    return order;
  }

  void moveToPrep(String id) {
    final i = _newOrders.indexWhere((o) => o.id == id);
    if (i < 0) return;
    final o = _newOrders.removeAt(i)..status = OrderStatus.preparing;
    _preparingOrders.insert(0, o);
    notifyListeners();
  }

  void moveToReady(String id) {
    final i = _preparingOrders.indexWhere((o) => o.id == id);
    if (i < 0) return;
    final o = _preparingOrders.removeAt(i)..status = OrderStatus.ready;
    _readyOrders.insert(0, o);
    notifyListeners();
  }

  void serveOrder(String id) {
    final i = _readyOrders.indexWhere((o) => o.id == id);
    if (i < 0) return;
    _readyOrders[i].status = OrderStatus.served;
    _readyOrders.removeAt(i);
    notifyListeners();
  }

  void loadOrderForRevision(PosOrder order) {
    _cart.clear();
    for (final item in order.items) {
      final key = '${item.menuItemId}_${item.size.name}';
      _cart[key] = OrderItem(
        menuItemId: item.menuItemId,
        name: item.name,
        emoji: item.emoji,
        size: item.size,
        price: item.price,
        qty: item.qty,
        itemGstRate: item.itemGstRate,
        note: item.note,
      );
    }
    _selectedTable = order.tableNo;
    _custName = order.custName;
    _custMobile = order.custMobile;
    _discount = order.discount;
    _newOrders.removeWhere((o) => o.id == order.id);
    _preparingOrders.removeWhere((o) => o.id == order.id);
    _allOrders.removeWhere((o) => o.id == order.id);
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
        orderCount: 1,
        totalSpend: order.grandTotal,
        lastVisit: DateTime.now(),
        orderIds: [order.id],
      ));
    }
  }

  PosOrder? orderForTable(String table) {
    final all = [..._newOrders, ..._preparingOrders, ..._readyOrders];
    try {
      return all.firstWhere((o) => o.tableNo == table);
    } catch (_) {
      return null;
    }
  }

  static List<MenuItem> _defaultMenu() => [
        MenuItem(
            id: '1',
            name: 'Classic Vanilla',
            description: 'Rich Madagascar vanilla cream',
            priceF: 89,
            priceH: 55,
            category: 'scoop',
            emoji: '\u{1F366}',
            isAvailable: true,
            gstRate: 5),
        MenuItem(
            id: '2',
            name: 'Choco Fudge',
            description: 'Dark Belgian chocolate, velvety',
            priceF: 99,
            priceH: 60,
            category: 'scoop',
            emoji: '\u{1F36B}',
            isAvailable: true,
            gstRate: 5),
        MenuItem(
            id: '3',
            name: 'Mango Tango',
            description: 'Alphonso mango, fresh and tropical',
            priceF: 109,
            priceH: 65,
            category: 'scoop',
            emoji: '\u{1F96D}',
            isAvailable: true,
            gstRate: 5),
        MenuItem(
            id: '4',
            name: 'Strawberry Dream',
            description: 'Real strawberry chunks',
            priceF: 99,
            priceH: 60,
            category: 'scoop',
            emoji: '\u{1F353}',
            isAvailable: true,
            gstRate: 5),
        MenuItem(
            id: '5',
            name: 'Blueberry Bliss',
            description: 'Wild blueberry swirl',
            priceF: 115,
            priceH: 70,
            category: 'scoop',
            emoji: '\u{1FAD0}',
            isAvailable: true,
            gstRate: 5),
        MenuItem(
            id: '6',
            name: 'Royal Sundae',
            description: '3 scoops, hot fudge, whipped cream',
            priceF: 229,
            priceH: 145,
            category: 'sundae',
            emoji: '\u{1F367}',
            isAvailable: true,
            gstRate: 5),
        MenuItem(
            id: '7',
            name: 'Berry Blast Sundae',
            description: 'Mixed berry compote and granola',
            priceF: 199,
            priceH: 125,
            category: 'sundae',
            emoji: '\u{1F353}',
            isAvailable: true,
            gstRate: 5),
        MenuItem(
            id: '8',
            name: 'Choco Shake',
            description: 'Thick Belgian chocolate milkshake',
            priceF: 159,
            priceH: 99,
            category: 'shake',
            emoji: '\u{1F964}',
            isAvailable: true,
            gstRate: 5),
        MenuItem(
            id: '9',
            name: 'Vanilla Shake',
            description: 'Classic creamy vanilla milkshake',
            priceF: 149,
            priceH: 89,
            category: 'shake',
            emoji: '\u{1F366}',
            isAvailable: false,
            gstRate: 5),
        MenuItem(
            id: '10',
            name: 'Mango Shake',
            description: 'Fresh Alphonso mango smoothie',
            priceF: 169,
            priceH: 105,
            category: 'shake',
            emoji: '\u{1F96D}',
            isAvailable: true,
            gstRate: 5),
        MenuItem(
            id: '11',
            name: 'Waffle Cone Delight',
            description: 'Crispy waffle plus 2 scoops',
            priceF: 179,
            priceH: 110,
            category: 'waffle',
            emoji: '\u{1F9C7}',
            isAvailable: true,
            gstRate: 5),
        MenuItem(
            id: '12',
            name: 'Hot Fudge Sauce',
            description: 'Warm Belgian chocolate sauce',
            priceF: 49,
            priceH: 30,
            category: 'topping',
            emoji: '\u{1F36B}',
            isAvailable: true,
            gstRate: 5),
        MenuItem(
            id: '13',
            name: 'Rainbow Sprinkles',
            description: 'Colorful sugar sprinkles',
            priceF: 29,
            priceH: 20,
            category: 'topping',
            emoji: '\u{1F308}',
            isAvailable: true,
            gstRate: 5),
        MenuItem(
            id: '14',
            name: 'Blueberry Compote',
            description: 'Fresh blueberry drizzle',
            priceF: 59,
            priceH: 35,
            category: 'topping',
            emoji: '\u{1FAD0}',
            isAvailable: true,
            gstRate: 5),
      ];
}
