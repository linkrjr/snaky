#!/usr/bin/env bash
# Plain bash checks for the GitHub Pages site and the export script.
# No network, no PICO-8 needed (the export is exercised with fake pico8 binaries).
# Run from anywhere: bash scripts/test-site.sh

set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DOCS="$ROOT/docs"
EXPORT="$ROOT/scripts/export-web.sh"
FAILS=0
TMPROOT="$(mktemp -d "${TMPDIR:-/tmp}/snaky-test.XXXXXX")"
trap 'rm -rf "$TMPROOT"' EXIT

pass() { echo "ok   - $1"; }
fail() { echo "FAIL - $1"; FAILS=$((FAILS + 1)); }
check() { # check "name" command...
  local name="$1"; shift
  if "$@" >/dev/null 2>&1; then pass "$name"; else fail "$name"; fi
}
snapshot() { (cd "$1" && find . -type f -exec shasum {} + | sort; find . | sort); }

# ---------------------------------------------------------------- AC1
check "no GitHub Actions workflow" test ! -e "$ROOT/.github/workflows"
check "docs/.nojekyll present" test -f "$DOCS/.nojekyll"
check "no build tooling in docs/" bash -c "! ls '$DOCS' | grep -E '^(package\.json|node_modules|vite\.config.*)$'"

# ---------------------------------------------------------------- AC3/AC5/AC8: committed player
check "docs/player.html exists" test -s "$DOCS/player.html"
check "docs/snaky.js exists" test -s "$DOCS/snaky.js"
check "player.html boots snaky.js" grep -q 'snaky\.js' "$DOCS/player.html"
check "player.html keeps fullscreen/sound buttons" grep -q 'p8b_full' "$DOCS/player.html"
check "player.html keeps touch controls" grep -q 'touch_controls_gfx' "$DOCS/player.html"
check "player.html has no external src/href" bash -c "! grep -E -i '(src|href)=[\"'\\'']?(https?:)?//' '$DOCS/player.html'"
check "snaky.js makes no absolute-URL fetches" bash -c "! grep -E -o '(fetch|XMLHttpRequest|importScripts)[^;]{0,40}https?://' '$DOCS/snaky.js'"

# ---------------------------------------------------------------- AC18: cart untouched
if git -C "$ROOT" rev-parse --git-dir >/dev/null 2>&1; then
  check "snaky.p8 and *.lua unchanged" git -C "$ROOT" diff --quiet HEAD -- snaky.p8 '*.lua'
fi

# ---------------------------------------------------------------- AC9: PICO-8 missing
D="$TMPROOT/docs-missing"; mkdir -p "$D"; echo "custom" > "$D/index.html"
before="$(snapshot "$D")"
out="$(PICO8="$TMPROOT/nope/pico8" DOCS_DIR="$D" bash "$EXPORT" 2>&1)"; rc=$?
check "missing PICO-8 exits non-zero" test "$rc" -ne 0
check "missing PICO-8 message names the path" grep -q "$TMPROOT/nope/pico8" <<<"$out"
check "missing PICO-8 message names the PICO8 override" grep -q 'PICO8' <<<"$out"
check "missing PICO-8 leaves docs untouched" test "$before" = "$(snapshot "$D")"

# Default-path message (only when the default location does not exist here)
if [ ! -x /Applications/PICO-8.app/Contents/MacOS/pico8 ]; then
  out="$(env -u PICO8 DOCS_DIR="$D" bash "$EXPORT" 2>&1)"; rc=$?
  check "default-path miss exits non-zero" test "$rc" -ne 0
  check "default-path miss names default location" grep -q '/Applications/PICO-8.app/Contents/MacOS/pico8' <<<"$out"
fi

# ---------------------------------------------------------------- AC9: export fails
FAKE_FAIL="$TMPROOT/fake-fail"
printf '#!/bin/sh\necho boom >&2\nexit 3\n' > "$FAKE_FAIL"; chmod +x "$FAKE_FAIL"
D="$TMPROOT/docs-fail"; mkdir -p "$D"; echo "custom" > "$D/index.html"; echo old > "$D/player.html"
before="$(snapshot "$D")"
out="$(PICO8="$FAKE_FAIL" DOCS_DIR="$D" bash "$EXPORT" 2>&1)"; rc=$?
check "failed export exits non-zero" test "$rc" -ne 0
check "failed export says so" grep -q 'export failed' <<<"$out"
check "failed export leaves docs untouched" test "$before" = "$(snapshot "$D")"

# ---------------------------------------------------------------- AC8: export succeeds, custom page preserved
FAKE_OK="$TMPROOT/fake-ok"
cat > "$FAKE_OK" <<'EOF'
#!/bin/sh
# usage: pico8 snaky.p8 -export <dir>/snaky.html
out="$3"
echo "<html>player</html>" > "$out"
echo "// js" > "${out%.html}.js"
EOF
chmod +x "$FAKE_OK"
D="$TMPROOT/docs-ok"; mkdir -p "$D/fonts"; echo "custom page" > "$D/index.html"; echo art > "$D/hero.svg"; echo f > "$D/fonts/a.woff2"
before_custom="$(cd "$D" && shasum index.html hero.svg fonts/a.woff2)"
out="$(PICO8="$FAKE_OK" DOCS_DIR="$D" bash "$EXPORT" 2>&1)"; rc=$?
check "successful export exits 0" test "$rc" -eq 0
check "export writes player.html" grep -q player "$D/player.html"
check "export writes snaky.js" test -s "$D/snaky.js"
check "export preserves custom page content" test "$before_custom" = "$(cd "$D" && shasum index.html hero.svg fonts/a.woff2)"
check "export leaves no temp files in docs" bash -c "[ \"\$(ls '$D' | sort | tr '\n' ' ')\" = 'fonts hero.svg index.html player.html snaky.js ' ]"

echo
if [ "$FAILS" -eq 0 ]; then echo "all checks passed"; exit 0; fi
echo "$FAILS check(s) failed"; exit 1
