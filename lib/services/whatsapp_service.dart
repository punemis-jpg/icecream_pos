import 'package:url_launcher/url_launcher.dart';
import '../models/models.dart';

class WhatsAppService {
  static Future<void> sendInvoice({required PosOrder order}) async {
    if (order.custMobile == null) return;
    final lines = order.items
        .map((i) =>
            '  • ${i.qty}× ${i.name} (${i.sizeLabel}) — Rs.${i.total.toStringAsFixed(0)}')
        .join('\n');
    final msg = '''🍦 *Ice Cream POS — Bill ${order.id}*

Dear ${order.custName ?? 'Customer'},

Your order summary:
$lines

${order.discountAmt > 0 ? '─────────────────\nSubtotal: Rs.${order.subtotal.toStringAsFixed(2)}\nDiscount: -Rs.${order.discountAmt.toStringAsFixed(2)}\n' : ''}GST (5%): Rs.${order.gst.toStringAsFixed(2)}
*Total: Rs.${order.grandTotal.toStringAsFixed(2)}*

Table: ${order.tableNo} · ${order.placedAt ?? ''}

'Thank you for visiting!'! 🎉
_Ice Cream POS, Mumbai_''';

    await _launch(order.custMobile!, msg);
  }

  static Future<void> sendScheme({
    required String mobile,
    required String name,
    required String message,
  }) async {
    await _launch(mobile, message);
  }

  static Future<void> sendDirectOffer({
    required String mobile,
    required String name,
  }) async {
    final msg = '''🍦 *Ice Cream POS — Special Offer*

Dear *$name*,

Thank you for your loyalty! 🎉

Enjoy *10% OFF* on your next order.
Use code: *LOYAL10*

📍 Ice Cream POS, Mumbai
📱 Reply to order

_Show this message at the counter to avail discount_''';
    await _launch(mobile, msg);
  }

  static Future<void> _launch(String mobile, String message) async {
    final encoded = Uri.encodeComponent(message);
    final url = Uri.parse('https://wa.me/91$mobile?text=$encoded');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }
}
