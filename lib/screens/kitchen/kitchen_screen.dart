import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pos_provider.dart';
import '../../providers/language_provider.dart';
import '../../models/models.dart';
import '../../config/app_theme.dart';
import '../../widgets/invoice_widget.dart';

class KitchenScreen extends StatelessWidget {
  const KitchenScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final pos = context.watch<PosProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFF0C1017),
      body: Column(children: [
        _KitchenTopBar(lang: lang, pos: pos),
        Expanded(
            child: Row(children: [
          Expanded(
              child: _KitchenColumn(
            title: '🔵  ${lang.t("new_orders")}',
            headerColor: const Color(0xFF0F1D2E),
            titleColor: AppColors.sky,
            tickets: pos.newOrders,
            ticketClass: _TicketVariant.newOrder,
            action1Label: lang.t('start_prep'),
            onAction1: (o) => pos.moveToPrep(o.id),
            onEdit: (o) => _editOrder(context, o, pos),
          )),
          Expanded(
              child: _KitchenColumn(
            title: '🟡  ${lang.t("preparing")}',
            headerColor: const Color(0xFF1E1205),
            titleColor: AppColors.amber,
            tickets: pos.preparingOrders,
            ticketClass: _TicketVariant.preparing,
            action1Label: lang.t('mark_ready'),
            onAction1: (o) => pos.moveToReady(o.id),
            onEdit: (o) => _editOrder(context, o, pos),
          )),
          Expanded(
              child: _KitchenColumn(
            title: '🟢  ${lang.t("ready")}',
            headerColor: const Color(0xFF071A10),
            titleColor: AppColors.mint,
            tickets: pos.readyOrders,
            ticketClass: _TicketVariant.ready,
            action1Label: lang.t('serve_bill'),
            onAction1: (o) {
              pos.serveOrder(o.id);
              InvoiceWidget.show(context, o);
            },
            onPrintBill: (o) => InvoiceWidget.show(context, o),
          )),
        ])),
      ]),
    );
  }

  void _editOrder(BuildContext ctx, PosOrder o, PosProvider pos) {
    pos.loadOrderForRevision(o);
    ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
      content: Text('Order loaded for editing. Go to Orders tab.'),
      backgroundColor: AppColors.amber,
    ));
  }
}

// ── Top bar ──
class _KitchenTopBar extends StatelessWidget {
  final LanguageProvider lang;
  final PosProvider pos;
  const _KitchenTopBar({required this.lang, required this.pos});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        color: const Color(0xFF141921),
        child: Row(children: [
          Text(lang.t('kitchen_display'),
              style: Theme.of(context)
                  .textTheme
                  .displaySmall
                  ?.copyWith(color: Colors.white, fontSize: 20)),
          const SizedBox(width: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
                color: AppColors.mint.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                      color: AppColors.mint, shape: BoxShape.circle)),
              const SizedBox(width: 5),
              const Text('LIVE',
                  style: TextStyle(
                      color: AppColors.mint,
                      fontSize: 11,
                      fontWeight: FontWeight.w800)),
            ]),
          ),
          const Spacer(),
          _KStat(
              value: '${pos.newOrders.length}',
              label: lang.t('new_k'),
              color: AppColors.sky),
          const SizedBox(width: 22),
          _KStat(
              value: '${pos.preparingOrders.length}',
              label: lang.t('prep_k'),
              color: AppColors.amber),
          const SizedBox(width: 22),
          _KStat(
              value: '${pos.readyOrders.length}',
              label: lang.t('ready_k'),
              color: AppColors.mint),
        ]),
      );
}

class _KStat extends StatelessWidget {
  final String value, label;
  final Color color;
  const _KStat({required this.value, required this.label, required this.color});
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Text(value,
            style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                fontFamily: 'JetBrains Mono',
                shadows: [
                  Shadow(color: color.withValues(alpha: 0.4), blurRadius: 8)
                ])),
        Text(label,
            style: const TextStyle(
                color: Color(0xFF6B7A8D),
                fontSize: 9,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w700)),
      ]);
}

// ── Column ──
enum _TicketVariant { newOrder, preparing, ready }

class _KitchenColumn extends StatelessWidget {
  final String title, action1Label;
  final Color headerColor, titleColor;
  final List<PosOrder> tickets;
  final _TicketVariant ticketClass;
  final Function(PosOrder) onAction1;
  final Function(PosOrder)? onEdit, onPrintBill;
  const _KitchenColumn({
    required this.title,
    required this.action1Label,
    required this.headerColor,
    required this.titleColor,
    required this.tickets,
    required this.ticketClass,
    required this.onAction1,
    this.onEdit,
    this.onPrintBill,
  });
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF141921),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF2A3340)),
        ),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
                color: headerColor,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(13))),
            child: Row(children: [
              Expanded(
                  child: Text(title,
                      style: TextStyle(
                          color: titleColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                decoration: BoxDecoration(
                    color: titleColor.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(8)),
                child: Text('${tickets.length}',
                    style: TextStyle(
                        color: titleColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w800)),
              ),
            ]),
          ),
          Expanded(
            child: tickets.isEmpty
                ? const Center(
                    child: Text('No orders',
                        style: TextStyle(
                            color: Color(0xFF3A4455),
                            fontSize: 13,
                            fontWeight: FontWeight.w600)))
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: tickets.length,
                    itemBuilder: (_, i) => _Ticket(
                      order: tickets[i],
                      variant: ticketClass,
                      action1Label: action1Label,
                      onAction1: () => onAction1(tickets[i]),
                      onEdit: onEdit != null ? () => onEdit!(tickets[i]) : null,
                      onPrintBill: onPrintBill != null
                          ? () => onPrintBill!(tickets[i])
                          : null,
                    ),
                  ),
          ),
        ]),
      );
}

// ── Ticket ──
class _Ticket extends StatefulWidget {
  final PosOrder order;
  final _TicketVariant variant;
  final String action1Label;
  final VoidCallback onAction1;
  final VoidCallback? onEdit, onPrintBill;
  const _Ticket(
      {required this.order,
      required this.variant,
      required this.action1Label,
      required this.onAction1,
      this.onEdit,
      this.onPrintBill});
  @override
  State<_Ticket> createState() => _TicketState();
}

class _TicketState extends State<_Ticket> {
  late int _seconds;
  late final _timer = Stream.periodic(const Duration(seconds: 1)).listen((_) {
    if (mounted) setState(() => _seconds++);
  });

  @override
  void initState() {
    super.initState();
    _seconds = DateTime.now().difference(widget.order.createdAt).inSeconds;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String get _timeStr {
    final m = _seconds ~/ 60;
    final s = _seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Color get _timerColor => _seconds > 420
      ? AppColors.danger
      : _seconds > 240
          ? AppColors.amber
          : AppColors.mint;
  String get _urgency => _seconds > 420
      ? 'urgent'
      : _seconds > 240
          ? 'warn'
          : 'ok';
  Color get _borderColor {
    switch (widget.variant) {
      case _TicketVariant.newOrder:
        return AppColors.sky;
      case _TicketVariant.preparing:
        return AppColors.amber;
      case _TicketVariant.ready:
        return AppColors.mint;
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.order;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1C2431),
        borderRadius: BorderRadius.circular(10),
        border: Border(left: BorderSide(color: _borderColor, width: 3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(o.id,
              style: const TextStyle(
                  color: Color(0xFFE0E8F0),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'JetBrains Mono')),
          const Spacer(),
          Text(o.tableNo,
              style: const TextStyle(color: Color(0xFF6B7A8D), fontSize: 10)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
                color: _timerColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6)),
            child: Text(_timeStr,
                style: TextStyle(
                    color: _timerColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700)),
          ),
        ]),
        if (o.custName?.isNotEmpty == true) ...[
          const SizedBox(height: 4),
          Text(
              '👤 ${o.custName}${o.custMobile != null ? "  📱 ${o.custMobile}" : ""}',
              style: const TextStyle(color: Color(0xFF6B7A8D), fontSize: 10)),
        ],
        const SizedBox(height: 8),
        ...o.items.map((it) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(children: [
                Text('×${it.qty}',
                    style: const TextStyle(
                        color: AppColors.caramel,
                        fontSize: 11,
                        fontWeight: FontWeight.w800)),
                const SizedBox(width: 6),
                Text('${it.emoji} ${it.name}',
                    style: const TextStyle(
                        color: Color(0xFFC8D6E5), fontSize: 11)),
                const SizedBox(width: 4),
                Text('(${it.sizeLabel})',
                    style:
                        const TextStyle(color: Color(0xFF6B7A8D), fontSize: 9)),
              ]),
            )),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
              child: _TkBtn(
                  label: widget.action1Label,
                  color: _borderColor,
                  onTap: widget.onAction1)),
          if (widget.onEdit != null) ...[
            const SizedBox(width: 5),
            _TkBtn(
                label: '✏️',
                color: AppColors.caramel,
                onTap: widget.onEdit!,
                width: 36),
          ],
          if (widget.onPrintBill != null) ...[
            const SizedBox(width: 5),
            _TkBtn(
                label: '🧾',
                color: AppColors.amber,
                onTap: widget.onPrintBill!,
                width: 36),
          ],
        ]),
      ]),
    );
  }
}

class _TkBtn extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  final double? width;
  const _TkBtn(
      {required this.label,
      required this.color,
      required this.onTap,
      this.width});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: width,
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
              child: Text(label,
                  style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w800))),
        ),
      );
}
