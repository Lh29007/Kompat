# Kompat

Kompat is a command-line tool for managing GE-Proton, Steam Linux Runtimes, game entries and Wine prefixes on Linux.

Kompat is **ProtonCLI v1** under its new name. The command is now `kompat`. Existing data and configuration directories keep their `proton-cli` names so current installations can continue using their existing files.

## Features

- Install and update GE-Proton.
- Manage multiple Proton versions and select a runtime for each game.
- Install Steam Linux Runtime 4 in Kompat's own data directory.
- Detect Steam-managed runtimes: Runtime 4, Sniper, Soldier and Scout.
- Use Pressure-Vessel when a compatible launcher is available.
- Create, back up and restore per-game Wine prefixes.
- Back up managed runtimes before replacing them.
- Check dependencies, graphics hardware, Vulkan and available runtimes with `kompat doctor`.
- Keep timestamped launch logs.
- Run without root privileges.

Kompat is not affiliated with or endorsed by Valve.

## Requirements

Kompat runs on Linux and requires:

- `sh` and standard archive utilities.
- `curl`, `python3` and `tar` to install GE-Proton.
- `curl`, `xz` and `sha256sum` to install Steam Linux Runtime 4.

Optional tools:

- `aria2c` for downloads.
- `lspci` and `vulkaninfo` for additional system diagnostics.
- Steam, for requesting installation of Runtime 3 or Runtime 2.

## Installation

### Install with curl

Run the installer directly:

```sh
curl -fsSL https://raw.githubusercontent.com/Lh29007/Kompat/main/install.sh | sh
```

The installer downloads the `kompat` executable, checks its shell syntax and installs it to `~/.local/bin` by default. It also removes an older `proton-cli` executable from that same directory.

### Install from a clone

```sh
git clone https://github.com/Lh29007/Kompat.git
cd Kompat
sh install.sh
```

Set `KOMPAT_INSTALL_DIR` to change the installation directory. The previous `PROTONCLI_INSTALL_DIR` variable is still accepted.

Make sure the installation directory is in your `PATH` before running Kompat.

## Getting started

Initialize Kompat:

```sh
kompat init
```

This creates the required directories, installs the latest supported GE-Proton release, installs Steam Linux Runtime 4 in Kompat's data directory and sets GE-Proton as the default runtime. It does not start Steam.

## Managing games

Add a game and launch it:

```sh
kompat game add portal2 "$HOME/Games/Portal 2/portal2.exe"
kompat game launch portal2
```

Update the managed runtime:

```sh
kompat update --runtime
```

When an update replaces the current runtime, Kompat creates a compressed backup of the previous version.

## Managing runtimes

```sh
kompat runtime list
kompat runtime default
kompat runtime steam list
kompat runtime steam install 4
kompat runtime versions
```

Runtime support:

- **Runtime 4:** downloaded and installed directly from Valve's public archive.
- **Runtime 3 and Runtime 2:** installation requests are handed off to the Steam client.
- **Steam-managed runtimes:** existing Runtime 4, Sniper, Soldier and Scout installations are detected but not modified.

The runtime mapping currently used by Kompat is:

- GE-Proton 11 and newer: Runtime 4.
- GE-Proton 8 to 10: Sniper.
- GE-Proton 5 to 7: Soldier.

Kompat uses the matching Pressure-Vessel launcher when one is available. If it cannot find a suitable launcher, it falls back to launching Proton directly and reports that choice. Direct launching does not provide the same isolation as Pressure-Vessel.

Restore a runtime from an archive:

```sh
kompat runtime restore /path/to/archive.tar.gz
```

## Prefix backups

Back up a game's prefix:

```sh
kompat prefix backup portal2
```

Restore a backup:

```sh
kompat prefix restore portal2 /path/to/backup.tar.gz --yes
```

Prefix reset, deletion and restoration can replace existing data. Review the target before confirming an operation with `--yes`.

## Diagnostics

Run:

```sh
kompat doctor
```

The report checks dependencies, graphics hardware, Vulkan, detected Steam Runtimes, managed Proton versions and available disk space. Launch logs are stored in Kompat's data directory.

## Data locations

Kompat follows the XDG base directory variables. By default, it keeps the existing ProtonCLI paths for compatibility:

| Data | Default location |
| --- | --- |
| GE-Proton, managed Runtime 4, games, prefixes, logs, cache and backups | `~/.local/share/proton-cli/` |
| Configuration | `~/.config/proton-cli/` |
| Default runtime selection | `~/.config/proton-cli/default-runtime` |

`XDG_DATA_HOME` and `XDG_CONFIG_HOME` override the corresponding default locations.

## Tests

Run from the repository root:

```sh
sh -n kompat
sh -n install.sh
sh tests/test-cli.sh
```

## Limitations

- The standalone installer currently provisions Runtime 4 only.
- Runtime 4 installation requires access to Valve's public archive, plus `curl`, `xz` and `sha256sum`.
- Installing Runtime 3 or Runtime 2 requires the Steam client.
- Pressure-Vessel also depends on user namespace support and the host system configuration.
- Direct Proton launching is not equivalent to running through Pressure-Vessel.
- GE-Proton SHA-256 verification is only available when GitHub provides an archive digest.
- A successful Vulkan diagnostic does not guarantee that a specific game will work. Anti-cheat compatibility depends on the game.

## License

MIT
