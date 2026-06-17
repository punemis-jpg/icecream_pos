import 'settings/gst_settings_screen.dart';
import '../models/models.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../config/app_theme.dart';
import 'menu/menu_screen.dart';
import 'order/order_screen.dart';
import 'kitchen/kitchen_screen.dart';
import 'reports/reports_screen.dart';
import 'order/tables_screen.dart';
import 'subscription/subscription_screen.dart';
import 'auth/login_screen.dart';

class MainScaffold extends StatefulWidget {
  final int initialIndex;
  const MainScaffold({super.key, this.initialIndex = 0});
  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  late int _selectedIndex;
  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  final List<Widget> _screens = const [
    MenuScreen(),
    OrderScreen(),
    KitchenScreen(),
    ReportsScreen(),
    TablesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final auth = context.watch<AuthProvider>();
    // Gate: if kitchen selected and no kitchen access, show upgrade
    return Scaffold(
      backgroundColor: AppColors.sidebarBg,
      body: Row(children: [
        // Sidebar navigation
        _buildSidebar(lang, auth),
        // Main content
        Expanded(child: _screens[_selectedIndex]),
      ]),
      // Mobile: show bottom nav instead of sidebar
      // (for real app, use LayoutBuilder to switch)
    );
  }

  Widget _buildSidebar(LanguageProvider lang, AuthProvider auth) {
    final items = [
      (Icons.restaurant_menu, lang.t('nav_menu')),
      (Icons.receipt_long, lang.t('nav_order')),
      (Icons.soup_kitchen, lang.t('nav_kitchen')),
      (Icons.bar_chart, lang.t('nav_reports')),
      (Icons.table_restaurant, lang.t('nav_tables')),
    ];
    return Container(
      width: 100,
      color: AppColors.sidebarBg,
      child: SafeArea(
      child: Column(
      children: [
        const SizedBox(height: 20),
        // Logo
        GestureDetector(
  onTap: () => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SubscriptionScreen())),
  child: Container(
    width: 52,
    height: 52,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppColors.caramel, AppColors.strawberry],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: AppColors.caramel.withValues(alpha: 0.4),
          blurRadius: 14,
        )
      ],
    ),
    child: const Icon(
      Icons.icecream,
      color: Colors.white,
      size: 28,
    ),
  ),
),
        const SizedBox(height: 20),
        ...items
            .asMap()
            .entries
            .map((e) => _navItem(e.key, e.value.$1, e.value.$2)),
        const Spacer(),
        // Subscription badge
        if (auth.user != null) _subBadge(auth.user!),
        const SizedBox(height: 6),
        // Language selector
        _langSelector(lang),
        const SizedBox(height: 6),
        // WA Offers
        _navIcon(
            Icons.chat,
            'Offers',
            () => _showFeatureGate(
                context, 'schemes', () => _showWADialog(context))),
        // Settings
        _navIcon(Icons.settings, 'Settings', () => _showSettings(context)),
        const SizedBox(height: 16),
            ],
    ),
  ),
);
  }

  Widget _navItem(int index, IconData icon, String label) {
    final isActive = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 64,
        height: 60,
        margin: const EdgeInsets.symmetric(vertical: 2),
        decoration: BoxDecoration(
          gradient: isActive
              ? const LinearGradient(
                  colors: [AppColors.caramel, Color(0xFFE8943A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          borderRadius: BorderRadius.circular(14),
          boxShadow: isActive
              ? [
                  BoxShadow(
                      color: AppColors.caramel.withValues(alpha: 0.4),
                      blurRadius: 12)
                ]
              : null,
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: isActive ? Colors.white : Colors.white38, size: 22),
          const SizedBox(height: 3),
          Text(label,
              style: TextStyle(
                color: isActive ? Colors.white : Colors.white38,
                fontSize: 8,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              )),
        ]),
      ),
    );
  }

  Widget _navIcon(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 64,
        height: 56,
        margin: const EdgeInsets.symmetric(vertical: 2),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: Colors.white38, size: 20),
          const SizedBox(height: 3),
          Text(label,
              style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 8,
                  fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }

  Widget _subBadge(dynamic user) {
    final color = user.subscriptionTier == SubscriptionTier.pro
        ? AppColors.caramel
        : user.subscriptionTier == SubscriptionTier.enterprise
            ? AppColors.blueberry
            : user.subscriptionTier == SubscriptionTier.basic
                ? AppColors.sky
                : AppColors.muted;
    String planLabel;
    switch (user.subscriptionTier) {
      case SubscriptionTier.pro:
        planLabel = 'PRO';
        break;
      case SubscriptionTier.enterprise:
        planLabel = 'ENT';
        break;
      case SubscriptionTier.basic:
        planLabel = 'BASIC';
        break;
      default:
        planLabel = 'FREE';
        break;
    }
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const SubscriptionScreen())),
      child: Container(
        width: 54,
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8)),
        child: Text(planLabel,
            textAlign: TextAlign.center,
            style: TextStyle(
                color: color, fontSize: 8, fontWeight: FontWeight.w800)),
      ),
    );
  }

  Widget _langSelector(LanguageProvider lang) {
  return Column(
    children: [
      const Text(
        'LANG',
        style: TextStyle(
          color: Colors.white24,
          fontSize: 7,
          fontWeight: FontWeight.w700,
        ),
      ),

      const SizedBox(height: 4),

      Wrap(
        alignment: WrapAlignment.center,
        spacing: 2,
        runSpacing: 2,
        children: [
          _langChip('EN', AppLanguage.english, lang),
          _langChip('MR', AppLanguage.marathi, lang),
          _langChip('HI', AppLanguage.hindi, lang),
        ],
      ),
    ],
  );
}

  
  Widget _langChip(String label, AppLanguage l, LanguageProvider lang) {
    final isActive = lang.language == l;
    return GestureDetector(
      onTap: () => lang.setLanguage(l),
      child: Container(
        width: 24,
        height: 20,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.caramel
              : Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Center(
            child: Text(label,
                style: TextStyle(
                  color: isActive ? Colors.white : Colors.white38,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                ))),
      ),
    );
  }

  void _showFeatureGate(
      BuildContext ctx, String feature, VoidCallback onAllowed) {
    final auth = context.read<AuthProvider>();
    if (auth.canUse(feature)) {
      onAllowed();
      return;
    }
    showDialog(
        context: ctx,
        builder: (_) => AlertDialog(
              title: const Text('Upgrade Required'),
              content: const Text(
                  'This feature is available on Pro and Enterprise plans.\n\nUpgrade to unlock WhatsApp offers, customer database, and more!'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                        ctx,
                        MaterialPageRoute(
                            builder: (_) => const SubscriptionScreen()));
                  },
                  child: const Text('Upgrade Now'),
                ),
              ],
            ));
  }

  void _showWADialog(BuildContext ctx) {
  ScaffoldMessenger.of(ctx).showSnackBar(
    const SnackBar(
      content: Text('Open Orders to send WhatsApp offers'),
    ),
  );
}

  void _showSettings(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
  leading: const Icon(Icons.percent),
  title: const Text('GST Settings'),
  onTap: () {
    Navigator.pop(ctx);

    Navigator.push(
      ctx,
      MaterialPageRoute(
        builder: (_) => const GstSettingsScreen(),
      ),
    );
  },
),
          ListTile(
            leading: const Icon(Icons.subscriptions),
            title: const Text('Subscription'),
            onTap: () {
              Navigator.pop(ctx);
              Navigator.push(ctx, MaterialPageRoute(
                builder: (_) => const SubscriptionScreen()));
            }),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.danger),
            title: const Text('Logout',
              style: TextStyle(color: AppColors.danger)),
            onTap: () async {
              await context.read<AuthProvider>().logout();
              if (mounted) {
                Navigator.pushAndRemoveUntil(ctx,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false);
              }
            }),
        ]),
      ),
    );
  }
}
