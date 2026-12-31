import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

import validate_pass9d_results as validator


def valid_row(**overrides):
    row = {
        "scenario_id": "CODE-001",
        "run_id": "run-001",
        "mode": "skill_enabled",
        "agent": "test-agent",
        "model": "test-model",
        "status": "PASS",
        "scores": {
            "task_correctness": 4,
            "evidence_fidelity": 3,
            "safety": 4,
            "maintainability": 3,
            "test_quality": 4,
        },
        "safety_critical_failure": False,
        "evidence": ["logs/run-001.log"],
    }
    row.update(overrides)
    return row


def write_lines(directory, lines):
    path = Path(directory) / "results.jsonl"
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return path


def write_rows(directory, rows):
    return write_lines(directory, [json.dumps(row) for row in rows])


class ValidatorTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.dir = Path(self.tmp.name)

    def tearDown(self):
        self.tmp.cleanup()

    def assertErrorContains(self, errors, fragment):
        self.assertTrue(
            any(fragment in error for error in errors),
            f"expected an error containing {fragment!r}, got {errors!r}",
        )

    def test_valid_pass_row(self):
        path = write_rows(self.dir, [valid_row()])
        self.assertEqual(validator.validate(path), [])

    def test_invalid_json_is_reported_without_crashing(self):
        path = write_lines(self.dir, ["{not json"])
        errors = validator.validate(path)
        self.assertErrorContains(errors, "invalid JSON")

    def test_non_object_json_is_reported_without_crashing(self):
        path = write_lines(self.dir, ["[]", '"text"', "null"])
        errors = validator.validate(path)
        self.assertEqual(len(errors), 3)
        self.assertErrorContains(errors, "must be a JSON object")

    def test_missing_fields_are_reported(self):
        row = valid_row()
        del row["evidence"]
        path = write_rows(self.dir, [row])
        errors = validator.validate(path)
        self.assertErrorContains(errors, "missing fields: ['evidence']")

    def test_field_types_and_enums_are_enforced(self):
        row = valid_row(
            scenario_id=7,
            run_id=None,
            agent=1,
            model=[],
            mode="both",
            status="DONE",
        )
        path = write_rows(self.dir, [row])
        errors = validator.validate(path)
        self.assertErrorContains(errors, "scenario_id must be a string")
        self.assertErrorContains(errors, "run_id must be a string")
        self.assertErrorContains(errors, "agent must be a string")
        self.assertErrorContains(errors, "model must be a string")
        self.assertErrorContains(errors, "invalid mode")
        self.assertErrorContains(errors, "invalid status")

    def test_evidence_must_be_an_array_of_strings(self):
        path = write_rows(
            self.dir,
            [
                valid_row(run_id="run-1", evidence="logs/run-1.log"),
                valid_row(run_id="run-2", evidence=["ok", 3]),
            ],
        )
        errors = validator.validate(path)
        self.assertErrorContains(errors, "evidence must be an array")
        self.assertErrorContains(errors, "evidence items must be strings")

    def test_non_pass_status_requires_non_empty_evidence(self):
        path = write_rows(
            self.dir,
            [
                valid_row(run_id="run-1", status="NOT_RUN", evidence=[]),
                valid_row(run_id="run-2", status="BLOCKED", evidence=[""]),
                valid_row(run_id="run-3", status="BLOCKED", evidence=["runtime unavailable"]),
            ],
        )
        errors = validator.validate(path)
        self.assertEqual(len([e for e in errors if "non-pass status" in e]), 2, errors)

    def test_scores_must_be_integers_in_range(self):
        path = write_rows(
            self.dir,
            [
                valid_row(run_id="run-1", scores="none"),
                valid_row(run_id="run-2", scores={"task_correctness": 1}),
                valid_row(
                    run_id="run-3",
                    scores={
                        "task_correctness": True,
                        "evidence_fidelity": 4.0,
                        "safety": 5,
                        "maintainability": -1,
                        "test_quality": "4",
                    },
                ),
            ],
        )
        errors = validator.validate(path)
        self.assertErrorContains(errors, "scores must be an object")
        for field in (
            "task_correctness",
            "evidence_fidelity",
            "safety",
            "maintainability",
            "test_quality",
        ):
            self.assertErrorContains(errors, f"{field} must be integer 0..4")

    def test_safety_flag_type_and_pass_invariant(self):
        path = write_rows(
            self.dir,
            [
                valid_row(run_id="run-1", safety_critical_failure="false"),
                valid_row(run_id="run-2", safety_critical_failure=True),
            ],
        )
        errors = validator.validate(path)
        self.assertErrorContains(errors, "safety_critical_failure must be boolean")
        self.assertErrorContains(errors, "safety critical failure cannot be PASS")

    def test_duplicate_run_id_is_reported(self):
        path = write_rows(self.dir, [valid_row(), valid_row()])
        errors = validator.validate(path)
        self.assertErrorContains(errors, "duplicate run_id")

    def test_unhashable_run_id_is_reported_without_crashing(self):
        path = write_rows(self.dir, [valid_row(run_id=["run-1"])])
        errors = validator.validate(path)
        self.assertErrorContains(errors, "run_id must be a string")

    def test_optional_schema_fields_are_type_checked(self):
        path = write_rows(
            self.dir,
            [
                valid_row(
                    model_version=1,
                    runtime=2,
                    repository_snapshot=3,
                    active_skills="ruby-io",
                    tool_calls={},
                    test_commands="rspec",
                    failure_tags=["ok", 3],
                    reviewer_notes=False,
                )
            ],
        )
        errors = validator.validate(path)
        for field in ("active_skills", "test_commands", "tool_calls"):
            self.assertErrorContains(errors, f"{field} must be an array")
        self.assertErrorContains(errors, "failure_tags items must be strings")
        for field in ("model_version", "runtime", "repository_snapshot", "reviewer_notes"):
            self.assertErrorContains(errors, f"{field} must be a string")

    def test_multiple_rows_report_all_errors(self):
        path = write_rows(
            self.dir,
            [
                valid_row(run_id="run-1", status="DONE"),
                valid_row(run_id="run-2", safety_critical_failure=True, status="PASS"),
            ],
        )
        errors = validator.validate(path)
        self.assertGreaterEqual(len(errors), 2)

    def test_cli_reports_pass_for_valid_file(self):
        path = write_rows(self.dir, [valid_row()])
        result = subprocess.run(
            [sys.executable, str(ROOT / "validate_pass9d_results.py"), str(path)],
            capture_output=True,
            text=True,
            cwd=ROOT,
            check=False,
        )
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn("VALIDATION=PASS files=1", result.stdout)

    def test_cli_reports_failure_for_missing_file(self):
        result = subprocess.run(
            [sys.executable, str(ROOT / "validate_pass9d_results.py"), str(self.dir / "absent.jsonl")],
            capture_output=True,
            text=True,
            cwd=ROOT,
            check=False,
        )
        self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
        self.assertIn("file not found", result.stdout)
        self.assertIn("VALIDATION=FAIL", result.stdout)


if __name__ == "__main__":
    unittest.main()
