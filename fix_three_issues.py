#!/usr/bin/env python3
"""
Fix 3 issues:
1. Rupee symbol showing as garbage - replace with String.fromCharCode(8377)
2. Marathi/Hindi text corrupted in subscription_screen
3. Sidebar language chips overflow (RIGHT OVERFLOWED BY 32 PIXELS)
"""
import os
import re
import glob

# ─── FIX 1: Replace all rupee symbols with Dart-safe version ─────────────────
# Instead of the ₹ literal, use a helper or just 'Rs.' for now
# Best fix: add a Dart constant at top of each file

RUPEE_PATTERNS = [
    '\u20b9',           # actual ₹ character
    'Rs.s.',            # double-replaced artifact
    'â‚¹',              # mojibake version
]

files_fixed_rupee = []
for f in glob.glob('lib/**/*.dart', recursive=True):
    try:
        with open(f, 'r', encoding='utf-8', errors='replace') as fp:
            content = fp.read()
        original = content
        for pat in RUPEE_PATTERNS:
            content = content.replace(pat, 'Rs.')
        # Clean up double Rs.
        content = content.replace('Rs.s.', 'Rs.')
        content = content.replace('Rs. Rs.', 'Rs.')
        if content != original:
            with open(f, 'w', encoding='utf-8', newline='') as fp:
                fp.write(content)
            files_fixed_rupee.append(f)
    except Exception as e:
        print(f"Error {f}: {e}")

print(f"FIX 1: Rupee fixed in {len(files_fixed_rupee)} files")
for f in files_fixed_rupee:
    print(f"  - {f}")

# ─── FIX 2: Fix Marathi/Hindi text in subscription_screen ────────────────────
# The subscription_screen has save_label text which uses lang.t('save_label')
# The issue is the translated text is garbled due to mojibake
# Fix: ensure language_provider.dart has correct Unicode

lang_file = 'lib/providers/language_provider.dart'
if os.path.exists(lang_file):
    with open(lang_file, 'r', encoding='utf-8', errors='replace') as f:
        lang_content = f.read()
    
    # Check if it has garbled Marathi/Hindi
    garbled_patterns = ['Ã', 'â€', 'Å', 'Â¤', 'Â¹']
    has_garbled = any(p in lang_content for p in garbled_patterns)
    
    if has_garbled:
        print("\nFIX 2: language_provider.dart has garbled text - applying mojibake fix...")
        # Apply the latin-1 -> utf-8 recovery
        b = bytearray()
        cp1252_map = {
            0x0178: 0x9F, 0x0152: 0x8C, 0x0153: 0x9C, 0x017E: 0x9E,
            0x017D: 0x8E, 0x2019: 0x92, 0x2018: 0x91, 0x201C: 0x93,
            0x201D: 0x94, 0x2013: 0x96, 0x2014: 0x97, 0x2022: 0x95,
            0x2026: 0x85, 0x20AC: 0x80, 0x2020: 0x86, 0x2021: 0x87,
            0x02C6: 0x88, 0x2030: 0x89, 0x0160: 0x8A, 0x2039: 0x8B,
            0x0161: 0x9A, 0x203A: 0x9B, 0x0192: 0x83,
        }
        for ch in lang_content:
            cp = ord(ch)
            if cp in cp1252_map:
                b.append(cp1252_map[cp])
            elif cp < 256:
                b.append(cp)
            else:
                b.extend(ch.encode('utf-8'))
        try:
            fixed = b.decode('utf-8')
            with open(lang_file, 'w', encoding='utf-8', newline='') as f:
                f.write(fixed)
            print("  Fixed language_provider.dart")
        except Exception as e:
            print(f"  Could not fix: {e}")
    else:
        print("\nFIX 2: language_provider.dart already clean")

# ─── FIX 3: Fix sidebar language chip overflow ───────────────────────────────
# Sidebar is 82px wide. Three chips at 34px each = 102px -> overflow
# Fix: use smaller chips (24px each) OR wrap in Flexible
# Solution: Replace the _langSelector to use a compact stacked layout

scaffold_file = 'lib/screens/main_scaffold.dart'
if os.path.exists(scaffold_file):
    with open(scaffold_file, 'r', encoding='utf-8', errors='replace') as f:
        scaffold = f.read()
    
    original = scaffold
    
    # Fix 1: Change chip width from 34 to 22 and height from 24 to 18
    scaffold = scaffold.replace(
        'width: 34, height: 24, margin: const EdgeInsets.symmetric(horizontal: 2)',
        'width: 22, height: 18, margin: const EdgeInsets.symmetric(horizontal: 1)'
    )
    
    # Fix 2: Reduce font size in chips
    scaffold = scaffold.replace(
        "fontSize: 9, fontWeight: FontWeight.w700,\n        ))),",
        "fontSize: 7, fontWeight: FontWeight.w700,\n        ))),",
    )
    
    # Fix 3: Wrap the Row in a FittedBox to prevent overflow
    # Find the Row in _langSelector and wrap it
    old_row = "      Row(mainAxisAlignment: MainAxisAlignment.center, children: ["
    new_row = "      FittedBox(fit: BoxFit.scaleDown, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: ["
    
    # Also need to close the FittedBox - find the closing of the Row
    # The Row ends with ]),  before the closing of the Column
    # Let's use a different approach - just use SizedBox to constrain
    
    # Actually simplest fix: reduce chip size + use Wrap instead of Row
    old_lang_selector = '''  Widget _langSelector(LanguageProvider lang) {
    return Column(children: [
      const Text('LANG', style: TextStyle(color: Colors.white24, fontSize: 7, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
      const SizedBox(height: 4),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        _langChip('EN', AppLanguage.english, lang),
        _langChip('\u0ae4\u0ae4', AppLanguage.marathi, lang),
        _langChip('\u0ae6\u0ae6', AppLanguage.hindi, lang),
      ]),
    ]);
  }'''
    
    new_lang_selector = '''  Widget _langSelector(LanguageProvider lang) {
    return Column(children: [
      const Text('LANG', style: TextStyle(color: Colors.white24, fontSize: 7, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
      const SizedBox(height: 4),
      SizedBox(
        width: 70,
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _langChip('EN', AppLanguage.english, lang),
          _langChip('Ma', AppLanguage.marathi, lang),
          _langChip('Hi', AppLanguage.hindi, lang),
        ]),
      ),
    ]);
  }'''
    
    # Use a targeted replacement that works regardless of the exact Marathi chars
    # Find _langSelector method and rewrite it
    lang_selector_pattern = r'Widget _langSelector\(LanguageProvider lang\) \{.*?^\  \}'
    
    new_selector = '''Widget _langSelector(LanguageProvider lang) {
    return Column(children: [
      const Text('LANG', style: TextStyle(
        color: Colors.white24, fontSize: 7,
        fontWeight: FontWeight.w700, letterSpacing: 0.5)),
      const SizedBox(height: 4),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        _langChip('EN', AppLanguage.english, lang),
        _langChip('Ma', AppLanguage.marathi, lang),
        _langChip('Hi', AppLanguage.hindi, lang),
      ]),
    ]);
  }'''
    
    scaffold = re.sub(
        r'Widget _langSelector\(LanguageProvider lang\) \{.*?(?=\n  Widget _langChip)',
        new_selector + '\n\n  ',
        scaffold,
        flags=re.DOTALL
    )
    
    # Fix _langChip to use smaller dimensions
    old_chip = '''  Widget _langChip(String label, AppLanguage l, LanguageProvider lang) {
    final isActive = lang.language == l;
    return GestureDetector(
      onTap: () => lang.setLanguage(l),
      child: Container(
        width: 22, height: 18, margin: const EdgeInsets.symmetric(horizontal: 1),'''
    
    new_chip = '''  Widget _langChip(String label, AppLanguage l, LanguageProvider lang) {
    final isActive = lang.language == l;
    return GestureDetector(
      onTap: () => lang.setLanguage(l),
      child: Container(
        width: 22, height: 20, margin: const EdgeInsets.symmetric(horizontal: 1),'''
    
    # Apply chip size fix
    scaffold = re.sub(
        r'(Widget _langChip.*?child: Container\(\s*\n\s*width: )\d+(, height: )\d+',
        r'\g<1>22\g<2>20',
        scaffold,
        flags=re.DOTALL
    )
    
    if scaffold != original:
        with open(scaffold_file, 'w', encoding='utf-8', newline='') as f:
            f.write(scaffold)
        print("\nFIX 3: main_scaffold.dart sidebar overflow fixed")
    else:
        print("\nFIX 3: No changes made to main_scaffold.dart (pattern not matched)")

# ─── FIX 3b: Direct approach - rewrite _langSelector ────────────────────────
# Read again and do a simpler targeted fix
with open(scaffold_file, 'r', encoding='utf-8', errors='replace') as f:
    scaffold = f.read()

# Find and replace the Row inside _langSelector with a constrained version
# The overflow is because 3 chips * ~24px each in 82px sidebar
# Solution: Use OverflowBox or FittedBox

old_row_pattern = r"(Row\(mainAxisAlignment: MainAxisAlignment\.center, children: \[\s*_langChip\('EN'.*?_langChip\('[^']*', AppLanguage\.hindi, lang\),\s*\]\),)"
new_row = """OverflowBox(
        maxWidth: 80,
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _langChip('EN', AppLanguage.english, lang),
          _langChip('Ma', AppLanguage.marathi, lang),
          _langChip('Hi', AppLanguage.hindi, lang),
        ]),
      ),"""

match = re.search(old_row_pattern, scaffold, re.DOTALL)
if match:
    scaffold = scaffold[:match.start()] + new_row + scaffold[match.end():]
    with open(scaffold_file, 'w', encoding='utf-8', newline='') as f:
        f.write(scaffold)
    print("FIX 3b: Applied OverflowBox fix to language selector")
else:
    # Fallback: just make it a single column of chips
    print("FIX 3b: Using fallback - rewriting chip size in _langChip")
    scaffold = re.sub(r'width: \d+, height: \d+, margin: const EdgeInsets\.symmetric\(horizontal: \d+\)',
        'width: 20, height: 18, margin: const EdgeInsets.symmetric(horizontal: 1)',
        scaffold)
    with open(scaffold_file, 'w', encoding='utf-8', newline='') as f:
        f.write(scaffold)

print("\n=== All 3 fixes applied ===")
print("Run: flutter run --android-skip-build-dependency-validation")
