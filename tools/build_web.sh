#!/usr/bin/env bash
# Builds the browser version into build/web.
# Works on a copy, so the editor add-on can be left out without touching the project.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
copy="$(mktemp -d)"
trap 'rm -rf "$copy"' EXIT
git -C "$root" ls-files -z --cached --others --exclude-standard | (cd "$root" && xargs -0 cp --parents -t "$copy")
rm -rf "$copy/addons"
sed -i -e '/^MCPRuntime=/d' -e '/^enabled=PackedStringArray("res:\/\/addons/d' "$copy/project.godot"
mkdir -p "$root/build/web"
godot --headless --path "$copy" --import
godot --headless --path "$copy" --export-release Web "$root/build/web/index.html"

# A second copy with its own page, split to fit hosts that limit file size.
# The data file is named .wasm because such hosts only accept known file types.
page="$root/build/page"
rm -rf "$page" && mkdir -p "$page"
cp "$root"/build/web/index.js "$root"/build/web/index.audio*.js "$page"
cp "$root/build/web/index.pck" "$page/game-data.wasm"
split -b 20M -d --additional-suffix=.wasm "$root/build/web/index.wasm" "$page/engine-"
parts="$(cd "$page" && printf '"%s",' engine-*.wasm)"
sed -e "s|/\*PARTS\*/\[\]|[${parts%,}]|" \
	-e "s|/\*SIZE\*/0|$(stat -c %s "$root/build/web/index.wasm")|" \
	-e "s|/\*PCK\*/0|$(stat -c %s "$root/build/web/index.pck")|" \
	"$root/tools/web_page/index.html" > "$page/index.html"
