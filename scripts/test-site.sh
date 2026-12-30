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

check "player.html background is black" grep -q 'background-color:#000;' "$DOCS/player.html"

# ---------------------------------------------------------------- AC2/AC4/AC7/AC12-AC16: custom page
INDEX="$DOCS/index.html"
check "index.html exists" test -s "$INDEX"
check "title is Snaky" grep -q '<title>Snaky</title>' "$INDEX"
check "h1 reads exactly Snaky" grep -q '<h1><img [^>]*alt="Snaky"' "$INDEX"
check "blurb present" grep -q 'class="blurb"' "$INDEX"
check "player embedded" grep -q '<iframe src="player.html"' "$INDEX"
check "player iframe allows fullscreen" grep -q 'allow="fullscreen' "$INDEX"
check "controls: arrow keys to move" grep -q 'Arrow keys</b> to move' "$INDEX"
check "controls: X to restart after game over" grep -q 'X</b> to restart after game over' "$INDEX"
check "link to GitHub repo" grep -q 'href="https://github.com/linkrjr/snaky"' "$INDEX"
check "link to Lexaloffle BBS post" grep -q 'href="https://www.lexaloffle.com/bbs/?pid=191786#p"' "$INDEX"
check "player iframe wide enough for canvas plus side buttons (>=620px)" bash -c "grep -E '^\\.game iframe\\{' '$INDEX' | head -1 | grep -o -E 'max-width:[0-9]+' | awk -F: '{exit !(\$2>=620)}'"
check "viewport meta present" grep -q 'name="viewport"' "$INDEX"
check "dark background" grep -q 'background:var(--p0)' "$INDEX"
check "hero alt text present" grep -q 'class="hero-art"[^>]*alt="Pixel-art banner' "$INDEX"
check "hero art not repeated behind the game" bash -c "! grep -E '\\.(game|wrap|rule|panel)[^{]*\\{[^}]*hero' '$INDEX'"
check "no iframe/img/script/link to other hosts" bash -c "! grep -E -i '(src|href)=[\"'\\'']?(https?:)?//' '$INDEX' | grep -v -E 'href=\"https://(github\\.com/linkrjr/snaky|www\\.lexaloffle\\.com/bbs/\\?pid=191786#p)\"'"
check "no http(s) urls in css" bash -c "! grep -E -i 'url\\((\"|\\x27)?(https?:)?//' '$INDEX'"
check "no external stylesheet or script" bash -c "! grep -E -i '<(script|link)[^>]*(src|href)=' '$INDEX' | grep -v 'rel=\"icon\"'"
check "fonts are self-hosted woff2" bash -c "ls '$DOCS'/fonts/*.woff2 | wc -l | grep -q '[3-9]'"
check "every file referenced by index.html exists" bash -c "
  for f in \$(grep -o -E '(src|href)=\"[^\":#]+\"' '$INDEX' | sed -E 's/.*=\"//; s/\"//'); do [ -e '$DOCS'/\$f ] || { echo missing \$f; exit 1; }; done
  for f in \$(grep -o -E 'url\\(\"[^\"]+\"\\)' '$INDEX' | sed -E 's/url\\(\"//; s/\"\\)//'); do [ -e '$DOCS'/\$f ] || { echo missing \$f; exit 1; }; done"

# hero art: SVGs are self-contained, PICO-8 palette only (AC13), no filters/blur (AC14)
PALETTE="000000 1D2B53 7E2553 008751 AB5236 5F574F C2C3C7 FFF1E8 FF004D FFA300 FFEC27 00E436 29ADFF 83769C FF77A8 FFCCAA"
for svg in hero.svg title.svg; do
  check "$svg exists" test -s "$DOCS/$svg"
  check "$svg has only PICO-8 palette colours" bash -c "
    for c in \$(grep -o -i -E '#[0-9a-f]{6}\\b' '$DOCS/$svg' | tr -d '#' | tr a-f A-F | sort -u); do
      case ' $PALETTE ' in *\" \$c \"*) ;; *) echo bad colour \$c; exit 1;; esac
    done; ! grep -E -i '#[0-9a-f]{3}\\b|rgb\\(|<image|<filter|blur|href=|url\\(' '$DOCS/$svg'"
  check "$svg has title and crisp rendering" bash -c "grep -q '<title' '$DOCS/$svg' && grep -q 'crispEdges' '$DOCS/$svg'"
done

# ---------------------------------------------------------------- AC10/AC11/AC17: README
README="$ROOT/README.md"
check "README cart image links to the site" bash -c "tr '\n' ' ' < '$README' | grep -q -E '<a href=\"https://linkrjr\\.github\\.io/snaky/\">\\s*<img src=\"images/snaky\\.p8\\.png\" />\\s*</a>'"
check "README has BBS secondary link" grep -q '<a href="https://www.lexaloffle.com/bbs/?pid=191786#p">Also on the Lexaloffle BBS</a>' "$README"
check "README top image unchanged" grep -q '<img src="images/old-snake.png" />' "$README"
check "README does not use hero art" bash -c "! grep -q -E '<img[^>]*(hero|title)\\.svg|docs/(hero|title)\\.svg' '$README'"
check "README names the export command" grep -q 'scripts/export-web.sh' "$README"
check "README says to commit docs" grep -q -i 'commit' "$README"
check "README documents PICO8 override" grep -q 'PICO8=' "$README"
check "README documents Pages setting" grep -q 'Deploy from a branch' "$README"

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
echo '<body style="padding:0px; margin:0px; background-color:#222; color:#ccc">player' > "$out"
echo "// js" > "${out%.html}.js"
EOF
chmod +x "$FAKE_OK"
D="$TMPROOT/docs-ok"; mkdir -p "$D/fonts"; echo "custom page" > "$D/index.html"; echo art > "$D/hero.svg"; echo f > "$D/fonts/a.woff2"
before_custom="$(cd "$D" && shasum index.html hero.svg fonts/a.woff2)"
out="$(PICO8="$FAKE_OK" DOCS_DIR="$D" bash "$EXPORT" 2>&1)"; rc=$?
check "successful export exits 0" test "$rc" -eq 0
check "export writes player.html" grep -q player "$D/player.html"
check "export writes snaky.js" test -s "$D/snaky.js"
check "export makes the player background black" grep -q 'background-color:#000;' "$D/player.html"
check "export preserves custom page content" test "$before_custom" = "$(cd "$D" && shasum index.html hero.svg fonts/a.woff2)"
check "export leaves no temp files in docs" bash -c "[ \"\$(ls '$D' | sort | tr '\n' ' ')\" = 'fonts hero.svg index.html player.html snaky.js ' ]"

echo
if [ "$FAILS" -eq 0 ]; then echo "all checks passed"; exit 0; fi
echo "$FAILS check(s) failed"; exit 1
