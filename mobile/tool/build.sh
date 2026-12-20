#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
flutter pub get
# Keep the previous guest bundle out of the next web build.
dart tool/pack.dart prepare
flutter build web --release --no-pub --no-web-resources-cdn --no-wasm-dry-run
dart tool/pack.dart pack
(cd .. && node server/verify.cjs --build)
flutter build apk --release --no-pub
