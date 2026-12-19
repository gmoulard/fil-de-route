#!/usr/bin/env bash
# Construit l'application Flutter pour le Web, branchée sur le faux serveur
# local (même origine que les pages : pas de CORS).
set -euo pipefail
cd "$(dirname "$0")/../../app"
export PATH="/opt/flutter/bin:$PATH"
flutter pub get
flutter build web --release --no-web-resources-cdn \
  --dart-define=ROADLINK_VALIDATION_WEB=true \
  --dart-define=ROADLINK_API=http://localhost:8099/nautilink/api \
  --dart-define=ROADLINK_WEB=http://localhost:8099/nautilink
