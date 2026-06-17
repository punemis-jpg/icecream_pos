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
          '${o.tableNo} · �‚�${o.grandTotal.toStringAsFixed(0)} · ${o.placedAt ?? ""}',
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