#!/bin/sh
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
swiftc -warnings-as-errors Sources/Recovery.swift Tests/main.swift -o "$tmp/tests"
"$tmp/tests"
swiftc -O -warnings-as-errors Sources/*.swift -o "$tmp/IMERebound"
if [ "${1:-}" = --live ]; then "$tmp/IMERebound" --check; fi
