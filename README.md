# ProtonCLI Experiments

Experimental terminal-first manager for running Windows applications with Proton without opening Steam. This repository is separate from stable [ProtonCLI](https://github.com/Lh29007/ProtonCLI). Back up prefixes before testing.

## Features
- Multiple Proton runtimes and global default.
- Per-game runtime selection and game library with stable IDs.
- Independent prefix per game.
- Prefix list, reset, delete, backup and restore.
- Timestamped launch logs.
- Host and graphics diagnostics, including optional Vulkan query.
- Uses aria2c for multi-connection GE-Proton downloads when available, with curl fallback.
- POSIX /bin/sh.

## Install
\`\`\`sh
git clone https://github.com/Lh29007/ProtonCLI-experiments.git
cd ProtonCLI-experiments
sudo sh install.sh
\`\`\`

## Quick start
\`\`\`sh
proton-cli install
proton-cli game add portal2 "$HOME/Games/Portal 2/portal2.exe"
proton-cli game launch portal2
\`\`\`

Other commands: \`proton-cli runtime list\`, \`proton-cli runtime default NAME\`, \`proton-cli game list\`, \`proton-cli game info ID\`, \`proton-cli prefix backup ID\`, \`proton-cli prefix reset ID --yes\`, \`proton-cli doctor\`, \`proton-cli logs ID\`.

## Data
- \`~/.local/share/proton-cli/runtimes/\`: Proton builds
- \`~/.local/share/proton-cli/games/ID/game.conf\`: game metadata
- \`~/.local/share/proton-cli/prefixes/ID/\`: per-game compat data
- \`~/.local/share/proton-cli/logs/\`: timestamped logs
- \`~/.local/share/proton-cli/cache/\`: metadata and backups
- \`~/.config/proton-cli/default-runtime\`: global runtime

XDG data and config home variables are respected.

## Limitations
- GE-Proton installer supports x86_64 only and refuses other architectures.
- Archives are checked for readability and unsafe paths, but upstream checksum/signature verification is not available for every asset.
- Vulkan checks only query the local driver; they cannot guarantee game compatibility.
- Anti-cheat compatibility is not guaranteed. This is not a Steam replacement.
- Prefix reset, delete and restore are destructive and require explicit --yes.

## Tests
Run \`sh -n proton-cli\`, \`sh -n install.sh\`, then \`sh tests/test-cli.sh\`. GitHub Actions runs ShellCheck and integration tests on Ubuntu 24.04.

MIT license. Independent project, not affiliated with Valve.
