#!/usr/bin/env bash
set -euo pipefail

SDK_VERSION="36"
PROJECT_ROOT="$(pwd)"

echo "Jonas Drive Android SDK fix"
echo "Project: $PROJECT_ROOT"
echo "Target compileSdk: $SDK_VERSION"

if [ ! -d "android" ]; then
  echo "Missing android/. Run this first: flutter create ."
  exit 1
fi

python3 - <<'PY'
from pathlib import Path
import os
import re

sdk = "36"
changed = []

def patch_file(path: Path) -> None:
    if not path.exists():
        return
    text = path.read_text()
    original = text

    # Kotlin DSL: compileSdk = flutter.compileSdkVersion / 34 / 35
    text = re.sub(r"compileSdk\s*=\s*flutter\.compileSdkVersion", f"compileSdk = {sdk}", text)
    text = re.sub(r"compileSdk\s*=\s*\d+", f"compileSdk = {sdk}", text)

    # Groovy DSL: compileSdk flutter.compileSdkVersion / compileSdkVersion 34
    text = re.sub(r"compileSdk\s+flutter\.compileSdkVersion", f"compileSdk {sdk}", text)
    text = re.sub(r"compileSdkVersion\s+flutter\.compileSdkVersion", f"compileSdkVersion {sdk}", text)
    text = re.sub(r"compileSdkVersion\s+\d+", f"compileSdkVersion {sdk}", text)
    text = re.sub(r"compileSdk\s+\d+", f"compileSdk {sdk}", text)

    if text != original:
        backup = path.with_suffix(path.suffix + ".bak")
        if not backup.exists():
            backup.write_text(original)
        path.write_text(text)
        changed.append(str(path))

# Patch the actual app project created by `flutter create .`.
for relative in [
    "android/app/build.gradle.kts",
    "android/app/build.gradle",
]:
    patch_file(Path(relative))

# Patch generated/plugin Android projects inside the local project, if present.
for pattern in [
    ".android/**/build.gradle",
    ".android/**/build.gradle.kts",
    "build/**/build.gradle",
    "build/**/build.gradle.kts",
]:
    for path in Path(".").glob(pattern):
        patch_file(path)

# Patch Pub cache plugin projects as a last-resort local development fix.
# This is needed on some Flutter/plugin combinations where :file_picker keeps compileSdk 34.
home = Path.home()
pub_roots = [
    home / ".pub-cache" / "hosted" / "pub.dev",
    home / ".pub-cache" / "hosted" / "pub.dartlang.org",
]
for root in pub_roots:
    if not root.exists():
        continue
    for package_prefix in ["file_picker-", "flutter_plugin_android_lifecycle-"]:
        for package in root.glob(package_prefix + "*"):
            for relative in ["android/build.gradle", "android/build.gradle.kts"]:
                patch_file(package / relative)

print("Changed files:")
if changed:
    for item in changed:
        print("-", item)
else:
    print("- none; files already looked patched or were not present")
PY

echo
echo "Now run:"
echo "flutter clean"
echo "flutter pub get"
echo "flutter run -d emulator-5554"
