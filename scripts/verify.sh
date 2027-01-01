#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "==> Root SHA256SUMS"
sha256sum -c SHA256SUMS >/dev/null

echo "==> Pass 7E4 report SHA256SUMS"
(
  cd evaluation/history/pass7e4/report
  sha256sum -c SHA256SUMS >/dev/null
)

echo "==> Pass 7E4 bundle manifest"
python3 - <<'PY'
import csv
import hashlib
from pathlib import Path

bundle = Path("evaluation/ruby-runtime-compatibility")
with (bundle / "package_manifest.csv").open(
    newline="", encoding="utf-8-sig"
) as handle:
    rows = list(csv.DictReader(handle))
if not rows:
    raise SystemExit("bundle manifest is empty")
for row in rows:
    path = bundle / row["path"]
    if not path.is_file():
        raise SystemExit(f"missing bundle file: {path}")
    if str(path.stat().st_size) != row["bytes"].strip():
        raise SystemExit(f"bundle size mismatch: {path}")
    digest = hashlib.sha256(path.read_bytes()).hexdigest()
    if digest != row["sha256"].strip().lower():
        raise SystemExit(f"bundle hash mismatch: {path}")
print(f"{len(rows)} bundle entries verified")
PY

echo "==> Canonical Ruby ID registry"
python3 scripts/verify_repo.py canonical-ids

echo "==> LICENSE presence"
python3 scripts/verify_repo.py license

echo "==> Relative Markdown link targets"
python3 scripts/verify_repo.py markdown-links

echo "==> Pass 7E4 runner output-directory safety"
python3 scripts/verify_repo.py runner-safety

echo "==> No tracked local report state"
python3 scripts/verify_repo.py tracked-kit-reports

echo "==> Pass 9 validator tests"
PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s evaluation/agent-skills/execution/tests

echo "==> Pass 7E4 runner tests"
PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s evaluation/ruby-runtime-compatibility/tests

echo "==> Verification helper tests"
PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s scripts/tests

echo "==> Skills and guide parity"
python3 - <<'PY'
import csv
from pathlib import Path

package = Path("skills/ruby")
with (package / "skill_manifest.csv").open(
    newline="", encoding="utf-8"
) as handle:
    manifest = list(csv.DictReader(handle))
manifest_names = sorted(row["skill"] for row in manifest)
skill_dirs = sorted(
    path.name for path in package.iterdir() if path.is_dir()
)
if manifest_names != skill_dirs or len(skill_dirs) != 28:
    raise SystemExit("skill manifest does not match skill directories")
for name in skill_dirs:
    text = (package / name / "SKILL.md").read_text(encoding="utf-8")
    if not text.startswith("---\n"):
        raise SystemExit(f"missing frontmatter: {name}")
    end = text.find("\n---\n", 4)
    frontmatter = text[4:end] if end != -1 else ""
    if "name:" not in frontmatter or "description:" not in frontmatter:
        raise SystemExit(f"incomplete frontmatter: {name}")
    if "Use when when" in frontmatter:
        raise SystemExit(f"duplicate wording in frontmatter: {name}")

guides = sorted(Path("docs/guides").glob("ruby-rails-*.md"))
if len(guides) != 5:
    raise SystemExit(f"expected 5 guides, found {len(guides)}")
for guide in guides:
    copy = Path("samples/agent-kit/docs/guides") / guide.name
    if not copy.is_file() or copy.read_bytes() != guide.read_bytes():
        raise SystemExit(f"guide copy out of sync: {guide.name}")
print(f"{len(skill_dirs)} skills and {len(guides)} guide pairs verified")
PY

echo "==> Shell syntax"
bash -n \
  evaluation/ruby-runtime-compatibility/run_runtime_matrix.sh \
  samples/agent-kit/install.sh \
  scripts/verify.sh

echo "All checks passed."
