#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
flutter pub get
# Keep the previous guest bundle out of the next web build.
dart tool/pack.dart prepare
flutter build web --release --no-pub --no-web-resources-cdn --no-wasm-dry-run
dart tool/pack.dart pack
dart compile js -O2 --no-source-maps -o ../server/engine.cjs tool/engine.dart
(cd .. && node server/verify.cjs)
flutter build apk --release --no-pub
