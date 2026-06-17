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
      title: const Text('�™️  Admin Panel'),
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
          Text('Full �‚�${item.priceF.toStringAsFixed(0)} · Half �‚�${item.priceH.toStringAsFixed(0)}',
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