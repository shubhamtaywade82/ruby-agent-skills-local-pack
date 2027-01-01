import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import verify_repo


def registry_ids(count=47):
    return [f"RUBY-CORE-{index:03d}" for index in range(1, count + 1)]


def write_canonical_fixture(
    root, registry=None, manifest_ids=None, coverage_ids=None
):
    registry = registry if registry is not None else registry_ids()
    manifest_ids = manifest_ids if manifest_ids is not None else registry
    coverage_ids = coverage_ids if coverage_ids is not None else registry

    inventory = root / verify_repo.INVENTORY
    inventory.parent.mkdir(parents=True, exist_ok=True)
    rows = "\n".join(
        f"| {identifier} | Topic {identifier} | Scope |" for identifier in registry
    )
    inventory.write_text(
        "# Inventory\n\n"
        "## 32.2 Canonical rule registry\n\n"
        "| ID | Topic | Scope |\n"
        "|---|---|---|\n"
        f"{rows}\n\n"
        "## 32.3 Crosswalk\n\n"
        "| RUBY-CORE-999 | ignored |\n",
        encoding="utf-8",
    )

    manifest = root / verify_repo.SKILL_MANIFEST
    manifest.parent.mkdir(parents=True, exist_ok=True)
    groups = [
        manifest_ids[index : index + 2] for index in range(0, len(manifest_ids), 2)
    ] or [[]]
    lines = ["skill,canonical_ids,status"]
    for index, group in enumerate(groups, 1):
        lines.append(
            f'skill-{index:02d},"{";".join(group)}",DRAFT_NOT_TECHNICALLY_CERTIFIED'
        )
    manifest.write_text("\n".join(lines) + "\n", encoding="utf-8")

    coverage = root / verify_repo.RULE_COVERAGE
    coverage.parent.mkdir(parents=True, exist_ok=True)
    lines = ["canonical_id,canonical_topic"] + [
        f"{identifier},Topic {identifier}" for identifier in coverage_ids
    ]
    coverage.write_text("\n".join(lines) + "\n", encoding="utf-8")


class CanonicalIdTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)

    def tearDown(self):
        self.tmp.cleanup()

    def test_actual_repository_matches_registry(self):
        message = verify_repo.check_canonical_ids(ROOT)
        self.assertIn("47 canonical IDs", message)

    def test_matching_fixture_passes(self):
        write_canonical_fixture(self.root)
        message = verify_repo.check_canonical_ids(self.root)
        self.assertIn("47 canonical IDs", message)

    def test_registry_must_have_47_unique_ids(self):
        write_canonical_fixture(self.root, registry=registry_ids(46))
        with self.assertRaisesRegex(verify_repo.VerificationError, "expected 47"):
            verify_repo.check_canonical_ids(self.root)

    def test_manifest_missing_or_extra_ids_fail(self):
        ids = registry_ids()
        write_canonical_fixture(self.root, manifest_ids=ids[:-1])
        with self.assertRaisesRegex(verify_repo.VerificationError, "do not match"):
            verify_repo.check_canonical_ids(self.root)

    def test_manifest_duplicate_owner_fails(self):
        ids = registry_ids()
        write_canonical_fixture(
            self.root, manifest_ids=ids[:-1] + [ids[0]]
        )
        with self.assertRaisesRegex(verify_repo.VerificationError, "duplicate"):
            verify_repo.check_canonical_ids(self.root)

    def test_rule_coverage_mismatch_fails(self):
        write_canonical_fixture(self.root, coverage_ids=registry_ids()[:-1])
        with self.assertRaisesRegex(verify_repo.VerificationError, "coverage"):
            verify_repo.check_canonical_ids(self.root)


class MarkdownLinkTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name) / "repo"
        self.root.mkdir()

    def tearDown(self):
        self.tmp.cleanup()

    def test_actual_repository_links_resolve(self):
        message = verify_repo.check_markdown_links(ROOT)
        self.assertIn("relative Markdown link targets verified", message)

    def test_valid_relative_links_and_ignored_contexts(self):
        docs = self.root / "docs"
        docs.mkdir()
        (docs / "guide.md").write_text("# Guide\n", encoding="utf-8")
        (docs / "page.md").write_text(
            "# Page\n"
            "[Guide](guide.md)\n"
            "[Guide section](guide.md#part)\n"
            "[External](https://example.com/path)\n"
            "[Anchor](#page)\n"
            "`[Inline](missing-inline.md)`\n"
            "```markdown\n"
            "[Fenced](missing-fenced.md)\n"
            "```\n",
            encoding="utf-8",
        )
        message = verify_repo.check_markdown_links(self.root)
        self.assertIn("2 relative Markdown link targets", message)

    def test_broken_link_reports_file_line_and_target(self):
        page = self.root / "page.md"
        page.write_text("# Page\n\n[Missing](missing.md)\n", encoding="utf-8")
        with self.assertRaises(verify_repo.VerificationError) as context:
            verify_repo.check_markdown_links(self.root)
        message = str(context.exception)
        self.assertIn("page.md:3", message)
        self.assertIn("missing.md", message)

    def test_link_escaping_repository_root_is_rejected(self):
        outside = self.root.parent / "outside.md"
        outside.write_text("# Outside\n", encoding="utf-8")
        docs = self.root / "docs"
        docs.mkdir()
        (docs / "page.md").write_text(
            "[Outside](../../outside.md)\n", encoding="utf-8"
        )
        with self.assertRaisesRegex(
            verify_repo.VerificationError, "escapes repository root"
        ):
            verify_repo.check_markdown_links(self.root)


class LicenseTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)

    def tearDown(self):
        self.tmp.cleanup()

    def test_actual_repository_license_exists(self):
        message = verify_repo.check_license(ROOT)
        self.assertIn("MIT", message)

    def test_missing_license_fails(self):
        with self.assertRaisesRegex(verify_repo.VerificationError, "missing"):
            verify_repo.check_license(self.root)

    def test_non_mit_license_fails(self):
        (self.root / "LICENSE").write_text(
            "Copyright 2027 Example\nAll rights reserved.\n", encoding="utf-8"
        )
        with self.assertRaisesRegex(verify_repo.VerificationError, "MIT"):
            verify_repo.check_license(self.root)


class RunnerSafetyTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name) / "repo"
        self.root.mkdir()

    def tearDown(self):
        self.tmp.cleanup()

    def write_runner(self, script):
        runner = self.root / verify_repo.RUNNER
        runner.parent.mkdir(parents=True, exist_ok=True)
        runner.write_text(script, encoding="utf-8")

    def test_actual_repository_runner_is_safe(self):
        message = verify_repo.check_runner_output_safety(ROOT)
        self.assertIn("exits 64/73", message)

    def test_safe_fixture_runner_passes(self):
        self.write_runner(
            "#!/usr/bin/env bash\n"
            "set -uo pipefail\n"
            'if [[ -z "${PASS7E4_OUTPUT_DIR:-}" ]]; then\n'
            "  printf 'ERROR: PASS7E4_OUTPUT_DIR required\\n' >&2\n"
            "  exit 64\n"
            "fi\n"
            'if [[ -e "$PASS7E4_OUTPUT_DIR" ]] && '
            '[[ -n "$(find "$PASS7E4_OUTPUT_DIR" -mindepth 1 -maxdepth 1 '
            '-print -quit)" ]]; then\n'
            "  printf 'ERROR: refusing to overwrite existing evidence\\n' >&2\n"
            "  exit 73\n"
            "fi\n"
            "exit 0\n"
        )
        message = verify_repo.check_runner_output_safety(self.root)
        self.assertIn("preserves existing evidence", message)

    def test_implicit_default_output_directory_is_rejected(self):
        self.write_runner(
            "#!/usr/bin/env bash\n"
            'HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"\n'
            'OUT="${PASS7E4_OUTPUT_DIR:-$HERE/runtime_results}"\n'
            'mkdir -p "$OUT"\n'
            "exit 0\n"
        )
        with self.assertRaisesRegex(
            verify_repo.VerificationError, "implicit default"
        ):
            verify_repo.check_runner_output_safety(self.root)

    def test_runner_not_exiting_64_without_config_is_rejected(self):
        self.write_runner("#!/usr/bin/env bash\nexit 0\n")
        with self.assertRaisesRegex(verify_repo.VerificationError, "exit 64"):
            verify_repo.check_runner_output_safety(self.root)

    def test_runner_overwriting_existing_evidence_is_rejected(self):
        self.write_runner(
            "#!/usr/bin/env bash\n"
            'if [[ -z "${PASS7E4_OUTPUT_DIR:-}" ]]; then\n'
            "  printf 'PASS7E4_OUTPUT_DIR required\\n' >&2\n"
            "  exit 64\n"
            "fi\n"
            'mkdir -p -- "$PASS7E4_OUTPUT_DIR"\n'
            'printf "clobbered\\n" > "$PASS7E4_OUTPUT_DIR/runtime_results.csv"\n'
            "exit 0\n"
        )
        with self.assertRaisesRegex(verify_repo.VerificationError, "exit 73"):
            verify_repo.check_runner_output_safety(self.root)


class TrackedKitReportTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name) / "repo"
        self.root.mkdir()

    def tearDown(self):
        self.tmp.cleanup()

    def init_git(self):
        subprocess.run(["git", "init", "-q", str(self.root)], check=True)
        subprocess.run(
            ["git", "-C", str(self.root), "config", "user.email", "test@example.com"],
            check=True,
        )
        subprocess.run(
            ["git", "-C", str(self.root), "config", "user.name", "Test User"],
            check=True,
        )

    def test_actual_repository_has_no_tracked_kit_reports(self):
        message = verify_repo.check_tracked_kit_reports(ROOT)
        self.assertIn("no tracked files", message)

    def test_untracked_local_state_passes_and_is_preserved(self):
        self.init_git()
        local = self.root / ".ai-kit" / "reports" / "local.jsonl"
        local.parent.mkdir(parents=True)
        local.write_text('{"local":"evidence"}\n', encoding="utf-8")
        other = self.root / ".ai-kit" / "state.txt"
        other.write_text("unrelated local state\n", encoding="utf-8")

        message = verify_repo.check_tracked_kit_reports(self.root)
        self.assertIn("no tracked files", message)
        self.assertEqual(local.read_text(encoding="utf-8"), '{"local":"evidence"}\n')
        self.assertEqual(other.read_text(encoding="utf-8"), "unrelated local state\n")

    def test_tracked_kit_report_file_fails_without_deleting_local_file(self):
        self.init_git()
        local = self.root / ".ai-kit" / "reports" / "host-denials.jsonl"
        local.parent.mkdir(parents=True)
        local.write_text('{"tracked":true}\n', encoding="utf-8")
        subprocess.run(
            ["git", "-C", str(self.root), "add", "-f", local.relative_to(self.root)],
            check=True,
        )

        with self.assertRaises(verify_repo.VerificationError) as context:
            verify_repo.check_tracked_kit_reports(self.root)
        self.assertIn(".ai-kit/reports/host-denials.jsonl", str(context.exception))
        self.assertTrue(local.is_file())
        self.assertEqual(local.read_text(encoding="utf-8"), '{"tracked":true}\n')

    def test_non_git_directory_fails(self):
        with self.assertRaisesRegex(verify_repo.VerificationError, "not a git"):
            verify_repo.check_tracked_kit_reports(self.root)


class VerifyCliTests(unittest.TestCase):
    def test_license_subcommand_passes_on_repository(self):
        result = subprocess.run(
            [sys.executable, str(ROOT / "scripts" / "verify_repo.py"), "license"],
            cwd=ROOT,
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn("LICENSE present", result.stdout)


if __name__ == "__main__":
    unittest.main()
