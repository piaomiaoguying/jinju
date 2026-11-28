#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

fail() { echo "FAIL: $*" >&2; exit 1; }

[[ -f JinjuApp.swift ]] || fail "JinjuApp.swift missing"
[[ -f jinju.html ]] || fail "jinju.html missing"
[[ -f icon.svg ]] || fail "icon.svg missing"
[[ -f build.sh ]] || fail "build.sh missing"
bash -n build.sh || fail "build.sh syntax"
grep -q 'quotesLibrary' jinju.html || fail "quotesLibrary missing"
grep -q 'WKWebView' JinjuApp.swift || fail "WKWebView missing"

if grep -RInE '/Users/[^/]+/|/Volumes/|工作/|token|secret|api[_-]?key|webhook' \
  README.md JinjuApp.swift build.sh jinju.html >/dev/null; then
  fail "personal path or credential found"
fi

echo "project tests passed"
