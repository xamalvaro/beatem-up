#!/usr/bin/env bash
# Runs the combat tests. Godot exits normally after a script error, so look for those too.
set -euo pipefail
cd "$(dirname "$0")/.."
godot --headless --path . --import > /dev/null
output="$(godot --headless --path . --script tests/run_tests.gd 2>&1)" || { echo "$output"; exit 1; }
echo "$output"
if grep -q "SCRIPT ERROR" <<< "$output" || ! grep -q "checks, 0 failed" <<< "$output"; then
	exit 1
fi
