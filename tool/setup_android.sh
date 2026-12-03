#!/usr/bin/env bash
# Genera la carpeta android/ del proyecto y ajusta el manifiesto.
# Uso (desde la raíz del proyecto):  bash tool/setup_android.sh
set -euo pipefail

if ! command -v flutter >/dev/null 2>&1; then
  echo "No se encontró Flutter. Instálalo desde https://docs.flutter.dev/get-started/install" >&2
  exit 1
fi

# 1. Crea android/ sin tocar lib/, test/ ni pubspec.yaml existentes.
flutter create --org co.elanden --project-name callejero --platforms android .

MANIFEST="android/app/src/main/AndroidManifest.xml"

# 2-4. Ajustes del manifiesto (perl funciona igual en macOS y Linux).
grep -q "android.permission.INTERNET" "$MANIFEST" || perl -0pi -e 's#(<manifest xmlns:android="http://schemas.android.com/apk/res/android">)#$1\n    <uses-permission android:name="android.permission.INTERNET"/>#' "$MANIFEST"

# Nombre visible de la app.
perl -pi -e 's#android:label="callejero"#android:label="Callejero"#' "$MANIFEST"

# Permite abrir enlaces web (fuentes de noticias) en Android 11+.
if ! grep -q 'android:scheme="https"' "$MANIFEST"; then
  perl -0pi -e 's#</manifest>#    <queries>\n        <intent>\n            <action android:name="android.intent.action.VIEW"/>\n            <data android:scheme="https"/>\n        </intent>\n    </queries>\n</manifest>#' "$MANIFEST"
fi

flutter pub get
echo "Listo. Conecta un teléfono o abre un emulador y ejecuta: flutter run"
