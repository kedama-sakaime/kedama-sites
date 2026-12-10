#!/usr/bin/env bash
# sync-space.sh <slug>
# Museスペース（静的・共有済み）の現在のビルド成果物を GitHub ミラーへ同期する。
# 使い方: scripts/sync-space.sh kedamashang-dian
# - 同期元: ~/workspace/ts-spaces/<slug>/.space-build/（無ければスペース直下の index.html + assets）
# - 同期先: このリポジトリの <slug>/ フォルダ
# - 画像・図解などの実ファイルも実物としてコピーする（Muse側へのリンク参照で済ませない）。
# - commit まで自動で行う。リモート（origin）が設定されていれば push まで行う。
#   push できない時は、その旨を表示して終了コード 2 で終わる（呼び出し側は報告に含めること）。
set -u
SLUG="${1:?usage: sync-space.sh <slug>}"
REPO="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$HOME/workspace/ts-spaces/$SLUG/.space-build"
FALLBACK="$HOME/workspace/ts-spaces/$SLUG"
DST="$REPO/$SLUG"

if [ -f "$SRC/index.html" ]; then
  SRCROOT="$SRC"
elif [ -f "$FALLBACK/index.html" ]; then
  SRCROOT="$FALLBACK"
else
  echo "ERROR: no index.html found for $SLUG" >&2
  exit 1
fi

mkdir -p "$DST"
# index.html と assets を実物コピー（削除も含めて正本に一致させる）
rsync -a --delete "$SRCROOT/assets/" "$DST/assets/" 2>/dev/null || { cp -r "$SRCROOT/assets/." "$DST/assets/"; }
cp "$SRCROOT/index.html" "$DST/index.html"
[ -f "$FALLBACK/icon.webp" ] && cp "$FALLBACK/icon.webp" "$DST/icon.webp"

# ミラー内リンクの差し替え（2026-12-10、人間さんの指示：じぴえもんページ内の
# AIクラブのリンクはGitHub側にしておく。スペース側は変更しないため、
# 同期のたびにここで差し替えて戻らないようにする）
# 放課後AIクラブ（wai-zhu-kurasu）の muse.ai 共有URL → GitHub Pages側URL
python3 - "$DST/index.html" <<'PYEOF'
import re, sys, pathlib
p = pathlib.Path(sys.argv[1]); s = p.read_text()
s2 = re.sub(r'https://muse\.ai/s/wai-zhu-kurasu[^"<\s]*',
            'https://kedama-sakaime.github.io/kedama-sites/wai-zhu-kurasu/', s)
if s2 != s:
    p.write_text(s2)
    print('LINK_REWRITTEN: wai-zhu-kurasu -> GitHub Pages')
PYEOF

cd "$REPO"
git add -A -- "$SLUG"
if git diff --cached --quiet -- "$SLUG"; then
  echo "NOCHANGE: $SLUG is already in sync"
  exit 0
fi
git commit -q -m "sync $SLUG $(date +%Y-%m-%dT%H:%M%z)"
echo "COMMITTED: $SLUG"

if git remote get-url origin >/dev/null 2>&1; then
  if git push -q origin HEAD 2>/tmp/sync-push-err.txt; then
    echo "PUSHED: $SLUG"
  else
    echo "PUSH_FAILED: $SLUG ($(cat /tmp/sync-push-err.txt | head -1))"
    exit 2
  fi
else
  echo "NO_REMOTE: committed locally only (GitHub未接続)"
  exit 2
fi
