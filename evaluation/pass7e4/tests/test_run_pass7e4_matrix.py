import csv
import json
import os
import shutil
import stat
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
BUNDLE = ROOT / "evaluation" / "pass7e4" / "bundle"
RUNNER = BUNDLE / "run_pass7e4_matrix.sh"

SUITES = (
    "pass7c3_p0_security_runtime_smoke.rb",
    "pass7c4_p1_core_object_smoke.rb",
    "pass7c5_p1_call_data_io_runtime_smoke.rb",
    "pass7c6_quality_tooling_smoke.rb",
    "pass7e2_g3_contract_suite.rb",
    "pass7e3_security_production_smoke.rb",
)


class RunnerHardeningTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.dir = Path(self.tmp.name)
        self.bundle = self.dir / "bundle"
        self.bundle.mkdir()
        self.runner = self.bundle / "run_pass7e4_matrix.sh"
        shutil.copy2(RUNNER, self.runner)
        for suite in SUITES:
            (self.bundle / suite).write_text("# placeholder suite\n", encoding="utf-8")

        self.bindir = self.dir / "bin"
        self.bindir.mkdir()
        self.ruby_4010 = self.make_fake_ruby("ruby-4.0.10", "4.0.10")
        self.ruby_410 = self.make_fake_ruby("ruby-4.1.0", "4.1.0")

    def tearDown(self):
        self.tmp.cleanup()

    def make_fake_ruby(self, name, version):
        path = self.bindir / name
        path.write_text(
            "#!/bin/sh\n"
            'if [ "$1" = "-e" ]; then\n'
            f"  printf '%s' '{version}'\n"
            "  exit 0\n"
            "fi\n"
            'printf "fake suite pass: %s\\n" "$1"\n'
            "exit 0\n",
            encoding="utf-8",
        )
        path.chmod(path.stat().st_mode | stat.S_IXUSR | stat.S_IXGRP | stat.S_IXOTH)
        return path

    def base_env(self):
        env = os.environ.copy()
        env.pop("PASS7E4_OUTPUT_DIR", None)
        env["RUBY_4010_BIN"] = str(self.ruby_4010)
        env["RUBY_410_BIN"] = str(self.ruby_410)
        return env

    def run_runner(self, env):
        return subprocess.run(
            ["bash", str(self.runner)],
            cwd=self.dir,
            env=env,
            capture_output=True,
            text=True,
            timeout=30,
            check=False,
        )

    def test_missing_output_dir_exits_64_without_creating_default(self):
        result = self.run_runner(self.base_env())
        self.assertEqual(result.returncode, 64, result.stdout + result.stderr)
        self.assertIn("PASS7E4_OUTPUT_DIR", result.stderr)
        self.assertFalse((self.bundle / "pass7e4_results").exists())

    def test_empty_output_dir_exits_64_without_creating_default(self):
        env = self.base_env()
        env["PASS7E4_OUTPUT_DIR"] = ""
        result = self.run_runner(env)
        self.assertEqual(result.returncode, 64, result.stdout + result.stderr)
        self.assertIn("PASS7E4_OUTPUT_DIR", result.stderr)
        self.assertFalse((self.bundle / "pass7e4_results").exists())

    def test_fresh_directory_execution_produces_complete_results(self):
        output = self.dir / "fresh" / "nested"
        env = self.base_env()
        env["PASS7E4_OUTPUT_DIR"] = str(output)

        result = self.run_runner(env)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)

        for name in ("runtime_results.csv", "summary.txt", "summary.json"):
            self.assertTrue((output / name).is_file(), name)

        with (output / "runtime_results.csv").open(
            newline="", encoding="utf-8"
        ) as handle:
            rows = list(csv.DictReader(handle))
        self.assertEqual(len(rows), 12)
        self.assertEqual({row["status"] for row in rows}, {"PASS"})
        self.assertEqual({row["exit_code"] for row in rows}, {"0"})
        seen = set()
        for row in rows:
            seen.add((row["runtime"], row["suite"]))
            self.assertEqual(row["version"], row["runtime"])
            log = Path(row["log"])
            self.assertTrue(log.is_file(), log)
            self.assertEqual(log.parent, output)
        self.assertEqual(len(seen), 12)

        summary = (output / "summary.txt").read_text(encoding="utf-8")
        self.assertIn("Suite totals: total=12 pass=12 fail=0 blocked=0", summary)
        self.assertIn("G3_MATRIX=RUNTIME_SUITE_PASS_REQUIRES_REVIEW", summary)

        payload = json.loads((output / "summary.json").read_text(encoding="utf-8"))
        self.assertEqual(payload["runner"], "Pass 7E4")
        self.assertEqual(payload["counts_by_status"], {"PASS": 12})
        self.assertIs(payload["certification_claim"], False)

    def test_precreated_empty_directory_is_accepted(self):
        output = self.dir / "empty"
        output.mkdir()
        env = self.base_env()
        env["PASS7E4_OUTPUT_DIR"] = str(output)

        result = self.run_runner(env)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertTrue((output / "summary.json").is_file())

    def test_existing_evidence_is_preserved(self):
        output = self.dir / "existing-evidence"
        output.mkdir()
        original = {
            "runtime_results.csv": b"sentinel-existing-results\n",
            "summary.txt": b"sentinel-existing-summary\n",
            "4.0.10_pass7c3_p0_security_runtime_smoke.log": b"old log\n",
            ".hidden-evidence": b"keep hidden\n",
        }
        for name, content in original.items():
            (output / name).write_bytes(content)
        before = {
            path.relative_to(output).as_posix(): path.read_bytes()
            for path in output.rglob("*")
            if path.is_file()
        }

        env = self.base_env()
        env["PASS7E4_OUTPUT_DIR"] = str(output)
        result = self.run_runner(env)
        self.assertEqual(result.returncode, 73, result.stdout + result.stderr)
        self.assertIn("refusing to overwrite existing evidence", result.stderr)

        after = {
            path.relative_to(output).as_posix(): path.read_bytes()
            for path in output.rglob("*")
            if path.is_file()
        }
        self.assertEqual(after, before)
        self.assertEqual(
            sorted(path.name for path in output.iterdir()), sorted(original)
        )

    def test_symlink_output_directory_is_rejected(self):
        target = self.dir / "symlink-target"
        target.mkdir()
        link = self.dir / "symlink-output"
        link.symlink_to(target, target_is_directory=True)
        env = self.base_env()
        env["PASS7E4_OUTPUT_DIR"] = str(link)

        result = self.run_runner(env)
        self.assertEqual(result.returncode, 73, result.stdout + result.stderr)
        self.assertIn("must not be a symlink", result.stderr)
        self.assertEqual(list(target.iterdir()), [])

    def test_symlink_with_trailing_slash_is_rejected(self):
        target = self.dir / "symlink-slash-target"
        target.mkdir()
        link = self.dir / "symlink-slash-output"
        link.symlink_to(target, target_is_directory=True)
        env = self.base_env()
        env["PASS7E4_OUTPUT_DIR"] = f"{link}/"

        result = self.run_runner(env)
        self.assertEqual(result.returncode, 73, result.stdout + result.stderr)
        self.assertIn("must not be a symlink", result.stderr)
        self.assertEqual(list(target.iterdir()), [])

    def test_whitespace_output_dir_exits_64(self):
        env = self.base_env()
        env["PASS7E4_OUTPUT_DIR"] = "   "
        result = self.run_runner(env)
        self.assertEqual(result.returncode, 64, result.stdout + result.stderr)
        self.assertIn("PASS7E4_OUTPUT_DIR", result.stderr)
        self.assertFalse((self.bundle / "pass7e4_results").exists())

    def test_non_directory_output_target_is_rejected(self):
        existing_file = self.dir / "not-a-dir"
        existing_file.write_bytes(b"keep file\n")
        env = self.base_env()
        env["PASS7E4_OUTPUT_DIR"] = str(existing_file)

        result = self.run_runner(env)
        self.assertEqual(result.returncode, 73, result.stdout + result.stderr)
        self.assertIn("not a directory", result.stderr)
        self.assertEqual(existing_file.read_bytes(), b"keep file\n")


if __name__ == "__main__":
    unittest.main()
