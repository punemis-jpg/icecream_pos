import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pos_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/models.dart';
import '../../config/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../services/whatsapp_service.dart';
import '../subscription/subscription_screen.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _tab = 'daily';
  static const _tabs = [
    ('daily','Daily'), ('weekly','Weekly'), ('monthly','Monthly'),
    ('items','Item-Wise'), ('tables','Table-Wise'), ('customers','Customers'),
  ];

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final pos  = context.watch<PosProvider>();
    final auth = context.watch<AuthProvider>();
    final canReport = auth.canUse('reports');

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Column(children: [
        // Top bar
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(18,14,18,10),
          child: Row(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(lang.t('reports'), style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 20)),
              Text(_dateStr(), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
            ]),
            const Spacer(),
            if (canReport) ...[
              AppButton(label: lang.t('export_csv'), icon: Icons.download_outlined, small: true,
                onTap: () => _exportCSV(context, pos)),
              const SizedBox(width: 8),
            ],
            AppButton(label: '🖨️ ${lang.t("print_summary")}', small: true,
              onTap: () => canReport ? _printSummary(context) : _upgradeGate(context)),
          ]),
        ),
        // Tabs
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(14,0,14,12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: _tabs.map((t) {
              final isActive = _tab == t.$1;
              return GestureDetector(
                onTap: () => setState(() => _tab = t.$1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.caramel : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: isActive ? AppColors.caramel : AppColors.border),
                  ),
                  child: Text(lang.t(t.$1), style: TextStyle(
                    color: isActive ? Colors.white : AppColors.muted,
                    fontSize: 12, fontWeight: FontWeight.w700,
                  )),
                ),
              );
            }).toList()),
          ),
        ),
        // Body
        Expanded(child: !canReport && _tab != 'daily'
          ? _UpgradeGate(onUpgrade: () => _upgradeGate(context))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: _buildTabContent(context, pos, lang, auth),
            ),
        ),
      ]),
    );
  }

  Widget _buildTabContent(BuildContext ctx, PosProvider pos, LanguageProvider lang, AuthProvider auth) {
    switch (_tab) {
      case 'daily': case 'weekly': case 'monthly':
        return _MainReportTab(pos: pos, lang: lang, period: _tab);
      case 'items':
        return _ItemWiseTab(pos: pos, lang: lang);
      case 'tables':
        return _TableWiseTab(pos: pos, lang: lang);
      case 'customers':
        return _CustomersTab(pos: pos, lang: lang, canSchemes: auth.canUse('schemes'),
          onUpgrade: () => _upgradeGate(ctx));
      default:
        return const SizedBox();
    }
  }

  String _dateStr() {
    final now = DateTime.now();
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    const days = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    return '${days[now.weekday-1]}, ${now.day} ${months[now.month-1]} ${now.year}';
  }

  void _exportCSV(BuildContext ctx, PosProvider pos) {
    final rows = ['Order ID,Table,Customer,Mobile,Items,Subtotal,Discount,GST,Total,Time'];
    for (final o in pos.allOrders) {
      rows.add([
        o.id, o.tableNo, o.custName??'', o.custMobile??'',
        o.items.map((i) => '${i.qty}x${i.name}(${i.sizeLabel})').join(';'),
        o.subtotal.toStringAsFixed(2), o.discountAmt.toStringAsFixed(2),
        o.gst.toStringAsFixed(2), o.grandTotal.toStringAsFixed(2), o.placedAt??''
      ].join(','));
    }
    ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('CSV ready — use share/save in production app'), backgroundColor: AppColors.mint));
  }

  void _printSummary(BuildContext ctx) {
    ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Printing daily summary…'), backgroundColor: AppColors.mint));
  }

  void _upgradeGate(BuildContext ctx) {
    Navigator.push(ctx, MaterialPageRoute(builder: (_) => const SubscriptionScreen()));
  }
}

// ── Main report tab ──
class _MainReportTab extends StatelessWidget {
  final PosProvider pos; final LanguageProvider lang; final String period;
  const _MainReportTab({required this.pos, required this.lang, required this.period});

  @override
  Widget build(BuildContext context) {
    // Merge real + sample data
    final revenue = pos.allOrders.fold<double>(0, (s, o) => s + o.grandTotal) + 15240;
    final ordCount = pos.allOrders.length + 138;
    final avgOrder = ordCount > 0 ? revenue / ordCount : 128.0;
    return Column(children: [
      // KPI cards
      GridView.count(crossAxisCount: 4, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.5,
        children: [
          _KpiCard(icon: '💰', label: lang.t('revenue'), value: 'Rs.${revenue.toStringAsFixed(0)}',
            change: '↑ 12.4%', isUp: true, colorIdx: 0),
          _KpiCard(icon: '🧾', label: lang.t('orders'), value: '$ordCount',
            change: '↑ 8 more', isUp: true, colorIdx: 1),
          _KpiCard(icon: '🛒', label: lang.t('avg_order'), value: 'Rs.${avgOrder.toStringAsFixed(0)}',
            change: '↑ Rs.12', isUp: true, colorIdx: 2),
          _KpiCard(icon: '⏱️', label: lang.t('avg_prep'), value: '4:32',
            change: '↓ 0:18', isUp: false, colorIdx: 3),
        ],
      ),
      const SizedBox(height: 16),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: _HourlyChart(lang: lang)),
        const SizedBox(width: 14),
        SizedBox(width: 260, child: _TopItemsCard(lang: lang)),
      ]),
      const SizedBox(height: 14),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: _PaymentBreakdown(lang: lang)),
        const SizedBox(width: 14),
        Expanded(child: _CategoryPerformance(lang: lang)),
      ]),
    ]);
  }
}

class _KpiCard extends StatelessWidget {
  final String icon, label, value, change; final bool isUp; final int colorIdx;
  const _KpiCard({required this.icon, required this.label, required this.value, required this.change, required this.isUp, required this.colorIdx});
  static const _bgs = [Color(0xFFFFF4EB), Color(0xFFFFF0F2), Color(0xFFE8FBF3), Color(0xFFEBEBFF)];
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10)]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 36, height: 36, decoration: BoxDecoration(color: _bgs[colorIdx], borderRadius: BorderRadius.circular(10)),
        child: Center(child: Text(icon, style: const TextStyle(fontSize: 18)))),
      const SizedBox(height: 8),
      Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.muted, letterSpacing: 0.5)),
      const SizedBox(height: 4),
      Text(value, style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 22)),
      const SizedBox(height: 4),
      Text(change, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: isUp ? AppColors.mint : AppColors.danger)),
    ]),
  );
}

class _HourlyChart extends StatelessWidget {
  final LanguageProvider lang;
  const _HourlyChart({required this.lang});
  static const _hours = ['10','11','12','1','2','3','4','5','6','7'];
  static const _vals  = [820,1100,1650,1890,2840,2200,1760,1400,980,600];
  @override
  Widget build(BuildContext context) {
    final maxV = _vals.reduce((a,b)=>a>b?a:b).toDouble();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(lang.t('revenue'), style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 15)),
        const Text('Hourly breakdown today', style: TextStyle(color: AppColors.muted, fontSize: 11)),
        const SizedBox(height: 16),
        SizedBox(height: 130, child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(_hours.length, (i) {
            final pct = _vals[i] / maxV;
            final isPeak = i == 4;
            return Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
              Text('${(_vals[i]/1000).toStringAsFixed(1)}k', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.muted)),
              const SizedBox(height: 3),
              Expanded(child: Align(alignment: Alignment.bottomCenter, child: FractionallySizedBox(
                heightFactor: pct,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isPeak ? [AppColors.caramel, AppColors.strawberry] : [AppColors.vanilla, AppColors.caramel.withValues(alpha: 0.5)],
                      begin: Alignment.bottomCenter, end: Alignment.topCenter,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ))),
              const SizedBox(height: 4),
              Text(_hours[i], style: const TextStyle(fontSize: 9, color: AppColors.muted, fontWeight: FontWeight.w600)),
            ]));
          }),
        )),
        const SizedBox(height: 10),
        const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('📈 Peak: 2PM — Rs.2,840', style: TextStyle(fontSize: 11, color: AppColors.muted)),
          Text('↑ 18% over avg', style: TextStyle(fontSize: 11, color: AppColors.mint, fontWeight: FontWeight.w700)),
        ]),
      ]),
    );
  }
}

class _TopItemsCard extends StatelessWidget {
  final LanguageProvider lang;
  const _TopItemsCard({required this.lang});
  static const _items = [
    ('🍧','Royal Sundae',38,8702,100), ('🥭','Mango Tango',52,5668,65),
    ('🍫','Choco Fudge',44,4356,50),  ('🥤','Choco Shake',29,4611,53), ('🧇','Waffle',25,4475,51),
  ];
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Top Items', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 15)),
      const Text('By revenue today', style: TextStyle(color: AppColors.muted, fontSize: 11)),
      const SizedBox(height: 12),
      ..._items.asMap().entries.map((e) {
        final it = e.value; final i = e.key;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            Container(width: 24, height: 24, decoration: BoxDecoration(
              color: i==0 ? const Color(0xFFFFF3CD) : i==1 ? const Color(0xFFF2F2F2) : AppColors.vanilla,
              borderRadius: BorderRadius.circular(7)),
              child: Center(child: Text('${i+1}', style: TextStyle(
                fontWeight: FontWeight.w800, fontSize: 11,
                color: i==0 ? const Color(0xFFB8960C) : i==1 ? const Color(0xFF6B6B6B) : AppColors.caramel,
              )))),
            const SizedBox(width: 7),
            Text(it.$1, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 6),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(it.$2, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.chocolate)),
              const SizedBox(height: 2),
              Text('${it.$3} orders', style: const TextStyle(fontSize: 10, color: AppColors.muted)),
              const SizedBox(height: 3),
              ClipRRect(borderRadius: BorderRadius.circular(3), child: LinearProgressIndicator(
                value: it.$5 / 100, backgroundColor: AppColors.vanilla,
                valueColor: const AlwaysStoppedAnimation(AppColors.caramel), minHeight: 5,
              )),
            ])),
            const SizedBox(width: 6),
            Text('Rs.${it.$4}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.caramel)),
          ]),
        );
      }),
    ]),
  );
}

class _PaymentBreakdown extends StatelessWidget {
  final LanguageProvider lang;
  const _PaymentBreakdown({required this.lang});
  static const _data = [
    ('UPI / QR', 9120, 50, Color(0xFF6B5CE7)),
    ('Cash',     5472, 30, AppColors.mint),
    ('Card/POS', 2736, 15, AppColors.sky),
    ('Other',     912,  5, AppColors.amber),
  ];
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Payment Methods', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 15)),
      const Text('By payment type', style: TextStyle(color: AppColors.muted, fontSize: 11)),
      const SizedBox(height: 14),
      ..._data.map((p) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(children: [
          Container(width: 9, height: 9, decoration: BoxDecoration(color: p.$4, shape: BoxShape.circle)),
          const SizedBox(width: 9),
          SizedBox(width: 72, child: Text(p.$1, style: const TextStyle(fontSize: 12, color: AppColors.muted))),
          Expanded(child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(
              value: p.$3 / 100, backgroundColor: AppColors.vanilla,
              valueColor: AlwaysStoppedAnimation(p.$4), minHeight: 7,
            )),
          )),
          Text('Rs.${p.$2}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.chocolate)),
        ]),
      )),
    ]),
  );
}

class _CategoryPerformance extends StatelessWidget {
  final LanguageProvider lang;
  const _CategoryPerformance({required this.lang});
  static const _data = [
    ('Sundaes','🍧',48,34,AppColors.strawberry), ('Scoops','🍦',41,29,AppColors.blueberry),
    ('Shakes','🥤',29,20,AppColors.sky), ('Waffles','🧇',17,12,AppColors.amber), ('Toppings','🍫',7,5,AppColors.mint),
  ];
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Categories', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 15)),
      const Text('Orders by category', style: TextStyle(color: AppColors.muted, fontSize: 11)),
      const SizedBox(height: 14),
      ..._data.map((c) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(children: [
          Text(c.$2, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 8),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(c.$1, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.chocolate)),
              Text('${c.$3} orders', style: const TextStyle(fontSize: 10, color: AppColors.muted)),
            ]),
            const SizedBox(height: 3),
            ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(
              value: c.$4/100, backgroundColor: AppColors.vanilla,
              valueColor: AlwaysStoppedAnimation(c.$5), minHeight: 7,
            )),
          ])),
          const SizedBox(width: 8),
          Text('${c.$4}%', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: c.$5)),
        ]),
      )),
    ]),
  );
}

// ── Item-wise tab ──
class _ItemWiseTab extends StatelessWidget {
  final PosProvider pos; final LanguageProvider lang;
  const _ItemWiseTab({required this.pos, required this.lang});
  @override
  Widget build(BuildContext context) {
    final items = pos.menuItems;
    int rng(int seed, int max) => (seed * 7 + 11) % max + 3;
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(children: [
        const _TblHeader(cols: ['Item','Category','Full Qty','Half Qty','Full Rev','Half Rev','Total']),
        ...items.map((it) {
          final fq = rng(it.id.hashCode, 30); final hq = rng(it.id.hashCode + 7, 20);
          final fr = fq * it.priceF; final hr = hq * it.priceH;
          return _TblRow(cells: [
            '${it.emoji} ${it.name}', it.category,
            fq.toString(), hq.toString(),
            'Rs.${fr.toStringAsFixed(0)}', 'Rs.${hr.toStringAsFixed(0)}',
            'Rs.${(fr+hr).toStringAsFixed(0)}'
          ], accent: const [false,false,true,true,false,false,true]);
        }),
      ]),
    );
  }
}

// ── Table-wise tab ──
class _TableWiseTab extends StatelessWidget {
  final PosProvider pos; final LanguageProvider lang;
  const _TableWiseTab({required this.pos, required this.lang});
  static const _tables = ['T1','T2','T3','T4','T5','T6'];
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      GridView.count(crossAxisCount: 3, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.8,
        children: _tables.map((t) {
          final h = t.hashCode.abs();
          final rev = 800 + (h % 4700); final ord = 4 + (h % 18);
          final active = pos.orderForTable(t) != null;
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(14),
              border: Border.all(color: active ? AppColors.caramel : AppColors.border, width: active ? 2 : 1),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(t, style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 20)),
                Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: active ? AppColors.caramel.withValues(alpha: 0.1) : AppColors.vanilla,
                    borderRadius: BorderRadius.circular(8)),
                  child: Text(active ? 'Active' : 'Clear', style: TextStyle(
                    fontSize: 10, fontWeight: FontWeight.w700,
                    color: active ? AppColors.caramel : AppColors.muted))),
              ]),
              const SizedBox(height: 6),
              Text('Rs.$rev', style: Theme.of(context).textTheme.headlineLarge?.copyWith(color: AppColors.caramel, fontSize: 17)),
              Text('$ord orders · Avg Rs.${(rev/ord).toStringAsFixed(0)}/bill', style: const TextStyle(fontSize: 10, color: AppColors.muted)),
            ]),
          );
        }).toList(),
      ),
    ]);
  }
}

// ── Customers tab ──
class _CustomersTab extends StatelessWidget {
  final PosProvider pos; final LanguageProvider lang; final bool canSchemes; final VoidCallback onUpgrade;
  const _CustomersTab({required this.pos, required this.lang, required this.canSchemes, required this.onUpgrade});
  @override
  Widget build(BuildContext context) {
    final custs = pos.customers;
    if (custs.isEmpty) {
      return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: const EmptyState(emoji: '👥', message: 'No registered customers yet.\nAdd mobile numbers while taking orders to build your list.'),
    );
    }
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(children: [
        const _TblHeader(cols: ['Customer','Mobile','Orders','Total Spend','Last Visit','Action']),
        ...custs.map((c) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
          child: Row(children: [
            Expanded(child: Text('👤 ${c.name}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.chocolate))),
            Expanded(child: Text('📱 ${c.mobile}', style: const TextStyle(fontSize: 12, color: AppColors.muted))),
            Expanded(child: Center(child: Text('${c.orderCount}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.caramel)))),
            Expanded(child: Text('Rs.${c.totalSpend.toStringAsFixed(0)}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.chocolate))),
            Expanded(child: Text('${c.lastVisit.day}/${c.lastVisit.month}', style: const TextStyle(fontSize: 12, color: AppColors.muted))),
            GestureDetector(
              onTap: () => canSchemes
                ? WhatsAppService.sendDirectOffer(mobile: c.mobile, name: c.name)
                : onUpgrade(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: const Color(0xFFE7FBF0), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFA8DFC0))),
                child: const Text('💬 WA Offer', style: TextStyle(color: Color(0xFF25D366), fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ),
          ]),
        )),
        // WA Scheme broadcast button
        if (canSchemes) Padding(
          padding: const EdgeInsets.all(14),
          child: AppButton(
            label: '💬  ${lang.t("wa_offers")} — Send to All Customers',
            onTap: () => _showSchemesModal(context, custs),
          ),
        ),
      ]),
    );
  }

  void _showSchemesModal(BuildContext ctx, List<Customer> custs) {
    showModalBottomSheet(context: ctx, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => _WASchemeSheet(customers: custs, lang: lang));
  }
}

// ── WhatsApp scheme sheet ──
class _WASchemeSheet extends StatefulWidget {
  final List<Customer> customers; final LanguageProvider lang;
  const _WASchemeSheet({required this.customers, required this.lang});
  @override State<_WASchemeSheet> createState() => _WASchemeSheetState();
}

class _WASchemeSheetState extends State<_WASchemeSheet> {
  final _nameCtrl = TextEditingController(text: 'Summer Special');
  final _discCtrl = TextEditingController(text: '20');
  final _codeCtrl = TextEditingController(text: 'ICE20');
  final _msgCtrl  = TextEditingController(text: 'Visit us for a sweet treat!');
  DateTime? _validTill;
  Set<int> _selected = {};

  @override
  void initState() { super.initState(); _selected = Set.from(List.generate(widget.customers.length,(i)=>i)); }

  String get _preview {
    final name  = _nameCtrl.text.isNotEmpty ? _nameCtrl.text : 'Special Offer';
    final disc  = _discCtrl.text.isNotEmpty ? _discCtrl.text : '20';
    final till  = _validTill != null ? '${_validTill!.day}/${_validTill!.month}/${_validTill!.year}' : 'Soon';
    final code  = _codeCtrl.text;
    final extra = _msgCtrl.text;
    return '🍦 *$name*\n\nDear Customer,\n\nEnjoy *$disc% OFF* on your next order!\n✅ Valid till: $till${code.isNotEmpty?'\n🎟️ Use code: *$code*':''}\n\n💬 $extra\n\n📍 Ice Cream POS, Mumbai\n_Show this message at the counter_';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      child: Column(children: [
        Container(height: 4, width: 40, margin: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
        Padding(padding: const EdgeInsets.fromLTRB(20,0,20,12),
          child: Text('WhatsApp Offers & Schemes', style: Theme.of(context).textTheme.displaySmall)),
        Expanded(child: SingleChildScrollView(padding: const EdgeInsets.symmetric(horizontal: 20), child: Column(children: [
          Row(children: [
            Expanded(child: _mini('Scheme Name', _nameCtrl)),
            const SizedBox(width: 10),
            Expanded(child: _mini('Discount %', _discCtrl, type: TextInputType.number)),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: _mini('Promo Code', _codeCtrl)),
            const SizedBox(width: 10),
            Expanded(child: GestureDetector(
              onTap: () async {
                final d = await showDatePicker(context: context, initialDate: DateTime.now().add(const Duration(days: 7)),
                  firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)));
                if (d != null) setState(() => _validTill = d);
              },
              child: Container(
                padding: const EdgeInsets.all(12), decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(10), color: AppColors.cream),
                child: Text(_validTill != null ? '📅 ${_validTill!.day}/${_validTill!.month}/${_validTill!.year}' : '📅 Valid Till',
                  style: const TextStyle(color: AppColors.muted, fontSize: 13)),
              ),
            )),
          ]),
          const SizedBox(height: 10),
          _mini('Custom Message', _msgCtrl),
          const SizedBox(height: 14),
          // Customer list
          Container(
            height: 150, decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(12)),
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: widget.customers.length,
              itemBuilder: (_, i) {
                final c = widget.customers[i];
                return CheckboxListTile(
                  dense: true, value: _selected.contains(i),
                  title: Text('${c.name} · ${c.mobile}', style: const TextStyle(fontSize: 12)),
                  onChanged: (v) => setState(() => v! ? _selected.add(i) : _selected.remove(i)),
                  activeColor: AppColors.caramel,
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          // Preview
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFF0B1929), borderRadius: BorderRadius.circular(14)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Preview', style: TextStyle(color: AppColors.mint.withValues(alpha: 0.7), fontSize: 10, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: const Color(0xFF1A3E22), borderRadius: BorderRadius.circular(12)),
                child: Text(_preview, style: const TextStyle(color: Color(0xFFE6F4EA), fontSize: 12, height: 1.65)),
              ),
              const Align(alignment: Alignment.centerRight, child: Text('🟢 WhatsApp', style: TextStyle(color: AppColors.mint, fontSize: 10))),
            ]),
          ),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: _send,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366), padding: const EdgeInsets.symmetric(vertical: 14)),
            child: Text('💬 Send to ${_selected.length} Customer(s)', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
          )),
          const SizedBox(height: 10),
          const Text('Opens WhatsApp for each customer. Customer must have WhatsApp installed.',
            style: TextStyle(fontSize: 10, color: AppColors.muted), textAlign: TextAlign.center),
        ]))),
      ]),
    );
  }

  Widget _mini(String label, TextEditingController c, {TextInputType? type}) => TextField(
    controller: c, keyboardType: type,
    decoration: InputDecoration(labelText: label),
    onChanged: (_) => setState((){}),
  );

  void _send() {
    final msg = _preview;
    final selected = _selected.map((i) => widget.customers[i]).toList();
    if (selected.isEmpty) return;
    for (final c in selected) {
      WhatsAppService.sendScheme(mobile: c.mobile, name: c.name, message: msg);
    }
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening WhatsApp for ${selected.length} customer(s)…'), backgroundColor: const Color(0xFF25D366)));
  }
}

class _UpgradeGate extends StatelessWidget {
  final VoidCallback onUpgrade;
  const _UpgradeGate({required this.onUpgrade});
  @override
  Widget build(BuildContext context) => Center(child: Container(
    margin: const EdgeInsets.all(32), padding: const EdgeInsets.all(32),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('🔒', style: TextStyle(fontSize: 52)),
      const SizedBox(height: 16),
      Text('Upgrade Required', style: Theme.of(context).textTheme.displaySmall),
      const SizedBox(height: 8),
      const Text('This report is available on Basic plan and above.', style: TextStyle(color: AppColors.muted), textAlign: TextAlign.center),
      const SizedBox(height: 20),
      ElevatedButton(onPressed: onUpgrade, child: const Text('Upgrade Now')),
    ]),
  ));
}

class _TblHeader extends StatelessWidget {
  final List<String> cols;
  const _TblHeader({required this.cols});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    decoration: const BoxDecoration(color: AppColors.vanilla, borderRadius: BorderRadius.vertical(top: Radius.circular(15))),
    child: Row(children: cols.map((c) => Expanded(child: Text(c,
      style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.muted, letterSpacing: 0.4)))).toList()),
  );
}

class _TblRow extends StatelessWidget {
  final List<String> cells; final List<bool> accent;
  const _TblRow({required this.cells, required this.accent});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
    child: Row(children: cells.asMap().entries.map((e) => Expanded(child: Text(e.value,
      style: TextStyle(fontSize: 12, fontWeight: accent[e.key] ? FontWeight.w800 : FontWeight.w500,
        color: accent[e.key] ? AppColors.caramel : AppColors.chocolate)))).toList()),
  );
}
