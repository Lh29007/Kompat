# ProtonCLI Experiments

Terminal-first, rootless manager for GE-Proton and Windows applications on Linux. Independent experiment, not affiliated with Valve.

## Features
- Latest GE-Proton installation and `proton-cli update --runtime`.
- Automatic compressed archive of a replaced runtime, plus runtime archive listing and restore.
- Steam Linux Runtime discovery and installation requests for Runtime 4, Sniper and Soldier.
- Automatic Pressure-Vessel launcher detection when available, with a clearly reported direct-Proton fallback.
- No UMU or Bottles dependency.
- Rootless installation by default in `~/.local/bin`.
- Multiple runtimes, per-game runtime selection and isolated prefixes.
- Prefix backup, restore, reset and delete.
- aria2c multi-connection downloads with curl resume/retry fallback; archive path checks and SHA-256 verification when GitHub publishes a digest.
- Host, Vulkan, Steam Runtime and dependency diagnostics; timestamped launch logs.
- POSIX `/bin/sh`.

## Install without root
```sh
git clone https://github.com/Lh29007/ProtonCLI-experiments.git
cd ProtonCLI-experiments
sh install.sh
```
The installer places the command in `~/.local/bin`. Add that directory to PATH if the installer asks.

## Quick start
```sh
proton-cli install
proton-cli game add portal2 "$HOME/Games/Portal 2/portal2.exe"
proton-cli game launch portal2
```

Update GE-Proton:
```sh
proton-cli update --runtime
```

Steam Runtime:
```sh
proton-cli runtime steam list
proton-cli runtime steam install 4
proton-cli runtime list
```
Proton 11+ targets Steam Runtime 4, Proton 8-10 targets Sniper, and Proton 5.13-7 targets Soldier. Runtime installation is requested through the installed Steam client. ProtonCLI detects Pressure-Vessel's launcher interface and uses it when present; otherwise it reports and uses direct Proton launch. The direct fallback is not equivalent to Steam's container isolation.

Runtime and prefix management:
```sh
proton-cli runtime versions
proton-cli runtime restore /path/to/archive.tar.gz
proton-cli prefix backup portal2
proton-cli prefix restore portal2 /path/to/backup.tar.gz --yes
proton-cli doctor
```

## Data locations
- `$XDG_DATA_HOME/proton-cli/runtimes/` (default `~/.local/share/proton-cli/runtimes`)
- `games/`, `prefixes/`, `logs/`, `cache/`, `backups/` under the same data directory
- `$XDG_CONFIG_HOME/proton-cli/default-runtime` (default `~/.config/proton-cli/default-runtime`)

## Tests
```sh
sh -n proton-cli
sh -n install.sh
sh tests/test-cli.sh
```

## Limitations
- Steam Runtime containers require a compatible local Steam Runtime installation and kernel/user-namespace support.
- Steam Runtime installation requests require the Steam client; ProtonCLI does not silently download or replace Valve's container components.
- Direct launch fallback does not provide Pressure-Vessel isolation.
- SHA-256 verification is performed only when the GitHub release API publishes an asset digest.
- Vulkan diagnostics cannot guarantee compatibility; anti-cheat support is game-dependent.
- Destructive prefix operations require explicit `--yes`.

MIT license.
