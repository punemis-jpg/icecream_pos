#!/usr/bin/env python3
"""
Add full Category management to Menu Master:
- Add new category button in sidebar
- Edit category on long press
- Delete category option
- Category shows in sidebar with correct emoji + color
"""
import os
import re

path = os.path.join('lib', 'screens', 'menu', 'menu_screen.dart')

with open(path, 'r', encoding='utf-8', errors='replace') as f:
    content = f.read()

# ── Write complete new menu_screen.dart ──────────────────────────
new_content = '''import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pos_provider.dart';
import '../../providers/language_provider.dart';
import '../../models/models.dart';
import '../../config/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'package:uuid/uuid.dart';
import 'bulk_import_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});
  @override State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  String _catFilter = 'all';
  String _search    = '';
  final _searchCtrl = TextEditingController();

  // Built-in categories — cannot be deleted
  static const _builtInCats = [
    ('all',     'All Items', '🍽️', AppColors.caramel),
    ('scoop',   'Scoops',   '🍦', AppColors.blueberry),
    ('sundae',  'Sundaes',  '🍧', AppColors.strawberry),
    ('shake',   'Shakes',   '🥤', AppColors.sky),
    ('waffle',  'Waffles',  '🧇', AppColors.amber),
    ('topping', 'Toppings', '🍫', AppColors.mint),
  ];

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final pos  = context.watch<PosProvider>();

    final items = pos.menuItems.where((i) {
      final catOk = _catFilter == 'all' || i.category == _catFilter;
      final qOk   = _search.isEmpty ||
          i.name.toLowerCase().contains(_search.toLowerCase());
      return catOk && qOk;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Row(children: [

        // ── Category Sidebar ──────────────────────────────────
        Container(
          width: 190,
          color: Colors.white,
          child: Column(children: [
            _SidebarHeader(
              title: lang.t('menu_master'),
              activeCount: pos.menuItems.where((i) => i.isAvailable).length,
              totalCount:  pos.menuItems.length,
            ),
            Expanded(child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              children: [
                // ── Built-in categories ───────────────────────
                ..._builtInCats.map((c) => _CatItem(
                  emoji:    c.$3,
                  label:    c.$2,
                  color:    c.$4,
                  isActive: _catFilter == c.$1,
                  isCustom: false,
                  onTap:    () => setState(() => _catFilter = c.$1),
                  onEdit:   null,   // built-in: no edit
                  onDelete: null,   // built-in: no delete
                )),

                // ── Custom categories ─────────────────────────
                if (pos.customCategories.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.fromLTRB(12, 10, 12, 4),
                    child: Text('Custom',
                      style: TextStyle(
                        fontSize: 10, fontWeight: FontWeight.w700,
                        color: AppColors.muted, letterSpacing: 0.8))),
                  ...pos.customCategories.map((cat) => _CatItem(
                    emoji:    cat.emoji,
                    label:    cat.name,
                    color:    Color(cat.colorValue),
                    isActive: _catFilter == cat.id,
                    isCustom: true,
                    onTap:    () => setState(() => _catFilter = cat.id),
                    onEdit:   () => _openCategorySheet(context, cat: cat),
                    onDelete: () => _deleteCategory(context, cat),
                  )),
                ],

                const SizedBox(height: 8),
                // ── Add Category button ───────────────────────
                _AddCategoryButton(
                  onTap: () => _openCategorySheet(context)),
              ],
            )),
          ]),
        ),

        // ── Content area ──────────────────────────────────────
        Expanded(child: Column(children: [
          // Top bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Row(children: [
              Expanded(child: AppTextField(
                controller: _searchCtrl,
                hint: 'Search items...',
                onChanged: (v) => setState(() => _search = v),
                prefixIcon: Icons.search,
              )),
              const SizedBox(width: 10),
              AppButton(
                label: '+ \${lang.t("add_item")}',
                icon: Icons.add,
                onTap: () => _openItemSheet(context),
              ),
              const SizedBox(width: 8),
              AppButton(
                label: 'Bulk Import',
                icon: Icons.upload_file_outlined,
                onTap: () => Navigator.push(context,
                  MaterialPageRoute(
                    builder: (_) => const BulkImportScreen())),
                color: AppColors.sky,
                small: true,
              ),
            ]),
          ),

          // Grid
          Expanded(child: items.isEmpty
            ? const EmptyState(emoji: '🍦', message: 'No items found')
            : GridView.builder(
                padding: const EdgeInsets.all(18),
                gridDelegate:
                    const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  childAspectRatio: 0.72,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                itemCount: items.length,
                itemBuilder: (_, i) => _MenuCard(
                  item:     items[i],
                  lang:     lang,
                  onEdit:   () => _openItemSheet(context, item: items[i]),
                  onDelete: () => _deleteItem(context, items[i]),
                  onToggle: () => _toggleAvailability(items[i]),
                ),
              ),
          ),
        ])),
      ]),
    );
  }

  // ── Category sheet (Add / Edit) ───────────────────────────────
  void _openCategorySheet(BuildContext ctx, {MenuCategory? cat}) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CategorySheet(
        cat: cat,
        onSave: (newCat) {
          final pos = context.read<PosProvider>();
          if (cat == null) {
            pos.addCategory(newCat);
          } else {
            pos.updateCategory(newCat);
            // If editing current filter, keep filter active
            if (_catFilter == cat.id) {
              setState(() => _catFilter = newCat.id);
            }
          }
        },
      ),
    );
  }

  // ── Delete category ───────────────────────────────────────────
  void _deleteCategory(BuildContext ctx, MenuCategory cat) {
    final pos = context.read<PosProvider>();
    final itemCount =
        pos.menuItems.where((i) => i.category == cat.id).length;

    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: Text('Delete "\${cat.name}"?'),
        content: Text(itemCount > 0
            ? 'This category has \$itemCount items. '
              'They will remain but uncategorised.'
            : 'Delete this category permanently?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              pos.deleteCategory(cat.id);
              if (_catFilter == cat.id) {
                setState(() => _catFilter = 'all');
              }
              Navigator.pop(ctx);
              ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                content: Text('"\${cat.name}" deleted'),
                backgroundColor: AppColors.danger));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger),
            child: const Text('Delete')),
        ],
      ),
    );
  }

  // ── Item sheet ────────────────────────────────────────────────
  void _openItemSheet(BuildContext ctx, {MenuItem? item}) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ItemSheet(item: item),
    );
  }

  void _deleteItem(BuildContext ctx, MenuItem item) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: Text('Delete "\${item.name}"?'),
        content: const Text(
          'This will remove the item from your menu permanently.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              context.read<PosProvider>().deleteMenuItem(item.id);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger),
            child: const Text('Delete')),
        ],
      ),
    );
  }

  void _toggleAvailability(MenuItem item) {
    context.read<PosProvider>().updateMenuItem(MenuItem(
      id:          item.id,
      name:        item.name,
      description: item.description,
      priceF:      item.priceF,
      priceH:      item.priceH,
      category:    item.category,
      emoji:       item.emoji,
      isAvailable: !item.isAvailable,
      gstRate:     item.gstRate,
    ));
  }
}

// ── Category sidebar item ─────────────────────────────────────────
class _CatItem extends StatelessWidget {
  final String emoji, label;
  final Color  color;
  final bool   isActive, isCustom;
  final VoidCallback  onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _CatItem({
    required this.emoji,
    required this.label,
    required this.color,
    required this.isActive,
    required this.isCustom,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: isCustom ? () => _showOptions(context) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: TextStyle(
            fontSize: 13,
            fontWeight:
                isActive ? FontWeight.w700 : FontWeight.w500,
            color: isActive ? Colors.white : AppColors.muted,
          ), overflow: TextOverflow.ellipsis)),
          // Show edit icon for custom categories
          if (isCustom)
            Icon(Icons.more_vert,
              size: 14,
              color: isActive
                  ? Colors.white.withValues(alpha: 0.7)
                  : AppColors.muted.withValues(alpha: 0.5)),
        ]),
      ),
    );
  }

  void _showOptions(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36, height: 4,
            margin: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2))),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20, vertical: 4),
            child: Row(children: [
              Text(emoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
              Text(label, style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15, color: AppColors.chocolate)),
            ])),
          const Divider(height: 1),
          if (onEdit != null)
            ListTile(
              leading: const Icon(
                Icons.edit_outlined, color: AppColors.caramel),
              title: const Text('Edit Category',
                style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(ctx);
                onEdit!();
              }),
          if (onDelete != null)
            ListTile(
              leading: const Icon(
                Icons.delete_outline, color: AppColors.danger),
              title: const Text('Delete Category',
                style: TextStyle(
                  color: AppColors.danger,
                  fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(ctx);
                onDelete!();
              }),
          const SizedBox(height: 8),
        ],
      )),
    );
  }
}

// ── Add Category button ───────────────────────────────────────────
class _AddCategoryButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddCategoryButton({required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.caramel.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.caramel.withValues(alpha: 0.25)),
      ),
      child: Row(children: [
        Container(
          width: 24, height: 24,
          decoration: BoxDecoration(
            color: AppColors.caramel.withValues(alpha: 0.12),
            shape: BoxShape.circle),
          child: const Icon(
            Icons.add, size: 14, color: AppColors.caramel)),
        const SizedBox(width: 8),
        const Expanded(child: Text('New Category',
          style: TextStyle(
            fontSize: 13, fontWeight: FontWeight.w600,
            color: AppColors.caramel))),
      ]),
    ),
  );
}

// ── Category Sheet (Add / Edit) ───────────────────────────────────
class _CategorySheet extends StatefulWidget {
  final MenuCategory? cat;
  final Function(MenuCategory) onSave;
  const _CategorySheet({this.cat, required this.onSave});
  @override State<_CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends State<_CategorySheet> {
  final _nameCtrl = TextEditingController();
  String _emoji   = '🍨';
  int    _colorValue = 0xFFE8943A;

  static const _emojis = [
    '🍨','🍦','🍧','🍡','🧁','🎂','🍩','🍪','🍫','🍬',
    '🧇','🥤','🍓','🥭','🫐','🌈','☕','🧊','🍰','🫙',
    '🍮','🥧','🍭','🥜','🌽','🥕','🍕','🍔','🌮','🥗',
  ];

  static const _colors = [
    0xFFE8943A, // caramel
    0xFF4A90D9, // blue
    0xFF27AE60, // green
    0xFFE74C3C, // red
    0xFF8E44AD, // purple
    0xFF2C3E50, // dark
    0xFFF39C12, // yellow
    0xFF16A085, // teal
    0xFFE91E63, // pink
    0xFF795548, // brown
  ];

  @override
  void initState() {
    super.initState();
    if (widget.cat != null) {
      _nameCtrl.text = widget.cat!.name;
      _emoji         = widget.cat!.emoji;
      _colorValue    = widget.cat!.colorValue;
    }
  }

  @override
  void dispose() { _nameCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.cat != null;
    return Container(
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(24))),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),

            // Title
            Row(children: [
              Text(
                isEdit ? 'Edit Category' : 'New Category',
                style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w800,
                  color: AppColors.chocolate)),
              const Spacer(),
              // Preview badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Color(_colorValue).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Color(_colorValue).withValues(alpha: 0.3))),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(_emoji,
                    style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 6),
                  Text(
                    _nameCtrl.text.isEmpty
                        ? 'Preview' : _nameCtrl.text,
                    style: TextStyle(
                      color: Color(_colorValue),
                      fontWeight: FontWeight.w700,
                      fontSize: 12)),
                ])),
            ]),
            const SizedBox(height: 20),

            // Name field
            TextField(
              controller: _nameCtrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Category Name *',
                hintText: 'e.g. Beverages, Desserts...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.caramel, width: 2))),
            ),
            const SizedBox(height: 20),

            // Emoji picker
            const Text('Choose Icon',
              style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.w700,
                color: AppColors.chocolate)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: _emojis.map((e) => GestureDetector(
                onTap: () => setState(() => _emoji = e),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: _emoji == e
                        ? Color(_colorValue).withValues(alpha: 0.12)
                        : AppColors.cream,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _emoji == e
                          ? Color(_colorValue)
                          : AppColors.border,
                      width: _emoji == e ? 2 : 1)),
                  child: Center(child: Text(e,
                    style: const TextStyle(fontSize: 22)))),
              )).toList()),
            const SizedBox(height: 20),

            // Color picker
            const Text('Choose Color',
              style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.w700,
                color: AppColors.chocolate)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10, runSpacing: 10,
              children: _colors.map((cv) => GestureDetector(
                onTap: () => setState(() => _colorValue = cv),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: Color(cv),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _colorValue == cv
                          ? AppColors.chocolate
                          : Colors.transparent,
                      width: 3)),
                  child: _colorValue == cv
                      ? const Icon(Icons.check,
                          color: Colors.white, size: 16)
                      : null),
              )).toList()),
            const SizedBox(height: 24),

            // Buttons
            Row(children: [
              Expanded(child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(vertical: 14)),
                child: const Text('Cancel'))),
              const SizedBox(width: 12),
              Expanded(flex: 2, child: ElevatedButton(
                onPressed: () {
                  if (_nameCtrl.text.trim().isEmpty) return;
                  final cat = MenuCategory(
                    id: widget.cat?.id ??
                        const Uuid().v4(),
                    name:       _nameCtrl.text.trim(),
                    emoji:      _emoji,
                    colorValue: _colorValue,
                  );
                  widget.onSave(cat);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isEdit
                          ? '"\${cat.name}" updated'
                          : '"\${cat.name}" category added'),
                      backgroundColor: AppColors.mint));
                },
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(vertical: 14)),
                child: Text(
                  isEdit ? 'Save Changes' : 'Add Category',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800)),
              )),
            ]),
          ],
        ),
      ),
    );
  }
}

// ── Sidebar header ────────────────────────────────────────────────
class _SidebarHeader extends StatelessWidget {
  final String title;
  final int activeCount, totalCount;
  const _SidebarHeader({
    required this.title,
    required this.activeCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 16, 14, 10),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.border))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title,
        style: Theme.of(context).textTheme.displaySmall
            ?.copyWith(fontSize: 18)),
      const SizedBox(height: 6),
      Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(10)),
        child: Row(children: [
          Container(
            width: 8, height: 8,
            decoration: const BoxDecoration(
              color: AppColors.mint, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text('$activeCount active / $totalCount total',
            style: const TextStyle(
              fontSize: 11, color: AppColors.muted,
              fontWeight: FontWeight.w600)),
        ]),
      ),
    ]),
  );
}

// ── Menu item card ────────────────────────────────────────────────
class _MenuCard extends StatelessWidget {
  final MenuItem item;
  final LanguageProvider lang;
  final VoidCallback onEdit, onDelete, onToggle;
  const _MenuCard({
    required this.item, required this.lang,
    required this.onEdit, required this.onDelete, required this.onToggle,
  });

  static const _catColors = {
    'scoop':   AppColors.blueberry,
    'sundae':  AppColors.strawberry,
    'shake':   AppColors.sky,
    'waffle':  AppColors.amber,
    'topping': AppColors.mint,
  };

  @override
  Widget build(BuildContext context) {
    final col = _catColors[item.category] ?? AppColors.caramel;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: item.isAvailable
              ? AppColors.border
              : AppColors.border.withValues(alpha: 0.5)),
        boxShadow: [BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 12, offset: const Offset(0, 3))],
      ),
      child: Column(children: [
        // Emoji area
        Container(
          height: 110,
          decoration: BoxDecoration(
            color: col.withValues(alpha: 0.08),
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(15))),
          child: Stack(children: [
            Center(child: Text(item.emoji,
              style: const TextStyle(fontSize: 52))),
            Positioned(top: 8, right: 8,
              child: GestureDetector(
                onTap: onToggle,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: item.isAvailable
                        ? AppColors.mint : AppColors.muted,
                    borderRadius: BorderRadius.circular(20)),
                  child: Text(
                    item.isAvailable ? 'Active' : 'Off',
                    style: const TextStyle(
                      color: Colors.white, fontSize: 9,
                      fontWeight: FontWeight.w800)),
                )),
            ),
          ]),
        ),
        // Info
        Expanded(child: Padding(
          padding: const EdgeInsets.all(11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Text(item.name, style: const TextStyle(
              fontWeight: FontWeight.w800, fontSize: 13,
              color: AppColors.chocolate),
              maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 3),
            Text(item.description, style: const TextStyle(
              fontSize: 10.5, color: AppColors.muted),
              maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 8),
            Row(children: [
              _priceTag(
                '\${lang.t("full")} Rs.\${item.priceF.toStringAsFixed(0)}',
                AppColors.caramel, const Color(0xFFFFF4EB)),
              const SizedBox(width: 4),
              _priceTag(
                '\${lang.t("half")} Rs.\${item.priceH.toStringAsFixed(0)}',
                AppColors.sky, const Color(0xFFEBF5FF)),
            ]),
            const Spacer(),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              _IconBtn(icon: Icons.edit_outlined,
                color: AppColors.caramel,
                bg: const Color(0xFFFFF4EB), onTap: onEdit),
              const SizedBox(width: 5),
              _IconBtn(icon: Icons.delete_outline,
                color: AppColors.danger,
                bg: const Color(0xFFFFF0F2), onTap: onDelete),
            ]),
          ]),
        )),
      ]),
    );
  }

  Widget _priceTag(String label, Color fg, Color bg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: bg, borderRadius: BorderRadius.circular(6),
      border: Border.all(color: fg.withValues(alpha: 0.25))),
    child: Text(label, style: TextStyle(
      color: fg, fontSize: 10.5, fontWeight: FontWeight.w800)));
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final Color color, bg;
  final VoidCallback onTap;
  const _IconBtn({
    required this.icon, required this.color,
    required this.bg,   required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 28, height: 28,
      decoration: BoxDecoration(
        color: bg, borderRadius: BorderRadius.circular(7)),
      child: Icon(icon, size: 16, color: color)));
}

// ── Add / Edit item bottom sheet ──────────────────────────────────
class _ItemSheet extends StatefulWidget {
  final MenuItem? item;
  const _ItemSheet({this.item});
  @override State<_ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends State<_ItemSheet> {
  final _formKey  = GlobalKey<FormState>();
  late TextEditingController _nameCtrl, _descCtrl, _fullCtrl, _halfCtrl;
  late TextEditingController _gstCtrl;
  String _cat   = 'scoop';
  String _emoji = '🍦';
  bool   _avail = true;

  static const _emojis = [
    '🍦','🍧','🍨','🍡','🍰','🧁','🎂','🍩','🍪','🍫',
    '🍬','🧇','🥤','🍓','🥭','🫐','🌈','☕','🧊','🫙',
    '🍮','🥧','🍭','🥜','🍕','🍔','🌮','🥗','🍜','🥘',
  ];

  @override
  void initState() {
    super.initState();
    final it = widget.item;
    _nameCtrl = TextEditingController(text: it?.name ?? '');
    _descCtrl = TextEditingController(text: it?.description ?? '');
    _fullCtrl = TextEditingController(
      text: it != null ? it.priceF.toStringAsFixed(0) : '');
    _halfCtrl = TextEditingController(
      text: it != null ? it.priceH.toStringAsFixed(0) : '');
    _gstCtrl  = TextEditingController(
      text: it != null ? it.gstRate.toStringAsFixed(0) : '5');
    if (it != null) {
      _cat   = it.category;
      _emoji = it.emoji;
      _avail = it.isAvailable;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _descCtrl.dispose();
    _fullCtrl.dispose(); _halfCtrl.dispose(); _gstCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang   = context.watch<LanguageProvider>();
    final pos    = context.watch<PosProvider>();
    final isEdit = widget.item != null;

    // All categories: built-in + custom
    final allCatOpts = <(String, String)>[
      ('scoop',   'Scoops'),
      ('sundae',  'Sundaes'),
      ('shake',   'Shakes'),
      ('waffle',  'Waffles'),
      ('topping', 'Toppings'),
      ...pos.customCategories.map((c) => (c.id, c.name)),
    ];

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(24))),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            Center(child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Text(isEdit ? lang.t('edit_item') : lang.t('add_item'),
              style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 20),

            // Emoji picker
            Text(lang.t('choose_emoji'), style: const TextStyle(
              fontSize: 11, fontWeight: FontWeight.w700,
              color: AppColors.muted, letterSpacing: 0.6)),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6,
              children: _emojis.map((e) => GestureDetector(
                onTap: () => setState(() => _emoji = e),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 38, height: 38,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _emoji == e
                          ? AppColors.caramel : AppColors.border,
                      width: _emoji == e ? 2 : 1),
                    borderRadius: BorderRadius.circular(8),
                    color: _emoji == e
                        ? AppColors.vanilla : Colors.white),
                  child: Center(child: Text(e,
                    style: const TextStyle(fontSize: 19)))),
              )).toList()),
            const SizedBox(height: 16),

            // Name
            TextFormField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: lang.t('item_name')),
              validator: (v) =>
                  v!.trim().isNotEmpty ? null : 'Required'),
            const SizedBox(height: 10),

            // Description
            TextFormField(
              controller: _descCtrl,
              decoration: InputDecoration(
                labelText: lang.t('description')),
              maxLines: 2),
            const SizedBox(height: 10),

            // Prices + GST
            Row(children: [
              Expanded(child: TextFormField(
                controller: _fullCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: lang.t('full_price'),
                  prefixText: 'Rs. '),
                validator: (v) =>
                    double.tryParse(v ?? '') != null
                        ? null : 'Required')),
              const SizedBox(width: 8),
              Expanded(child: TextFormField(
                controller: _halfCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: lang.t('half_price'),
                  prefixText: 'Rs. '))),
              const SizedBox(width: 8),
              SizedBox(width: 80, child: TextFormField(
                controller: _gstCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'GST %',
                  suffixText: '%'))),
            ]),
            const SizedBox(height: 10),

            // Category dropdown
            DropdownButtonFormField<String>(
              value: allCatOpts.any((c) => c.\$1 == _cat)
                  ? _cat : allCatOpts.first.\$1,
              decoration: InputDecoration(
                labelText: lang.t('category')),
              items: allCatOpts.map((c) => DropdownMenuItem(
                value: c.\$1,
                child: Text(
                  c.\$2[0].toUpperCase() + c.\$2.substring(1))
              )).toList(),
              onChanged: (v) => setState(() => _cat = v!)),
            const SizedBox(height: 10),

            // Availability toggle
            SwitchListTile(
              value: _avail,
              onChanged: (v) => setState(() => _avail = v),
              title: Text(lang.t('availability')),
              subtitle: Text(
                _avail
                    ? lang.t('available')
                    : lang.t('unavailable'),
                style: TextStyle(
                  color: _avail
                      ? AppColors.mint : AppColors.muted)),
              activeThumbColor: AppColors.mint,
              contentPadding: EdgeInsets.zero),
            const SizedBox(height: 20),

            // Save / Cancel
            Row(children: [
              Expanded(child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(vertical: 13)),
                child: Text(lang.t('cancel')))),
              const SizedBox(width: 10),
              Expanded(flex: 2, child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(vertical: 13)),
                child: Text(
                  isEdit ? lang.t('save') : lang.t('add_item'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700)))),
            ]),
          ]),
        ),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final pF  = double.parse(_fullCtrl.text);
    final pH  = double.tryParse(_halfCtrl.text) ?? (pF * 0.6);
    final gst = double.tryParse(_gstCtrl.text)  ?? 5.0;
    final pos = context.read<PosProvider>();
    final item = MenuItem(
      id:          widget.item?.id ?? const Uuid().v4(),
      name:        _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      priceF:      pF,  priceH: pH,
      category:    _cat,
      emoji:       _emoji,
      isAvailable: _avail,
      gstRate:     gst,
    );
    if (widget.item != null) {
      pos.updateMenuItem(item);
    } else {
      pos.addMenuItem(item);
    }
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(
        '\${item.name} \${widget.item != null ? "updated" : "added"}!'),
      backgroundColor: AppColors.mint));
  }
}
'''

with open(path, 'w', encoding='utf-8', newline='') as f:
    f.write(new_content)

print("OK: menu_screen.dart rewritten with full category management")
print()
print("Features added:")
print("  - Add new category: click '+ New Category' at bottom of sidebar")
print("  - Edit category: long-press any custom category > Edit")
print("  - Delete category: long-press any custom category > Delete")
print("  - Built-in categories (Scoops, Sundaes etc) cannot be edited/deleted")
print("  - Category preview shown while creating (emoji + color)")
print("  - 10 color options for custom categories")
print("  - 30 emoji options for custom categories")
print("  - GST field added to item add/edit sheet")
print("  - Custom categories appear in item dropdown")
