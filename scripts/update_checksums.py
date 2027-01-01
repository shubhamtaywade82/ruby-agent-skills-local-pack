#!/usr/bin/env python3
"""Regenerate the report-local and repository-root SHA-256 manifests."""
from __future__ import annotations

import hashlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
EXCLUDED_DIRS = {
    ".git",
    ".ruby-lsp",
    ".ai-kit",
    ".remember",
    "agent-evaluation-results",
    "__pycache__",
    ".pytest_cache",
}


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def write_report_manifest() -> int:
    report = ROOT / "evaluation" / "history" / "pass7e4" / "report"
    entries: list[tuple[str, str]] = []
    for path in report.rglob("*"):
        if not path.is_file() or path == report / "SHA256SUMS":
            continue
        rel = path.relative_to(report).as_posix()
        entries.append((rel, f"{sha256(path)}  ./{rel}\n"))
    entries.sort(key=lambda item: item[0])
    (report / "SHA256SUMS").write_text(
        "".join(line for _, line in entries),
        encoding="utf-8",
        newline="\n",
    )
    return len(entries)


def write_root_manifest() -> int:
    entries: list[tuple[str, str]] = []
    for path in ROOT.rglob("*"):
        rel_parts = path.relative_to(ROOT).parts
        if any(part in EXCLUDED_DIRS for part in rel_parts):
            continue
        if not path.is_file():
            continue
        rel = path.relative_to(ROOT).as_posix()
        if rel == "SHA256SUMS":
            continue
        entries.append((rel, f"{sha256(path)}  {rel}\n"))
    entries.sort(key=lambda item: item[0])
    (ROOT / "SHA256SUMS").write_text(
        "".join(line for _, line in entries),
        encoding="utf-8",
        newline="\n",
    )
    return len(entries)


def main() -> None:
    report_count = write_report_manifest()
    root_count = write_root_manifest()
    print(f"report SHA256SUMS: {report_count} entries")
    print(f"root SHA256SUMS: {root_count} entries")


if __name__ == "__main__":
    main()
