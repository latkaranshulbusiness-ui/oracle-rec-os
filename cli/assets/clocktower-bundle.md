# Clocktower Recursive Full-Frame Copy
Format: clocktower-recursive-frame-v1
Command-Authority: clocktower
Exported: 2026-12-31T06:30:06Z
Frame-SHA256: 0afde7879800511c39cecb3e9fb8db835bfc41d7f756604c062d0e53109e87ee

=== FRAME MANIFEST ===
{
  "format": "clocktower-recursive-frame-v1",
  "command_authority": "clocktower",
  "exported_at": "2026-12-31T06:30:06Z",
  "file_count": 7,
  "frame_sha256": "0afde7879800511c39cecb3e9fb8db835bfc41d7f756604c062d0e53109e87ee",
  "files": [
    {
      "path": "_BOARD.md",
      "sha256": "d375bd3d6affba67f84e2cb61c8efd21d923304fa2f54e4554a67efb8db6c5f6",
      "bytes": 1211
    },
    {
      "path": "_oracle_index.json",
      "sha256": "294cb9e6de262bcfddc734844f778c2113a9d081b772064f641c9448ed43a8fc",
      "bytes": 6973
    },
    {
      "path": "clocktower-watcher.md",
      "sha256": "ba3fca9ba60c751c97e3ebc8508fe07e911ec94fdf94102f7e00d5357cea1bc4",
      "bytes": 1023
    },
    {
      "path": "goals.md",
      "sha256": "57a4b0fe06a8a1fb347503794dee06aade6406417c71cab29608edc9f4fb1f9e",
      "bytes": 224
    },
    {
      "path": "learned.md",
      "sha256": "fec19e3f4267aa005946f3b2873ba119df76376ff61c8a19d1e590113872cb66",
      "bytes": 503
    },
    {
      "path": "local-mission.md",
      "sha256": "5586766ab48ef9367d6be0572b3b9a90c1aaa0103cf38d71a71b8e75a03d2a11",
      "bytes": 1201
    },
    {
      "path": "rec-recursive-os.md",
      "sha256": "8bc6c23b072fcc63f2a407803c65667b3541bd91cefd2c081009714c34db16ae",
      "bytes": 1794
    }
  ]
}
=== END FRAME MANIFEST ===

=== FILE: _BOARD.md ===
# Clocktower Project Board
_Updated: 2026-12-31T06:29:54Z_

## Ranked Main Goals
1. Rise Above — Arm Oracle / Clocktower to take over operations and help businesses succeed
2. Set up and run Recursive OS (recursive-oss/rec) with Oracle / Clocktower wired in
3. [Red Hood to rank]

## Active Projects
| Project | Status | Next Step | Deadline | Threat | Danger | Open Loops |
| --- | --- | --- | --- | --- | --- | --- |
| Recursive OS (rec) | Bootable Ubuntu 24.04 Live ISO (1.4 GB) & Git Bundle Ready | Verify ISO SHA-256, flash to the 7.8 GB drive, rotate the initial live password immediately on first boot with passwd, and push oracle-rec-os.bundle to The-Red-Hood-Gang/oracle-rec-os. | — | 4/10 | 2/10 | 6 |
| Clocktower Watcher Daemon (oracle_engine.py watch) | Active (Hardened & Verified — 41/41 Tests Passing) | Run the hardened watcher daemon with --push-frame --to-drive auto-sync and confirm clean change detection in run/oracle_watch.log. | — | 2/10 | 2/10 | 1 |
| Recursive OS Setup with Oracle / Clocktower Integration | Planning | Confirm target hardware (Mac M4/M5 48GB+ vs DGX Spark vs x86_64 Ollama/llama.cpp/vLLM), verify rec docs, and lock wiring contract. | — | 5/10 | 5/10 | 5 |
=== END FILE ===

=== FILE: _oracle_index.json ===
{
  "generated_at": "2026-12-31T06:29:54Z",
  "workspace": "/home/antigravity/clocktower/oracle",
  "goals": [
    "Rise Above — Arm Oracle / Clocktower to take over operations and help businesses succeed",
    "Set up and run Recursive OS (recursive-oss/rec) with Oracle / Clocktower wired in",
    "[Red Hood to rank]"
  ],
  "project_count": 3,
  "projects": [
    {
      "file": "rec-recursive-os.md",
      "title": "Recursive OS (rec)",
      "status": "Bootable Ubuntu 24.04 Live ISO (1.4 GB) & Git Bundle Ready",
      "goal": "Set up recursive-oss/rec (Flint local inference engine + pi/opencode harnesses) under The-Red-Hood-Gang/oracle-rec-os with Oracle + Clocktower sync and portable Ubuntu 24.04 LTS Live-USB tooling.",
      "next_step": "Verify ISO SHA-256, flash to the 7.8 GB drive, rotate the initial live password immediately on first boot with passwd, and push oracle-rec-os.bundle to The-Red-Hood-Gang/oracle-rec-os.",
      "deadline": null,
      "threat_level": 4,
      "threat_reason": "Flint inference requires Apple Silicon M4/M5 Pro/Max (48 GB+) or NVIDIA DGX Spark; local flash and git push remain on local hardware.",
      "danger_level": 2,
      "danger_reason": "Rotate initial live password on first boot via passwd; keep private notes, Drive IDs, and handles out of public repos.",
      "open_loops": [
        "Boot ORACLE_UBUNTU_2404 and rotate redhood password via passwd",
        "Complete OPSEC commit/file audit on oracle-rec-os.bundle",
        "Push main + oracle-setup to The-Red-Hood-Gang/oracle-rec-os",
        "Run rec doctor and verify pi/opencode harness readiness",
        "Verify Flint inference on Apple Silicon M4/M5 Pro/Max (48 GB+) or DGX Spark",
        "Rank real top goals in goals.md and set hard deadlines if needed"
      ],
      "loops": [
        {
          "text": "Verify ubuntu-24.04-oracle-rec-amd64.iso SHA-256 and flash to 7.8 GB USB",
          "done": true
        },
        {
          "text": "Boot ORACLE_UBUNTU_2404 and rotate redhood password via passwd",
          "done": false
        },
        {
          "text": "Complete OPSEC commit/file audit on oracle-rec-os.bundle",
          "done": false
        },
        {
          "text": "Push main + oracle-setup to The-Red-Hood-Gang/oracle-rec-os",
          "done": false
        },
        {
          "text": "Run rec doctor and verify pi/opencode harness readiness",
          "done": false
        },
        {
          "text": "Verify Flint inference on Apple Silicon M4/M5 Pro/Max (48 GB+) or DGX Spark",
          "done": false
        },
        {
          "text": "Rank real top goals in goals.md and set hard deadlines if needed",
          "done": false
        },
        {
          "text": "Confirm private Clocktower files remain outside the git working tree",
          "done": true
        }
      ],
      "tags": [
        "github",
        "iso",
        "opencode",
        "oracle",
        "pi",
        "rec",
        "recursive-os",
        "ubuntu-usb"
      ],
      "notes": "Upstream: https://github.com/recursive-oss/rec\nTarget repo: https://github.com/The-Red-Hood-Gang/oracle-rec-os (main, oracle-setup)\nISO SHA-256: fecd1396bd04bb26bd937d2507d112d8127f0f0942891024abb9921469b6397a\nBundle SHA-256: ca353be7095b4fcded02895cdfbb6a534539b0f8211e94c7003203c96ffe07de"
    },
    {
      "file": "clocktower-watcher.md",
      "title": "Clocktower Watcher Daemon (oracle_engine.py watch)",
      "status": "Active (Hardened & Verified — 41/41 Tests Passing)",
      "goal": "Operate hardened oracle_engine.py watch to keep Clocktower synced in support of Goal #1 and Goal #2.",
      "next_step": "Run the hardened watcher daemon with --push-frame --to-drive auto-sync and confirm clean change detection in run/oracle_watch.log.",
      "deadline": null,
      "threat_level": 2,
      "threat_reason": "Hardened watcher and dedicated TDD tests pass; uptime depends on host supervision across reboots.",
      "danger_level": 2,
      "danger_reason": "shell=True eliminated, runtime paths/symlinks excluded from hashing, logs redacted; OAuth token hygiene mandatory.",
      "open_loops": [
        "Configure host-level supervision (systemd/launchd) for auto-restart across reboots"
      ],
      "loops": [
        {
          "text": "Configure host-level supervision (systemd/launchd) for auto-restart across reboots",
          "done": false
        }
      ],
      "tags": [
        "clocktower",
        "daemon",
        "drive-sync",
        "hardening",
        "opsec",
        "oracle",
        "watcher"
      ],
      "notes": "Self-managed PID + stale cleanup, SIGTERM graceful shutdown, persistent redacted log (0600), shell=False argv hooks, recursive (size, sha256) snapshot hashing."
    },
    {
      "file": "local-mission.md",
      "title": "Recursive OS Setup with Oracle / Clocktower Integration",
      "status": "Planning",
      "goal": "Set up and run Recursive OS (recursive-oss/rec) with Oracle / Clocktower wired in.",
      "next_step": "Confirm target hardware (Mac M4/M5 48GB+ vs DGX Spark vs x86_64 Ollama/llama.cpp/vLLM), verify rec docs, and lock wiring contract.",
      "deadline": null,
      "threat_level": 5,
      "threat_reason": "Architecture alignment needed: rec targets Apple Silicon 48GB+ & DGX Spark ARM64 rather than standard amd64 live USB.",
      "danger_level": 5,
      "danger_reason": "Provisional medium until runtime prerequisites and OPSEC boundaries are verified.",
      "open_loops": [
        "Confirm target host hardware architecture and access to recursive-oss/rec",
        "Review recursive-oss/rec prerequisites and run instructions",
        "Define exact wiring contract (state boundaries, control layers, OPSEC rules)",
        "Run baseline installation and verify clean startup",
        "Validate end-to-end Oracle / Clocktower operation and finalize Threat/Danger scores"
      ],
      "loops": [
        {
          "text": "Confirm target host hardware architecture and access to recursive-oss/rec",
          "done": false
        },
        {
          "text": "Review recursive-oss/rec prerequisites and run instructions",
          "done": false
        },
        {
          "text": "Define exact wiring contract (state boundaries, control layers, OPSEC rules)",
          "done": false
        },
        {
          "text": "Run baseline installation and verify clean startup",
          "done": false
        },
        {
          "text": "Validate end-to-end Oracle / Clocktower operation and finalize Threat/Danger scores",
          "done": false
        }
      ],
      "tags": [
        "clocktower",
        "oracle",
        "recursive",
        "integration"
      ],
      "notes": "Mission Run ID: 20261221T212857Z-g1-2f745e49. Scope limited to baseline verification and wiring contract between runtime and Oracle/Clocktower."
    }
  ],
  "deadline_pings": [],
  "danger_flags": []
}
=== END FILE ===

=== FILE: clocktower-watcher.md ===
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
=== END FILE ===

=== FILE: goals.md ===
# Main Goals (Ranked)

1. Rise Above — Arm Oracle / Clocktower to take over operations and help businesses succeed
2. Set up and run Recursive OS (recursive-oss/rec) with Oracle / Clocktower wired in
3. [Red Hood to rank]
=== END FILE ===

=== FILE: learned.md ===
# Learned About Red Hood

- Communication style: ultra-concise, fast, direct, zero red tape, no lectures.
- Active tooling: recursive-oss/rec (Flint local engine, pi & opencode harnesses) + Oracle v2 (oracle_engine.py + clocktower_cmd.py).
- OPSEC Rule #1 (zero exceptions): NEVER write personal/business account names, GitHub handles, or emails in ANY file, note, doc, repo file, or git commit metadata.
- OPSEC Rule #2: keep private Clocktower files and Drive IDs strictly out of public GitHub repos.
=== END FILE ===

=== FILE: local-mission.md ===
# Recursive OS Setup with Oracle / Clocktower Integration

- **Status**: Planning
- **Goal**: Set up and run Recursive OS (recursive-oss/rec) with Oracle / Clocktower wired in.
- **Next Step**: Confirm target hardware (Mac M4/M5 48GB+ vs DGX Spark vs x86_64 Ollama/llama.cpp/vLLM), verify rec docs, and lock wiring contract.
- **Deadline**: None set
- **Threat Level**: 5/10 - Architecture alignment needed: rec targets Apple Silicon 48GB+ & DGX Spark ARM64 rather than standard amd64 live USB.
- **Danger Level**: 5/10 - Provisional medium until runtime prerequisites and OPSEC boundaries are verified.

## Notes
Mission Run ID: 20261221T212857Z-g1-2f745e49. Scope limited to baseline verification and wiring contract between runtime and Oracle/Clocktower.
- Tags: #clocktower #oracle #recursive #integration

## Follow-ups
- [ ] Confirm target host hardware architecture and access to recursive-oss/rec
- [ ] Review recursive-oss/rec prerequisites and run instructions
- [ ] Define exact wiring contract (state boundaries, control layers, OPSEC rules)
- [ ] Run baseline installation and verify clean startup
- [ ] Validate end-to-end Oracle / Clocktower operation and finalize Threat/Danger scores
=== END FILE ===

=== FILE: rec-recursive-os.md ===
# Recursive OS (rec)

- **Status**: Bootable Ubuntu 24.04 Live ISO (1.4 GB) & Git Bundle Ready
- **Goal**: Set up recursive-oss/rec (Flint local inference engine + pi/opencode harnesses) under The-Red-Hood-Gang/oracle-rec-os with Oracle + Clocktower sync and portable Ubuntu 24.04 LTS Live-USB tooling.
- **Next Step**: Verify ISO SHA-256, flash to the 7.8 GB drive, rotate the initial live password immediately on first boot with passwd, and push oracle-rec-os.bundle to The-Red-Hood-Gang/oracle-rec-os.
- **Deadline**: None set
- **Threat Level**: 4/10 - Flint inference requires Apple Silicon M4/M5 Pro/Max (48 GB+) or NVIDIA DGX Spark; local flash and git push remain on local hardware.
- **Danger Level**: 2/10 - Rotate initial live password on first boot via passwd; keep private notes, Drive IDs, and handles out of public repos.

## Notes
Upstream: https://github.com/recursive-oss/rec
Target repo: https://github.com/The-Red-Hood-Gang/oracle-rec-os (main, oracle-setup)
ISO SHA-256: fecd1396bd04bb26bd937d2507d112d8127f0f0942891024abb9921469b6397a
Bundle SHA-256: ca353be7095b4fcded02895cdfbb6a534539b0f8211e94c7003203c96ffe07de
- Tags: #github #iso #opencode #oracle #pi #rec #recursive-os #ubuntu-usb

## Follow-ups
- [x] Verify ubuntu-24.04-oracle-rec-amd64.iso SHA-256 and flash to 7.8 GB USB
- [ ] Boot ORACLE_UBUNTU_2404 and rotate redhood password via passwd
- [ ] Complete OPSEC commit/file audit on oracle-rec-os.bundle
- [ ] Push main + oracle-setup to The-Red-Hood-Gang/oracle-rec-os
- [ ] Run rec doctor and verify pi/opencode harness readiness
- [ ] Verify Flint inference on Apple Silicon M4/M5 Pro/Max (48 GB+) or DGX Spark
- [ ] Rank real top goals in goals.md and set hard deadlines if needed
- [x] Confirm private Clocktower files remain outside the git working tree
=== END FILE ===
