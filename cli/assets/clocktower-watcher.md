# Clocktower Watcher Daemon (oracle_engine.py watch)

- **Status**: Active (Hardened & Verified — 41/41 Tests Passing)
- **Goal**: Operate hardened oracle_engine.py watch to keep Clocktower synced in support of Goal #1 and Goal #2.
- **Next Step**: Run the hardened watcher daemon with --push-frame --to-drive auto-sync and confirm clean change detection in run/oracle_watch.log.
- **Deadline**: None set
- **Threat Level**: 2/10 - Hardened watcher and dedicated TDD tests pass; uptime depends on host supervision across reboots.
- **Danger Level**: 2/10 - shell=True eliminated, runtime paths/symlinks excluded from hashing, logs redacted; OAuth token hygiene mandatory.

## Notes
Self-managed PID + stale cleanup, SIGTERM graceful shutdown, persistent redacted log (0600), shell=False argv hooks, recursive (size, sha256) snapshot hashing.
- Tags: #clocktower #daemon #drive-sync #hardening #opsec #oracle #watcher

## Follow-ups
- [ ] Configure host-level supervision (systemd/launchd) for auto-restart across reboots
