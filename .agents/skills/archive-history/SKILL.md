---
name: archive-history
description: >-
  Consolidates markdown logs from Docs/plans/, Docs/processes/, and Docs/fixes/ into a single
  long-term history document in Docs/history/HISTORY_YYYYMMDD.md and safely cleans up archived source
  files after user confirmation. Use when the user says "/history", "archive logs", "dong goi lich su",
  or "tong hop lich su".
---

# Archive History

## Purpose
Prevent `Docs/plans/`, `Docs/processes/`, and `Docs/fixes/` from growing cluttered over time by consolidating them into a structured, searchable history snapshot in `Docs/history/`.

## Mandatory Rules
- **Read Every Source File**: Read all `.md` files in `Docs/plans/`, `Docs/processes/`, and `Docs/fixes/` before summarizing.
- **Empty Check**: If all three source folders have no `.md` files (ignoring `.gitkeep`), inform the user and stop immediately.
- **No Overwrite Same-Day History**: If `Docs/history/HISTORY_YYYYMMDD.md` already exists, create `HISTORY_YYYYMMDD_v2.md`, `_v3.md`, etc.
- **Meaningful Synthesis**: Preserve architectural context, root causes, key file changes, migrations, and cross-platform parity decisions — do not dump raw unedited copies.
- **Explicit Confirmation Before Deletion**: Never delete source `.md` files without asking the user first. Never delete `.gitkeep` files or the folders themselves, and never touch `Docs/logs/` unless explicitly asked.

## Procedure
1. List all `.md` files inside:
   - `Docs/plans/`
   - `Docs/processes/`
   - `Docs/fixes/`
2. If none exist, report that there are no pending logs to archive and stop.
3. Read every discovered `.md` file and group related entries chronologically by date and sequence number (`YYYYMMDD_XX`), organized cleanly across `ANDROID`, `IOS`, and `SHARED`.
4. Write the consolidated summary to `Docs/history/HISTORY_YYYYMMDD.md` (or `_v2`, `_v3` if needed) containing:
   - Executive overview of milestones & fixes covered.
   - Chronological feature/change sections (Plan -> Process -> Fix linkage).
   - Schema/storage compatibility & release highlights.
   - List of archived source filenames.
5. Present the created history file link to the user and ask for explicit confirmation to delete the processed `.md` files from `Docs/plans/`, `Docs/processes/`, and `Docs/fixes/`.
6. Once confirmed, delete only those processed `.md` files (keeping `.gitkeep` intact) and confirm cleanup status.
