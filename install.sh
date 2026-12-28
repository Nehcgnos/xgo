#!/usr/bin/env bash
set -euo pipefail

REPO="${XGO_REPO:-Nehcgnos/xgo}"
REF="${XGO_REF:-main}"
INSTALL_DIR="${XGO_INSTALL_DIR:-$HOME/.local/bin}"
TARGET="${INSTALL_DIR}/xgo"
URL="https://raw.githubusercontent.com/${REPO}/${REF}/xgo"

if [ "$(uname -s)" != "Darwin" ]; then
  echo "error: xgo requires macOS." >&2
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "error: python3 is required." >&2
  exit 1
fi

mkdir -p "$INSTALL_DIR"
TMP="$(mktemp "${TMPDIR:-/tmp}/xgo.XXXXXX")"
trap 'rm -f "$TMP"' EXIT

echo "Downloading xgo (${REF}) from ${URL} ..."
curl -fsSL "$URL" -o "$TMP"
chmod +x "$TMP"
mv "$TMP" "$TARGET"

echo "Installed xgo to ${TARGET}"

case ":${PATH}:" in
  *":${INSTALL_DIR}:"*) ;;
  *)
    echo ""
    echo "Note: ${INSTALL_DIR} is not in your PATH. Add it to your shell config:"
    echo "  export PATH=\"${INSTALL_DIR}:\$PATH\""
    ;;
esac
