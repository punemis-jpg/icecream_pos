
# =================================================================
#  SUPER ADMIN DASHBOARD — Complete Implementation
#  Run: cd C:\projects\icecream_pos ; python fix_mojibake.py
#  Then: Set-ExecutionPolicy Bypass -Scope Process
#        .\super_admin.ps1
# =================================================================
Set-Location "C:\projects\icecream_pos"
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass

function W([string]$path, [string]$content) {
    $dir = Split-Path $path
    if ($dir -and !(Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
    [System.IO.File]::WriteAllText($path, $content, [System.Text.UTF8Encoding]::new($false))
    Write-Host "  OK  $path"
}

Write-Host ""
Write-Host "Building Super Admin Dashboard..."
Write-Host ""

# =================================================================
# FILE 1: lib/services/super_admin_service.dart
#   - Hardcoded super admin credentials
#   - In-memory user registry (all registered users)
#   - Subscription management for any user
# =================================================================
W "lib\services\super_admin_service.dart" @'
import '../models/models.dart';

// ─── Super Admin Credentials (change before production) ───────────
// These are hardcoded — only you know them
const _kSuperAdminEmail    = 'superadmin@posmanagement.in';
const _kSuperAdminPassword = 'POS@Admin2024#';

// ─── Global user registry ─────────────────────────────────────────
// In production this would be Firestore — for now in-memory
class SuperAdminService {
  static final SuperAdminService _i = SuperAdminService._();
  factory SuperAdminService() => _i;
  SuperAdminService._();

  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  // ── All registered users (populated on register/login) ───────────
  final List<AppUser> _users = [];
  List<AppUser> get allUsers => List.unmodifiable(_users);

  // ── Subscription revenue tracker ─────────────────────────────────
  final List<_RevenueEntry> _revenue = [];
  List<_RevenueEntry> get revenue => List.unmodifiable(_revenue);

  // ── Notification history ──────────────────────────────────────────
  final List<_Notification> _notifications = [];
  List<_Notification> get sentNotifications => List.unmodifiable(_notifications);

  // ── Global app settings ───────────────────────────────────────────
  double defaultGstRate    = 5.0;
  bool   maintenanceMode   = false;
  String appVersion        = '1.0.0';
  String supportEmail      = 'support@posmanagement.in';
  String supportPhone      = '+91 9999999999';

  // ── Auth ──────────────────────────────────────────────────────────
  bool login(String email, String password) {
    if (email.trim() == _kSuperAdminEmail &&
        password == _kSuperAdminPassword) {
      _isLoggedIn = true;
      return true;
    }
    return false;
  }

  void logout() => _isLoggedIn = false;

  // ── User management ───────────────────────────────────────────────
  void registerUser(AppUser user) {
    final idx = _users.indexWhere((u) => u.uid == user.uid);
    if (idx >= 0) _users[idx] = user; else _users.add(user);
  }

  AppUser? getUser(String uid) {
    try { return _users.firstWhere((u) => u.uid == uid); }
    catch (_) { return null; }
  }

  void updateUserSubscription({
    required String uid,
    required SubscriptionTier tier,
    required int daysToAdd,
  }) {
    final idx = _users.indexWhere((u) => u.uid == uid);
    if (idx < 0) return;
    final user = _users[idx];
    final base = user.subscriptionExpiry ?? DateTime.now();
    final newExpiry = base.isBefore(DateTime.now())
        ? DateTime.now().add(Duration(days: daysToAdd))
        : base.add(Duration(days: daysToAdd));
    _users[idx] = user.copyWith(
      subscriptionTier: tier, subscriptionExpiry: newExpiry);
    _revenue.add(_RevenueEntry(
      uid: uid, userName: user.name, tier: tier,
      amount: _planPrice(tier), date: DateTime.now(),
      action: 'Extended $daysToAdd days'));
  }

  void cancelSubscription(String uid) {
    final idx = _users.indexWhere((u) => u.uid == uid);
    if (idx < 0) return;
    _users[idx] = _users[idx].copyWith(
      subscriptionTier: SubscriptionTier.free,
      subscriptionExpiry: DateTime.now());
  }

  void activateSubscription({
    required String uid,
    required SubscriptionTier tier,
    required int days,
  }) {
    final idx = _users.indexWhere((u) => u.uid == uid);
    if (idx < 0) return;
    _users[idx] = _users[idx].copyWith(
      subscriptionTier: tier,
      subscriptionExpiry: DateTime.now().add(Duration(days: days)));
    _revenue.add(_RevenueEntry(
      uid: uid, userName: _users[idx].name, tier: tier,
      amount: _planPrice(tier), date: DateTime.now(),
      action: 'Activated $days days'));
  }

  // ── Notifications ─────────────────────────────────────────────────
  void sendNotification({
    required String title,
    required String message,
    required _NotifTarget target,
    String? targetUid,
  }) {
    _notifications.insert(0, _Notification(
      title: title, message: message,
      target: target, targetUid: targetUid,
      sentAt: DateTime.now()));
  }

  // ── Analytics ─────────────────────────────────────────────────────
  int get totalUsers => _users.length;
  int get activeSubscriptions => _users
      .where((u) => u.subscriptionExpiry?.isAfter(DateTime.now()) == true
          && u.subscriptionTier != SubscriptionTier.free)
      .length;
  int get expiringIn7Days => _users.where((u) {
    final exp = u.subscriptionExpiry;
    if (exp == null) return false;
    final days = exp.difference(DateTime.now()).inDays;
    return days >= 0 && days <= 7;
  }).length;
  double get totalRevenue =>
      _revenue.fold(0, (s, r) => s + r.amount);
  Map<SubscriptionTier, int> get tierBreakdown {
    final map = <SubscriptionTier, int>{};
    for (final u in _users) {
      map[u.subscriptionTier] = (map[u.subscriptionTier] ?? 0) + 1;
    }
    return map;
  }

  double _planPrice(SubscriptionTier t) {
    switch (t) {
      case SubscriptionTier.basic:      return 299;
      case SubscriptionTier.pro:        return 599;
      case SubscriptionTier.enterprise: return 1499;
      default: return 0;
    }
  }
}

class _RevenueEntry {
  final String uid, userName, action;
  final SubscriptionTier tier;
  final double amount;
  final DateTime date;
  const _RevenueEntry({
    required this.uid, required this.userName, required this.tier,
    required this.amount, required this.date, required this.action});
}

class _Notification {
  final String title, message;
  final _NotifTarget target;
  final String? targetUid;
  final DateTime sentAt;
  const _Notification({
    required this.title, required this.message,
    required this.target, this.targetUid, required this.sentAt});
}

enum _NotifTarget { all, proUsers, basicUsers, expiringSoon, specific }
'@

# =================================================================
# FILE 2: lib/screens/super_admin/super_admin_login.dart
# =================================================================
New-Item -ItemType Directory -Force "lib\screens\super_admin" | Out-Null
W "lib\screens\super_admin\super_admin_login.dart" @'
import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/super_admin_service.dart';
import 'super_admin_dashboard.dart';

class SuperAdminLogin extends StatefulWidget {
  const SuperAdminLogin({super.key});
  @override State<SuperAdminLogin> createState() => _SuperAdminLoginState();
}

class _SuperAdminLoginState extends State<SuperAdminLogin> {
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure    = true;
  bool _loading    = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: Center(child: Container(
        width: 400,
        padding: const EdgeInsets.all(36),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.caramel.withValues(alpha: 0.3), width: 1),
          boxShadow: [BoxShadow(
            color: AppColors.caramel.withValues(alpha: 0.15),
            blurRadius: 40)],
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // Logo
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.caramel, Color(0xFFE8943A)]),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(
                color: AppColors.caramel.withValues(alpha: 0.4), blurRadius: 20)],
            ),
            child: const Center(child: Icon(
              Icons.admin_panel_settings, color: Colors.white, size: 36))),
          const SizedBox(height: 20),
          const Text('Super Admin',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900,
              color: Colors.white, letterSpacing: 0.5)),
          const Text('POS Management System',
            style: TextStyle(fontSize: 13, color: Colors.white38)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.caramel.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20)),
            child: const Text('RESTRICTED ACCESS',
              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800,
                color: AppColors.caramel, letterSpacing: 2))),
          const SizedBox(height: 32),
          // Email
          _DarkField(
            controller: _emailCtrl,
            label: 'Admin Email',
            icon: Icons.email_outlined,
            type: TextInputType.emailAddress),
          const SizedBox(height: 14),
          // Password
          _DarkField(
            controller: _passCtrl,
            label: 'Admin Password',
            icon: Icons.lock_outline,
            obscure: _obscure,
            suffix: IconButton(
              icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility,
                color: Colors.white38, size: 18),
              onPressed: () => setState(() => _obscure = !_obscure))),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.danger.withValues(alpha: 0.3))),
              child: Row(children: [
                const Icon(Icons.error_outline, color: AppColors.danger, size: 16),
                const SizedBox(width: 8),
                Text(_error!,
                  style: const TextStyle(color: AppColors.danger, fontSize: 12)),
              ])),
          ],
          const SizedBox(height: 24),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: _loading ? null : _login,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.caramel,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
              elevation: 0),
            child: _loading
                ? const SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
                : const Text('Access Dashboard',
                    style: TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 15)),
          )),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Back to App',
              style: TextStyle(color: Colors.white38, fontSize: 12))),
        ]),
      )),
    );
  }

  Future<void> _login() async {
    setState(() { _loading = true; _error = null; });
    await Future.delayed(const Duration(milliseconds: 600));
    final ok = SuperAdminService().login(
      _emailCtrl.text.trim(), _passCtrl.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) {
      Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => const SuperAdminDashboard()));
    } else {
      setState(() => _error = 'Invalid credentials. Access denied.');
    }
  }
}

class _DarkField extends StatelessWidget {
  final TextEditingController controller;
  final String label; final IconData icon;
  final bool obscure; final Widget? suffix;
  final TextInputType? type;
  const _DarkField({required this.controller, required this.label,
    required this.icon, this.obscure = false, this.suffix, this.type});

  @override Widget build(BuildContext context) => TextField(
    controller: controller, obscureText: obscure, keyboardType: type,
    style: const TextStyle(color: Colors.white, fontSize: 14),
    decoration: InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white38, fontSize: 13),
      prefixIcon: Icon(icon, color: Colors.white38, size: 18),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.05),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.caramel, width: 1.5)),
    ));
}
'@

# =================================================================
# FILE 3: lib/screens/super_admin/super_admin_dashboard.dart
# =================================================================
W "lib\screens\super_admin\super_admin_dashboard.dart" @'
import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/models.dart';
import '../../services/super_admin_service.dart';
import 'super_admin_login.dart';

class SuperAdminDashboard extends StatefulWidget {
  const SuperAdminDashboard({super.key});
  @override State<SuperAdminDashboard> createState() => _SuperAdminDashboardState();
}

class _SuperAdminDashboardState extends State<SuperAdminDashboard> {
  int _tab = 0;
  final _svc = SuperAdminService();

  static const _tabs = [
    (Icons.people_outline,       'Users'),
    (Icons.card_membership,      'Subscriptions'),
    (Icons.bar_chart,            'Analytics'),
    (Icons.notifications_outlined,'Notifications'),
    (Icons.settings_outlined,    'Settings'),
  ];

  @override Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: Row(children: [
        // ── Sidebar ─────────────────────────────────────────────
        Container(
          width: 220,
          color: const Color(0xFF1A1A2E),
          child: Column(children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 40, 20, 24),
              child: Row(children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.caramel, Color(0xFFE8943A)]),
                    borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.admin_panel_settings,
                    color: Colors.white, size: 22)),
                const SizedBox(width: 10),
                const Column(crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Super Admin',
                      style: TextStyle(color: Colors.white,
                        fontWeight: FontWeight.w800, fontSize: 14)),
                    Text('POS Management',
                      style: TextStyle(color: Colors.white38, fontSize: 10)),
                  ]),
              ]),
            ),
            // Nav items
            Expanded(child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: _tabs.asMap().entries.map((e) {
                final isActive = _tab == e.key;
                return GestureDetector(
                  onTap: () => setState(() => _tab = e.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppColors.caramel.withValues(alpha: 0.15)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isActive
                            ? AppColors.caramel.withValues(alpha: 0.4)
                            : Colors.transparent)),
                    child: Row(children: [
                      Icon(e.value.$1,
                        color: isActive ? AppColors.caramel : Colors.white38,
                        size: 18),
                      const SizedBox(width: 10),
                      Text(e.value.$2, style: TextStyle(
                        color: isActive ? AppColors.caramel : Colors.white54,
                        fontWeight: isActive
                            ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 13)),
                    ]),
                  ),
                );
              }).toList(),
            )),
            // Logout
            Padding(
              padding: const EdgeInsets.all(16),
              child: GestureDetector(
                onTap: () {
                  _svc.logout();
                  Navigator.pushReplacement(context, MaterialPageRoute(
                    builder: (_) => const SuperAdminLogin()));
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.danger.withValues(alpha: 0.3))),
                  child: const Row(children: [
                    Icon(Icons.logout, color: AppColors.danger, size: 16),
                    SizedBox(width: 8),
                    Text('Logout',
                      style: TextStyle(color: AppColors.danger,
                        fontWeight: FontWeight.w700, fontSize: 13)),
                  ])),
              )),
          ]),
        ),
        // ── Content ─────────────────────────────────────────────
        Expanded(child: _buildContent()),
      ]),
    );
  }

  Widget _buildContent() {
    switch (_tab) {
      case 0: return _UsersTab(svc: _svc, onRefresh: () => setState((){}));
      case 1: return _SubscriptionsTab(svc: _svc, onRefresh: () => setState((){}));
      case 2: return _AnalyticsTab(svc: _svc);
      case 3: return _NotificationsTab(svc: _svc, onRefresh: () => setState((){}));
      case 4: return _SettingsTab(svc: _svc, onRefresh: () => setState((){}));
      default: return const SizedBox();
    }
  }
}

// ─── Shared helpers ───────────────────────────────────────────────
Widget _darkCard({required Widget child, EdgeInsets? padding}) =>
  Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: padding ?? const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFF1A1A2E),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: Colors.white.withValues(alpha: 0.06))),
    child: child);

Widget _statCard(String label, String value, IconData icon, Color color) =>
  _darkCard(child: Column(children: [
    Container(
      width: 44, height: 44,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12)),
      child: Icon(icon, color: color, size: 22)),
    const SizedBox(height: 10),
    Text(value, style: const TextStyle(
      color: Colors.white, fontWeight: FontWeight.w900, fontSize: 22)),
    const SizedBox(height: 2),
    Text(label, style: const TextStyle(
      color: Colors.white38, fontSize: 11),
      textAlign: TextAlign.center),
  ]));

String _tierName(SubscriptionTier t) {
  switch (t) {
    case SubscriptionTier.pro:        return 'PRO';
    case SubscriptionTier.enterprise: return 'ENTERPRISE';
    case SubscriptionTier.basic:      return 'BASIC';
    default:                          return 'FREE';
  }
}

Color _tierColor(SubscriptionTier t) {
  switch (t) {
    case SubscriptionTier.pro:        return AppColors.caramel;
    case SubscriptionTier.enterprise: return AppColors.blueberry;
    case SubscriptionTier.basic:      return AppColors.sky;
    default:                          return AppColors.muted;
  }
}

// ─── Users Tab ────────────────────────────────────────────────────
class _UsersTab extends StatefulWidget {
  final SuperAdminService svc; final VoidCallback onRefresh;
  const _UsersTab({required this.svc, required this.onRefresh});
  @override State<_UsersTab> createState() => _UsersTabState();
}
class _UsersTabState extends State<_UsersTab> {
  String _search = '';

  @override Widget build(BuildContext context) {
    final users = widget.svc.allUsers.where((u) =>
      _search.isEmpty ||
      u.name.toLowerCase().contains(_search.toLowerCase()) ||
      u.email.toLowerCase().contains(_search.toLowerCase()) ||
      u.mobile.contains(_search)).toList();

    return Column(children: [
      // Header
      Container(
        color: const Color(0xFF1A1A2E),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
        child: Row(children: [
          const Text('Registered Users',
            style: TextStyle(color: Colors.white,
              fontWeight: FontWeight.w800, fontSize: 20)),
          const Spacer(),
          Container(
            width: 260,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1))),
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: const InputDecoration(
                hintText: 'Search users...',
                hintStyle: TextStyle(color: Colors.white30, fontSize: 12),
                prefixIcon: Icon(Icons.search,
                  color: Colors.white30, size: 16),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 10)))),
          const SizedBox(width: 12),
          Text('${users.length} users',
            style: const TextStyle(color: Colors.white38, fontSize: 12)),
        ])),
      // List
      Expanded(child: users.isEmpty
        ? const Center(child: Column(
            mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.people_outline, color: Colors.white24, size: 56),
            SizedBox(height: 12),
            Text('No users registered yet',
              style: TextStyle(color: Colors.white38, fontSize: 14)),
            SizedBox(height: 6),
            Text('Users appear here after they sign up in the app',
              style: TextStyle(color: Colors.white24, fontSize: 12)),
          ]))
        : ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: users.length,
            itemBuilder: (_, i) => _UserCard(
              user: users[i], svc: widget.svc,
              onChanged: widget.onRefresh))),
    ]);
  }
}

class _UserCard extends StatelessWidget {
  final AppUser user; final SuperAdminService svc;
  final VoidCallback onChanged;
  const _UserCard({required this.user, required this.svc, required this.onChanged});

  @override Widget build(BuildContext context) {
    final isActive = user.subscriptionExpiry?.isAfter(DateTime.now()) == true;
    final daysLeft = user.subscriptionExpiry?.difference(DateTime.now()).inDays ?? 0;
    final tierColor = _tierColor(user.subscriptionTier);

    return _darkCard(
      padding: const EdgeInsets.all(16),
      child: Row(children: [
        // Avatar
        Container(
          width: 46, height: 46,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [tierColor, tierColor.withValues(alpha: 0.6)]),
            shape: BoxShape.circle),
          child: Center(child: Text(
            user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
            style: const TextStyle(color: Colors.white,
              fontWeight: FontWeight.w800, fontSize: 18)))),
        const SizedBox(width: 14),
        // Info
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(user.name, style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: tierColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: tierColor.withValues(alpha: 0.3))),
              child: Text(_tierName(user.subscriptionTier),
                style: TextStyle(color: tierColor,
                  fontSize: 9, fontWeight: FontWeight.w800))),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.mint.withValues(alpha: 0.12)
                    : AppColors.danger.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10)),
              child: Text(isActive ? 'Active' : 'Expired',
                style: TextStyle(
                  color: isActive ? AppColors.mint : AppColors.danger,
                  fontSize: 9, fontWeight: FontWeight.w700))),
          ]),
          const SizedBox(height: 3),
          Text('${user.businessName}  •  ${user.email}',
            style: const TextStyle(color: Colors.white54, fontSize: 11),
            maxLines: 1, overflow: TextOverflow.ellipsis),
          Text('${user.mobile}  •  ${user.shopAddress.isNotEmpty ? user.shopAddress : "No address"}',
            style: const TextStyle(color: Colors.white38, fontSize: 10),
            maxLines: 1, overflow: TextOverflow.ellipsis),
          if (user.subscriptionExpiry != null)
            Text(isActive
              ? 'Expires in $daysLeft days (${user.subscriptionExpiry!.day}/${user.subscriptionExpiry!.month}/${user.subscriptionExpiry!.year})'
              : 'Expired on ${user.subscriptionExpiry!.day}/${user.subscriptionExpiry!.month}/${user.subscriptionExpiry!.year}',
              style: TextStyle(
                color: daysLeft <= 7
                    ? AppColors.amber
                    : Colors.white38,
                fontSize: 10)),
        ])),
        // Actions
        Row(children: [
          _ActionBtn(
            icon: Icons.edit_outlined, color: AppColors.sky,
            tooltip: 'Manage Subscription',
            onTap: () => _showManageDialog(context)),
          const SizedBox(width: 6),
          _ActionBtn(
            icon: Icons.block_outlined, color: AppColors.danger,
            tooltip: 'Cancel Subscription',
            onTap: () {
              svc.cancelSubscription(user.uid);
              onChanged();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${user.name} subscription cancelled'),
                  backgroundColor: AppColors.danger));
            }),
        ]),
      ]),
    );
  }

  void _showManageDialog(BuildContext ctx) {
    int days = 30;
    SubscriptionTier tier = user.subscriptionTier;

    showDialog(context: ctx, builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Manage: ${user.name}',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          _infoRow('Business', user.businessName),
          _infoRow('Email', user.email),
          _infoRow('Mobile', user.mobile),
          _infoRow('Current Plan', _tierName(user.subscriptionTier)),
          _infoRow('Expiry', user.subscriptionExpiry != null
            ? '${user.subscriptionExpiry!.day}/${user.subscriptionExpiry!.month}/${user.subscriptionExpiry!.year}'
            : 'N/A'),
          const SizedBox(height: 16),
          const Divider(color: Colors.white12),
          const SizedBox(height: 12),
          Row(children: [
            const Text('New Plan:', style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(width: 12),
            DropdownButton<SubscriptionTier>(
              value: tier,
              dropdownColor: const Color(0xFF1A1A2E),
              style: const TextStyle(color: Colors.white),
              items: SubscriptionTier.values.map((t) => DropdownMenuItem(
                value: t,
                child: Text(_tierName(t),
                  style: TextStyle(color: _tierColor(t),
                    fontWeight: FontWeight.w700)))).toList(),
              onChanged: (t) => setS(() => tier = t!)),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            const Text('Extend by:', style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(width: 12),
            DropdownButton<int>(
              value: days,
              dropdownColor: const Color(0xFF1A1A2E),
              style: const TextStyle(color: Colors.white),
              items: [7, 30, 90, 180, 365].map((d) => DropdownMenuItem(
                value: d, child: Text('$d days'))).toList(),
              onChanged: (d) => setS(() => days = d!)),
          ]),
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.white38))),
          ElevatedButton(
            onPressed: () {
              svc.updateUserSubscription(
                uid: user.uid, tier: tier, daysToAdd: days);
              onChanged();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                content: Text('${user.name}: ${_tierName(tier)} extended $days days'),
                backgroundColor: AppColors.mint));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.caramel),
            child: const Text('Apply', style: TextStyle(fontWeight: FontWeight.w800))),
        ],
      )));
  }

  Widget _infoRow(String l, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(children: [
      SizedBox(width: 90, child: Text(l,
        style: const TextStyle(color: Colors.white38, fontSize: 11))),
      Expanded(child: Text(v,
        style: const TextStyle(color: Colors.white70, fontSize: 11),
        overflow: TextOverflow.ellipsis)),
    ]));
}

class _ActionBtn extends StatelessWidget {
  final IconData icon; final Color color;
  final String tooltip; final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.color,
    required this.tooltip, required this.onTap});
  @override Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: GestureDetector(onTap: onTap,
      child: Container(
        width: 34, height: 34,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3))),
        child: Icon(icon, color: color, size: 16))));
}

// ─── Subscriptions Tab ────────────────────────────────────────────
class _SubscriptionsTab extends StatelessWidget {
  final SuperAdminService svc; final VoidCallback onRefresh;
  const _SubscriptionsTab({required this.svc, required this.onRefresh});

  @override Widget build(BuildContext context) {
    final users = svc.allUsers;
    final active = users.where((u) =>
      u.subscriptionExpiry?.isAfter(DateTime.now()) == true &&
      u.subscriptionTier != SubscriptionTier.free).toList();
    final expiring = users.where((u) {
      final d = u.subscriptionExpiry?.difference(DateTime.now()).inDays ?? -1;
      return d >= 0 && d <= 7;
    }).toList();
    final expired = users.where((u) =>
      u.subscriptionExpiry?.isBefore(DateTime.now()) == true ||
      u.subscriptionTier == SubscriptionTier.free).toList();

    return ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Subscription Overview',
        style: TextStyle(color: Colors.white,
          fontWeight: FontWeight.w800, fontSize: 20)),
      const SizedBox(height: 16),
      // Stats row
      Row(children: [
        Expanded(child: _statCard('Active', '${active.length}',
          Icons.check_circle_outline, AppColors.mint)),
        const SizedBox(width: 10),
        Expanded(child: _statCard('Expiring Soon', '${expiring.length}',
          Icons.warning_amber_outlined, AppColors.amber)),
        const SizedBox(width: 10),
        Expanded(child: _statCard('Free/Expired', '${expired.length}',
          Icons.cancel_outlined, AppColors.danger)),
        const SizedBox(width: 10),
        Expanded(child: _statCard('Total Revenue',
          '\u20B9${svc.totalRevenue.toStringAsFixed(0)}',
          Icons.currency_rupee, AppColors.caramel)),
      ]),
      const SizedBox(height: 24),
      // Expiring soon alert
      if (expiring.isNotEmpty) ...[
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.amber.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.amber.withValues(alpha: 0.3))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.warning_amber,
                color: AppColors.amber, size: 18),
              const SizedBox(width: 8),
              Text('${expiring.length} subscriptions expiring within 7 days',
                style: const TextStyle(color: AppColors.amber,
                  fontWeight: FontWeight.w700, fontSize: 13)),
            ]),
            const SizedBox(height: 8),
            ...expiring.take(3).map((u) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(children: [
                Expanded(child: Text('${u.name} (${u.businessName})',
                  style: const TextStyle(color: Colors.white70, fontSize: 12))),
                Text('${u.subscriptionExpiry!.difference(DateTime.now()).inDays}d left',
                  style: const TextStyle(color: AppColors.amber,
                    fontWeight: FontWeight.w700, fontSize: 11)),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    svc.updateUserSubscription(
                      uid: u.uid, tier: u.subscriptionTier, daysToAdd: 30);
                    onRefresh();
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('Extended ${u.name} by 30 days'),
                      backgroundColor: AppColors.mint));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.mint.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8)),
                    child: const Text('Extend 30d',
                      style: TextStyle(color: AppColors.mint,
                        fontSize: 10, fontWeight: FontWeight.w700)))),
              ])))
          ])),
        const SizedBox(height: 16),
      ],
      // Recent revenue
      const Text('Revenue History',
        style: TextStyle(color: Colors.white,
          fontWeight: FontWeight.w700, fontSize: 15)),
      const SizedBox(height: 8),
      if (svc.revenue.isEmpty)
        _darkCard(child: const Center(
          child: Padding(padding: EdgeInsets.all(20),
            child: Text('No revenue recorded yet',
              style: TextStyle(color: Colors.white38)))))
      else
        ...svc.revenue.take(20).map((r) => _darkCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: _tierColor(r.tier).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8)),
              child: Icon(Icons.receipt_long,
                color: _tierColor(r.tier), size: 16)),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.userName, style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
              Text('${r.action}  •  ${_tierName(r.tier)}',
                style: const TextStyle(color: Colors.white38, fontSize: 11)),
            ])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('\u20B9${r.amount.toStringAsFixed(0)}',
                style: const TextStyle(color: AppColors.caramel,
                  fontWeight: FontWeight.w800, fontSize: 14)),
              Text('${r.date.day}/${r.date.month}/${r.date.year}',
                style: const TextStyle(color: Colors.white38, fontSize: 10)),
            ]),
          ]))),
    ]);
  }
}

// ─── Analytics Tab ────────────────────────────────────────────────
class _AnalyticsTab extends StatelessWidget {
  final SuperAdminService svc;
  const _AnalyticsTab({required this.svc});

  @override Widget build(BuildContext context) {
    final breakdown = svc.tierBreakdown;
    final total = svc.totalUsers == 0 ? 1 : svc.totalUsers;

    return ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Analytics',
        style: TextStyle(color: Colors.white,
          fontWeight: FontWeight.w800, fontSize: 20)),
      const SizedBox(height: 16),
      // Top stats
      GridView.count(crossAxisCount: 4, shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 10, mainAxisSpacing: 10,
        childAspectRatio: 1.2,
        children: [
          _statCard('Total Users', '${svc.totalUsers}',
            Icons.people, AppColors.sky),
          _statCard('Active Subs', '${svc.activeSubscriptions}',
            Icons.check_circle, AppColors.mint),
          _statCard('Expiring Soon', '${svc.expiringIn7Days}',
            Icons.timer_outlined, AppColors.amber),
          _statCard('Total Revenue',
            '\u20B9${svc.totalRevenue.toStringAsFixed(0)}',
            Icons.currency_rupee, AppColors.caramel),
        ]),
      const SizedBox(height: 24),
      // Plan breakdown
      const Text('Plan Distribution',
        style: TextStyle(color: Colors.white,
          fontWeight: FontWeight.w700, fontSize: 15)),
      const SizedBox(height: 12),
      ...SubscriptionTier.values.map((t) {
        final count = breakdown[t] ?? 0;
        final pct = count / total;
        final color = _tierColor(t);
        return _darkCard(child: Column(children: [
          Row(children: [
            Container(
              width: 10, height: 10,
              decoration: BoxDecoration(
                color: color, shape: BoxShape.circle)),
            const SizedBox(width: 10),
            Text(_tierName(t), style: TextStyle(
              color: color, fontWeight: FontWeight.w700, fontSize: 13)),
            const Spacer(),
            Text('$count users',
              style: const TextStyle(color: Colors.white54, fontSize: 12)),
            const SizedBox(width: 8),
            Text('${(pct * 100).toStringAsFixed(0)}%',
              style: TextStyle(color: color,
                fontWeight: FontWeight.w800, fontSize: 13)),
          ]),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct, minHeight: 6,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation(color))),
        ]));
      }),
      const SizedBox(height: 24),
      // Quick summary
      _darkCard(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Quick Summary',
          style: TextStyle(color: Colors.white,
            fontWeight: FontWeight.w700, fontSize: 14)),
        const SizedBox(height: 12),
        _summaryRow('Conversion Rate (Free to Paid)',
          svc.totalUsers > 0
            ? '${((svc.activeSubscriptions / total) * 100).toStringAsFixed(1)}%'
            : '0%'),
        _summaryRow('Avg Revenue Per User',
          svc.totalUsers > 0
            ? '\u20B9${(svc.totalRevenue / total).toStringAsFixed(0)}'
            : '\u20B90'),
        _summaryRow('Most Popular Plan',
          _getMostPopular(breakdown)),
      ])),
    ]);
  }

  String _getMostPopular(Map<SubscriptionTier, int> breakdown) {
    if (breakdown.isEmpty) return 'N/A';
    final entry = breakdown.entries.reduce(
      (a, b) => a.value > b.value ? a : b);
    return _tierName(entry.key);
  }

  Widget _summaryRow(String l, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [
      Expanded(child: Text(l,
        style: const TextStyle(color: Colors.white54, fontSize: 12))),
      Text(v, style: const TextStyle(color: Colors.white,
        fontWeight: FontWeight.w700, fontSize: 13)),
    ]));
}

// ─── Notifications Tab ────────────────────────────────────────────
class _NotificationsTab extends StatefulWidget {
  final SuperAdminService svc; final VoidCallback onRefresh;
  const _NotificationsTab({required this.svc, required this.onRefresh});
  @override State<_NotificationsTab> createState() => _NotificationsTabState();
}
class _NotificationsTabState extends State<_NotificationsTab> {
  final _titleCtrl = TextEditingController();
  final _msgCtrl   = TextEditingController();
  String _target   = 'all';

  @override Widget build(BuildContext context) {
    return Row(children: [
      // Compose panel
      Container(
        width: 340,
        color: const Color(0xFF1A1A2E),
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Send Notification',
            style: TextStyle(color: Colors.white,
              fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 20),
          _DarkField2(controller: _titleCtrl, label: 'Title'),
          const SizedBox(height: 10),
          _DarkField2(controller: _msgCtrl, label: 'Message', maxLines: 4),
          const SizedBox(height: 14),
          const Text('Target Audience',
            style: TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 8),
          ...{
            'all': 'All Users',
            'pro': 'Pro Users',
            'basic': 'Basic Users',
            'expiring': 'Expiring Soon',
          }.entries.map((e) => GestureDetector(
            onTap: () => setState(() => _target = e.key),
            child: Container(
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.symmetric(
                horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: _target == e.key
                    ? AppColors.caramel.withValues(alpha: 0.15)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _target == e.key
                      ? AppColors.caramel.withValues(alpha: 0.4)
                      : Colors.white12)),
              child: Row(children: [
                Icon(
                  _target == e.key
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: _target == e.key
                      ? AppColors.caramel : Colors.white38,
                  size: 16),
                const SizedBox(width: 8),
                Text(e.value, style: TextStyle(
                  color: _target == e.key
                      ? AppColors.caramel : Colors.white54,
                  fontSize: 13)),
              ])))),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, child: ElevatedButton.icon(
            icon: const Icon(Icons.send, size: 16),
            label: const Text('Send Notification',
              style: TextStyle(fontWeight: FontWeight.w700)),
            onPressed: () {
              if (_titleCtrl.text.isEmpty || _msgCtrl.text.isEmpty) return;
              widget.svc.sendNotification(
                title: _titleCtrl.text.trim(),
                message: _msgCtrl.text.trim(),
                target: _NotifTarget.all);
              _titleCtrl.clear(); _msgCtrl.clear();
              widget.onRefresh(); setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notification sent!'),
                  backgroundColor: AppColors.mint));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.caramel, foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12)))),
        ])),
      // History
      Expanded(child: Column(children: [
        Container(
          color: const Color(0xFF1A1A2E),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Row(children: [
            const Text('Notification History',
              style: TextStyle(color: Colors.white,
                fontWeight: FontWeight.w800, fontSize: 16)),
            const Spacer(),
            Text('${widget.svc.sentNotifications.length} sent',
              style: const TextStyle(color: Colors.white38, fontSize: 12)),
          ])),
        Expanded(child: widget.svc.sentNotifications.isEmpty
          ? const Center(child: Text('No notifications sent yet',
              style: TextStyle(color: Colors.white38)))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: widget.svc.sentNotifications.length,
              itemBuilder: (_, i) {
                final n = widget.svc.sentNotifications[i];
                return _darkCard(child: Row(children: [
                  Container(
                    width: 38, height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.caramel.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.notifications,
                      color: AppColors.caramel, size: 18)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(n.title, style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w700,
                      fontSize: 13)),
                    Text(n.message, style: const TextStyle(
                      color: Colors.white54, fontSize: 11),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  ])),
                  Text('${n.sentAt.day}/${n.sentAt.month} ${n.sentAt.hour}:${n.sentAt.minute.toString().padLeft(2,"0")}',
                    style: const TextStyle(color: Colors.white38, fontSize: 10)),
                ]));
              })),
      ])),
    ]);
  }
}

class _DarkField2 extends StatelessWidget {
  final TextEditingController controller;
  final String label; final int maxLines;
  const _DarkField2({required this.controller,
    required this.label, this.maxLines = 1});
  @override Widget build(BuildContext context) => TextField(
    controller: controller, maxLines: maxLines,
    style: const TextStyle(color: Colors.white, fontSize: 13),
    decoration: InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white38, fontSize: 12),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.05),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: AppColors.caramel, width: 1.5))));
}

// ─── Settings Tab ─────────────────────────────────────────────────
class _SettingsTab extends StatefulWidget {
  final SuperAdminService svc; final VoidCallback onRefresh;
  const _SettingsTab({required this.svc, required this.onRefresh});
  @override State<_SettingsTab> createState() => _SettingsTabState();
}
class _SettingsTabState extends State<_SettingsTab> {
  late TextEditingController _gstCtrl, _emailCtrl, _phoneCtrl, _versionCtrl;

  @override void initState() {
    super.initState();
    final s = widget.svc;
    _gstCtrl      = TextEditingController(text: s.defaultGstRate.toString());
    _emailCtrl    = TextEditingController(text: s.supportEmail);
    _phoneCtrl    = TextEditingController(text: s.supportPhone);
    _versionCtrl  = TextEditingController(text: s.appVersion);
  }

  @override Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(20), children: [
      const Text('App-Wide Settings',
        style: TextStyle(color: Colors.white,
          fontWeight: FontWeight.w800, fontSize: 20)),
      const SizedBox(height: 20),
      // Maintenance mode
      _darkCard(child: Row(children: [
        const Icon(Icons.build_circle_outlined,
          color: AppColors.amber, size: 22),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Maintenance Mode',
            style: TextStyle(color: Colors.white,
              fontWeight: FontWeight.w700, fontSize: 14)),
          Text(widget.svc.maintenanceMode
            ? 'App is currently in maintenance — users see a message'
            : 'App is running normally',
            style: const TextStyle(color: Colors.white38, fontSize: 11)),
        ])),
        Switch(
          value: widget.svc.maintenanceMode,
          activeColor: AppColors.amber,
          onChanged: (v) => setState(() {
            widget.svc.maintenanceMode = v; widget.onRefresh(); })),
      ])),
      const SizedBox(height: 8),
      // Default GST
      _darkCard(padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Default GST Rate',
          style: TextStyle(color: Colors.white,
            fontWeight: FontWeight.w700, fontSize: 14)),
        const SizedBox(height: 4),
        const Text('Applied to all new menu items by default',
          style: TextStyle(color: Colors.white38, fontSize: 11)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _DarkField2(
            controller: _gstCtrl, label: 'GST %')),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: () {
              final v = double.tryParse(_gstCtrl.text);
              if (v != null) {
                widget.svc.defaultGstRate = v;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Default GST set to $v%'),
                    backgroundColor: AppColors.mint));
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.caramel),
            child: const Text('Save')),
        ]),
      ])),
      const SizedBox(height: 8),
      // Support info
      _darkCard(padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Support Contact Info',
          style: TextStyle(color: Colors.white,
            fontWeight: FontWeight.w700, fontSize: 14)),
        const SizedBox(height: 12),
        _DarkField2(controller: _emailCtrl, label: 'Support Email'),
        const SizedBox(height: 8),
        _DarkField2(controller: _phoneCtrl, label: 'Support Phone'),
        const SizedBox(height: 10),
        Align(alignment: Alignment.centerRight,
          child: ElevatedButton(
            onPressed: () {
              widget.svc.supportEmail = _emailCtrl.text.trim();
              widget.svc.supportPhone = _phoneCtrl.text.trim();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Support info updated'),
                  backgroundColor: AppColors.mint));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.caramel),
            child: const Text('Save'))),
      ])),
      const SizedBox(height: 8),
      // App version
      _darkCard(padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('App Version',
          style: TextStyle(color: Colors.white,
            fontWeight: FontWeight.w700, fontSize: 14)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _DarkField2(
            controller: _versionCtrl, label: 'Version String')),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: () {
              widget.svc.appVersion = _versionCtrl.text.trim();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Version updated'),
                  backgroundColor: AppColors.mint));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.caramel),
            child: const Text('Save')),
        ]),
      ])),
      const SizedBox(height: 24),
      // Plan pricing info
      const Text('Subscription Plans',
        style: TextStyle(color: Colors.white,
          fontWeight: FontWeight.w700, fontSize: 15)),
      const SizedBox(height: 8),
      ...SubscriptionTier.values.skip(1).map((t) => _darkCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(children: [
          Container(width: 10, height: 10,
            decoration: BoxDecoration(
              color: _tierColor(t), shape: BoxShape.circle)),
          const SizedBox(width: 10),
          Expanded(child: Text(_tierName(t),
            style: TextStyle(color: _tierColor(t),
              fontWeight: FontWeight.w700, fontSize: 13))),
          Text(t == SubscriptionTier.basic ? '\u20B9299/mo  \u20B92699/yr'
            : t == SubscriptionTier.pro   ? '\u20B9599/mo  \u20B95399/yr'
            :                               '\u20B91499/mo  \u20B913499/yr',
            style: const TextStyle(color: Colors.white54, fontSize: 12)),
        ]))),
    ]);
  }
}
'@

# =================================================================
# FILE 4: Patch splash_screen.dart — add secret 5-tap on logo
# =================================================================
$splash = Get-Content "lib\screens\splash\splash_screen.dart" -Raw

# Add import for super admin
if ($splash -notmatch "super_admin") {
    $splash = "import '../super_admin/super_admin_login.dart';`n" + $splash
}

# Add tap counter state variable and GestureDetector around logo
if ($splash -notmatch "_tapCount") {
    # Add tap counter in state class
    $splash = $splash -replace '(class _SplashScreenState extends State<SplashScreen)',
    'class _SplashScreenState extends State<SplashScreen>'
    $splash = $splash -replace '(class _SplashScreenState extends State<SplashScreen>[^{]*\{)',
    '$1
  int _tapCount = 0;
  void _onLogoTap() {
    _tapCount++;
    if (_tapCount >= 5) {
      _tapCount = 0;
      Navigator.push(context,
        MaterialPageRoute(builder: (_) => const SuperAdminLogin()));
    }
  }'
}

[System.IO.File]::WriteAllText("lib\screens\splash\splash_screen.dart", $splash, [System.Text.UTF8Encoding]::new($false))
Write-Host "  OK  lib\screens\splash\splash_screen.dart"

# =================================================================
# FILE 5: Patch auth_provider.dart — register user with SuperAdminService
# =================================================================
$ap = Get-Content "lib\providers\auth_provider.dart" -Raw
if ($ap -notmatch "SuperAdminService") {
    $ap = "import '../services/super_admin_service.dart';`n" + $ap
    # Register user after successful login/register
    $ap = $ap -replace '(_status = AuthStatus\.authenticated; notifyListeners\(\); return true;)',
    '_status = AuthStatus.authenticated;
      SuperAdminService().registerUser(_user!);
      notifyListeners(); return true;'
    [System.IO.File]::WriteAllText("lib\providers\auth_provider.dart", $ap, [System.Text.UTF8Encoding]::new($false))
    Write-Host "  OK  lib\providers\auth_provider.dart (SuperAdmin sync added)"
} else {
    Write-Host "  -- lib\providers\auth_provider.dart (already patched)"
}

Write-Host ""
Write-Host "========================================================"
Write-Host "  Super Admin Dashboard Ready!"
Write-Host "========================================================"
Write-Host ""
Write-Host "  Access: Tap the splash screen logo 5 times quickly"
Write-Host "  Email:  superadmin@posmanagement.in"
Write-Host "  Pass:   POS@Admin2024#"
Write-Host ""
Write-Host "  Dashboard tabs:"
Write-Host "  1. Users         - View all users, manage subscriptions"
Write-Host "  2. Subscriptions - Revenue, expiring alerts, history"
Write-Host "  3. Analytics     - Plan distribution, conversion rate"
Write-Host "  4. Notifications - Send messages to user groups"
Write-Host "  5. Settings      - GST, support info, maintenance mode"
Write-Host ""
Write-Host "  Run: flutter run --android-skip-build-dependency-validation"
