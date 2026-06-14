#!/usr/bin/env bash
#
# install-apk.sh — ビルド済みAPKをPCから一発でインストール（＆起動）する
#
# 使い方:
#   ./scripts/install-apk.sh <APKファイル> [パッケージ名]
#
# 例:
#   ./scripts/install-apk.sh app-debug.apk
#   ./scripts/install-apk.sh app-debug.apk com.yourcompany.yourgame
#
set -euo pipefail

APK="${1:-}"
PACKAGE="${2:-}"

if [[ -z "$APK" ]]; then
  echo "使い方: $0 <APKファイル> [パッケージ名]" >&2
  exit 1
fi

if [[ ! -f "$APK" ]]; then
  echo "エラー: APKが見つかりません: $APK" >&2
  exit 1
fi

if ! command -v adb >/dev/null 2>&1; then
  echo "エラー: adb が見つかりません。README の手順2を参照してください。" >&2
  exit 1
fi

# 端末が接続・認証されているか確認
if ! adb get-state >/dev/null 2>&1; then
  echo "エラー: 端末が接続されていません。" >&2
  echo "  - USBケーブルで接続し、スマホ側の『USBデバッグを許可』ダイアログで許可してください。" >&2
  echo "  - 'adb devices' で 'device' と表示されるか確認できます。" >&2
  exit 1
fi

echo "==> インストール中: $APK"
# -r: 上書き再インストール / -d: ダウングレード許可
adb install -r -d "$APK"
echo "==> インストール完了"

if [[ -n "$PACKAGE" ]]; then
  echo "==> 起動中: $PACKAGE"
  adb shell monkey -p "$PACKAGE" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1 \
    && echo "==> 起動しました" \
    || echo "警告: 起動に失敗しました。パッケージ名を確認してください: $PACKAGE" >&2
fi
