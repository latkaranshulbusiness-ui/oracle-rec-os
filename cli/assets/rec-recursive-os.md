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
