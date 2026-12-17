#!/usr/bin/env bash
set -uo pipefail

if [[ $# -ne 1 ]]; then
    echo "Usage: $0 res://tests/test_name.gd" >&2
    exit 2
fi

test_script="$1"
output_file="$(mktemp)"
trap 'rm -f "$output_file"' EXIT

status=0
if timeout 120s godot --headless --path . --script "$test_script" >"$output_file" 2>&1; then
    status=0
else
    status=$?
fi

cat "$output_file"

if [[ $status -ne 0 ]]; then
    echo "FAIL: $test_script exited with status $status (or timed out)." >&2
    exit "$status"
fi

if grep -q "SCRIPT ERROR" "$output_file"; then
    echo "FAIL: $test_script emitted SCRIPT ERROR." >&2
    exit 1
fi

if ! grep -q '^OK:' "$output_file"; then
    echo "FAIL: $test_script did not emit its required OK: success line." >&2
    exit 1
fi

echo "PASS: $test_script"
