#!/bin/sh
set -eu
ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
SRC="$ROOT/proton-cli"
DEST_DIR=${PROTONCLI_INSTALL_DIR:-"$HOME/.local/bin"}
[ -f "$SRC" ] || { echo "Missing $SRC" >&2; exit 1; }
sh -n "$SRC" || { echo "Syntax check failed" >&2; exit 1; }
mkdir -p "$DEST_DIR"
[ -w "$DEST_DIR" ] || { echo "Cannot write to $DEST_DIR" >&2; exit 1; }
install -m 755 "$SRC" "$DEST_DIR/proton-cli"
echo "Installed $DEST_DIR/proton-cli"
case ":$PATH:" in *":$DEST_DIR:"*) ;; *) echo "Add this to your shell profile: export PATH=\"$DEST_DIR:\$PATH\"";; esac
echo "Run: proton-cli doctor"
