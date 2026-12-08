import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "Source")

EMOJI_RE = re.compile(r"[\U0001F300-\U0001FAFF]")
IMPORT_LOCAL_RE = re.compile(r'#import\s+"([^"]+)"')

def audit_all():
    files = sorted(os.listdir(SRC))
    errors = []
    checks = 0

    for fn in files:
        path = os.path.join(SRC, fn)
        with open(path, "r", encoding="utf-8") as f:
            txt = f.read()

        # 1. Zero emojis
        checks += 1
        if EMOJI_RE.search(txt):
            errors.append(f"{fn}: contains prohibited emoji character")

        # 2. Local #import resolution
        for imp in IMPORT_LOCAL_RE.findall(txt):
            checks += 1
            if imp not in files:
                errors.append(f"{fn}: missing local import {imp}")

        # 3. Brace balance
        checks += 1
        if txt.count("{") != txt.count("}"):
            errors.append(f"{fn}: unbalanced braces ({{={txt.count('{')}, }}={txt.count('}')})")

        # 4. Header nullability macros (skip raw C data headers)
        if fn.endswith(".h") and fn != "AdsLogoData.h":
            checks += 1
            if "NS_ASSUME_NONNULL_BEGIN" not in txt or "NS_ASSUME_NONNULL_END" not in txt:
                errors.append(f"{fn}: missing NS_ASSUME_NONNULL_BEGIN/END")

        # 5. Weak self in blocks
        if "^(" in txt or "^ {" in txt or "^{" in txt:
            checks += 1
            if "__weak" not in txt and "dispatch_once" not in txt:
                errors.append(f"{fn}: block used without __weak capture guard")

        # 6. Observer cleanup
        if "addObserver:" in txt:
            checks += 1
            if "removeObserver:" not in txt:
                errors.append(f"{fn}: NSNotificationCenter addObserver without removeObserver")

        # 7. iOS availability guards for Deployment Target 10.0+
        if "connectedScenes" in txt:
            checks += 1
            if "@available(iOS 13.0" not in txt:
                errors.append(f"{fn}: connectedScenes missing @available(iOS 13.0, *)")
        if "nw_path_monitor_create" in txt:
            checks += 1
            if "@available(iOS 12.0" not in txt:
                errors.append(f"{fn}: nw_path_monitor_create missing @available(iOS 12.0, *)")

    print(f"STATIC_AUDIT files={len(files)} checks={checks} errors={len(errors)}")
    for e in errors:
        print("  ERROR:", e)
    return 0 if not errors else 1

if __name__ == "__main__":
    sys.exit(audit_all())
