#!/bin/sh
set -eu
ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
SRC="$ROOT/proton-cli"
DEST_DIR=$(printenv PROTONCLI_INSTALL_DIR || true); [ -n "$DEST_DIR" ] || DEST_DIR=/usr/local/bin
[ -f "$SRC" ] || { echo "Missing $SRC" >&2; exit 1; }
sh -n "$SRC" || { echo "Syntax check failed" >&2; exit 1; }
[ -w "$DEST_DIR" ] || { echo "Cannot write to $DEST_DIR. Run: sudo sh install.sh" >&2; exit 1; }
install -m 755 "$SRC" "$DEST_DIR/proton-cli"
echo "Installed $DEST_DIR/proton-cli"
echo "Run: proton-cli doctor"
