#!/usr/bin/env bash
# Membuat kunci tanda tangan APK, sekali seumur aplikasi. Password-nya diacak dan hanya ditulis ke android/key.properties.
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."

KUNCI=${KUNCI_RILIS:-$HOME/kunci/tk-ta8-rilis.jks}
PENGATURAN=android/key.properties
for f in "$KUNCI" "$PENGATURAN"; do
  [[ ! -e $f ]] || { echo "$f sudah ada, tidak ditimpa. App yang sudah terpasang hanya bisa diperbarui dengan kunci lama." >&2; exit 1; }
done
git check-ignore -q "$PENGATURAN" || { echo "$PENGATURAN tidak diabaikan git." >&2; exit 1; }

mkdir -p "$(dirname "$KUNCI")"
SANDI=$(openssl rand -hex 24)
export SANDI
keytool -genkeypair -keystore "$KUNCI" -storetype PKCS12 -alias rilis -keyalg RSA -keysize 4096 -validity 10950 \
  -dname "CN=TK Tarbiyatul Athfal 8, L=Semarang, C=ID" -storepass:env SANDI -keypass:env SANDI 2>/dev/null
printf '%s\n' "storeFile=$KUNCI" "storePassword=$SANDI" "keyAlias=rilis" "keyPassword=$SANDI" >"$PENGATURAN"

echo "Kunci rilis dibuat."
echo "Simpan salinan dua file ini di tempat lain (misalnya flashdisk), jangan lewat chat:"
echo "  $KUNCI"
echo "  $PWD/$PENGATURAN"
echo "Kalau hilang, aplikasi yang sudah terpasang tidak bisa diperbarui lagi."
