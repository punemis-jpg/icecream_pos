import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../config/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/pos_provider.dart';
import '../services/whatsapp_service.dart';
import '../services/bluetooth_print_service.dart';

class InvoiceWidget {
  static void show(BuildContext context, PosOrder order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _InvoiceSheet(order: order),
    );
  }
}

class _InvoiceSheet extends StatelessWidget {
  final PosOrder order;
  const _InvoiceSheet({required this.order});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(children: [
        Container(
          width: 40,
          height: 4,
          margin: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
              color: AppColors.border, borderRadius: BorderRadius.circular(2)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: Row(children: [
            Text('🧾  Invoice ${order.id}',
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.chocolate)),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
          ]),
        ),
        Expanded(
            child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _InvoicePaper(order: order),
        )),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          decoration: BoxDecoration(
            color: Colors.white,
            border: const Border(top: BorderSide(color: AppColors.border)),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, -3))
            ],
          ),
          child: Row(children: [
            Expanded(
                child: _ActionBtn(
              icon: Icons.print_outlined,
              label: 'Thermal',
              color: AppColors.sky,
              onTap: () =>
                  BluetoothPrintService.instance.printInvoice(order, context),
            )),
            const SizedBox(width: 8),
            Expanded(
                child: _ActionBtn(
              icon: Icons.picture_as_pdf_outlined,
              label: 'PDF/Print',
              color: AppColors.muted,
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Use PDF plugin in production'))),
            )),
            const SizedBox(width: 8),
            Expanded(
                child: _ActionBtn(
              icon: Icons.chat_outlined,
              label: 'WhatsApp',
              color: const Color(0xFF25D366),
              onTap: () {
                if (order.custMobile == null ||
                    order.custMobile!.length != 10) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('No valid mobile for this order'),
                      backgroundColor: AppColors.danger));
                  return;
                }
                WhatsAppService.sendInvoice(order: order);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Opening WhatsApp…'),
                    backgroundColor: Color(0xFF25D366)));
              },
            )),
          ]),
        ),
      ]),
    );
  }
}

class _InvoicePaper extends StatelessWidget {
  final PosOrder order;
  const _InvoicePaper({required this.order});

  @override
  Widget build(BuildContext context) {
    // Read business info from auth — show shop address, NO email
    final user = context.read<AuthProvider>().user;
    final pos = context.read<PosProvider>();
    final now = DateTime.now();
    final bizName = user?.businessName ?? 'POS Management';
    final shopAddr = (user?.shopAddress ?? '').trim();
    final logoPath = user?.logoPath?.isNotEmpty == true
        ? user!.logoPath
        : pos.logoPath?.isNotEmpty == true
            ? pos.logoPath
            : null;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // ── Shop header ───────────────────────────────────────
        Center(
            child: Column(children: [
          if (logoPath != null)
            Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Image.asset(logoPath,
                    height: 60,
                    errorBuilder: (_, __, ___) => const Icon(Icons.store,
                        size: 48, color: AppColors.caramel)))
          else
            const Text('🏪', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 4),
          Text(
            bizName.toUpperCase(),
            style: const TextStyle(
                fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 1.2),
          ),
          if (shopAddr.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              shopAddr,
              style: const TextStyle(color: AppColors.muted, fontSize: 10),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ])),

        const SizedBox(height: 12),
        _Div(),

        // ── Order meta ────────────────────────────────────────
        _Row('Bill No:', order.id, bold: true),
        _Row('Table:', order.tableNo),
        _Row('Date:', '${now.day}/${now.month}/${now.year}'),
        _Row('Time:',
            '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}'),
        if (order.custName?.isNotEmpty == true)
          _Row('Customer:', order.custName!, bold: true),
        if (order.custMobile?.isNotEmpty == true)
          _Row('Mobile:', order.custMobile!),

        _Div(),

        // ── Column headers ────────────────────────────────────
        const Row(children: [
          Expanded(
              flex: 4,
              child: Text('Item',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11))),
          Expanded(
              child: Text('Qty',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11))),
          Expanded(
              child: Text('Rate',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11))),
          Expanded(
              child: Text('Amt',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11))),
        ]),
        _Div(),

        // ── Line items ────────────────────────────────────────
        ...order.items.map((it) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                Expanded(
                    flex: 4,
                    child: Text('${it.emoji} ${it.name} (${it.sizeLabel})',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.chocolate))),
                Expanded(
                    child: Text('${it.qty}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700))),
                Expanded(
                    child: Text('Rs.${it.price.toStringAsFixed(0)}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.muted))),
                Expanded(
                    child: Text('Rs.${it.total.toStringAsFixed(0)}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700))),
              ]),
            )),
        _Div(),

        // ── Totals ────────────────────────────────────────────
        _Row('Subtotal:', 'Rs.${order.subtotal.toStringAsFixed(2)}'),
        if (order.discountAmt > 0)
          _Row('Discount (${order.discount?.label ?? ""}):',
              'Rs.${order.discountAmt.toStringAsFixed(2)}',
              color: AppColors.danger),
        _Row('GST:', 'Rs.${order.gst.toStringAsFixed(2)}'),
        _Div(),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('TOTAL',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          Text('Rs.${order.grandTotal.toStringAsFixed(2)}',
              style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  color: AppColors.caramel)),
        ]),
        _Div(),

        // ── Footer — NO email ─────────────────────────────────
        const Center(
            child: Column(children: [
          SizedBox(height: 8),
          Text('Thank you for visiting! 🍦',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          SizedBox(height: 4),
          Text('Please visit again!',
              style: TextStyle(color: AppColors.muted, fontSize: 11)),
          SizedBox(height: 4),
          Text('Powered by POS Management System',
              style: TextStyle(color: AppColors.border, fontSize: 9)),
        ])),
      ]),
    );
  }
}

class _Div extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
          children: List.generate(
              40,
              (i) => Expanded(
                  child: Container(
                      height: 1,
                      color: i % 2 == 0
                          ? AppColors.border
                          : Colors.transparent)))));
}

class _Row extends StatelessWidget {
  final String l, r;
  final bool bold;
  final Color? color;
  const _Row(this.l, this.r, {this.bold = false, this.color});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(l, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        Text(r,
            style: TextStyle(
                fontSize: 12,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                color: color ?? AppColors.chocolate)),
      ]));
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
          child: Column(children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    color: color, fontSize: 11, fontWeight: FontWeight.w700)),
          ]),
        ),
      );
}
