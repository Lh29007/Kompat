# ProtonCLI Experiments

A terminal-first, rootless manager for GE-Proton and Windows applications on Linux.

> **Note**
> This is an independent project and is not affiliated with Valve.

## Features

- Install and update the latest GE-Proton release.
- Keep compressed backups when replacing a runtime.
- List, select, restore, and manage multiple Proton runtimes.
- Discover Steam Linux Runtime installations and request installation of Runtime 4, Sniper, or Soldier through Steam.
- Detect the Pressure-Vessel launcher interface when available.
- Manage games, per-game runtime selection, and isolated Wine prefixes.
- Back up, restore, reset, and delete prefixes.
- Download with aria2c when available, or curl with retry/resume support.
- Validate downloaded archives and verify SHA-256 when GitHub publishes an asset digest.
- Run host, Vulkan, dependency, and Steam Runtime diagnostics.
- Keep timestamped launch logs.
- Use POSIX `/bin/sh`.
- Install without root. No UMU or Bottles dependency.

## Requirements

- Linux
- `sh` and standard archive utilities
- `curl` (or `aria2c` for downloads)
- Steam is required for Steam Runtime installation requests.
- Optional diagnostic tools such as `lspci` and `vulkaninfo` improve the information reported by `proton-cli doctor`.

## Installation

The default installation is rootless and places `proton-cli` in `~/.local/bin`.

```sh
git clone https://github.com/Lh29007/ProtonCLI-experiments.git
cd ProtonCLI-experiments
sh install.sh
```

If `~/.local/bin` is not already in your `PATH`, add it using the instructions printed by the installer, then open a new terminal or reload your shell configuration.

## Quick start

Install GE-Proton:

```sh
proton-cli install
```

Register a Windows game executable and launch it:

```sh
proton-cli game add portal2 "$HOME/Games/Portal 2/portal2.exe"
proton-cli game launch portal2
```

Update the managed GE-Proton runtime:

```sh
proton-cli update --runtime
```

When an update replaces the current runtime, ProtonCLI creates a compressed backup of the previous one.

## Steam Linux Runtime

List the Steam Runtime components ProtonCLI can detect:

```sh
proton-cli runtime steam list
```

Request installation of Steam Runtime 4:

```sh
proton-cli runtime steam install 4
```

The version mapping used by ProtonCLI is:

| GE-Proton version | Target Steam Runtime |
| --- | --- |
| 11 and newer | Runtime 4 |
| 8 to 10 | Sniper |
| 5.13 to 7 | Soldier |

Installation requests are passed to the installed Steam client. ProtonCLI does not silently download or replace Valve's runtime components.

When launching, ProtonCLI uses the detected Pressure-Vessel launcher interface when available. If it is unavailable, ProtonCLI reports that it is falling back to direct Proton launch. **Direct launch does not provide the same container isolation as Pressure-Vessel.**

## Runtime management

List installed runtimes:

```sh
proton-cli runtime list
proton-cli runtime versions
```

Restore a runtime from an archive:

```sh
proton-cli runtime restore /path/to/archive.tar.gz
```

## Prefix management

Back up a game's prefix:

```sh
proton-cli prefix backup portal2
```

Restore a prefix backup:

```sh
proton-cli prefix restore portal2 /path/to/backup.tar.gz --yes
```

Prefix reset and deletion are destructive operations. ProtonCLI requires explicit confirmation with `--yes` for destructive prefix operations.

## Diagnostics

Run the system diagnostics:

```sh
proton-cli doctor
```

The report can include dependencies, graphics hardware, Vulkan availability, Steam Runtime detection, and available disk space. Launch logs are stored in the ProtonCLI data directory.

## Data locations

ProtonCLI follows the XDG base directory settings:

| Data | Default location |
| --- | --- |
| Runtimes, games, prefixes, logs, cache, and backups | `~/.local/share/proton-cli/` |
| Configuration | `~/.config/proton-cli/` |
| Default runtime selection | `~/.config/proton-cli/default-runtime` |

If `XDG_DATA_HOME` or `XDG_CONFIG_HOME` is set, ProtonCLI uses those locations instead of the defaults.

## Tests

Run the syntax checks and test suite from the repository root:

```sh
sh -n proton-cli
sh -n install.sh
sh tests/test-cli.sh
```

## Limitations

- Steam Runtime containers need a compatible local Steam Runtime installation and kernel/user-namespace support.
- Steam Runtime installation requests require the Steam client.
- The direct Proton fallback is not equivalent to Pressure-Vessel container isolation.
- SHA-256 verification is available only when the GitHub release API publishes an asset digest.
- Vulkan diagnostics cannot guarantee that a particular game will work.
- Anti-cheat compatibility depends on the game.

## License

MIT
