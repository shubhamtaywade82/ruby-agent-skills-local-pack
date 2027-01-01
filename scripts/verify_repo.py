#!/usr/bin/env python3
"""Repository invariant checks invoked by scripts/verify.sh."""
from __future__ import annotations

import argparse
import csv
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path
from urllib.parse import unquote

REPO_ROOT = Path(__file__).resolve().parents[1]
INVENTORY = Path("docs/inventory/Ruby_Engineering_Knowledge_Inventory_Pass5R_Pass9D.md")
SKILL_MANIFEST = Path("skills/ruby-agent-skills-pass8b/SKILL_MANIFEST.csv")
RULE_COVERAGE = Path("evaluation/pass7e4/bundle/pass7e2_rule_test_coverage.csv")
RUNNER = Path("evaluation/pass7e4/bundle/run_pass7e4_matrix.sh")
TRACKED_REPORTS_PREFIX = ".ai-kit/reports"
EXPECTED_CANONICAL_IDS = 47
MARKDOWN_SKIP_PARTS = {
    ".git",
    ".ruby-lsp",
    ".ai-kit",
    ".remember",
    "pass9d-results",
    "__pycache__",
    ".pytest_cache",
}


class VerificationError(RuntimeError):
    """Raised when a repository invariant is violated."""


def check_canonical_ids(root: Path) -> str:
    inventory_text = (root / INVENTORY).read_text(encoding="utf-8")
    heading = "## 32.2 Canonical rule registry"
    start = inventory_text.find(heading)
    if start == -1:
        raise VerificationError(f"missing registry heading in {INVENTORY}")
    end = inventory_text.find("\n## ", start + len(heading))
    section = inventory_text[start:] if end == -1 else inventory_text[start:end]
    registry_ids = re.findall(r"^\|\s*(RUBY-[A-Z]+-\d{3})\s*\|", section, re.M)
    if len(registry_ids) != EXPECTED_CANONICAL_IDS:
        raise VerificationError(
            f"expected {EXPECTED_CANONICAL_IDS} canonical IDs in {INVENTORY} "
            f"section 32.2, found {len(registry_ids)}"
        )
    if len(set(registry_ids)) != len(registry_ids):
        raise VerificationError("duplicate canonical IDs in inventory registry")
    registry = set(registry_ids)

    with (root / SKILL_MANIFEST).open(newline="", encoding="utf-8-sig") as handle:
        skill_rows = list(csv.DictReader(handle))
    manifest_ids: list[str] = []
    for row in skill_rows:
        values = [value.strip() for value in row.get("canonical_ids", "").split(";")]
        if not values or any(not value for value in values):
            raise VerificationError(
                f"empty canonical ID entry for skill {row.get('skill', '<unknown>')}"
            )
        manifest_ids.extend(values)
    duplicates = sorted(
        {value for value in manifest_ids if manifest_ids.count(value) > 1}
    )
    if duplicates:
        raise VerificationError(
            f"skill manifest has duplicate canonical IDs: {', '.join(duplicates[:10])}"
        )
    if len(manifest_ids) != EXPECTED_CANONICAL_IDS or set(manifest_ids) != registry:
        missing = sorted(registry - set(manifest_ids))
        extra = sorted(set(manifest_ids) - registry)
        raise VerificationError(
            "skill manifest canonical IDs do not match the inventory registry: "
            f"count={len(manifest_ids)} missing={missing[:10]} extra={extra[:10]}"
        )

    with (root / RULE_COVERAGE).open(newline="", encoding="utf-8-sig") as handle:
        coverage_rows = list(csv.DictReader(handle))
    coverage_ids = [row.get("canonical_id", "").strip() for row in coverage_rows]
    if (
        len(coverage_ids) != EXPECTED_CANONICAL_IDS
        or len(set(coverage_ids)) != len(coverage_ids)
        or set(coverage_ids) != registry
    ):
        raise VerificationError(
            "rule test coverage canonical IDs do not match the inventory registry: "
            f"count={len(coverage_ids)}"
        )

    return (
        f"{EXPECTED_CANONICAL_IDS} canonical IDs match inventory registry, "
        f"skill manifest ({len(skill_rows)} skills), and rule coverage"
    )


def _iter_markdown_files(root: Path):
    for path in sorted(root.rglob("*.md")):
        if not path.is_file():
            continue
        rel_parts = path.relative_to(root).parts
        if any(part in MARKDOWN_SKIP_PARTS for part in rel_parts):
            continue
        yield path


def check_markdown_links(root: Path) -> str:
    root_resolved = root.resolve()
    fence_re = re.compile(r"^\s*(```+|~~~+)")
    link_re = re.compile(
        r"!?\[[^\]]*\]\(\s*<?([^)>\s]+)>?"
        r"(?:\s+(?:\"[^\"]*\"|'[^']*'))?\s*\)"
    )
    errors: list[str] = []
    file_count = 0
    checked = 0
    for path in _iter_markdown_files(root):
        file_count += 1
        rel = path.relative_to(root).as_posix()
        in_fence = False
        text = path.read_text(encoding="utf-8", errors="replace")
        for lineno, line in enumerate(text.splitlines(), 1):
            if fence_re.match(line):
                in_fence = not in_fence
                continue
            if in_fence:
                continue
            line_without_code = re.sub(r"`[^`]*`", "", line)
            for match in link_re.finditer(line_without_code):
                target = match.group(1).strip()
                if target.startswith(
                    ("http://", "https://", "mailto:", "tel:", "ftp://", "data:", "#")
                ):
                    continue
                if target.startswith("/") or target.startswith("//"):
                    continue
                target_path = unquote(target.split("#", 1)[0].split("?", 1)[0])
                if not target_path:
                    continue
                checked += 1
                candidate = (path.parent / target_path).resolve()
                try:
                    candidate.relative_to(root_resolved)
                except ValueError:
                    errors.append(
                        f"{rel}:{lineno}: target escapes repository root: {target}"
                    )
                    continue
                if not candidate.exists():
                    errors.append(f"{rel}:{lineno}: missing target: {target}")

    if errors:
        shown = "\n  ".join(errors[:20])
        remainder = len(errors) - 20
        suffix = f"\n  ... and {remainder} more" if remainder > 0 else ""
        raise VerificationError(
            f"{len(errors)} broken relative Markdown link target(s):\n  {shown}{suffix}"
        )
    return (
        f"{checked} relative Markdown link targets verified across {file_count} files"
    )


def check_license(root: Path) -> str:
    path = root / "LICENSE"
    if not path.is_file() or path.is_symlink():
        raise VerificationError("LICENSE file is missing")
    text = path.read_text(encoding="utf-8", errors="replace")
    if "MIT License" not in text or "Permission is hereby granted, free of charge" not in text:
        raise VerificationError("LICENSE does not contain the expected MIT license text")
    return "LICENSE present with MIT license text"


def _run_runner(runner: Path, root: Path, env: dict[str, str]):
    return subprocess.run(
        ["bash", str(runner)],
        cwd=root,
        env=env,
        capture_output=True,
        text=True,
        timeout=10,
        check=False,
    )


def check_runner_output_safety(root: Path) -> str:
    runner = root / RUNNER
    if not runner.is_file():
        raise VerificationError(f"missing runner: {RUNNER}")
    source = runner.read_text(encoding="utf-8")
    if re.search(
        r"^\s*OUT\s*=.*PASS7E4_OUTPUT_DIR:-|PASS7E4_OUTPUT_DIR:-[^}\n]*pass7e4_results",
        source,
        re.M,
    ):
        raise VerificationError(
            "runner still selects an implicit default output directory"
        )

    default_out = runner.parent / "pass7e4_results"
    default_existed = default_out.exists()
    with tempfile.TemporaryDirectory() as tmp:
        base_env = os.environ.copy()
        base_env.pop("PASS7E4_OUTPUT_DIR", None)
        base_env["RUBY_4010_BIN"] = str(Path(tmp) / "missing-ruby-4.0.10")
        base_env["RUBY_410_BIN"] = str(Path(tmp) / "missing-ruby-4.1.0")

        missing_result = _run_runner(runner, root, base_env)
        if missing_result.returncode != 64:
            raise VerificationError(
                "runner without PASS7E4_OUTPUT_DIR must exit 64, "
                f"got {missing_result.returncode}"
            )
        if "PASS7E4_OUTPUT_DIR" not in missing_result.stderr:
            raise VerificationError(
                "runner missing-configuration error does not name PASS7E4_OUTPUT_DIR"
            )
        if not default_existed and default_out.exists():
            raise VerificationError(
                "runner without PASS7E4_OUTPUT_DIR created a default output directory"
            )

        evidence = Path(tmp) / "existing-evidence"
        evidence.mkdir()
        sentinel = evidence / "runtime_results.csv"
        sentinel.write_text("sentinel-existing-evidence\n", encoding="utf-8")
        before = {
            path.relative_to(evidence).as_posix(): path.read_bytes()
            for path in evidence.rglob("*")
            if path.is_file()
        }
        env = base_env.copy()
        env["PASS7E4_OUTPUT_DIR"] = str(evidence)
        existing_result = _run_runner(runner, root, env)
        if existing_result.returncode != 73:
            raise VerificationError(
                "runner with non-empty PASS7E4_OUTPUT_DIR must exit 73, "
                f"got {existing_result.returncode}"
            )
        after = {
            path.relative_to(evidence).as_posix(): path.read_bytes()
            for path in evidence.rglob("*")
            if path.is_file()
        }
        if after != before:
            raise VerificationError(
                "runner modified existing evidence in a non-empty output directory"
            )

    return "runner requires a fresh/empty output dir, exits 64/73, and preserves existing evidence"


def check_tracked_kit_reports(root: Path) -> str:
    top = subprocess.run(
        ["git", "-C", str(root), "rev-parse", "--is-inside-work-tree"],
        capture_output=True,
        text=True,
        check=False,
    )
    if top.returncode != 0 or top.stdout.strip() != "true":
        raise VerificationError(
            "cannot verify tracked report files: not a git working tree"
        )
    result = subprocess.run(
        ["git", "-C", str(root), "ls-files", "-z", "--", TRACKED_REPORTS_PREFIX],
        capture_output=True,
        text=True,
        check=False,
    )
    if result.returncode != 0:
        raise VerificationError(
            f"git ls-files failed: {result.stderr.strip() or result.returncode}"
        )
    tracked = [entry for entry in result.stdout.split("\0") if entry]
    if tracked:
        raise VerificationError(
            f"tracked files under {TRACKED_REPORTS_PREFIX}/ are forbidden: "
            f"{', '.join(tracked[:10])}"
        )
    return f"no tracked files under {TRACKED_REPORTS_PREFIX}/"


CHECKS = {
    "canonical-ids": check_canonical_ids,
    "markdown-links": check_markdown_links,
    "license": check_license,
    "runner-safety": check_runner_output_safety,
    "tracked-kit-reports": check_tracked_kit_reports,
}


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("check", nargs="?", choices=sorted(CHECKS))
    parser.add_argument("--root", type=Path, default=REPO_ROOT)
    args = parser.parse_args(argv)
    selected = (
        sorted(CHECKS.items()) if args.check is None else [(args.check, CHECKS[args.check])]
    )
    try:
        for _name, check in selected:
            print(check(args.root.resolve()))
    except VerificationError as exc:
        print(f"FAIL: {exc}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
