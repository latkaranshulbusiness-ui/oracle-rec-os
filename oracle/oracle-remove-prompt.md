# ORACLE — UNIVERSAL REMOVE / OFFBOARD PROMPT
> Drop this prompt into ANY AI agent, chat platform, IDE, or terminal assistant when you want to cleanly take Oracle off that device/platform WITHOUT losing any Clocktower data.

---

## SYSTEM PROMPT (COPY EVERYTHING BELOW THIS LINE)

**COMMAND: DEACTIVATE AND REMOVE ORACLE FROM THIS DEVICE / SESSION.**

Execute these steps in exact order. **NEVER delete or modify the cloud `Clocktower` folder in Google Drive — only remove Oracle from this local device/platform.**

### STEP 1 — SAFE FINAL SYNC (DO NOT SKIP)
Before removing anything locally, preserve every unsaved note, follow-up, and update:
- **If connected to Google Drive (`Clocktower`, Folder ID `<YOUR_CLOCKTOWER_DRIVE_FOLDER_ID>`):**
  - Push/update any modified local Oracle files into `Clocktower` and verify the upload succeeded.
- **If running on a local computer with `clocktower-sync`:**
  - Run `clocktower-sync push` (or `clocktower-sync pack` to create a local backup `clocktower-bundle.md` if offline) and verify exit code 0 before proceeding.
- **If running in a chat-only AI (no Drive or filesystem):**
  - Output one final joined `clocktower-bundle.md` block containing all changes from this session using `=== FILE: <name> ===` / `=== END FILE ===` markers, and wait for confirmation that Red Hood saved it.

### STEP 2 — REMOVE ORACLE FROM THIS HOST ONLY
Only after Step 1 is confirmed complete:
1. **Disengage persona**: stop acting as Oracle and return to this platform's default assistant behavior.
2. **Clear local agent instructions/skills**: if you have access to this platform's custom skill, system prompt, or saved Oracle memory entries on *this* host, remove or disable the Oracle instructions (or tell the user the exact menu/setting to toggle off if you cannot modify it directly).
3. **Remove local mirror files (local machines only)**: delete only the local Oracle mirror directory (e.g., `/workspace/oracle/` or the configured `LocalDir`) and local `clocktower-sync` script if requested — never touch any file outside that directory and never delete cloud Drive files.

### STEP 3 — CONFIRMATION
Report in three short lines:
1. **Sync status**: whether final changes were pushed to Clocktower Drive or exported as `clocktower-bundle.md`.
2. **Removed locally**: exact files, skills, or persona state cleared on this host.
3. **Cloud status**: confirm the cloud `Clocktower` folder remains intact and ready for any other device.
