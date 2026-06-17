import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pos_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/models.dart';
import '../../config/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/invoice_widget.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});
  @override State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  String _filter = 'All';
  final _nameCtrl   = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _discValCtrl = TextEditingController();
  DiscountType _discType = DiscountType.percent;
  bool _discApplied = false;

  static const _filters = ['All','Scoops','Sundaes','Shakes','Waffles','Toppings'];
  static const _catMap  = {'Scoops':'scoop','Sundaes':'sundae','Shakes':'shake','Waffles':'waffle','Toppings':'topping'};

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final pos  = context.watch<PosProvider>();
    final auth = context.watch<AuthProvider>();

    final items = _filter == 'All'
        ? pos.availableItems
        : pos.availableItems.where((i) => i.category == _catMap[_filter]).toList();

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Row(children: [
        // ── Left: Item picker ──
        Expanded(child: Column(children: [
          // Filter chips
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(children: [
              Expanded(child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: _filters.map((f) => Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: _FilterChip(label: f, active: _filter == f, onTap: () => setState(() => _filter = f)),
                )).toList()),
              )),
              const SizedBox(width: 8),
              AppButton(label: lang.t('table_orders'), icon: Icons.table_restaurant, small: true,
                onTap: () => Navigator.of(context).pushNamed('/tables')),
            ]),
          ),
          // Items grid
          Expanded(child: items.isEmpty
            ? const EmptyState(emoji: '🛍️', message: 'No items in this category')
            : GridView.builder(
                padding: const EdgeInsets.all(14),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 170, childAspectRatio: 0.8,
                  crossAxisSpacing: 10, mainAxisSpacing: 10,
                ),
                itemCount: items.length,
                itemBuilder: (_, i) => _ItemCard(item: items[i], lang: lang),
              ),
          ),
        ])),

        // ── Right: Cart ──
        Container(
          width: 310,
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(left: BorderSide(color: AppColors.border)),
          ),
          child: Column(children: [
            // Cart header
            _CartHeader(lang: lang, count: pos.cartCount,
              onRevise: () => _openReviseModal(context),
            ),
            // Customer info
            _CustomerBar(nameCtrl: _nameCtrl, mobileCtrl: _mobileCtrl, lang: lang,
              onChanged: (n,m) => pos.setCustomer(name: n.isEmpty?null:n, mobile: m.isEmpty?null:m),
            ),
            // Table selector
            _TableBar(selected: pos.selectedTable, onSelect: pos.setTable, lang: lang),
            // Cart items
            Expanded(child: pos.cartItems.isEmpty
              ? _EmptyCart(lang: lang)
              : _CartList(items: pos.cartItems, onQtyChanged: pos.changeQty),
            ),
            // Footer: discount + totals + CTA
            _CartFooter(
              lang: lang, pos: pos,
              discValCtrl: _discValCtrl,
              discType: _discType,
              discApplied: _discApplied,
              onDiscTypeChanged: (t) => setState(() => _discType = t),
              onApplyDiscount: () {
                final v = double.tryParse(_discValCtrl.text);
                if (v == null || v <= 0) return;
                pos.setDiscount(v, _discType);
                setState(() => _discApplied = true);
              },
              onClearDiscount: () { pos.clearDiscount(); setState(() { _discApplied = false; _discValCtrl.clear(); }); },
              onHold: () { pos.clearCart(); setState((){ _discApplied=false; _discValCtrl.clear(); }); },
              onPlaceOrder: () => _placeOrder(context),
              canDiscount: auth.canUse('manual_discount') || true, // basic+ feature
            ),
          ]),
        ),
      ]),
    );
  }

  void _placeOrder(BuildContext ctx) {
    final pos = ctx.read<PosProvider>();
    if (pos.cartItems.isEmpty) {
      _showSnack(ctx, 'Cart is empty', isError: true); return;
    }
    pos.setCustomer(
      name: _nameCtrl.text.trim().isEmpty ? null : _nameCtrl.text.trim(),
      mobile: _mobileCtrl.text.trim().isEmpty ? null : _mobileCtrl.text.trim(),
    );
    final order = pos.placeOrder();
    _nameCtrl.clear(); _mobileCtrl.clear();
    setState(() { _discApplied = false; _discValCtrl.clear(); });
    _showSnack(ctx, '${order.id} sent to Kitchen (${order.tableNo})');
    // Show invoice option
    showDialog(context: ctx, builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Row(children: [
        const Text('🍽️  ', style: TextStyle(fontSize: 22)),
        Text('Order ${order.id} placed!', style: Theme.of(ctx).textTheme.headlineLarge),
      ]),
      content: Text('Table: ${order.tableNo}  •  Total: Rs.${order.grandTotal.toStringAsFixed(2)}'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
        ElevatedButton.icon(
          icon: const Icon(Icons.receipt_long, size: 16),
          label: const Text('Print Bill'),
          onPressed: () { Navigator.pop(ctx); InvoiceWidget.show(ctx, order); },
        ),
      ],
    ));
  }

  void _openReviseModal(BuildContext ctx) {
    final pos = ctx.read<PosProvider>();
    if (pos.allOrders.isEmpty) {
      _showSnack(ctx, 'No placed orders to revise', isError: true); return;
    }
    showModalBottomSheet(
      context: ctx, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => _ReviseModal(orders: pos.allOrders, pos: pos),
    );
  }

  void _showSnack(BuildContext ctx, String msg, {bool isError = false}) {
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? AppColors.danger : AppColors.mint,
      behavior: SnackBarBehavior.floating,
    ));
  }
}

// ── Filter chip ──
class _FilterChip extends StatelessWidget {
  final String label; final bool active; final VoidCallback onTap;
  const _FilterChip({required this.label, required this.active, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: active ? AppColors.caramel : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: active ? AppColors.caramel : AppColors.border, width: 1.5),
      ),
      child: Text(label, style: TextStyle(
        color: active ? Colors.white : AppColors.muted,
        fontSize: 12, fontWeight: FontWeight.w700,
      )),
    ),
  );
}

// ── Item card ──
class _ItemCard extends StatelessWidget {
  final MenuItem item; final LanguageProvider lang;
  const _ItemCard({required this.item, required this.lang});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)],
      ),
      child: Column(children: [
        Expanded(child: Center(child: Text(item.emoji, style: const TextStyle(fontSize: 42)))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(item.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.chocolate),
            textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 0, 6, 10),
          child: Row(children: [
            Expanded(child: _SizeBtn(
              label: '${lang.t("full")}\nRs.${item.priceF.toStringAsFixed(0)}',
              color: AppColors.caramel,
              onTap: () => context.read<PosProvider>().addToCart(item, ItemSize.full),
            )),
            const SizedBox(width: 4),
            Expanded(child: _SizeBtn(
              label: '${lang.t("half")}\nRs.${item.priceH.toStringAsFixed(0)}',
              color: AppColors.sky,
              onTap: () => context.read<PosProvider>().addToCart(item, ItemSize.half),
            )),
          ]),
        ),
      ]),
    );
  }
}

class _SizeBtn extends StatelessWidget {
  final String label; final Color color; final VoidCallback onTap;
  const _SizeBtn({required this.label, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(label, textAlign: TextAlign.center,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w800, height: 1.4)),
    ),
  );
}

// ── Cart header ──
class _CartHeader extends StatelessWidget {
  final LanguageProvider lang; final int count; final VoidCallback onRevise;
  const _CartHeader({required this.lang, required this.count, required this.onRevise});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
    child: Row(children: [
      Text(lang.t('current_order'), style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 16)),
      const Spacer(),
      GestureDetector(
        onTap: onRevise,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(color: AppColors.vanilla, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.border)),
          child: Text('✏️  ${lang.t("revise_order")}', style: const TextStyle(color: AppColors.caramel, fontSize: 11, fontWeight: FontWeight.w700)),
        ),
      ),
      const SizedBox(width: 8),
      Container(
        width: 24, height: 24,
        decoration: const BoxDecoration(color: AppColors.caramel, shape: BoxShape.circle),
        child: Center(child: Text('$count', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800))),
      ),
    ]),
  );
}

// ── Customer bar ──
class _CustomerBar extends StatelessWidget {
  final TextEditingController nameCtrl, mobileCtrl;
  final LanguageProvider lang;
  final Function(String,String) onChanged;
  const _CustomerBar({required this.nameCtrl, required this.mobileCtrl, required this.lang, required this.onChanged});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
    child: Row(children: [
      Expanded(child: _mini(nameCtrl, '👤  ${lang.t("customer_name")}', TextInputType.name)),
      const SizedBox(width: 6),
      Expanded(child: _mini(mobileCtrl, '📱  ${lang.t("customer_mobile")}', TextInputType.phone, maxLen: 10)),
    ]),
  );
  Widget _mini(TextEditingController c, String hint, TextInputType type, {int? maxLen}) =>
    TextField(controller: c, keyboardType: type, maxLength: maxLen,
      style: const TextStyle(fontSize: 12),
      decoration: InputDecoration(
        hintText: hint, hintStyle: const TextStyle(fontSize: 11, color: AppColors.muted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        filled: true, fillColor: AppColors.cream, counterText: '',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.caramel, width: 1.5)),
      ),
    );
}

// ── Table bar ──
class _TableBar extends StatelessWidget {
  final String selected; final Function(String) onSelect; final LanguageProvider lang;
  const _TableBar({required this.selected, required this.onSelect, required this.lang});
  static const _tables = ['T1','T2','T3','T4','T5','T6','Takeaway'];
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
    child: Row(children: [
      Text('${lang.t("table")} ', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.muted)),
      Expanded(child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: _tables.map((t) {
          final isActive = selected == t;
          return GestureDetector(
            onTap: () => onSelect(t),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.only(right: 5),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: isActive ? AppColors.chocolate : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isActive ? AppColors.chocolate : AppColors.border),
              ),
              child: Text(t, style: TextStyle(
                color: isActive ? Colors.white : AppColors.muted,
                fontSize: 11, fontWeight: FontWeight.w700,
              )),
            ),
          );
        }).toList()),
      )),
    ]),
  );
}

// ── Empty cart ──
class _EmptyCart extends StatelessWidget {
  final LanguageProvider lang;
  const _EmptyCart({required this.lang});
  @override
  Widget build(BuildContext context) => Center(child: Column(
    mainAxisAlignment: MainAxisAlignment.center, children: [
      const Text('🛒', style: TextStyle(fontSize: 48)),
      const SizedBox(height: 12),
      Text(lang.t('no_items_cart'), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.muted)),
      const SizedBox(height: 6),
      Text(lang.t('tap_to_add'), style: const TextStyle(fontSize: 12, color: AppColors.muted), textAlign: TextAlign.center),
    ],
  ));
}

// ── Cart list ──
class _CartList extends StatelessWidget {
  final List<OrderItem> items;
  final Function(String, int) onQtyChanged;
  const _CartList({required this.items, required this.onQtyChanged});
  @override
  Widget build(BuildContext context) => ListView.separated(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    itemCount: items.length,
    separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.border),
    itemBuilder: (_, i) {
      final item = items[i];
      final key = '${item.menuItemId}_${item.size.name}';
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Text(item.emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 8),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.chocolate),
              maxLines: 1, overflow: TextOverflow.ellipsis),
            Text('${item.sizeLabel} · Rs.${item.price.toStringAsFixed(0)}',
              style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
          ])),
          Row(children: [
            _QtyBtn(icon: Icons.remove, onTap: () => onQtyChanged(key, -1)),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text('${item.qty}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800))),
            _QtyBtn(icon: Icons.add, onTap: () => onQtyChanged(key, 1)),
          ]),
          const SizedBox(width: 8),
          Text('Rs.${item.total.toStringAsFixed(0)}',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.caramel)),
        ]),
      );
    },
  );
}

class _QtyBtn extends StatelessWidget {
  final IconData icon; final VoidCallback onTap;
  const _QtyBtn({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 24, height: 24,
      decoration: BoxDecoration(
        color: AppColors.cream, borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.border),
      ),
      child: Icon(icon, size: 14, color: AppColors.caramel),
    ),
  );
}

// ── Cart footer ──
class _CartFooter extends StatelessWidget {
  final LanguageProvider lang; final PosProvider pos;
  final TextEditingController discValCtrl;
  final DiscountType discType; final bool discApplied, canDiscount;
  final Function(DiscountType) onDiscTypeChanged;
  final VoidCallback onApplyDiscount, onClearDiscount, onHold, onPlaceOrder;
  const _CartFooter({
    required this.lang, required this.pos,
    required this.discValCtrl, required this.discType, required this.discApplied,
    required this.onDiscTypeChanged, required this.onApplyDiscount, required this.onClearDiscount,
    required this.onHold, required this.onPlaceOrder, required this.canDiscount,
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
    child: Column(children: [
      // Discount
      if (canDiscount) ...[
        Row(children: [
          const Icon(Icons.local_offer_outlined, size: 14, color: AppColors.caramel),
          const SizedBox(width: 5),
          Text(lang.t('manual_discount'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.muted)),
        ]),
        const SizedBox(height: 6),
        Row(children: [
          SizedBox(width: 70, child: TextField(
            controller: discValCtrl, keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 12),
            decoration: InputDecoration(
              hintText: '0', contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              filled: true, fillColor: AppColors.cream,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.danger, width: 1.5)),
            ),
          )),
          const SizedBox(width: 5),
          DropdownButton<DiscountType>(
            value: discType, isDense: true, underline: const SizedBox(),
            style: const TextStyle(fontSize: 12, color: AppColors.chocolate),
            items: [
              DropdownMenuItem(value: DiscountType.percent, child: Text(lang.t('discount_percent'))),
              DropdownMenuItem(value: DiscountType.flat,    child: Text(lang.t('discount_flat'))),
            ],
            onChanged: (t) => onDiscTypeChanged(t!),
          ),
          const Spacer(),
          GestureDetector(onTap: onApplyDiscount, child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(color: const Color(0xFFFFF0F2), borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.danger.withValues(alpha: 0.4))),
            child: Text(lang.t('apply'), style: const TextStyle(color: AppColors.danger, fontSize: 11, fontWeight: FontWeight.w700)),
          )),
          const SizedBox(width: 5),
          if (discApplied) GestureDetector(onTap: onClearDiscount, child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(color: AppColors.vanilla, borderRadius: BorderRadius.circular(8)),
            child: Text(lang.t('clear'), style: const TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.w700)),
          )),
        ]),
        const SizedBox(height: 10),
        const Divider(height: 1),
        const SizedBox(height: 8),
      ],
      // Totals
      _TotalRow(label: lang.t('subtotal'), value: 'Rs.${pos.subtotal.toStringAsFixed(2)}'),
      if (pos.discountAmt > 0) _TotalRow(label: lang.t('discount'), value: '-Rs.${pos.discountAmt.toStringAsFixed(2)}', isDiscount: true),
      _TotalRow(label: lang.t('gst'), value: 'Rs.${pos.gst.toStringAsFixed(2)}'),
      const Divider(height: 12),
      _TotalRow(label: lang.t('total'), value: 'Rs.${pos.grandTotal.toStringAsFixed(2)}', isGrand: true),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: OutlinedButton(
          onPressed: onHold,
          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
          child: Text(lang.t('hold'), style: const TextStyle(fontWeight: FontWeight.w700)),
        )),
        const SizedBox(width: 8),
        Expanded(flex: 2, child: ElevatedButton(
          onPressed: pos.cartItems.isEmpty ? null : onPlaceOrder,
          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
          child: Text(lang.t('place_order'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
        )),
      ]),
    ]),
  );
}

class _TotalRow extends StatelessWidget {
  final String label, value; final bool isDiscount, isGrand;
  const _TotalRow({required this.label, required this.value, this.isDiscount=false, this.isGrand=false});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: TextStyle(
        fontSize: isGrand ? 15 : 12.5, fontWeight: isGrand ? FontWeight.w800 : FontWeight.w500,
        color: isGrand ? AppColors.chocolate : AppColors.muted,
      )),
      Text(value, style: TextStyle(
        fontSize: isGrand ? 15 : 12.5, fontWeight: FontWeight.w800,
        color: isDiscount ? AppColors.danger : isGrand ? AppColors.caramel : AppColors.chocolate,
      )),
    ]),
  );
}

// ── Revise order modal ──
class _ReviseModal extends StatelessWidget {
  final List<PosOrder> orders; final PosProvider pos;
  const _ReviseModal({required this.orders, required this.pos});
  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(height: 4, width: 40, margin: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
      Padding(
        padding: const EdgeInsets.fromLTRB(20,0,20,8),
        child: Text('Revise Order', style: Theme.of(context).textTheme.displaySmall),
      ),
      Flexible(child: ListView.builder(
        shrinkWrap: true, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: orders.length,
        itemBuilder: (_, i) {
          final o = orders[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.cream, borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(o.id, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.chocolate)),
                  const SizedBox(width: 8),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(color: AppColors.vanilla, borderRadius: BorderRadius.circular(8)),
                    child: Text(o.tableNo, style: const TextStyle(color: AppColors.caramel, fontSize: 11, fontWeight: FontWeight.w700))),
                ]),
                const SizedBox(height: 4),
                Text(o.items.map((it) => '${it.qty}× ${it.name} (${it.sizeLabel})').join(' · '),
                  style: const TextStyle(fontSize: 11, color: AppColors.muted), maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text('Rs.${o.grandTotal.toStringAsFixed(2)} · ${o.placedAt ?? ""}',
                  style: const TextStyle(color: AppColors.caramel, fontWeight: FontWeight.w700, fontSize: 12)),
              ])),
              const SizedBox(width: 10),
              Column(children: [
                GestureDetector(
                  onTap: () { pos.loadOrderForRevision(o); Navigator.pop(context); },
                  child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: AppColors.vanilla, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.border)),
                    child: const Text('✏️ Edit', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.caramel))),
                ),
                const SizedBox(height: 5),
                GestureDetector(
                  onTap: () { Navigator.pop(context); InvoiceWidget.show(context, o); },
                  child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFFEBF5FF), borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.sky.withValues(alpha: 0.4))),
                    child: const Text('🧾 Bill', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.sky))),
                ),
              ]),
            ]),
          );
        },
      )),
      const SizedBox(height: 16),
    ]),
  );
}
