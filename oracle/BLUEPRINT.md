# Oracle v2 — Clocktower System Blueprint

This project extends Red Hood's original **Oracle** (`oracle-cli-template.md`) into a portable, self-indexing, cross-device system **without breaking compatibility** with plain markdown files or Oracle's strict guardrails.

## What Changed vs. Oracle v1

| Capability | Oracle v1 (Prompt + Manual Files) | Oracle v2 (Clocktower Engine + Sync) |
| --- | --- | --- |
| **Storage** | Local `/workspace/oracle/` on one laptop | Single synced Google Drive `Clocktower` folder + local mirror on any device |
| **Portability** | Manual copy/paste of template | Account-wide `oracle-clocktower` Antigravity skill + drop-in Deploy & Remove prompts |
| **On-Open Briefing** | LLM rereads every file manually | `oracle_engine.py brief` deterministically ranks Danger Flags (>=6), 7d/2d/day-of Deadlines, and Threat Scores |
| **Cross-Project Memory** | Isolated per-project `.md` files | `_oracle_index.json` links shared tags, blockers, entities, and stale loops across every project |
| **Background Daemon** | None | `oracle_engine.py watch --on-change-cmd ...` auto-rebuilds `_BOARD.md` + pushes to Drive whenever a file changes |
| **Safe Offboarding** | Manual cleanup | `oracle-remove-prompt.md` + `clocktower-sync uninstall` syncs final changes first, then strips only that device |

## File Map (Clocktower System)

- `oracle-cli-template.md` — Canonical Oracle profile (verbatim source)
- `oracle-deploy-prompt.md` — Drop into any AI/IDE/agent to activate Oracle + connect to Clocktower
- `oracle-remove-prompt.md` — Drop into any AI/IDE/agent to safely sync and take Oracle off that device
- `clocktower-sync.ps1` / `clocktower-sync.sh` — Manual terminal sync + joined `clocktower-bundle.md` pack/unpack + safe `uninstall`
- `oracle-v2/oracle_engine.py` — Zero-dependency Python 3 adaptive indexer, board builder, and background watcher

## Quick Start

```bash
# 1. Inspect current Top-3 priorities
python3 oracle_engine.py brief --workspace /workspace/oracle

# 2. Rebuild live _BOARD.md and cross-project _oracle_index.json
python3 oracle_engine.py board --workspace /workspace/oracle

# 3. Run background daemon that re-indexes + syncs to Drive on every edit
python3 oracle_engine.py watch --workspace /workspace/oracle \
  --on-change-cmd "./clocktower-sync.sh push /workspace/oracle"
```

## Guardrails Preserved
- Read-only by default outside Oracle's own workspace (`_BOARD.md` and `_oracle_index.json` never overwrite Red Hood's hand-written markdown).
- Calendar remains strictly read-only.
- No web browsing, no bots, no outbound messages to anyone other than Red Hood.
- Cloud `Clocktower` folder is never deleted by local uninstall scripts.
