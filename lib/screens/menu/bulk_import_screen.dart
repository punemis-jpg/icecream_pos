import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../config/app_theme.dart';
import '../../providers/pos_provider.dart';
import '../../models/models.dart';

// ─── Bulk Import Screen ───────────────────────────────────────────
class BulkImportScreen extends StatefulWidget {
  const BulkImportScreen({super.key});
  @override State<BulkImportScreen> createState() => _BulkImportScreenState();
}

class _BulkImportScreenState extends State<BulkImportScreen> {
  static const _builtInCats = [
    ('scoop',   '🍦', 'Scoops'),
    ('sundae',  '🍧', 'Sundaes'),
    ('shake',   '🥤', 'Shakes'),
    ('waffle',  '🧇', 'Waffles'),
    ('topping', '🍫', 'Toppings'),
  ];

  static const _itemEmojis = [
    '🍦','🍧','🍨','🍡','🧁','�‚','🍩','🍪','🍫','🍬',
    '🧇','🥤','🍓','🥭','🫐','🌈','�˜�','🧊','🍰','�™',
    '🍮','🥧','🍭','🍡','🥜','🫒','🌽','🥕',
  ];

  String _selectedCat = 'scoop';
  double _defaultGst  = 5.0;
  bool   _importing   = false;

  final List<_Row> _rows = [_Row(), _Row(), _Row()];
  final _csvCtrl = TextEditingController();

  @override Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();
    final allCats = [
      ..._builtInCats.map((c) => (c.$1, c.$2, c.$3)),
      ...pos.customCategories.map((c) => (c.id, c.emoji, c.name)),
    ];
    final validCount = _rows.where((r) => r.name.trim().isNotEmpty && r.priceF > 0).length;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('📥  Bulk Import Items'),
        backgroundColor: AppColors.chocolate, foregroundColor: Colors.white,
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.help_outline, color: Colors.white, size: 16),
            label: const Text('Format', style: TextStyle(color: Colors.white)),
            onPressed: _showFormat),
        ],
      ),
      body: Column(children: [

        // ── Settings bar ───────────────────────────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(children: [
            const Text('Category:',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(width: 8),
            Expanded(child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedCat,
                isExpanded: true,
                items: allCats.map((c) => DropdownMenuItem(
                  value: c.$1,
                  child: Text('${c.$2} ${c.$3}',
                    overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (v) { if (v != null) setState(() => _selectedCat = v); },
              ))),
            const SizedBox(width: 10),
            const Text('GST:', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(width: 4),
            DropdownButtonHideUnderline(child: DropdownButton<double>(
              value: _defaultGst,
              items: [0, 5, 12, 18, 28].map((g) => DropdownMenuItem(
                value: g.toDouble(), child: Text('$g%'))).toList(),
              onChanged: (v) { if (v != null) setState(() => _defaultGst = v); },
            )),
          ]),
        ),

        // ── CSV paste area ─────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
          child: Column(children: [
            TextField(
              controller: _csvCtrl, maxLines: 3,
              style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
              decoration: InputDecoration(
                hintText: 'Paste CSV here: Name | Desc | FullPrice | HalfPrice | Emoji | GST%\n'
                    'Classic Vanilla | Madagascar cream | 89 | 55 | 🍦 | 5\n'
                    'Choco Fudge | Dark chocolate | 99 | 60 | 🍫 | 5',
                hintStyle:
                    const TextStyle(fontSize: 10, color: AppColors.muted),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10)),
                contentPadding: const EdgeInsets.all(10),
              ),
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.upload_file, size: 14),
                label: const Text('Parse CSV'),
                onPressed: _parseCsv,
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  textStyle: const TextStyle(fontSize: 12)),
              ),
            ),
            const Row(children: [
              Expanded(child: Divider()),
              Padding(padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text('or fill manually',
                  style: TextStyle(fontSize: 11, color: AppColors.muted))),
              Expanded(child: Divider()),
            ]),
          ]),
        ),

        // ── Manual rows ────────────────────────────────────────
        Expanded(child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          itemCount: _rows.length + 1,
          itemBuilder: (ctx, i) {
            if (i == _rows.length) {
              return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: OutlinedButton.icon(
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add Row'),
                onPressed: () => setState(() => _rows.add(_Row()))));
            }
            return _RowWidget(
              key: ValueKey(i), row: _rows[i], index: i + 1,
              emojis: _itemEmojis,
              onDelete: () => setState(() {
                if (_rows.length > 1) _rows.removeAt(i);
              }),
            );
          },
        )),

        // ── Footer ────────────────────────────────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
          child: Row(children: [
            Expanded(child: OutlinedButton(
              onPressed: validCount > 0 ? () => _preview(pos) : null,
              child: const Text('Preview'))),
            const SizedBox(width: 10),
            Expanded(flex: 2, child: ElevatedButton.icon(
              icon: _importing
                  ? const SizedBox(width: 14, height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.upload, size: 16),
              label: Text(_importing
                  ? 'Importing…'
                  : 'Import $validCount Item${validCount == 1 ? "" : "s"}'),
              onPressed: _importing || validCount == 0
                  ? null
                  : () => _doImport(pos),
            )),
          ]),
        ),
      ]),
    );
  }

  void _parseCsv() {
    final lines = _csvCtrl.text
        .trim()
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .toList();
    if (lines.isEmpty) return;

    final parsed = <_Row>[];
    for (final line in lines) {
      final parts = line.split('|').map((p) => p.trim()).toList();
      if (parts.isEmpty || parts[0].isEmpty) continue;
      final r = _Row()
        ..name   = parts.isNotEmpty ? parts[0] : ''
        ..desc   = parts.length > 1 ? parts[1] : ''
        ..priceF = parts.length > 2 ? (double.tryParse(parts[2]) ?? 0) : 0
        ..priceH = parts.length > 3 ? (double.tryParse(parts[3]) ?? 0) : 0
        ..emoji  = parts.length > 4 ? parts[4] : ''
        ..gst    = parts.length > 5 ? (double.tryParse(parts[5]) ?? _defaultGst) : _defaultGst;
      parsed.add(r);
    }
    if (parsed.isNotEmpty) {
      setState(() { _rows.clear(); _rows.addAll(parsed); });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${parsed.length} rows parsed'),
        backgroundColor: AppColors.mint));
    }
  }

  void _preview(PosProvider pos) {
    final valid = _validRows();
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PreviewSheet(
        items: valid.map((r) => _toMenuItem(r)).toList(),
        category: _catName(pos),
        onConfirm: () => _doImport(pos),
      ),
    );
  }

  Future<void> _doImport(PosProvider pos) async {
    final valid = _validRows();
    setState(() => _importing = true);
    await Future.delayed(const Duration(milliseconds: 200));
    for (final r in valid) {
      pos.addMenuItem(_toMenuItem(r));
    }
    if (mounted) {
      setState(() => _importing = false);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('✓ ${valid.length} items imported to ${_catName(pos)}'),
        backgroundColor: AppColors.mint));
    }
  }

  List<_Row> _validRows() =>
      _rows.where((r) => r.name.trim().isNotEmpty && r.priceF > 0).toList();

  MenuItem _toMenuItem(_Row r) => MenuItem(
    id: const Uuid().v4(),
    name: r.name.trim(),
    description: r.desc.trim(),
    priceF: r.priceF,
    priceH: r.priceH > 0 ? r.priceH : (r.priceF * 0.6).roundToDouble(),
    category: _selectedCat,
    emoji: r.emoji.isNotEmpty ? r.emoji : '🍦',
    isAvailable: true,
    gstRate: r.gst > 0 ? r.gst : _defaultGst,
  );

  String _catName(PosProvider pos) {
    for (final c in _builtInCats) {
      if (c.$1 == _selectedCat) return c.$3;
    }
    try {
      return pos.customCategories.firstWhere((c) => c.id == _selectedCat).name;
    } catch (_) {
      return _selectedCat;
    }
  }

  void _showFormat() {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('CSV Format'),
      content: SingleChildScrollView(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('One item per line, pipe-separated:',
            style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(8)),
            child: const SelectableText(
              'Name | Description | Full Price | Half Price | Emoji | GST%\n\n'
              'Classic Vanilla | Madagascar cream | 89 | 55 | 🍦 | 5\n'
              'Choco Fudge | Dark chocolate | 99 | 60 | 🍫 | 5\n'
              'Mango Tango | Fresh mango | 109 | 65 | 🥭 | 5',
              style: TextStyle(fontFamily: 'monospace', fontSize: 11))),
          const SizedBox(height: 8),
          const Text(
            '• Name and Full Price are required\n'
            '• Half Price defaults to 60% of Full if blank\n'
            '• Emoji defaults to 🍦 if blank\n'
            '• GST defaults to selected rate if blank',
            style: TextStyle(fontSize: 11, color: AppColors.muted, height: 1.6)),
        ])),
      actions: [TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Got it'))],
    ));
  }
}

// ─── Row data model ───────────────────────────────────────────────
class _Row {
  String name = '', desc = '', emoji = '';
  double priceF = 0, priceH = 0, gst = 5;
}

// ─── Row widget ───────────────────────────────────────────────────
class _RowWidget extends StatefulWidget {
  final _Row row; final int index;
  final List<String> emojis; final VoidCallback onDelete;
  const _RowWidget({super.key, required this.row, required this.index,
    required this.emojis, required this.onDelete});
  @override State<_RowWidget> createState() => _RowWidgetState();
}
class _RowWidgetState extends State<_RowWidget> {
  late final TextEditingController _name, _desc, _pF, _pH;

  @override void initState() {
    super.initState();
    _name = TextEditingController(text: widget.row.name);
    _desc = TextEditingController(text: widget.row.desc);
    _pF   = TextEditingController(
      text: widget.row.priceF > 0
          ? widget.row.priceF.toStringAsFixed(0) : '');
    _pH   = TextEditingController(
      text: widget.row.priceH > 0
          ? widget.row.priceH.toStringAsFixed(0) : '');
  }

  @override Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white, borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border)),
    child: Column(children: [
      Row(children: [
        // Row number
        Container(
          width: 22, height: 22,
          decoration: BoxDecoration(
            color: AppColors.caramel.withValues(alpha: 0.1),
            shape: BoxShape.circle),
          child: Center(child: Text('${widget.index}',
            style: const TextStyle(
              fontSize: 10, fontWeight: FontWeight.w800,
              color: AppColors.caramel)))),
        const SizedBox(width: 6),
        // Emoji
        GestureDetector(
          onTap: () => showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Pick Emoji'),
              content: Wrap(spacing: 6, runSpacing: 6,
                children: widget.emojis.map((e) => GestureDetector(
                  onTap: () {
                    setState(() => widget.row.emoji = e);
                    Navigator.pop(context);
                  },
                  child: Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.cream,
                      borderRadius: BorderRadius.circular(8)),
                    child: Center(child: Text(e,
                      style: const TextStyle(fontSize: 24)))))).toList()),
            )),
          child: Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: AppColors.cream, borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border)),
            child: Center(child: Text(
              widget.row.emoji.isNotEmpty ? widget.row.emoji : '🍦',
              style: const TextStyle(fontSize: 22))))),
        const SizedBox(width: 8),
        // Name
        Expanded(child: TextField(
          controller: _name,
          onChanged: (v) => widget.row.name = v,
          decoration: const InputDecoration(
            hintText: 'Item name *', isDense: true,
            contentPadding:
                EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            border: OutlineInputBorder()))),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: widget.onDelete,
          child: Container(
            width: 28, height: 28,
            decoration: BoxDecoration(
              color: AppColors.danger.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(7)),
            child: const Icon(Icons.close,
              size: 15, color: AppColors.danger))),
      ]),
      const SizedBox(height: 6),
      Row(children: [
        // Description
        Expanded(flex: 3, child: TextField(
          controller: _desc,
          onChanged: (v) => widget.row.desc = v,
          decoration: const InputDecoration(
            hintText: 'Description', isDense: true,
            contentPadding:
                EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            border: OutlineInputBorder()))),
        const SizedBox(width: 6),
        // Full price
        SizedBox(width: 76, child: TextField(
          controller: _pF, keyboardType: TextInputType.number,
          onChanged: (v) => widget.row.priceF = double.tryParse(v) ?? 0,
          decoration: const InputDecoration(
            hintText: 'Full �‚� *', isDense: true,
            contentPadding:
                EdgeInsets.symmetric(horizontal: 8, vertical: 9),
            border: OutlineInputBorder()))),
        const SizedBox(width: 6),
        // Half price
        SizedBox(width: 76, child: TextField(
          controller: _pH, keyboardType: TextInputType.number,
          onChanged: (v) => widget.row.priceH = double.tryParse(v) ?? 0,
          decoration: const InputDecoration(
            hintText: 'Half �‚�', isDense: true,
            contentPadding:
                EdgeInsets.symmetric(horizontal: 8, vertical: 9),
            border: OutlineInputBorder()))),
      ]),
    ]),
  );
}

// ─── Preview Sheet ────────────────────────────────────────────────
class _PreviewSheet extends StatelessWidget {
  final List<MenuItem> items; final String category; final VoidCallback onConfirm;
  const _PreviewSheet({required this.items, required this.category, required this.onConfirm});

  @override Widget build(BuildContext context) => Container(
    height: MediaQuery.of(context).size.height * 0.65,
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    child: Column(children: [
      Container(width: 40, height: 4,
        margin: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.border, borderRadius: BorderRadius.circular(2))),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(children: [
          Expanded(child: Text(
            'Preview — ${items.length} items → $category',
            style: const TextStyle(
              fontSize: 15, fontWeight: FontWeight.w800,
              color: AppColors.chocolate))),
          ElevatedButton(
            onPressed: () { Navigator.pop(context); onConfirm(); },
            child: const Text('Confirm Import',
              style: TextStyle(fontWeight: FontWeight.w700))),
        ])),
      const Divider(height: 16),
      Expanded(child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        itemBuilder: (_, i) {
          final it = items[i];
          return ListTile(
            dense: true,
            leading: Text(it.emoji,
              style: const TextStyle(fontSize: 24)),
            title: Text(it.name,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            subtitle: Text(it.description,
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11)),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('�‚�${it.priceF.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 13,
                  color: AppColors.caramel)),
              Text('H:�‚�${it.priceH.toStringAsFixed(0)} · GST ${it.gstRate.toStringAsFixed(0)}%',
                style: const TextStyle(fontSize: 10, color: AppColors.muted)),
            ]),
          );
        },
      )),
    ]),
  );
}