#!/usr/bin/env bash
# Generates the Flutter platform scaffolding, then overlays our native engine.
set -euo pipefail
cd "$(dirname "$0")/.."
flutter create --org com.kudukudupukaaran --project-name kudukudupukaaran --platforms=android,ios .
cp -R native_overlay/android/. android/
flutter pub get
echo "Done. Run: flutter run   (use a physical Android phone for unlock testing)"
