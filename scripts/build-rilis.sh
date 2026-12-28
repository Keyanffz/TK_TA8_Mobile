#!/usr/bin/env bash
# APK rilis untuk HP wali, guru, dan Kepala Sekolah, tersambung ke situs asli.
set -euo pipefail
cd "$(dirname "$0")/.."

SITUS=tarbiyathulathfal8.cloud
APK=build/app/outputs/flutter-apk/app-release.apk
[[ -f android/key.properties ]] || { echo "Kunci rilis belum ada. Jalankan scripts/buat-kunci-rilis.sh dulu." >&2; exit 1; }
[[ -f android/app/google-services.json ]] || { echo "google-services.json belum ada, lihat docs/firebase.md." >&2; exit 1; }

rm -f "$APK"
# Tanpa x86_64: hanya dipakai emulator, dan menambah sepertiga ukuran APK.
flutter build apk --release --target-platform android-arm,android-arm64 \
  --dart-define=API_URL="https://api.$SITUS/api/v1" --dart-define=WEB_URL="https://$SITUS"

VERSI=$(sed -n 's/^version: *//p' pubspec.yaml)
HASIL="build/tk-ta8-${VERSI/+/-}.apk"
cp "$APK" "$HASIL"
ALAT=$(ls -d "${ANDROID_HOME:-$HOME/Android/Sdk}"/build-tools/* | sort -V | tail -1)
"$ALAT/apksigner" verify --print-certs "$HASIL" | grep -E "certificate (DN|SHA-256)"
echo "$HASIL ($(du -h "$HASIL" | cut -f1))"

# Nama file di rilis GitHub harus tetap, karena alamatnya tertanam di web dan di app yang sudah terpasang.
RILIS=build/rilis
mkdir -p "$RILIS"
cp "$HASIL" "$RILIS/tk-ta8.apk"
printf '{"versi": "%s", "kode": %s, "ukuran": %s}\n' "${VERSI%+*}" "${VERSI#*+}" "$(stat -c %s "$HASIL")" > "$RILIS/versi.json"
echo "Siap diterbitkan: $RILIS/tk-ta8.apk dan $RILIS/versi.json, lihat docs/rilis.md bagian 5."
