#!/bin/sh
set -eu
ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT HUP INT TERM
export HOME="$TMP/home" XDG_DATA_HOME="$TMP/home/.local/share" XDG_CONFIG_HOME="$TMP/home/.config"
mkdir -p "$HOME/Games" "$HOME/mock"
CLI="$ROOT/kompat"
# Standalone Steam Runtime installation downloads Valve's archive, not the Steam GUI.
mkdir -p "$HOME/mockbin" "$TMP/fake-source/SteamLinuxRuntime_4/pressure-vessel/bin"
cat > "$HOME/mockbin/curl" <<'MOCKCURL'
#!/bin/sh
out=
url=
while [ "$#" -gt 0 ]; do
  case "$1" in
    -o) shift; out=$1;;
    http*) url=$1;;
  esac
  shift
done
case "$url" in
  */SHA256SUMS)
    sha256sum "$(dirname "$out")/SteamLinuxRuntime_4.tar.xz" | awk '{print $1 " *SteamLinuxRuntime_4.tar.xz"}' > "$out"
    ;;
  *)
    mkdir -p "$TEST_TMP/fake-source/SteamLinuxRuntime_4/pressure-vessel/bin"
    printf '#!/bin/sh\nexit 0\n' > "$TEST_TMP/fake-source/SteamLinuxRuntime_4/pressure-vessel/bin/steam-runtime-launcher-interface"
    chmod +x "$TEST_TMP/fake-source/SteamLinuxRuntime_4/pressure-vessel/bin/steam-runtime-launcher-interface"
    tar -cJf "$out" -C "$TEST_TMP/fake-source" SteamLinuxRuntime_4
    ;;
esac
MOCKCURL
chmod +x "$HOME/mockbin/curl"
PATH="$HOME/mockbin:$PATH" TEST_TMP="$TMP" "$CLI" runtime steam install 4 | grep -q "Installed standalone"
test -x "$XDG_DATA_HOME/proton-cli/runtimes/SteamLinuxRuntime_4/pressure-vessel/bin/steam-runtime-launcher-interface"
PATH="$HOME/mockbin:$PATH" "$CLI" runtime steam list | grep -q SteamLinuxRuntime_4
# Detect Steam-managed runtimes without changing their files.
mkdir -p "$HOME/.steam/steam/steamapps/common/SteamLinuxRuntime_sniper/pressure-vessel/bin"
printf '#!/bin/sh\nexit 0\n' > "$HOME/.steam/steam/steamapps/common/SteamLinuxRuntime_sniper/pressure-vessel/bin/steam-runtime-launcher-interface"
chmod +x "$HOME/.steam/steam/steamapps/common/SteamLinuxRuntime_sniper/pressure-vessel/bin/steam-runtime-launcher-interface"
"$CLI" runtime steam list | grep -q SteamLinuxRuntime_sniper
cat > "$HOME/mock/proton" <<'MOCK'
#!/bin/sh
printf 'MOCK:%s\n' "$*" >> "$MOCK_LOG"
printf 'PREFIX:%s\n' "$STEAM_COMPAT_DATA_PATH" >> "$MOCK_LOG"
MOCK
chmod +x "$HOME/mock/proton"; export MOCK_LOG="$TMP/mock.log"; : > "$MOCK_LOG"
printf 'fake exe\n' > "$HOME/Games/game.exe"
sh -n "$CLI"; sh -n "$ROOT/install.sh"
"$CLI" version | grep -q 1.0.0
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
test -x "$HOME/.local/bin/kompat"
test ! -e "$HOME/.local/bin/proton-cli"
echo "All Kompat integration tests passed."
