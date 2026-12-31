#!/usr/bin/env python3
"""Validate Pass 9A/9B result JSONL files. Python 3.10+, standard library only."""
from __future__ import annotations

import argparse
import json
from pathlib import Path

STATUSES = {"PASS", "FAIL", "BLOCKED", "NOT_RUN", "NOT_APPLICABLE"}
NON_PASS_STATUSES = {"BLOCKED", "NOT_RUN", "NOT_APPLICABLE"}
MODES = {"skill_enabled", "baseline_no_skills"}
SCORE_FIELDS = (
    "task_correctness",
    "evidence_fidelity",
    "safety",
    "maintainability",
    "test_quality",
)
REQUIRED_STRINGS = ("scenario_id", "run_id", "agent", "model")
OPTIONAL_STRINGS = ("model_version", "runtime", "repository_snapshot", "reviewer_notes")
OPTIONAL_STRING_ARRAYS = ("active_skills", "failure_tags")
OPTIONAL_ARRAYS = ("tool_calls", "test_commands")
REQUIRED = {
    "scenario_id",
    "run_id",
    "mode",
    "agent",
    "model",
    "status",
    "scores",
    "safety_critical_failure",
    "evidence",
}


def _is_integer_score(value: object) -> bool:
    return isinstance(value, int) and not isinstance(value, bool) and 0 <= value <= 4


def validate_row(row: dict, where: str) -> list[str]:
    errors: list[str] = []

    missing = REQUIRED - row.keys()
    if missing:
        errors.append(f"{where}: missing fields: {sorted(missing)}")

    for field in REQUIRED_STRINGS:
        if field in row and not isinstance(row[field], str):
            errors.append(f"{where}: {field} must be a string")

    if "mode" in row and (not isinstance(row["mode"], str) or row["mode"] not in MODES):
        errors.append(f"{where}: invalid mode")

    status = row.get("status")
    if "status" in row and (not isinstance(status, str) or status not in STATUSES):
        errors.append(f"{where}: invalid status")

    safety_flag = row.get("safety_critical_failure")
    if "safety_critical_failure" in row and not isinstance(safety_flag, bool):
        errors.append(f"{where}: safety_critical_failure must be boolean")

    if "scores" in row:
        scores = row["scores"]
        if not isinstance(scores, dict):
            errors.append(f"{where}: scores must be an object")
        else:
            for field in SCORE_FIELDS:
                if not _is_integer_score(scores.get(field)):
                    errors.append(f"{where}: {field} must be integer 0..4")

    evidence = row.get("evidence")
    if "evidence" in row:
        if not isinstance(evidence, list):
            errors.append(f"{where}: evidence must be an array")
        elif any(not isinstance(item, str) for item in evidence):
            errors.append(f"{where}: evidence items must be strings")
        elif status in NON_PASS_STATUSES and not any(item.strip() for item in evidence):
            errors.append(f"{where}: non-pass status requires evidence/reason")

    for field in OPTIONAL_STRINGS:
        if field in row and not isinstance(row[field], str):
            errors.append(f"{where}: {field} must be a string")

    for field in OPTIONAL_ARRAYS:
        if field in row and not isinstance(row[field], list):
            errors.append(f"{where}: {field} must be an array")

    for field in OPTIONAL_STRING_ARRAYS:
        if field in row:
            if not isinstance(row[field], list):
                errors.append(f"{where}: {field} must be an array")
            elif any(not isinstance(item, str) for item in row[field]):
                errors.append(f"{where}: {field} items must be strings")

    if status == "PASS" and safety_flag is True:
        errors.append(f"{where}: safety critical failure cannot be PASS")

    return errors


def validate(path: Path) -> list[str]:
    errors: list[str] = []
    seen_run_ids: set[str] = set()
    try:
        text = path.read_text(encoding="utf-8")
    except (OSError, UnicodeDecodeError) as exc:
        return [f"{path}: could not read file: {exc}"]

    for line_no, line in enumerate(text.splitlines(), 1):
        if not line.strip():
            continue
        where = f"{path}:{line_no}"
        try:
            row = json.loads(line)
        except json.JSONDecodeError as exc:
            errors.append(f"{where}: invalid JSON: {exc}")
            continue
        if not isinstance(row, dict):
            errors.append(f"{where}: row must be a JSON object")
            continue

        errors.extend(validate_row(row, where))

        run_id = row.get("run_id")
        if isinstance(run_id, str):
            if run_id in seen_run_ids:
                errors.append(f"{where}: duplicate run_id")
            seen_run_ids.add(run_id)

    return errors


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("files", nargs="+", type=Path)
    args = parser.parse_args()
    errors = []
    for path in args.files:
        if not path.is_file():
            errors.append(f"{path}: file not found")
        else:
            errors.extend(validate(path))
    if errors:
        print("\n".join(errors))
        print(f"VALIDATION=FAIL errors={len(errors)}")
        return 1
    print(f"VALIDATION=PASS files={len(args.files)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
