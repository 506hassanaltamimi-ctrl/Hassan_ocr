#!/usr/bin/env bash
# تنزيل نماذج اللغة العربية والإنجليزية (tessdata_best) إلى assets/tessdata
# يُستخدم محلياً وقبل البناء في GitHub Actions، لأن الملفين كبيران (~28 MB) ولا يُرفعان إلى المستودع.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
DEST_DIR="$ROOT_DIR/assets/tessdata"
BASE_URL="${TESSDATA_BASE_URL:-https://github.com/tesseract-ocr/tessdata_best/raw/main}"

mkdir -p "$DEST_DIR"

for lang in ara eng; do
  target="$DEST_DIR/${lang}.traineddata"
  if [ -s "$target" ]; then
    echo "موجود مسبقاً: $target"
    continue
  fi
  echo "جارٍ تنزيل ${lang}.traineddata ..."
  tmp="${target}.part"
  if command -v curl >/dev/null 2>&1; then
    curl -fL --retry 5 --retry-delay 3 --connect-timeout 30 -o "$tmp" "${BASE_URL}/${lang}.traineddata"
  elif command -v wget >/dev/null 2>&1; then
    wget -O "$tmp" "${BASE_URL}/${lang}.traineddata"
  else
    echo "خطأ: curl أو wget غير متوفر." >&2
    exit 1
  fi
  mv "$tmp" "$target"
done

echo "تم تجهيز نماذج اللغة في: $DEST_DIR"
