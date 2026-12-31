#!/usr/bin/env bash
# يختار آخر ملف zip اترفع على جيت هاب ويفكّه عشان كلود فلير ينشره
set -euo pipefail
cd "$(dirname "$0")"
if [ "$(git rev-parse --is-shallow-repository)" = "true" ]; then
  git fetch -q --unshallow origin || git fetch -q --unshallow https://github.com/zeinahmed15590-sudo/zein-tv.git || true
fi
if [ "$(git rev-parse --is-shallow-repository)" = "true" ]; then
  echo "خطأ: مش قادر أعرف أحدث ملف، فوقفت بدل ما أنشر نسخة قديمة"; exit 1
fi
best=""; top=0
for f in *.zip; do
  [ -e "$f" ] || { echo "خطأ: مفيش ملف zip"; exit 1; }
  t=$(git log -1 --format=%ct -- "$f"); t=${t:-0}
  if [ "$t" -ge "$top" ]; then top=$t; best=$f; fi
done
echo "الملف: $best"
rm -rf _site
if command -v unzip >/dev/null; then unzip -q "$best" -d _site
else python3 -m zipfile -e "$best" _site; fi
[ -f _site/index.html ] || { echo "خطأ: الملف ده مش ملف الموقع"; exit 1; }
echo "تمام: $(find _site -type f | wc -l) ملف"
