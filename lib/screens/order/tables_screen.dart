import '../main_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pos_provider.dart';
import '../../providers/language_provider.dart';
import '../../models/models.dart';
import '../../config/app_theme.dart';
import '../../widgets/invoice_widget.dart';

class TablesScreen extends StatelessWidget {
  const TablesScreen({super.key});
  static const _tables = ['T1', 'T2', 'T3', 'T4', 'T5', 'T6'];

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final pos = context.watch<PosProvider>();
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: Text(lang.t('table_orders'))),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 260,
              childAspectRatio: 1.1,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14),
          itemCount: _tables.length,
          itemBuilder: (_, i) {
            final t = _tables[i];
            final order = pos.orderForTable(t);
            final isReady = pos.readyOrders.any((o) => o.tableNo == t);
            return _TableCard(
              table: t,
              order: order,
              isReady: isReady,
              lang: lang,
              onNewOrder: () {
                pos.setTable(t);
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                      builder: (_) => const MainScaffold(initialIndex: 1)),
                  (route) => false,
                );
              },
              onPrintBill: order != null
                  ? () => InvoiceWidget.show(context, order)
                  : null,
              onServe: isReady && order != null
                  ? () {
                      pos.serveOrder(order.id);
                    }
                  : null,
            );
          },
        ),
      ),
    );
  }
}

class _TableCard extends StatelessWidget {
  final String table;
  final PosOrder? order;
  final bool isReady;
  final LanguageProvider lang;
  final VoidCallback onNewOrder;
  final VoidCallback? onPrintBill, onServe;
  const _TableCard(
      {required this.table,
      required this.order,
      required this.isReady,
      required this.lang,
      required this.onNewOrder,
      this.onPrintBill,
      this.onServe});

  @override
  Widget build(BuildContext context) {
    final hasOrder = order != null;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isReady
              ? AppColors.mint
              : hasOrder
                  ? AppColors.caramel
                  : AppColors.border,
          width: isReady || hasOrder ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10)
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(table,
              style: Theme.of(context)
                  .textTheme
                  .displayMedium
                  ?.copyWith(fontSize: 24)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isReady
                  ? AppColors.mint.withValues(alpha: 0.12)
                  : hasOrder
                      ? AppColors.caramel.withValues(alpha: 0.1)
                      : AppColors.vanilla,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              isReady
                  ? '🟢 Ready'
                  : hasOrder
                      ? '🟡 Active'
                      : '⚪ Empty',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: isReady
                    ? AppColors.mint
                    : hasOrder
                        ? AppColors.caramel
                        : AppColors.muted,
              ),
            ),
          ),
        ]),
        const SizedBox(height: 8),
        if (hasOrder) ...[
          if (order!.custName?.isNotEmpty == true)
            Text('��˜� ${order!.custName}',
                style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.sky,
                    fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Expanded(
              child: Text(
            order!.items
                .take(3)
                .map((i) => '${i.qty}� ${i.name} (${i.sizeLabel})')
                .join('\n'),
            style: const TextStyle(
                fontSize: 11, color: AppColors.muted, height: 1.5),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          )),
          const SizedBox(height: 6),
          Text('Rs.${order!.grandTotal.toStringAsFixed(2)}',
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.caramel)),
          const SizedBox(height: 8),
          Row(children: [
            if (onPrintBill != null)
              Expanded(
                  child: _Btn(
                      label: '🧾 Bill',
                      onTap: onPrintBill!,
                      color: AppColors.sky)),
            if (onServe != null) ...[
              const SizedBox(width: 6),
              Expanded(
                  child: _Btn(
                      label: '✅ Serve',
                      onTap: onServe!,
                      color: AppColors.mint)),
            ],
          ]),
        ] else ...[
          const Spacer(),
          SizedBox(
              width: double.infinity,
              child: _Btn(
                label: '+ ${lang.t("new_order")}',
                onTap: onNewOrder,
                color: AppColors.caramel,
              )),
        ],
      ]),
    );
  }
}

class _Btn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color color;
  const _Btn({required this.label, required this.onTap, required this.color});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Center(
              child: Text(label,
                  style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w800))),
        ),
      );
}
