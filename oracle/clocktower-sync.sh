#!/usr/bin/env bash
# Clocktower / Oracle Manual Sync & Joined-Bundle CLI (Linux / macOS / WSL / Git Bash)
# Usage:
#   ./clocktower-sync.sh setup
#   ./clocktower-sync.sh push   [LOCAL_DIR]
#   ./clocktower-sync.sh pull   [LOCAL_DIR]
#   ./clocktower-sync.sh pack      [LOCAL_DIR] [BUNDLE_FILE]
#   ./clocktower-sync.sh unpack    [BUNDLE_FILE] [LOCAL_DIR]
#   ./clocktower-sync.sh uninstall [LOCAL_DIR]  # Final push to Drive, then remove local mirror only

set -euo pipefail

ACTION="${1:-}"
LOCAL_DIR="${2:-/workspace/oracle}"
REMOTE_NAME="${CLOCKTOWER_REMOTE:-gdrive}"
DRIVE_FOLDER="${CLOCKTOWER_FOLDER:-Clocktower}"
BUNDLE_FILE="${3:-$HOME/clocktower-bundle.md}"

ensure_rclone() {
  if ! command -v rclone >/dev/null 2>&1; then
    echo "rclone not found. Install it with: curl https://rclone.org/install.sh | sudo bash"
    exit 1
  fi
}

case "$ACTION" in
  setup)
    ensure_rclone
    rclone config create "$REMOTE_NAME" drive
    rclone lsf "${REMOTE_NAME}:${DRIVE_FOLDER}"
    ;;
  push)
    ensure_rclone
    [ -d "$LOCAL_DIR" ] || { echo "Local directory not found: $LOCAL_DIR"; exit 1; }
    rclone copy "$LOCAL_DIR" "${REMOTE_NAME}:${DRIVE_FOLDER}" --update --progress
    echo "Push complete."
    ;;
  pull)
    ensure_rclone
    mkdir -p "$LOCAL_DIR"
    rclone copy "${REMOTE_NAME}:${DRIVE_FOLDER}" "$LOCAL_DIR" --update --progress
    echo "Pull complete."
    ;;
  pack)
    [ -d "$LOCAL_DIR" ] || { echo "Local directory not found: $LOCAL_DIR"; exit 1; }
    python3 - "$LOCAL_DIR" "$BUNDLE_FILE" <<'PY'
import os, sys, datetime
root, out = os.path.abspath(sys.argv[1]), sys.argv[2]
exts = {".md", ".txt", ".json", ".yaml", ".yml", ".html", ".css", ".js"}
files = []
for dp, _, fns in os.walk(root):
    for fn in sorted(fns):
        if os.path.splitext(fn)[1].lower() in exts:
            files.append(os.path.join(dp, fn))
files.sort()
with open(out, "w", encoding="utf-8") as w:
    w.write(f"# Clocktower Joined State Bundle\nExported: {datetime.datetime.now().isoformat()}\nSource: {root}\n\n")
    for p in files:
        rel = os.path.relpath(p, root).replace(os.sep, "/")
        w.write(f"=== FILE: {rel} ===\n")
        with open(p, "r", encoding="utf-8", errors="replace") as r:
            w.write(r.read().rstrip("\n") + "\n")
        w.write("=== END FILE ===\n\n")
print(f"Packed {len(files)} file(s) into {out}")
PY
    ;;
  unpack)
    BUNDLE_IN="${2:-$HOME/clocktower-bundle.md}"
    OUT_DIR="${3:-/workspace/oracle}"
    [ -f "$BUNDLE_IN" ] || { echo "Bundle not found: $BUNDLE_IN"; exit 1; }
    python3 - "$BUNDLE_IN" "$OUT_DIR" <<'PY'
import os, re, sys
bundle, out = sys.argv[1], os.path.abspath(sys.argv[2])
os.makedirs(out, exist_ok=True)
cur, buf, count = None, [], 0
with open(bundle, "r", encoding="utf-8") as f:
    for line in f:
        m = re.match(r"^=== FILE: (.+) ===$", line.rstrip("\r\n"))
        if m:
            cur, buf = m.group(1).strip(), []
        elif line.rstrip("\r\n") == "=== END FILE ===" and cur:
            target = os.path.join(out, *cur.split("/"))
            os.makedirs(os.path.dirname(target), exist_ok=True)
            with open(target, "w", encoding="utf-8") as w:
                w.write("".join(buf))
            count += 1
            cur = None
        elif cur is not None:
            buf.append(line)
print(f"Unpacked {count} file(s) into {out}")
PY
    ;;
  uninstall)
    if [ -d "$LOCAL_DIR" ]; then
      if command -v rclone >/dev/null 2>&1; then
        echo "Pushing final local changes to ${REMOTE_NAME}:${DRIVE_FOLDER} before removal..."
        rclone copy "$LOCAL_DIR" "${REMOTE_NAME}:${DRIVE_FOLDER}" --update --progress
      else
        echo "rclone not installed; creating safety backup bundle at $BUNDLE_FILE before removal..."
        "$0" pack "$LOCAL_DIR" "$BUNDLE_FILE"
      fi
      rm -rf "$LOCAL_DIR"
      echo "Removed local mirror: $LOCAL_DIR"
    else
      echo "Local mirror already absent: $LOCAL_DIR"
    fi
    echo "Oracle offline on this device. Cloud Clocktower untouched."
    ;;
  *)
    echo "Usage: $0 {setup|push|pull|pack|unpack|uninstall} [args]"
    exit 1
    ;;
esac
