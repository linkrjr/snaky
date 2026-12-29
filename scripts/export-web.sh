#!/usr/bin/env bash
# Regenerate the PICO-8 web player in docs/ from snaky.p8.
#
# Usage (from anywhere, normally the repo root):
#   scripts/export-web.sh
#   PICO8=/path/to/pico8 scripts/export-web.sh     # use another PICO-8 install
#
# The export is built in a temp dir and copied into docs/ only if it succeeds.
# Only player.html and snaky.js are written; the custom page (docs/index.html,
# hero art, fonts) is never touched.

set -u

DEFAULT_PICO8="/Applications/PICO-8.app/Contents/MacOS/pico8"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CART="snaky.p8"
DOCS_DIR="${DOCS_DIR:-$REPO_ROOT/docs}"

if [ -n "${PICO8:-}" ]; then
  PICO8_BIN="$PICO8"
  PICO8_NOTE="  (from \$PICO8)"
else
  PICO8_BIN="$DEFAULT_PICO8"
  PICO8_NOTE=""
fi

if [ ! -x "$PICO8_BIN" ] || [ -d "$PICO8_BIN" ]; then
  echo "error: PICO-8 not found." >&2
  echo "  looked in: $PICO8_BIN$PICO8_NOTE" >&2
  if [ -n "${PICO8:-}" ]; then
    echo "  fix the path, or unset PICO8 for the default:" >&2
    echo "    $DEFAULT_PICO8" >&2
  else
    echo "  to use another install, set PICO8:" >&2
    echo "    PICO8=/path/to/pico8 scripts/export-web.sh" >&2
  fi
  echo "docs/ was not modified." >&2
  exit 1
fi

if [ ! -f "$REPO_ROOT/$CART" ]; then
  echo "error: cart not found: $REPO_ROOT/$CART" >&2
  echo "docs/ was not modified." >&2
  exit 1
fi

TMP="$(mktemp -d "${TMPDIR:-/tmp}/snaky-export.XXXXXX")" || {
  echo "error: could not create a temp dir." >&2
  echo "docs/ was not modified." >&2
  exit 1
}
trap 'rm -rf "$TMP"' EXIT

echo "PICO-8: $PICO8_BIN"
echo "Exporting $CART ..."

(cd "$REPO_ROOT" && "$PICO8_BIN" "$CART" -export "$TMP/snaky.html" >"$TMP/pico8.log" 2>&1)
status=$?

if [ $status -ne 0 ] || [ ! -s "$TMP/snaky.html" ] || [ ! -s "$TMP/snaky.js" ]; then
  [ $status -eq 0 ] && status=1
  echo "error: PICO-8 export failed (exit $status)." >&2
  echo "  cart: $CART" >&2
  [ -s "$TMP/pico8.log" ] && sed 's/^/  pico8: /' "$TMP/pico8.log" >&2
  echo "docs/ was not modified." >&2
  echo "  (built in a temp dir; copied only on success)" >&2
  exit 1
fi

# The only edit to the raw export: PICO-8's default page background (#222) becomes the
# site's black, so the embedded player has no grey box. Player code and assets are untouched.
if grep -q 'background-color:#222;' "$TMP/snaky.html"; then
  sed 's/background-color:#222;/background-color:#000;/' "$TMP/snaky.html" > "$TMP/player.html" && mv "$TMP/player.html" "$TMP/snaky.html"
else
  echo "warning: page background not found in the export; the player keeps PICO-8's default (#222)." >&2
fi

mkdir -p "$DOCS_DIR" || { echo "error: cannot create $DOCS_DIR" >&2; exit 1; }
cp "$TMP/snaky.html" "$DOCS_DIR/player.html" && cp "$TMP/snaky.js" "$DOCS_DIR/snaky.js" || {
  echo "error: could not copy the export into $DOCS_DIR" >&2
  exit 1
}

echo "OK web player files updated in docs/"
echo
echo "Next: git add docs && git commit"
