# Kompat v1.0.0

**Kompat v1.0.0** is the first major release of **ProtonCLI**, continued under the new name Kompat. It is a terminal-first, rootless manager for GE-Proton and Windows games on Linux. It manages Proton runtimes, Steam Linux Runtime components, per-game prefixes, backups and launch logs without requiring the Steam desktop client for ordinary game launches.

Kompat is not affiliated with Valve. The `proton-cli` executable name and existing `proton-cli` data/configuration directories are retained for compatibility with ProtonCLI installations.

## Features

- One-command initialization with `proton-cli init`.
- Install and update GE-Proton in Kompat's private data directory.
- Download GE-Proton with aria2c when available, or curl with retry and resume support.
- Validate downloaded archives and verify SHA-256 when GitHub publishes an asset digest.
- Install Steam Linux Runtime 4 directly from Valve's official archive, without SteamCMD or the Steam client.
- Detect Steam Runtime installations already managed by the Steam client, including Runtime 4, Sniper, Soldier and Scout layouts.
- Use the matching Pressure-Vessel launcher when available, with a clearly reported direct-Proton fallback.
- Keep the standalone Steam Runtime separate from any Steam library installation.
- Keep compressed backups when replacing Proton runtimes.
- List, select, restore and manage multiple Proton runtimes.
- Manage games, per-game runtime selection and isolated Wine prefixes.
- Back up, restore, reset and delete prefixes.
- Run host, Vulkan, dependency and Steam Runtime diagnostics.
- Keep timestamped launch logs.
- POSIX `/bin/sh`; rootless installation by default.

> Kompat is **ProtonCLI v1** under its new project name. The executable command remains `proton-cli`, and existing ProtonCLI data/configuration directories are retained so existing installations and scripts keep working.

## Requirements

- Linux
- `sh` and standard archive utilities
- `curl`, `python3` and `tar` for GE-Proton installation
- `curl`, `xz` and `sha256sum` for standalone Steam Linux Runtime 4 installation
- Optional: `aria2c`, `lspci`, `vulkaninfo` and the Steam client (for requesting Runtime 3 or 2 installation)

Kompat downloads the standalone Steam Runtime 4 archive from Valve's public repository, verifies its published SHA-256 checksum, and extracts it into its private runtime directory. Runtime 3 and Runtime 2 installation requests are handed to an existing Steam client. Existing Steam-managed runtimes are detected but never modified.

## Installation

The default installation is rootless and places `proton-cli` in `~/.local/bin`.

```sh
git clone https://github.com/Lh29007/Kompat.git
cd Kompat
sh install.sh
```

If `~/.local/bin` is not already in your `PATH`, add it using the instructions printed by the installer, then open a new terminal or reload your shell configuration.

## First-time setup

Install the required utilities using your distribution's package manager, then run:

```sh
proton-cli init
```

This creates Kompat's directories, installs the latest compatible GE-Proton release, downloads Steam Linux Runtime 4 directly from Valve into Kompat's private runtime directory, and sets GE-Proton as the default runtime. It does not start Steam.

## Quick start

Register a Windows game executable and launch it:

```sh
proton-cli game add portal2 "$HOME/Games/Portal 2/portal2.exe"
proton-cli game launch portal2
```

Update GE-Proton:

```sh
proton-cli update --runtime
```

When an update replaces the current runtime, Kompat creates a compressed backup of the previous one.

## Runtime management

```sh
proton-cli runtime list
proton-cli runtime default
proton-cli runtime steam list
proton-cli runtime steam install 4
proton-cli runtime versions
```

- Runtime 4 can be installed standalone from Valve's official archive and is stored under Kompat's private data directory.
- Runtime 3 and Runtime 2 installation requests are opened through the installed Steam client.
- Existing Steam-managed Runtime 4, Sniper, Soldier and Scout installations are discovered automatically.
- GE-Proton 11 and newer target Runtime 4; GE-Proton 8-10 target Sniper; GE-Proton 5-7 target Soldier.

When launching a compatible Proton version, Kompat prefers the matching Pressure-Vessel launcher from its managed Runtime 4 or an existing Steam installation. If no compatible launcher is found, it reports that it is falling back to direct Proton launch. **Direct launch does not provide the same container isolation as Pressure-Vessel.**

Restore a Proton runtime from an archive:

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

Prefix reset, deletion and restore are destructive operations. Kompat requires explicit confirmation with `--yes` for these operations.

## Diagnostics

```sh
proton-cli doctor
```

The report includes dependencies, graphics hardware, Vulkan availability, detected Steam Runtimes, managed Proton runtimes and available disk space. Launch logs are stored in Kompat's data directory.

## Data locations

Kompat follows the XDG base directory settings. The existing `proton-cli` directory names are retained to avoid breaking upgrades:

| Data | Default location |
| --- | --- |
| GE-Proton, managed Steam Runtime 4, games, prefixes, logs, cache and backups | `~/.local/share/proton-cli/` |
| Configuration | `~/.config/proton-cli/` |
| Default runtime selection | `~/.config/proton-cli/default-runtime` |

If `XDG_DATA_HOME` or `XDG_CONFIG_HOME` is set, Kompat uses those locations instead of the defaults.

## Tests

Run the syntax checks and test suite from the repository root:

```sh
sh -n proton-cli
sh -n install.sh
sh tests/test-cli.sh
```

## Limitations

- Standalone Steam Runtime installation currently provisions Runtime 4 only.
- Standalone Runtime 4 installation requires access to Valve's public repository and the `curl`, `xz` and `sha256sum` utilities.
- Runtime 3 and Runtime 2 installation requests require an installed Steam client.
- Pressure-Vessel startup also depends on kernel/user-namespace support and host configuration.
- Direct Proton fallback is not equivalent to Pressure-Vessel container isolation.
- SHA-256 verification for GE-Proton is available only when the GitHub release API publishes an asset digest.
- Vulkan diagnostics cannot guarantee that a particular game will work; anti-cheat compatibility depends on the game.

## License

MIT
