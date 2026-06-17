#!/usr/bin/env python3
"""
Fix double-UTF8 mojibake in Dart files.
The files were encoded as UTF-8 but each Unicode char was mis-encoded
via cp1252->UTF8 double encoding.
Fix: decode each UTF-8 sequence back to its original byte, then re-decode as UTF-8.
"""
import os
import re

def fix_mojibake(text):
    """Convert double-encoded UTF-8 string back to correct Unicode."""
    # Encode each character back to its cp1252/latin-1 byte value,
    # using cp1252 for the special cases (like U+0178 -> 0x9F)
    result = bytearray()
    i = 0
    chars = list(text)
    
    # Build a flat byte sequence from each character
    for ch in chars:
        cp = ord(ch)
        if cp < 128:
            result.append(cp)
        elif cp == 0x0178:  # Ÿ -> 0x9F in cp1252
            result.append(0x9F)
        elif cp == 0x0152:  # Œ -> 0x8C in cp1252
            result.append(0x8C)
        elif cp == 0x0153:  # œ -> 0x9C in cp1252
            result.append(0x9C)
        elif cp == 0x017E:  # ž -> 0x9E in cp1252
            result.append(0x9E)
        elif cp == 0x017D:  # Ž -> 0x8E in cp1252
            result.append(0x8E)
        elif cp == 0x2019:  # ' -> 0x92 in cp1252
            result.append(0x92)
        elif cp == 0x2018:  # ' -> 0x91 in cp1252
            result.append(0x91)
        elif cp == 0x201C:  # " -> 0x93 in cp1252
            result.append(0x93)
        elif cp == 0x201D:  # " -> 0x94 in cp1252
            result.append(0x94)
        elif cp == 0x2013:  # – -> 0x96 in cp1252
            result.append(0x96)
        elif cp == 0x2014:  # — -> 0x97 in cp1252
            result.append(0x97)
        elif cp == 0x2022:  # • -> 0x95 in cp1252
            result.append(0x95)
        elif cp == 0x2026:  # … -> 0x85 in cp1252
            result.append(0x85)
        elif cp == 0x20AC:  # € -> 0x80 in cp1252
            result.append(0x80)
        elif cp == 0x2020:  # † -> 0x86 in cp1252
            result.append(0x86)
        elif cp == 0x2021:  # ‡ -> 0x87 in cp1252
            result.append(0x87)
        elif cp == 0x02C6:  # ˆ -> 0x88 in cp1252
            result.append(0x88)
        elif cp == 0x2030:  # ‰ -> 0x89 in cp1252
            result.append(0x89)
        elif cp == 0x0160:  # Š -> 0x8A in cp1252
            result.append(0x8A)
        elif cp == 0x2039:  # ‹ -> 0x8B in cp1252
            result.append(0x8B)
        elif cp == 0x0161:  # š -> 0x9A in cp1252
            result.append(0x9A)
        elif cp == 0x203A:  # › -> 0x9B in cp1252
            result.append(0x9B)
        elif cp == 0x0192:  # ƒ -> 0x83 in cp1252
            result.append(0x83)
        elif cp < 256:
            result.append(cp)
        else:
            # Unknown high char - keep as-is by encoding to UTF-8
            result.extend(ch.encode('utf-8'))
    
    # Now try to decode as UTF-8
    try:
        return result.decode('utf-8')
    except UnicodeDecodeError:
        # Fall back: decode with replacement
        return result.decode('utf-8', errors='replace')


def needs_fixing(text):
    """Check if text has mojibake patterns."""
    patterns = ['°', '¢', '©', '¨', 'Â¹', 'Å¸', 'Â·', 'Â«', 'â€']
    return any(p in text for p in patterns)


files = [
    r"lib\models\models.dart",
    r"lib\providers\pos_provider.dart",
    r"lib\screens\main_scaffold.dart",
    r"lib\screens\admin\admin_screen.dart",
    r"lib\screens\admin\id_management_screen.dart",
    r"lib\screens\auth\register_screen.dart",
    r"lib\screens\menu\bulk_import_screen.dart",
    r"lib\screens\menu\menu_screen.dart",
    r"lib\screens\order\tables_screen.dart",
    r"lib\screens\subscription\subscription_screen.dart",
    r"lib\widgets\invoice_widget.dart",
]

for fpath in files:
    if not os.path.exists(fpath):
        print(f"SKIP (not found): {fpath}")
        continue
    
    # Read as UTF-8
    with open(fpath, 'r', encoding='utf-8', errors='replace') as f:
        original = f.read()
    
    if not needs_fixing(original):
        print(f"CLEAN: {fpath}")
        continue
    
    fixed = fix_mojibake(original)
    
    # Write back as UTF-8 without BOM
    with open(fpath, 'w', encoding='utf-8', newline='') as f:
        f.write(fixed)
    
    print(f"FIXED: {fpath}")

print("\nDone! Verifying...")

# Verify
still_bad = []
for fpath in files:
    if not os.path.exists(fpath):
        continue
    with open(fpath, 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()
    if needs_fixing(content):
        still_bad.append(fpath)

if still_bad:
    print("Still garbled:")
    for f in still_bad:
        print(f"  {f}")
else:
    print("All files clean!")
