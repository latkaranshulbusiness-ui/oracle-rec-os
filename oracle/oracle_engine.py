#!/usr/bin/env python3
"""
Oracle v2 — Clocktower Engine
Zero-dependency local & cloud-syncable intelligence layer for /workspace/oracle/.

Capabilities:
  - Parses Red Hood's plain markdown files (goals.md, learned.md, and per-project .md files)
    without requiring a database or altering hand-written notes.
  - Builds an adaptive cross-project memory index (_oracle_index.json) linking shared
    entities, tags, blockers, deadlines, and open follow-ups.
  - Generates a live project board (_BOARD.md) ranked by Threat Level & Danger Flag.
  - Produces the "On Open" Top-3 Priority Brief (7d / 2d / day-of deadline radar,
    danger flags >= 6, stale projects, overdue promises).
  - Runs as a lightweight background daemon (`watch`) that re-indexes on change and
    optionally invokes `clocktower-sync` to keep every device aligned.
"""

from __future__ import annotations

import argparse
import collections
import datetime as dt
import json
import os
import re
import subprocess
import sys
import time
from dataclasses import asdict, dataclass, field
from pathlib import Path
from typing import Dict, List, Optional, Tuple


SKIP_FILES = {
    "goals.md",
    "learned.md",
    "_board.md",
    "clocktower-bundle.md",
    "oracle-cli-template.md",
    "oracle-deploy-prompt.md",
    "oracle-remove-prompt.md",
    "blueprint.md",
    "readme.md",
}

DATE_RE = re.compile(r"\b(20\d{2}-\d{2}-\d{2})\b")
TAG_RE = re.compile(r"(?<!\w)#([a-zA-Z][a-zA-Z0-9_-]{1,32})")
KV_RE = re.compile(
    r"^\s*(?:[-*]\s*)?(?:\*\*)?([A-Za-z][A-Za-z0-9 _/-]{1,30})(?:\*\*)?\s*:\s*(.+?)\s*$"
)
CHECKBOX_OPEN_RE = re.compile(r"^\s*[-*]\s*\[\s\]\s+(.+?)\s*$")
STOPWORDS = {
    "the", "and", "for", "with", "that", "this", "from", "into", "your", "have",
    "will", "need", "needs", "next", "step", "goal", "status", "notes", "project",
    "deadline", "threat", "danger", "level", "follow", "open", "high", "none",
    "about", "more", "when", "what", "keep", "make", "done", "todo", "date",
}


@dataclass
class ProjectRecord:
    file: str
    title: str
    status: str = "Unknown"
    goal: str = ""
    next_step: str = ""
    deadline: Optional[str] = None
    days_to_deadline: Optional[int] = None
    threat_level: int = 0
    threat_reason: str = ""
    danger_level: int = 0
    danger_reason: str = ""
    open_loops: List[str] = field(default_factory=list)
    tags: List[str] = field(default_factory=list)
    keywords: List[str] = field(default_factory=list)
    last_modified: str = ""
    days_stale: int = 0


def _parse_int_1_to_10(raw: str) -> Tuple[int, str]:
    m = re.search(r"\b(10|[1-9])\b", raw)
    score = int(m.group(1)) if m else 0
    reason = re.sub(r"^\s*(?:10|[1-9])(?:\s*/\s*10)?\s*[-—:()]*\s*", "", raw).strip()
    return score, reason


def parse_project_file(path: Path, today: dt.date) -> ProjectRecord:
    text = path.read_text(encoding="utf-8", errors="replace")
    lines = text.splitlines()

    title = path.stem.replace("-", " ").replace("_", " ").title()
    for line in lines:
        if line.startswith("# "):
            title = line[2:].strip()
            break

    rec = ProjectRecord(file=path.name, title=title)
    mtime = dt.datetime.fromtimestamp(path.stat().st_mtime)
    rec.last_modified = mtime.isoformat(timespec="seconds")
    rec.days_stale = max(0, (today - mtime.date()).days)

    in_followups = False
    for line in lines:
        stripped = line.strip()
        if re.match(r"^#{2,3}\s+.*(follow[- ]?up|open loop|promise|action)", stripped, re.I):
            in_followups = True
            continue
        if stripped.startswith("#"):
            in_followups = False

        cb = CHECKBOX_OPEN_RE.match(line)
        if cb:
            rec.open_loops.append(cb.group(1).strip())
            continue

        if in_followups and re.match(r"^\s*[-*]\s+(.+)$", line):
            item = re.sub(r"^\s*[-*]\s+", "", line).strip()
            if item and not item.lower().startswith("[x]"):
                rec.open_loops.append(item)

        kv = KV_RE.match(line)
        if kv:
            key = kv.group(1).strip().lower()
            val = kv.group(2).strip()
            if key in {"status", "state"}:
                rec.status = val
            elif key in {"goal", "objective"}:
                rec.goal = val
            elif key in {"next step", "next", "next move", "next action"}:
                rec.next_step = val
            elif key in {"deadline", "due", "due date", "target date"}:
                dm = DATE_RE.search(val)
                if dm:
                    rec.deadline = dm.group(1)
            elif key in {"threat", "threat level", "risk", "threat score"}:
                rec.threat_level, rec.threat_reason = _parse_int_1_to_10(val)
            elif key in {"threat reason", "risk reason"} and not rec.threat_reason:
                rec.threat_reason = val
            elif key in {"danger", "danger level", "danger flag", "exposure"}:
                rec.danger_level, rec.danger_reason = _parse_int_1_to_10(val)
            elif key in {"danger reason"} and not rec.danger_reason:
                rec.danger_reason = val

    if not rec.deadline:
        all_dates = DATE_RE.findall(text)
        future_or_recent = []
        for d_str in all_dates:
            try:
                d_val = dt.date.fromisoformat(d_str)
                if (d_val - today).days >= -14:
                    future_or_recent.append(d_val)
            except ValueError:
                pass
        if future_or_recent:
            rec.deadline = min(future_or_recent).isoformat()

    if rec.deadline:
        try:
            d_val = dt.date.fromisoformat(rec.deadline)
            rec.days_to_deadline = (d_val - today).days
        except ValueError:
            rec.days_to_deadline = None

    rec.tags = sorted({m.group(1).lower() for m in TAG_RE.finditer(text)})
    tokens = re.findall(r"\b[a-zA-Z][a-zA-Z0-9_-]{3,}\b", text.lower())
    freq = collections.Counter(t for t in tokens if t not in STOPWORDS)
    rec.keywords = [w for w, _ in freq.most_common(10)]
    return rec


def parse_goals(workspace: Path) -> List[str]:
    goals_path = workspace / "goals.md"
    if not goals_path.exists():
        return []
    goals: List[str] = []
    for line in goals_path.read_text(encoding="utf-8", errors="replace").splitlines():
        m = re.match(r"^\s*(?:\d+[.)]|[-*])\s+(.+?)\s*$", line)
        if m:
            goals.append(m.group(1).strip())
    return goals


def scan_workspace(workspace: Path) -> Dict:
    today = dt.date.today()
    projects: List[ProjectRecord] = []

    if workspace.exists():
        for md in sorted(workspace.glob("*.md")):
            if md.name.lower() in SKIP_FILES or md.name.startswith("_"):
                continue
            projects.append(parse_project_file(md, today))

    # Rank projects: highest danger/threat + nearest deadline first
    def urgency_key(p: ProjectRecord) -> Tuple:
        dl = p.days_to_deadline if p.days_to_deadline is not None else 9999
        urgent_dl = 0 if dl <= 2 else (1 if dl <= 7 else 2)
        return (-p.danger_level, urgent_dl, -p.threat_level, dl, p.title.lower())

    projects.sort(key=urgency_key)

    # Cross-project adaptive memory links (shared tags or top keywords)
    term_map: Dict[str, List[str]] = collections.defaultdict(list)
    for p in projects:
        for term in set(p.tags) | set(p.keywords[:6]):
            term_map[term].append(p.title)
    cross_links = {
        term: sorted(set(titles))
        for term, titles in sorted(term_map.items())
        if len(set(titles)) > 1
    }

    # Deadline radar (7d / 2d / day-of / overdue)
    pings: List[Dict] = []
    for p in projects:
        if p.days_to_deadline is not None:
            if p.days_to_deadline < 0:
                pings.append({"level": "OVERDUE", "project": p.title, "days": p.days_to_deadline, "deadline": p.deadline})
            elif p.days_to_deadline == 0:
                pings.append({"level": "DAY_OF", "project": p.title, "days": 0, "deadline": p.deadline})
            elif p.days_to_deadline <= 2:
                pings.append({"level": "2_DAY", "project": p.title, "days": p.days_to_deadline, "deadline": p.deadline})
            elif p.days_to_deadline <= 7:
                pings.append({"level": "7_DAY", "project": p.title, "days": p.days_to_deadline, "deadline": p.deadline})

    danger_flags = [
        {"project": p.title, "danger": p.danger_level, "reason": p.danger_reason or "Unspecified exposure"}
        for p in projects
        if p.danger_level >= 6
    ]

    stale = [
        {"project": p.title, "days_stale": p.days_stale, "next_step": p.next_step or "(missing next step)"}
        for p in projects
        if p.days_stale >= 7 or not p.next_step
    ]

    return {
        "generated_at": dt.datetime.now().isoformat(timespec="seconds"),
        "workspace": str(workspace),
        "goals": parse_goals(workspace),
        "project_count": len(projects),
        "projects": [asdict(p) for p in projects],
        "deadline_pings": pings,
        "danger_flags": danger_flags,
        "stale_or_missing_next_step": stale,
        "cross_project_links": cross_links,
    }


def render_board_markdown(index: Dict) -> str:
    lines = [
        "# Clocktower Project Board",
        f"_Updated: {index['generated_at']}_",
        "",
    ]
    if index["goals"]:
        lines.append("## Ranked Main Goals")
        for i, g in enumerate(index["goals"], 1):
            lines.append(f"{i}. {g}")
        lines.append("")

    lines.append("## Active Projects")
    if not index["projects"]:
        lines.append("_No project markdown files found yet. Drop project `.md` files into this folder._")
    else:
        lines.append("| Project | Status | Next Step | Deadline | Threat | Danger | Open Loops |")
        lines.append("| --- | --- | --- | --- | --- | --- | --- |")
        for p in index["projects"]:
            dl = p["deadline"] or "—"
            if p["days_to_deadline"] is not None:
                d = p["days_to_deadline"]
                dl += f" ({d}d)" if d >= 0 else f" ({abs(d)}d overdue)"
            threat = f"{p['threat_level']}/10" if p["threat_level"] else "—"
            danger = f"{p['danger_level']}/10" if p["danger_level"] else "—"
            nxt = (p["next_step"] or "—").replace("|", "/")
            st = (p["status"] or "—").replace("|", "/")
            lines.append(f"| {p['title']} | {st} | {nxt} | {dl} | {threat} | {danger} | {len(p['open_loops'])} |")

    if index["danger_flags"]:
        lines.extend(["", "## Danger Flags (>= 6)"])
        for d in index["danger_flags"]:
            lines.append(f"- **{d['project']}** ({d['danger']}/10): {d['reason']}")

    if index["cross_project_links"]:
        lines.extend(["", "## Cross-Project Links (Adaptive Memory)"])
        for term, linked in list(index["cross_project_links"].items())[:12]:
            lines.append(f"- `{term}`: {', '.join(linked)}")

    lines.append("")
    return "\n".join(lines)


def render_brief(index: Dict) -> str:
    items: List[str] = []
    for d in index["danger_flags"]:
        items.append(f"[DANGER {d['danger']}/10] {d['project']} — {d['reason']}")
    for ping in index["deadline_pings"]:
        items.append(f"[{ping['level']}] {ping['project']} due {ping['deadline']} ({ping['days']}d)")
    for p in index["projects"]:
        if len(items) >= 3:
            break
        if p["next_step"]:
            items.append(f"[THREAT {p['threat_level']}/10] {p['title']} — Next: {p['next_step']}")

    if not items:
        return "Red Hood — Clocktower is quiet. No active deadlines, danger flags, or project files loaded yet."

    top3 = items[:3]
    out = ["Red Hood — Top items on deck right now:"]
    for i, item in enumerate(top3, 1):
        out.append(f"{i}. {item}")
    return "\n".join(out)


def write_outputs(workspace: Path, index: Dict) -> None:
    workspace.mkdir(parents=True, exist_ok=True)
    (workspace / "_oracle_index.json").write_text(
        json.dumps(index, indent=2) + "\n", encoding="utf-8"
    )
    (workspace / "_BOARD.md").write_text(
        render_board_markdown(index), encoding="utf-8"
    )


def init_templates(workspace: Path) -> List[str]:
    workspace.mkdir(parents=True, exist_ok=True)
    created: List[str] = []
    templates = {
        "goals.md": (
            "# Main Goals (Ranked)\n\n"
            "1. Primary mission objective\n"
            "2. Financial / operational stability\n"
            "3. Skill & system leverage\n"
        ),
        "learned.md": (
            "# Learned About Red Hood\n\n"
            "- Communication style: fast, direct, zero red tape, no lectures.\n"
            "- Blind spots / patterns to watch: (updated over time)\n"
        ),
        "sample-project.md": (
            "# Sample Project\n\n"
            "- **Status**: Active\n"
            "- **Goal**: Link this project to #1 in goals.md\n"
            "- **Next Step**: Replace with real project next move\n"
            f"- **Deadline**: {(dt.date.today() + dt.timedelta(days=5)).isoformat()}\n"
            "- **Threat Level**: 6/10 - Delay stalls primary goal\n"
            "- **Danger Level**: 2/10 - Low personal exposure\n\n"
            "## Follow-ups\n"
            "- [ ] Replace sample-project.md with real projects from HP laptop\n"
        ),
    }
    for name, content in templates.items():
        p = workspace / name
        if not p.exists():
            p.write_text(content, encoding="utf-8")
            created.append(name)
    return created


def snapshot_mtimes(workspace: Path) -> Dict[str, float]:
    if not workspace.exists():
        return {}
    return {
        p.name: p.stat().st_mtime
        for p in workspace.glob("*.md")
        if not p.name.startswith("_")
    }


def watch_loop(workspace: Path, interval: float, on_change_cmd: Optional[str]) -> None:
    print(f"[Oracle v2] Watching {workspace} every {interval:.1f}s (Ctrl+C to stop)...")
    last = snapshot_mtimes(workspace)
    idx = scan_workspace(workspace)
    write_outputs(workspace, idx)
    print(render_brief(idx))

    while True:
        time.sleep(interval)
        cur = snapshot_mtimes(workspace)
        if cur != last:
            last = cur
            idx = scan_workspace(workspace)
            write_outputs(workspace, idx)
            print(f"\n[Oracle v2] Change detected at {idx['generated_at']} -> rebuilt _BOARD.md & _oracle_index.json")
            print(render_brief(idx))
            if on_change_cmd:
                subprocess.run(on_change_cmd, shell=True, check=False)


def main() -> int:
    parser = argparse.ArgumentParser(description="Oracle v2 Clocktower Engine")
    parser.add_argument(
        "command",
        choices=["brief", "board", "index", "watch", "init-templates"],
        help="Action to execute",
    )
    parser.add_argument(
        "--workspace",
        default="/workspace/oracle",
        help="Path to Oracle markdown workspace (default: /workspace/oracle)",
    )
    parser.add_argument(
        "--interval",
        type=float,
        default=5.0,
        help="Polling interval in seconds for watch mode (default: 5.0)",
    )
    parser.add_argument(
        "--on-change-cmd",
        default=None,
        help="Optional shell command to run after re-indexing in watch mode (e.g. clocktower-sync push)",
    )
    args = parser.parse_args()
    ws = Path(args.workspace).expanduser()

    if args.command == "init-templates":
        created = init_templates(ws)
        print(f"Initialized in {ws}: {', '.join(created) if created else 'all files already existed'}")
        return 0

    if args.command == "watch":
        try:
            watch_loop(ws, args.interval, args.on_change_cmd)
        except KeyboardInterrupt:
            print("\n[Oracle v2] Watch stopped.")
        return 0

    idx = scan_workspace(ws)
    write_outputs(ws, idx)

    if args.command == "brief":
        print(render_brief(idx))
    elif args.command == "board":
        print(render_board_markdown(idx))
    elif args.command == "index":
        print(json.dumps(idx, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
