import os
import re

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
        print(f"SKIP {fpath}")
        continue
    # Read as latin-1 to get raw bytes
    with open(fpath, 'r', encoding='latin-1') as f:
        content = f.read()
    # Re-encode: latin-1 bytes -> utf-8 string
    try:
        fixed = content.encode('latin-1').decode('utf-8')
        with open(fpath, 'w', encoding='utf-8', newline='') as f:
            f.write(fixed)
        print(f"FIXED {fpath}")
    except Exception as e:
        print(f"ERROR {fpath}: {e}")