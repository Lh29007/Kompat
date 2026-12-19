# ProtonCLI Experiments

A terminal-first, rootless manager for GE-Proton and Windows applications on Linux. ProtonCLI manages its own Proton runtime, Steam Linux Runtime files, prefixes, backups, and logs without launching the Steam desktop client.

> **Note**
> This is an independent project and is not affiliated with Valve.

## Features

- One-command initialization with `proton-cli init`.
- Install and update GE-Proton in ProtonCLI's private data directory.
- Install Steam Linux Runtime 4 directly from Valve’s official archive, without SteamCMD or the Steam client.
- Keep the managed Steam Runtime separate from any Steam library installation.
- Keep compressed backups when replacing runtimes.
- List, select, restore, and manage multiple Proton runtimes.
- Manage games, per-game runtime selection, and isolated Wine prefixes.
- Back up, restore, reset, and delete prefixes.
- Download GE-Proton with aria2c when available, or curl with retry/resume support.
- Validate downloaded archives and verify SHA-256 when GitHub publishes an asset digest.
- Run host, Vulkan, dependency, and managed runtime diagnostics.
- Keep timestamped launch logs.
- Use POSIX `/bin/sh`.
- Install without root. No Steam GUI, UMU, or Bottles dependency.

## Requirements

- Linux
- `sh` and standard archive utilities
- `curl`, `python3`, and `tar` for GE-Proton installation
- `xz` and `sha256sum` for standalone Steam Linux Runtime 4 installation
- Optional: `aria2c`, `lspci`, and `vulkaninfo`

ProtonCLI downloads the official Steam Runtime 4 archive from Valve’s public repository, verifies its published SHA-256 checksum, and extracts it into its private runtime directory. It does not invoke SteamCMD, the Steam desktop client, or `steam://` links.

## Installation

The default installation is rootless and places `proton-cli` in `~/.local/bin`.

```sh
git clone https://github.com/Lh29007/ProtonCLI-experiments.git
cd ProtonCLI-experiments
sh install.sh
```

If `~/.local/bin` is not already in your `PATH`, add it using the instructions printed by the installer, then open a new terminal or reload your shell configuration.

## First-time setup

Install the `curl`, `xz`, and `sha256sum` utilities using your distribution's package manager, then run:

```sh
proton-cli init
```

This creates ProtonCLI's directories, installs the latest compatible GE-Proton release, downloads Steam Linux Runtime 4 directly from Valve into ProtonCLI's private runtime directory, and sets GE-Proton as the default runtime.

The command does not start Steam. It verifies the runtime archive against Valve's published SHA-256 checksum before extracting it.

## Quick start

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

## Runtime management

```sh
proton-cli runtime list
proton-cli runtime default
proton-cli runtime steam list
proton-cli runtime steam install 4
proton-cli runtime versions
```

Steam Runtime 4 is downloaded from Valve's `latest-public-stable` archive endpoint, checked against `SHA256SUMS`, and installed under ProtonCLI's own data directory. No Steam library is modified.

Proton 11 and newer use Steam Runtime 4. Older GE-Proton generations may require Sniper, Soldier, or Scout; this standalone installer currently provisions Runtime 4 only. Do not assume older runtime generations are available in the managed directory.

When launching a compatible Proton version, ProtonCLI uses the managed Pressure-Vessel launcher if present. If it is unavailable, ProtonCLI reports that it is falling back to direct Proton launch. **Direct launch does not provide the same container isolation as Pressure-Vessel.**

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

Prefix reset and deletion are destructive operations. ProtonCLI requires explicit confirmation with `--yes` for destructive prefix operations.

## Diagnostics

```sh
proton-cli doctor
```

The report includes dependencies, graphics hardware, Vulkan availability, managed Steam Runtime status, and available disk space. Launch logs are stored in the ProtonCLI data directory.

## Data locations

ProtonCLI follows the XDG base directory settings:

| Data | Default location |
| --- | --- |
| GE-Proton, Steam Runtime 4, games, prefixes, logs, cache, and backups | `~/.local/share/proton-cli/` |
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

- Steam Runtime 4 standalone installation requires access to Valve’s public repository and the `curl`, `xz`, and `sha256sum` utilities.
- This release provisions Steam Runtime 4 only.
- Pressure-Vessel container startup also depends on kernel/user-namespace support and host configuration.
- Direct Proton fallback is not equivalent to Pressure-Vessel container isolation.
- SHA-256 verification is available only when the GitHub release API publishes an asset digest.
- Vulkan diagnostics cannot guarantee that a particular game will work.
- Anti-cheat compatibility depends on the game.

## License

MIT
