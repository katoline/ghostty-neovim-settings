#!/bin/bash

# 合成斜体（synthetic italic）が切られているかを確認する
#
# Ghostty 1.4.0 では、斜体の日本語を合成斜体で描くと別の漢字に化ける。
# ghostty/text.ghostty の font-synthetic-style で斜体の合成を切って防いでいるので、
# その設定が消えたり、斜体の合成が戻ったりしていないかを見る。
#
# この設定は「有効にする項目を並べる」書き方ではないため、書いてある字面だけでなく、
# 斜体（italic）と太字の斜体（bold-italic）の両方が切られているかまで見る。
# 設定値として妥当かどうかは ghostty +validate-config が確かめる。

set -uo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

CONFIG_FILE="ghostty/text.ghostty"

# コメントを落としてから、font-synthetic-style の最後の定義を取る（後勝ちのため）
value="$(
	sed 's/#.*//' "$CONFIG_FILE" |
		grep -E '^[[:space:]]*font-synthetic-style[[:space:]]*=' |
		tail -n 1 |
		sed -E 's/^[^=]*=[[:space:]]*//; s/[[:space:]]*$//'
)"

# カンマ区切りの値を、小文字・空白なしの配列にする
read -r -a styles <<<"$(echo "$value" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]' | tr ',' ' ')"

has() {
	local want="$1"
	local style
	for style in "${styles[@]}"; do
		if [ "$style" = "$want" ]; then
			return 0
		fi
	done
	return 1
}

status=0

if [ -z "$value" ]; then
	echo "not ok - $CONFIG_FILE に font-synthetic-style がありません"
	echo "  斜体の日本語が別の漢字に化けるのを防ぐため、italic と bold-italic の合成を切ってください"
	echo "  例: font-synthetic-style = no-italic,no-bold-italic"
	status=1
elif has "false"; then
	echo "ok - font-synthetic-style = $value（すべての合成をしない）"
elif has "true"; then
	echo "not ok - font-synthetic-style = $value（すべての合成が有効）"
	echo "  斜体の日本語が別の漢字に化けます。no-italic,no-bold-italic にしてください"
	status=1
else
	missing=()
	has "no-italic" || missing+=("no-italic")
	has "no-bold-italic" || missing+=("no-bold-italic")

	# 斜体を有効にする書き方が残っていたら失敗にする（no-italic と併記されていても分かりにくいため）
	enabled=()
	has "italic" && enabled+=("italic")
	has "bold-italic" && enabled+=("bold-italic")

	if [ ${#missing[@]} -gt 0 ] || [ ${#enabled[@]} -gt 0 ]; then
		echo "not ok - font-synthetic-style = $value"
		if [ ${#missing[@]} -gt 0 ]; then
			echo "  斜体の合成が切られていません: ${missing[*]} がありません"
		fi
		if [ ${#enabled[@]} -gt 0 ]; then
			echo "  斜体を有効にする値が残っています: ${enabled[*]}"
		fi
		echo "  例: font-synthetic-style = no-italic,no-bold-italic"
		echo "  （斜体を切っても、太字の斜体は別扱いなので両方切ります）"
		status=1
	else
		echo "ok - font-synthetic-style = $value（斜体と太字の斜体を合成しない）"
	fi
fi

exit "$status"
