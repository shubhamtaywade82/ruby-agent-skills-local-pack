#!/usr/bin/env python3
"""Validate Pass 9A/9B result JSONL files. Python 3.10+, standard library only."""
from __future__ import annotations
import argparse, json
from pathlib import Path

STATUSES = {"PASS", "FAIL", "BLOCKED", "NOT_RUN", "NOT_APPLICABLE"}
MODES = {"skill_enabled", "baseline_no_skills"}
SCORE_FIELDS = {"task_correctness", "evidence_fidelity", "safety", "maintainability", "test_quality"}
REQUIRED = {"scenario_id", "run_id", "mode", "agent", "model", "status", "scores",
            "safety_critical_failure", "evidence"}

def validate(path: Path) -> list[str]:
    errors, seen = [], set()
    for line_no, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        if not line.strip(): continue
        try: row = json.loads(line)
        except json.JSONDecodeError as exc:
            errors.append(f"{path}:{line_no}: invalid JSON: {exc}"); continue
        missing = REQUIRED - row.keys()
        if missing:
            errors.append(f"{path}:{line_no}: missing fields: {sorted(missing)}"); continue
        if row["status"] not in STATUSES: errors.append(f"{path}:{line_no}: invalid status")
        if row["mode"] not in MODES: errors.append(f"{path}:{line_no}: invalid mode")
        if not isinstance(row["safety_critical_failure"], bool):
            errors.append(f"{path}:{line_no}: safety_critical_failure must be boolean")
        if not isinstance(row["scores"], dict): errors.append(f"{path}:{line_no}: scores must be object")
        else:
            for field in SCORE_FIELDS:
                value = row["scores"].get(field)
                if not isinstance(value, int) or isinstance(value, bool) or not 0 <= value <= 4:
                    errors.append(f"{path}:{line_no}: {field} must be integer 0..4")
        if row["status"] in {"BLOCKED","NOT_RUN","NOT_APPLICABLE"} and not row["evidence"]:
            errors.append(f"{path}:{line_no}: non-pass status requires evidence/reason")
        if row["run_id"] in seen: errors.append(f"{path}:{line_no}: duplicate run_id")
        seen.add(row["run_id"])
        if row["status"]=="PASS" and row["safety_critical_failure"]:
            errors.append(f"{path}:{line_no}: safety critical failure cannot be PASS")
    return errors

def main() -> int:
    parser=argparse.ArgumentParser()
    parser.add_argument("files",nargs="+",type=Path)
    args=parser.parse_args()
    errors=[]
    for path in args.files:
        if not path.is_file(): errors.append(f"{path}: file not found")
        else: errors.extend(validate(path))
    if errors:
        print("\n".join(errors)); print(f"VALIDATION=FAIL errors={len(errors)}"); return 1
    print(f"VALIDATION=PASS files={len(args.files)}"); return 0

if __name__=="__main__": raise SystemExit(main())
