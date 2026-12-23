#!/bin/sh
set -eu

REPO_URL="https://raw.githubusercontent.com/Lh29007/Kompat/main"
DEST_DIR=${KOMPAT_INSTALL_DIR:-${PROTONCLI_INSTALL_DIR:-"$HOME/.local/bin"}}
TMP_DIR=""

cleanup() {
    [ -z "$TMP_DIR" ] || rm -rf "$TMP_DIR"
}
trap cleanup EXIT HUP INT TERM

# Reuse the executable beside install.sh when running from a cloned repository.
# When piped from curl, download the matching executable into a temporary directory.
ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")" 2>/dev/null && pwd || true)
SRC=""
if [ -n "$ROOT" ] && [ -f "$ROOT/kompat" ]; then
    SRC="$ROOT/kompat"
else
    command -v curl >/dev/null 2>&1 || {
        echo "Kompat installer: curl is required for remote installation." >&2
        exit 1
    }
    TMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/kompat-install.XXXXXX")
    SRC="$TMP_DIR/kompat"
    echo "Downloading Kompat..."
    curl -fsSL --retry 3 "$REPO_URL/kompat" -o "$SRC"
fi

[ -f "$SRC" ] || {
    echo "Kompat installer: executable not found." >&2
    exit 1
}
sh -n "$SRC" || {
    echo "Kompat installer: syntax check failed." >&2
    exit 1
}

mkdir -p "$DEST_DIR"
[ -w "$DEST_DIR" ] || {
    echo "Kompat installer: cannot write to $DEST_DIR" >&2
    exit 1
}

install -m 755 "$SRC" "$DEST_DIR/kompat"
rm -f "$DEST_DIR/proton-cli"

echo "Kompat is installed at $DEST_DIR/kompat"
case ":$PATH:" in
    *":$DEST_DIR:"*) ;;
    *) echo "Add this to your shell profile: export PATH=\"$DEST_DIR:\$PATH\"" ;;
esac
echo "All set! Run: kompat doctor"
