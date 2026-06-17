// ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚� Enums ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚�
enum ItemSize { full, half }

enum DiscountType { percent, flat }

enum OrderStatus { pending, preparing, ready, served }

enum SubscriptionTier { free, basic, pro, enterprise }

// ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚� MenuCategory ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚�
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
        'id': id,
        'name': name,
        'emoji': emoji,
        'colorValue': colorValue,
      };

  factory MenuCategory.fromMap(Map<String, dynamic> m) => MenuCategory(
        id: m['id'] as String,
        name: m['name'] as String,
        emoji: m['emoji'] as String,
        colorValue: (m['colorValue'] as int?) ?? 0xFFE8943A,
      );
}

// ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚� MenuItem ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚�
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
        'id': id,
        'name': name,
        'description': description,
        'priceF': priceF,
        'priceH': priceH,
        'category': category,
        'emoji': emoji,
        'isAvailable': isAvailable,
        'gstRate': gstRate,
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

// ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚� AppUser ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚�
// All fields match auth_service.dart exactly
class AppUser {
  final String uid;
  final String email;
  final String name;
  final String businessName;
  final String mobile;
  final String shopAddress; // ��‚���‚��‚�‚�‚� new: entered at registration
  final String? logoPath; // ��‚���‚��‚�‚�‚� new: set from admin panel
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
  bool get isSubscriptionActive =>
      subscriptionExpiry != null && subscriptionExpiry!.isAfter(DateTime.now());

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
  }) =>
      AppUser(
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
        'uid': uid,
        'email': email,
        'name': name,
        'businessName': businessName,
        'mobile': mobile,
        'shopAddress': shopAddress,
        'logoPath': logoPath,
        'subscriptionTier': subscriptionTier.name,
        'subscriptionExpiry': subscriptionExpiry?.toIso8601String(),
        'isYearly': isYearly,
        'role': role,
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

// ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚� OrderItem ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚�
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
        'menuItemId': menuItemId,
        'name': name,
        'emoji': emoji,
        'size': size.name,
        'price': price,
        'qty': qty,
        'itemGstRate': itemGstRate,
        'note': note,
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

// ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚� Discount ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚�
class Discount {
  final double value;
  final DiscountType type;
  const Discount({required this.value, required this.type});

  double calculate(double subtotal) {
    if (type == DiscountType.percent) return subtotal * (value / 100);
    return value.clamp(0, subtotal);
  }

  String get label =>
      type == DiscountType.percent ? '$value%' : '��‚���‚�š‚�‚�$value flat';
  Map<String, dynamic> toMap() => {'value': value, 'type': type.name};
}

// ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚� PosOrder ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚�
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
    required this.id,
    required this.tableNo,
    this.custName,
    this.custMobile,
    required this.items,
    this.discount,
    required this.subtotal,
    required this.discountAmt,
    required this.gst,
    required this.grandTotal,
    required this.status,
    required this.createdAt,
    this.placedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'tableNo': tableNo,
        'custName': custName,
        'custMobile': custMobile,
        'items': items.map((i) => i.toMap()).toList(),
        'discount': discount?.toMap(),
        'subtotal': subtotal,
        'discountAmt': discountAmt,
        'gst': gst,
        'grandTotal': grandTotal,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        'placedAt': placedAt,
      };
}

// ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚� Customer ��‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚���‚���‚��‚����‚���‚�
class Customer {
  final String id;
  String name;
  final String mobile;
  int orderCount;
  double totalSpend;
  DateTime lastVisit;
  List<String> orderIds;

  Customer({
    required this.id,
    required this.name,
    required this.mobile,
    required this.orderCount,
    required this.totalSpend,
    required this.lastVisit,
    required this.orderIds,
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
        'id': id,
        'name': name,
        'mobile': mobile,
        'orderCount': orderCount,
        'totalSpend': totalSpend,
        'lastVisit': lastVisit.toIso8601String(),
        'orderIds': orderIds,
      };
}

// --- SubscriptionPlan ---------------------------------------------
class SubscriptionPlan {
  final SubscriptionTier tier;
  final String name, description;
  final double monthlyPrice, yearlyPrice;
  final List<String> features;
  final bool hasReports,
      hasBluetooth,
      hasWhatsApp,
      hasMultiLang,
      hasCustomerDB,
      hasSchemes;

  const SubscriptionPlan({
    required this.tier,
    required this.name,
    required this.description,
    required this.monthlyPrice,
    required this.yearlyPrice,
    required this.features,
    this.hasReports = false,
    this.hasBluetooth = false,
    this.hasWhatsApp = false,
    this.hasMultiLang = false,
    this.hasCustomerDB = false,
    this.hasSchemes = false,
  });

  static const allPlans = [
    SubscriptionPlan(
      tier: SubscriptionTier.free,
      name: 'Free',
      description: 'Get started',
      monthlyPrice: 0,
      yearlyPrice: 0,
      features: ['3 Tables', '10 Menu Items', 'Full/Half Pricing'],
    ),
    SubscriptionPlan(
      tier: SubscriptionTier.basic,
      name: 'Basic',
      description: 'For small shops',
      monthlyPrice: 299,
      yearlyPrice: 2699,
      features: [
        '6 Tables',
        '50 Items',
        'Kitchen Display',
        'Reports',
        'Bluetooth Print'
      ],
      hasReports: true,
      hasBluetooth: true,
      hasMultiLang: true,
    ),
    SubscriptionPlan(
      tier: SubscriptionTier.pro,
      name: 'Pro',
      description: 'Most popular',
      monthlyPrice: 599,
      yearlyPrice: 5399,
      features: [
        'Unlimited Tables',
        'Unlimited Items',
        'WhatsApp',
        'Customer DB',
        'WA Schemes'
      ],
      hasReports: true,
      hasBluetooth: true,
      hasWhatsApp: true,
      hasMultiLang: true,
      hasCustomerDB: true,
      hasSchemes: true,
    ),
    SubscriptionPlan(
      tier: SubscriptionTier.enterprise,
      name: 'Enterprise',
      description: 'Multi-outlet',
      monthlyPrice: 1499,
      yearlyPrice: 13499,
      features: [
        'Everything in Pro',
        'Multi-outlet',
        'Staff Roles',
        'Priority Support'
      ],
      hasReports: true,
      hasBluetooth: true,
      hasWhatsApp: true,
      hasMultiLang: true,
      hasCustomerDB: true,
      hasSchemes: true,
    ),
  ];
}
