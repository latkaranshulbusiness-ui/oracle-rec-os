#!/usr/bin/env bash
# Wire Oracle v2 & Clocktower into rec's Pi and OpenCode harnesses.
# Usage:
#   ./oracle/setup-oracle-rec.sh [--workspace DIR] [--skip-rec-install]
#   ./oracle/setup-oracle-rec.sh --uninstall [--workspace DIR]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
BIN_DIR="$HOME/.local/bin"
MARKER="<!-- ORACLE-CLOCKTOWER-MANAGED -->"

OPENCODE_AGENTS="$DATA_HOME/rec/clients/opencode/user/config/AGENTS.md"
PI_AGENTS="$DATA_HOME/rec/clients/pi/user/AGENTS.md"
ENGINE_SHIM="$BIN_DIR/oracle-engine"
SYNC_SHIM="$BIN_DIR/clocktower-sync"

WORKSPACE=""
SKIP_REC_INSTALL=0
UNINSTALL=0

usage() {
  cat <<'EOF'
Usage: ./oracle/setup-oracle-rec.sh [OPTIONS]

Options:
  --workspace DIR     Oracle markdown workspace (default: /workspace/oracle if writable/creatable, else $HOME/workspace/oracle)
  --skip-rec-install  Skip running repo install.sh (useful on non-Mac / non-DGX dev machines)
  --uninstall         Safely sync/back up workspace, then remove Oracle-managed shims and AGENTS.md files
  -h, --help          Show this help
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --workspace)
      [ $# -ge 2 ] || { echo "Error: --workspace requires a directory path" >&2; exit 1; }
      WORKSPACE="$2"
      shift 2
      ;;
    --skip-rec-install)
      SKIP_REC_INSTALL=1
      shift
      ;;
    --uninstall)
      UNINSTALL=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

default_workspace() {
  if [ -d /workspace ] && [ -w /workspace ]; then
    printf '%s\n' "/workspace/oracle"
  elif [ ! -e /workspace ] && [ -w / ]; then
    printf '%s\n' "/workspace/oracle"
  else
    printf '%s\n' "$HOME/workspace/oracle"
  fi
}

if [ -z "$WORKSPACE" ]; then
  WORKSPACE="$(default_workspace)"
fi

remove_managed_file() {
  local target="$1"
  if [ -f "$target" ]; then
    if grep -qF "$MARKER" "$target"; then
      rm -f "$target"
      echo "Removed Oracle-managed file: $target"
    else
      echo "Skipped (not Oracle-managed): $target"
    fi
  else
    echo "Already absent: $target"
  fi
}

if [ "$UNINSTALL" -eq 1 ]; then
  if [ -d "$WORKSPACE" ]; then
    if command -v rclone >/dev/null 2>&1; then
      echo "Pushing final local Oracle workspace to Drive Clocktower before removing shims..."
      bash "$SCRIPT_DIR/clocktower-sync.sh" push "$WORKSPACE"
    else
      backup="$HOME/clocktower-bundle.md"
      echo "rclone not found; creating safety backup bundle at $backup..."
      bash "$SCRIPT_DIR/clocktower-sync.sh" pack "$WORKSPACE" "$backup"
    fi
  else
    echo "Workspace directory absent (no sync needed): $WORKSPACE"
  fi

  remove_managed_file "$OPENCODE_AGENTS"
  remove_managed_file "$PI_AGENTS"

  for shim in "$ENGINE_SHIM" "$SYNC_SHIM"; do
    if [ -e "$shim" ] || [ -L "$shim" ]; then
      rm -f "$shim"
      echo "Removed shim: $shim"
    else
      echo "Already absent: $shim"
    fi
  done

  echo "Oracle unwired from rec harnesses. Local workspace ($WORKSPACE) and cloud Clocktower remain untouched."
  exit 0
fi

# Optionally install rec on supported hardware.
if [ "$SKIP_REC_INSTALL" -eq 0 ] && ! command -v rec >/dev/null 2>&1; then
  OS="$(uname -s)"
  ARCH="$(uname -m)"
  if [ "$OS" = "Darwin" ] && [ "$ARCH" = "arm64" ]; then
    echo "Detected Apple Silicon (Darwin arm64). Running install.sh..."
    bash "$REPO_ROOT/install.sh"
  elif [ "$OS" = "Linux" ] && [ "$ARCH" = "aarch64" ] && command -v nvidia-smi >/dev/null 2>&1; then
    echo "Detected Linux aarch64 with NVIDIA GPU. Running install.sh..."
    bash "$REPO_ROOT/install.sh"
  else
    echo "Warning: Unsupported hardware ($OS $ARCH) for Flint inference." >&2
    echo "  rec serve requires an Apple Silicon Mac (M4/M5 Pro/Max, >= 48 GB) or an NVIDIA DGX Spark." >&2
    echo "  Skipping rec install.sh and continuing Oracle harness wiring." >&2
  fi
fi

# Install executable shims in ~/.local/bin.
mkdir -p "$BIN_DIR"

cat > "$ENGINE_SHIM" <<EOF
#!/usr/bin/env bash
exec python3 "$SCRIPT_DIR/oracle_engine.py" "\$@"
EOF
chmod +x "$ENGINE_SHIM"

cat > "$SYNC_SHIM" <<EOF
#!/usr/bin/env bash
exec bash "$SCRIPT_DIR/clocktower-sync.sh" "\$@"
EOF
chmod +x "$SYNC_SHIM"

# Create Oracle workspace directory.
mkdir -p "$WORKSPACE"

# Install AGENTS.md into both rec harness user directories, backing up unmanaged files.
install_agents_md() {
  local dest="$1"
  local ts
  mkdir -p "$(dirname "$dest")"
  if [ -f "$dest" ] && ! grep -qF "$MARKER" "$dest"; then
    ts="$(date +%Y%m%d%H%M%S)"
    cp "$dest" "${dest}.bak.${ts}"
    echo "Backed up existing AGENTS.md -> ${dest}.bak.${ts}"
  fi
  cp "$SCRIPT_DIR/AGENTS.md" "$dest"
  chmod 600 "$dest"
}

install_agents_md "$OPENCODE_AGENTS"
install_agents_md "$PI_AGENTS"

echo ""
echo "Oracle v2 wired into rec harnesses."
echo "  Workspace:       $WORKSPACE"
echo "  Engine shim:     $ENGINE_SHIM"
echo "  Sync shim:       $SYNC_SHIM"
echo "  OpenCode AGENTS: $OPENCODE_AGENTS"
echo "  Pi AGENTS:       $PI_AGENTS"
echo ""
case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) echo "Note: add $BIN_DIR to PATH: export PATH=\"\$HOME/.local/bin:\$PATH\"" ; echo "" ;;
esac
echo "Next commands:"
echo "  clocktower-sync setup"
echo "  clocktower-sync pull \"$WORKSPACE\""
echo "  oracle-engine brief --workspace \"$WORKSPACE\""
echo "  rec doctor"
echo "  rec launch pi"
echo "  rec launch opencode   # macOS arm64 pinned upstream; see oracle/README.md for Linux"
