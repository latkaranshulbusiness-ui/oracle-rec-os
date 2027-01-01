# Oracle v2 + Clocktower for `rec`

This directory wires Red Hood's **Oracle v2** workspace engine and **Clocktower** Drive sync into [`rec`](https://github.com/recursive-oss/rec) without modifying any upstream `rec` source files.

## Files

- `oracle-cli-template.md` — Canonical Oracle profile (verbatim).
- `AGENTS.md` — Oracle instructions loaded by `rec launch pi` and `rec launch opencode`.
- `oracle_engine.py` — Zero-dependency Python 3 indexer, project board builder, top-3 brief generator, and watcher.
- `clocktower-sync.sh` / `clocktower-sync.ps1` — Manual `rclone` sync with Google Drive `Clocktower` and joined `clocktower-bundle.md` pack/unpack.
- `setup-oracle-rec.sh` — Installs `~/.local/bin/oracle-engine` + `~/.local/bin/clocktower-sync` shims and wires `AGENTS.md` into `rec`'s harness user directories.
- `BLUEPRINT.md` — Oracle v2 architecture overview.
- `oracle-deploy-prompt.md` / `oracle-remove-prompt.md` — Universal sanitized deploy and offboard prompts.

## Quick Install

```bash
./oracle/setup-oracle-rec.sh
```

Options:
- `--workspace DIR` — Custom Oracle workspace directory (default: `/workspace/oracle` if writable/creatable, else `$HOME/workspace/oracle`).
- `--skip-rec-install` — Skip `install.sh` on dev machines without Flint-capable hardware.
- `--uninstall` — Syncs (via `rclone`) or packs a safety backup bundle (`~/clocktower-bundle.md`), then removes only the Oracle-managed `AGENTS.md` files and `~/.local/bin` shims. Never deletes your local workspace or cloud `Clocktower` folder.

After installing:

```bash
clocktower-sync setup
clocktower-sync pull /workspace/oracle
oracle-engine brief --workspace /workspace/oracle
rec doctor
rec launch pi
rec launch opencode   # macOS arm64 pinned upstream; see Linux notes below
```

## Harness Paths Wired

`rec` isolates its harnesses from global user configs (`cli/pi.go`, `cli/launch.go`, `cli/clients/opencode/rec-home.patch`). `setup-oracle-rec.sh` places `oracle/AGENTS.md` in both:

- **Pi** (`PI_CODING_AGENT_DIR`): `${XDG_DATA_HOME:-$HOME/.local/share}/rec/clients/pi/user/AGENTS.md`
- **OpenCode** (`REC_OPENCODE_HOME/config`): `${XDG_DATA_HOME:-$HOME/.local/share}/rec/clients/opencode/user/config/AGENTS.md`

Any pre-existing `AGENTS.md` without the `<!-- ORACLE-CLOCKTOWER-MANAGED -->` marker is backed up to `AGENTS.md.bak.<timestamp>` before replacement.

## Hardware Requirements (`rec serve` / Flint)

- Apple Silicon Mac with M4 Pro, M4 Max, M5 Pro, or M5 Max and at least **48 GB unified memory**, **or**
- NVIDIA DGX Spark running Linux
- ~30 GB free disk space
- Node.js 22 and npm (for `pi`)

`setup-oracle-rec.sh` skips `install.sh` with a warning on unsupported hardware (e.g., x86_64 CPU-only machines) while still installing Oracle shims and `AGENTS.md`.

## Building OpenCode Clients via `.github/workflows/opencode-client.yml`

Upstream `cli/clients/opencode/pins.json` currently pins **`darwin/arm64` only** (`opencode-rec-2.0.29-1`), so Linux hosts should use `rec launch pi` by default.

To build and publish `darwin-arm64`, `linux-arm64`, and `linux-x64` OpenCode clients on this fork using GitHub Actions (`.github/workflows/opencode-client.yml`, Bun `1.4.2`):

1. Push a tag matching `opencode-rec-*` (for example, `opencode-rec-2.0.29-2`):
   ```bash
   git tag opencode-rec-2.0.29-2
   git push origin opencode-rec-2.0.29-2
   ```
2. Wait for the **OpenCode client** workflow to publish the prerelease assets (`opencode-darwin-arm64.gz`, `opencode-linux-arm64.gz`, `opencode-linux-x64.gz`).
3. Pin the printed asset `size`, `sha256`, `tag`, and release download `url` values in `cli/clients/opencode/pins.json`.

## OPSEC

Never commit personal Clocktower markdown files (`goals.md`, `learned.md`, project trackers, `_BOARD.md`, `_oracle_index.json`) or real Google Drive folder IDs into this public fork. Keep personal state exclusively in your private Google Drive `Clocktower` folder and local `/workspace/oracle/` mirror.
