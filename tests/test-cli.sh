#!/bin/sh
set -eu
ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT HUP INT TERM
export HOME="$TMP/home" XDG_DATA_HOME="$TMP/home/.local/share" XDG_CONFIG_HOME="$TMP/home/.config"
mkdir -p "$HOME/Games" "$HOME/mock"
CLI="$ROOT/proton-cli"
# Standalone Steam Runtime installation must use steamcmd, never the Steam GUI.
mkdir -p "$HOME/mockbin"
cat > "$HOME/mockbin/steamcmd" <<'MOCKCMD'
#!/bin/sh
stage=
while [ "$#" -gt 0 ]; do
  if [ "$1" = +force_install_dir ]; then shift; stage=$1; fi
  shift
done
mkdir -p "$stage/steamapps/common/SteamLinuxRuntime_4/pressure-vessel/bin"
printf '#!/bin/sh\nexit 0\n' > "$stage/steamapps/common/SteamLinuxRuntime_4/pressure-vessel/bin/steam-runtime-launcher-interface"
chmod +x "$stage/steamapps/common/SteamLinuxRuntime_4/pressure-vessel/bin/steam-runtime-launcher-interface"
MOCKCMD
chmod +x "$HOME/mockbin/steamcmd"
PATH="$HOME/mockbin:$PATH" "$CLI" runtime steam install 4 | grep -q "Installed standalone"
test -x "$XDG_DATA_HOME/proton-cli/runtimes/SteamLinuxRuntime_4/pressure-vessel/bin/steam-runtime-launcher-interface"
PATH="$HOME/mockbin:$PATH" "$CLI" runtime steam list | grep -q SteamLinuxRuntime_4
cat > "$HOME/mock/proton" <<'MOCK'
#!/bin/sh
printf 'MOCK:%s\n' "$*" >> "$MOCK_LOG"
printf 'PREFIX:%s\n' "$STEAM_COMPAT_DATA_PATH" >> "$MOCK_LOG"
MOCK
chmod +x "$HOME/mock/proton"; export MOCK_LOG="$TMP/mock.log"; : > "$MOCK_LOG"
printf 'fake exe\n' > "$HOME/Games/game.exe"
sh -n "$CLI"; sh -n "$ROOT/install.sh"
"$CLI" version | grep -q 0.8.0
"$CLI" help | grep -q "init"
"$CLI" game add alpha "$HOME/Games/game.exe"
mkdir -p "$XDG_DATA_HOME/proton-cli/runtimes/mock"; cp "$HOME/mock/proton" "$XDG_DATA_HOME/proton-cli/runtimes/mock/proton"
"$CLI" runtime default mock; "$CLI" runtime list | grep -q mock
"$CLI" game list | grep -q alpha; "$CLI" game info alpha | grep -q game.exe
"$CLI" game launch alpha --test-arg
grep -q 'MOCK:run' "$MOCK_LOG"; grep -q 'PREFIX:' "$MOCK_LOG"
"$CLI" prefix list | grep -q alpha
"$CLI" prefix backup alpha "$TMP/alpha.tar.gz"; test -s "$TMP/alpha.tar.gz"
"$CLI" prefix reset alpha --yes; "$CLI" prefix restore alpha "$TMP/alpha.tar.gz" --yes
"$CLI" logs alpha | grep -q alpha; "$CLI" game remove alpha
if "$CLI" game info alpha >/dev/null 2>&1; then exit 1; fi
"$CLI" runtime versions | grep -q 'none'
"$CLI" runtime remove mock
if "$CLI" runtime list | grep -q mock; then exit 1; fi
"$CLI" doctor >/dev/null
# Rootless installer defaults to HOME/.local/bin.
sh "$ROOT/install.sh"
test -x "$HOME/.local/bin/proton-cli"
echo "All ProtonCLI integration tests passed."
