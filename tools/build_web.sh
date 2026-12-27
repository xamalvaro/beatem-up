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
