import 'package:flutter/material.dart';
import '../models/models.dart';
import '../config/app_theme.dart';

/// Bluetooth thermal printer service.
/// Uses bluetooth_print package (ESC/POS commands).
/// Real integration requires: bluetooth_print: ^4.2.0
class BluetoothPrintService {
  BluetoothPrintService._();
  static final BluetoothPrintService instance = BluetoothPrintService._();

  bool _connected = false;
  String _deviceName = '';
  bool get isConnected => _connected;
  String get deviceName => _deviceName;

  /// Scan and connect to a Bluetooth printer
  Future<bool> connect(BuildContext context) async {
    // In production with bluetooth_print package:
    // final BluetoothPrint _bluetoothPrint = BluetoothPrint.instance;
    // List<BluetoothDevice> devices = await _bluetoothPrint.getBondedDevices();
    // await _bluetoothPrint.connect(selectedDevice);
    //
    // Simulating connection dialog for demo:
    final device = await showDialog<String>(
      context: context,
      builder: (_) => _BluetoothScanDialog(),
    );
    if (device != null) {
      _connected = true;
      _deviceName = device;
      return true;
    }
    return false;
  }

  void disconnect() { _connected = false; _deviceName = ''; }

  /// Print invoice via ESC/POS commands
  Future<void> printInvoice(PosOrder order, BuildContext context) async {
    if (!_connected) {
      final ok = await connect(context);
      if (!ok) return;
    }
    // In production:
    // Map<String, dynamic> config = {};
    // List<LineText> list = [];
    // list.add(LineText(type: LineText.TYPE_TEXT, content: 'ICE CREAM POS', weight: 1, align: LineText.ALIGN_CENTER, linefeed: 1));
    // for (var item in order.items) {
    //   list.add(LineText(type: LineText.TYPE_TEXT, content: '${item.qty}x ${item.name}  Rs.${item.total.toStringAsFixed(0)}', linefeed: 1));
    // }
    // list.add(LineText(type: LineText.TYPE_TEXT, content: 'TOTAL: Rs.${order.grandTotal.toStringAsFixed(2)}', weight: 1, linefeed: 1));
    // await _bluetoothPrint.printReceipt(config, list);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('✅ Printed to $_deviceName'), backgroundColor: AppColors.mint));
  }
}

class _BluetoothScanDialog extends StatefulWidget {
  @override State<_BluetoothScanDialog> createState() => _BluetoothScanDialogState();
}

class _BluetoothScanDialogState extends State<_BluetoothScanDialog> {
  bool _scanning = true;
  final _devices = <String>[];

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
        _scanning = false;
        _devices.addAll(['Xprinter XP-58', 'POS-58 Thermal', 'EPSON TM-T20', 'Star TSP143']);
      });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Text('🖨️ Select Printer'),
      content: SizedBox(
        width: 280, height: 200,
        child: _scanning
          ? const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              CircularProgressIndicator(color: AppColors.caramel),
              SizedBox(height: 12),
              Text('Scanning for devices…', style: TextStyle(color: AppColors.muted)),
            ]))
          : ListView(children: _devices.map((d) => ListTile(
              leading: const Icon(Icons.print, color: AppColors.caramel),
              title: Text(d, style: const TextStyle(fontSize: 13)),
              subtitle: const Text('Bluetooth • Ready', style: TextStyle(fontSize: 11)),
              onTap: () => Navigator.pop(context, d),
            )).toList()),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      ],
    );
  }
}
