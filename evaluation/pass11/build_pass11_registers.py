#!/usr/bin/env python3
"""Build the new Pass 11 G1/G2 registers from the canonical inventory.

These are new Pass 11 artifacts. They are not recovered copies of the
historical Pass 7D8/7D9 CSV exports referenced in the inventory.
"""
from __future__ import annotations

import csv
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
INVENTORY = ROOT / "docs" / "inventory" / "Ruby_Engineering_Knowledge_Inventory_Pass5R_Pass9D.md"
OUT_DIR = Path(__file__).resolve().parent

DOCS_4_0 = "https://docs.ruby-lang.org/en/4.0/"

PASS11_G1_REGISTER_PROVENANCE = (
    "PASS11_NEW_REGISTER_FROM_INVENTORY_SECTIONS_161_2_162_NOT_HISTORICAL_PASS7D8_CSV_OR_PASS7D9_CSV"
)
PASS11_LIMITATION_REGISTER_PROVENANCE = (
    "PASS11_NEW_REGISTER_RECONSTRUCTED_FROM_SECTION_162_NOT_HISTORICAL_PASS7D9_CSV"
)
PASS11_INLINE_REGISTER_PROVENANCE = (
    "PASS11_NEW_REGISTER_FROM_INVENTORY_SECTIONS_156_6_161_3_NOT_HISTORICAL_EVIDENCE"
)
PASS11_SOURCE_IDENTITY_REGISTER_PROVENANCE = (
    "PASS11_NEW_REGISTER_FROM_PASS11_LIVE_RETRIEVAL_AND_INVENTORY_NARRATIVE_NOT_HISTORICAL_RECOVERED_ARTIFACT"
)
PASS11_RULE_REGISTER_PROVENANCE = (
    "PASS11_NEW_REGISTER_FROM_INVENTORY_SECTIONS_32_2_148_153_163_164_NOT_HISTORICAL_PASS7D8_CSV_OR_PASS7D9_CSV"
)
PASS11_LIMITATION_REFS_BASIS = (
    "PASS11_NEW_ANNOTATION_FROM_RECORDED_RULE_LIMITS_AND_163_4_NOT_HISTORICAL_PASS7D9_COLUMN"
)

# Targets verified HTTP 200 on 2027-01-01 (see validate_pass11.py --check-urls).
DOC_TARGETS = {
    "RUBY-CORE-001": [DOCS_4_0 + "syntax_rdoc.html", DOCS_4_0 + "language/globals_md.html"],
    "RUBY-CORE-002": [DOCS_4_0 + "Object.html", DOCS_4_0 + "syntax/calling_methods_rdoc.html"],
    "RUBY-CORE-003": [DOCS_4_0 + "syntax/methods_rdoc.html", DOCS_4_0 + "syntax/calling_methods_rdoc.html"],
    "RUBY-CORE-004": [DOCS_4_0 + "syntax/control_expressions_rdoc.html", DOCS_4_0 + "syntax/operators_rdoc.html"],
    "RUBY-CORE-005": [DOCS_4_0 + "syntax/keywords_rdoc.html", DOCS_4_0 + "syntax/assignment_rdoc.html"],
    "RUBY-CORE-006": [DOCS_4_0 + "syntax/assignment_rdoc.html", DOCS_4_0 + "syntax/methods_rdoc.html"],
    "RUBY-CORE-007": [DOCS_4_0 + "syntax/methods_rdoc.html", DOCS_4_0 + "syntax/modules_and_classes_rdoc.html"],
    "RUBY-CORE-008": [DOCS_4_0 + "Module.html", DOCS_4_0 + "security/security_rdoc.html"],
    "RUBY-CORE-009": [DOCS_4_0 + "syntax/control_expressions_rdoc.html", DOCS_4_0 + "syntax/pattern_matching_rdoc.html"],
    "RUBY-CORE-010": [DOCS_4_0 + "syntax/control_expressions_rdoc.html"],
    "RUBY-CORE-011": [DOCS_4_0 + "syntax/exceptions_rdoc.html", DOCS_4_0 + "Exception.html"],
    "RUBY-CORE-012": [DOCS_4_0 + "syntax/exceptions_rdoc.html", DOCS_4_0 + "Tempfile.html"],
    "RUBY-OBJ-001": [DOCS_4_0 + "Object.html", DOCS_4_0 + "Class.html"],
    "RUBY-OBJ-002": [DOCS_4_0 + "Module.html", DOCS_4_0 + "Object.html"],
    "RUBY-OBJ-003": [DOCS_4_0 + "Class.html", DOCS_4_0 + "syntax/modules_and_classes_rdoc.html"],
    "RUBY-OBJ-004": [DOCS_4_0 + "Module.html", DOCS_4_0 + "syntax/modules_and_classes_rdoc.html"],
    "RUBY-OBJ-005": [DOCS_4_0 + "syntax/modules_and_classes_rdoc.html", DOCS_4_0 + "Module.html"],
    "RUBY-OBJ-006": [DOCS_4_0 + "Object.html", DOCS_4_0 + "syntax/modules_and_classes_rdoc.html"],
    "RUBY-OBJ-007": [DOCS_4_0 + "BasicObject.html", DOCS_4_0 + "Object.html", DOCS_4_0 + "Comparable.html"],
    "RUBY-OBJ-008": [DOCS_4_0 + "Object.html", DOCS_4_0 + "BasicObject.html"],
    "RUBY-CALL-001": [DOCS_4_0 + "syntax/methods_rdoc.html", DOCS_4_0 + "Proc.html"],
    "RUBY-CALL-002": [DOCS_4_0 + "Proc.html", DOCS_4_0 + "Kernel.html"],
    "RUBY-CALL-003": [DOCS_4_0 + "Method.html", DOCS_4_0 + "UnboundMethod.html"],
    "RUBY-CALL-004": [DOCS_4_0 + "Enumerable.html"],
    "RUBY-CALL-005": [DOCS_4_0 + "Enumerator.html", DOCS_4_0 + "Enumerator/Lazy.html"],
    "RUBY-DATA-001": [DOCS_4_0 + "syntax/literals_rdoc.html", DOCS_4_0 + "Numeric.html", DOCS_4_0 + "Symbol.html"],
    "RUBY-DATA-002": [DOCS_4_0 + "Kernel.html", DOCS_4_0 + "String.html"],
    "RUBY-DATA-003": [DOCS_4_0 + "String.html", DOCS_4_0 + "syntax/literals_rdoc.html"],
    "RUBY-DATA-004": [DOCS_4_0 + "Encoding.html", DOCS_4_0 + "language/encodings_rdoc.html", DOCS_4_0 + "String.html"],
    "RUBY-DATA-005": [DOCS_4_0 + "Time.html", DOCS_4_0 + "Date.html", DOCS_4_0 + "language/calendars_rdoc.html"],
    "RUBY-DATA-006": [DOCS_4_0 + "Array.html", DOCS_4_0 + "Hash.html", DOCS_4_0 + "Range.html", DOCS_4_0 + "Set.html"],
    "RUBY-DATA-007": [DOCS_4_0 + "Regexp.html", DOCS_4_0 + "MatchData.html", DOCS_4_0 + "language/regexp/methods_rdoc.html"],
    "RUBY-DATA-008": [DOCS_4_0 + "String.html", DOCS_4_0 + "StringScanner.html"],
    "RUBY-IO-001": [DOCS_4_0 + "Kernel.html", DOCS_4_0 + "language/globals_md.html"],
    "RUBY-IO-002": [DOCS_4_0 + "IO.html", DOCS_4_0 + "File.html"],
    "RUBY-IO-003": [DOCS_4_0 + "File.html", DOCS_4_0 + "Dir.html", DOCS_4_0 + "Pathname.html", DOCS_4_0 + "Tempfile.html"],
    "RUBY-IO-004": [DOCS_4_0 + "Open3.html", DOCS_4_0 + "Process.html", DOCS_4_0 + "security/command_injection_rdoc.html"],
    "RUBY-RUNTIME-001": [DOCS_4_0 + "Object.html", DOCS_4_0 + "BasicObject.html"],
    "RUBY-RUNTIME-002": [DOCS_4_0 + "Module.html", DOCS_4_0 + "Class.html"],
    "RUBY-RUNTIME-003": [DOCS_4_0 + "Module.html", DOCS_4_0 + "Object.html", DOCS_4_0 + "Kernel.html"],
    "RUBY-RUNTIME-004": [DOCS_4_0 + "Kernel.html", DOCS_4_0 + "Binding.html", DOCS_4_0 + "Module.html", DOCS_4_0 + "BasicObject.html"],
    "RUBY-RUNTIME-005": [DOCS_4_0 + "Thread/Backtrace/Location.html", DOCS_4_0 + "Kernel.html", DOCS_4_0 + "Exception.html"],
    "RUBY-RUNTIME-006": [DOCS_4_0 + "Thread.html", DOCS_4_0 + "Thread/Mutex.html", DOCS_4_0 + "Thread/Queue.html", DOCS_4_0 + "Fiber.html", DOCS_4_0 + "Ractor.html"],
    "RUBY-QUALITY-001": [DOCS_4_0 + "Coverage.html", "https://docs.seattlerb.org/minitest/", "https://rspec.info/documentation/"],
    "RUBY-QUALITY-002": [DOCS_4_0 + "GC.html", DOCS_4_0 + "Coverage.html", DOCS_4_0 + "ObjectSpace.html", "https://github.com/ruby/benchmark"],
    "RUBY-QUALITY-003": [DOCS_4_0 + "syntax/comments_rdoc.html", "https://rubystyle.guide/", "https://ruby.github.io/rdoc/"],
    "RUBY-QUALITY-004": [
        DOCS_4_0 + "Gem.html",
        DOCS_4_0 + "Bundler.html",
        "https://docs.rubocop.org/rubocop/latest/plugins.html",
        "https://docs.rubocop.org/rubocop/latest/configuration.html",
        "https://docs.rubocop.org/rubocop/latest/plugin_migration_guide.html",
        "https://ruby.github.io/rdoc/index.html",
        "https://ruby.github.io/irb/",
        "https://ruby.github.io/rake/",
        "https://guides.rubygems.org/",
        "https://bundler.io/docs.html",
    ],
}

DOC_SCOPE_NOTES = {
    "RUBY-QUALITY-001": "Ruby 4.0 Coverage reference is framework-neutral context; Minitest/RSpec links are handoff references only, not framework-specific sources for this Ruby-wide rule.",
    "RUBY-QUALITY-002": "Ruby 4.0 GC/Coverage/ObjectSpace references are baseline runtime docs; github.com/ruby/benchmark is the maintainers' project reference and is not part of the docs.ruby-lang.org 4.0 generation.",
    "RUBY-QUALITY-003": "Ruby 4.0 comments syntax and RDoc are baseline/tool references; rubystyle.guide is a live supplementary guide pinned by commit/digest in PASS11_SOURCE_IDENTITY_REGISTER.csv (historical 2020 wording excluded).",
    "RUBY-QUALITY-004": "Gem/Bundler are Ruby 4.0 baseline docs; external RuboCop/RDoc/IRB/Rake/RubyGems/Bundler tool docs must be pinned to the consuming repository's tool versions at authoring time.",
}

LIMITATION_REFS_BY_RULE = {
    "RUBY-CORE-005": "LIM-04",
    "RUBY-DATA-006": "LIM-01",
    "RUBY-OBJ-001": "LIM-01",
    "RUBY-OBJ-002": "LIM-01",
    "RUBY-OBJ-003": "LIM-01",
    "RUBY-OBJ-004": "LIM-01;LIM-07",
    "RUBY-OBJ-005": "LIM-01",
    "RUBY-QUALITY-001": "LIM-01;LIM-04",
    "RUBY-QUALITY-002": "LIM-01",
    "RUBY-QUALITY-003": "LIM-04;LIM-06",
    "RUBY-QUALITY-004": "LIM-04;LIM-06",
}

SKILL_AUTHORING_PROVENANCE_RULE = (
    "A strong source-derived claim must carry the best available locator "
    "(page/listing/figure/table/issue/master section). If only a chapter range exists, "
    "label it CROSS_SOURCE_SYNTHESIS or ENGINEERING_RECOMMENDATION unless the exact claim "
    "is verified elsewhere. Never upgrade KNOWN_SOURCE_LIMITATION to SOURCE_CONFIRMED."
)


def write_csv(
    out_dir: Path, name: str, fieldnames: list[str], rows: list[dict[str, str]]
) -> None:
    target = out_dir / name
    with target.open("w", encoding="utf-8", newline="") as handle:
        writer = csv.DictWriter(
            handle,
            fieldnames=fieldnames,
            quoting=csv.QUOTE_MINIMAL,
            lineterminator="\n",
        )
        writer.writeheader()
        for row in rows:
            missing = [field for field in fieldnames if field not in row]
            if missing:
                raise SystemExit(f"{name}: row missing fields {missing}")
            extra = [field for field in row if field not in fieldnames]
            if extra:
                raise SystemExit(f"{name}: row has extra fields {extra}")
            writer.writerow(row)


def parse_registry(text: str) -> list[dict[str, str]]:
    start = text.index("## 32.2 Canonical rule registry")
    end = text.find("\n## ", start + 5)
    section = text[start:end] if end != -1 else text[start:]
    rows: list[dict[str, str]] = []
    for line in section.splitlines():
        match = re.match(
            r"^\|\s*(RUBY-[A-Z]+-\d{3})\s*\|\s*([^|]+?)\s*\|\s*([^|]+?)\s*\|",
            line,
        )
        if match:
            rows.append(
                {
                    "canonical_id": match.group(1).strip(),
                    "title": match.group(2).strip(),
                    "synopsis": match.group(3).strip(),
                }
            )
    if len(rows) != 47:
        raise SystemExit(f"expected 47 registry rows, found {len(rows)}")
    return rows


def parse_cards(text: str) -> dict[str, dict[str, str]]:
    markers = [
        ("149.3", "## 149.3 Normative rule definitions", "## 149.4"),
        ("148.3", "## 148.3 Normative rule cards", "## 148.4"),
        ("150.2", "## 150.2 Canonical rule drafts", "## 150.3"),
        ("151.2", "## 151.2 Normalized canonical rules", "## 151.3"),
    ]
    cards: dict[str, dict[str, str]] = {}
    for section, start_marker, end_marker in markers:
        section_text = text[text.index(start_marker):text.index(end_marker)]
        headings = list(
            re.finditer(
                r"^###\s+.*?`?(RUBY-[A-Z]+-\d{3})`?.*$",
                section_text,
                re.M,
            )
        )
        for index, heading in enumerate(headings):
            canonical_id = heading.group(1)
            if canonical_id in cards:
                raise SystemExit(f"duplicate rule card for {canonical_id}")
            start = heading.end()
            end = headings[index + 1].start() if index + 1 < len(headings) else len(section_text)
            cards[canonical_id] = {
                "section": section,
                "block": section_text[start:end],
            }
    if len(cards) != 47:
        registry_ids = {row["canonical_id"] for row in parse_registry(text)}
        missing = registry_ids - set(cards)
        raise SystemExit(
            f"expected 47 rule cards, found {len(cards)} missing={sorted(missing)}"
        )
    return cards


def normalize(text: str) -> str:
    lines = []
    for line in text.splitlines():
        line = line.strip()
        if not line:
            continue
        line = re.sub(r"^-\s+", "", line)
        lines.append(line)
    return re.sub(r"\s+", " ", " ".join(lines)).strip()


def extract_provenance(block: str, section: str) -> tuple[str, str]:
    if section == "148.3":
        match = re.search(
            r"\*\*Source map:\*\*\s*(.*?)(?=\n\s*\*\*Evidence:|\Z)", block, re.S
        )
        if not match:
            raise SystemExit("missing Source map field in §148.3 block")
        return "Source map (§148.3)", normalize(match.group(1))
    if section == "149.3":
        match = re.search(r"\*\*Evidence:\*\*\s*(.*?)(?=\n\s*\*\*|\Z)", block, re.S)
        if not match:
            raise SystemExit("missing Evidence line in §149.3 block")
        return (
            "Evidence line only (§149.3; no separate Source map/Sources field)",
            normalize(match.group(1)),
        )
    if section == "150.2":
        match = re.search(
            r"\*\*Sources:\*\*\s*(.*?)\s*\*\*Evidence:\*\*", block, re.S
        )
        if not match:
            raise SystemExit("missing Sources field in §150.2 block")
        return "Sources (§150.2)", normalize(match.group(1))
    if section == "151.2":
        match = re.search(
            r"\*\*Source mapping\*\*\s*(.*?)(?=\*\*Evidence labels:|\*\*Local tool availability|\*\*Verification contract)",
            block,
            re.S,
        )
        if not match:
            raise SystemExit("missing Source mapping section in §151.2 block")
        return "Source mapping (§151.2)", normalize(match.group(1))
    raise SystemExit(f"unexpected rule-card section {section}")


def extract_evidence(block: str, canonical_id: str) -> str:
    match = re.search(
        r"\*\*Evidence(?: labels)?:\*\*\s*(.*?)(?=\n\s*\*\*|\Z)",
        block,
        re.S,
    )
    if match:
        return normalize(match.group(1))
    if canonical_id == "RUBY-QUALITY-004":
        return (
            "No separate Evidence/Evidence labels line in §151.2; the card records "
            "Source mapping, Current RuboCop documentation qualification, Local tool "
            "availability (Ruby 3.3.8, Minitest 5.20.0, Bundler library 2.5.22 with "
            "bundle3.3, Rake 13.2.1, RDoc 6.6.3.1, IRB 1.13.1, Benchmark 0.3.0, gem, ri; "
            "RuboCop and YARD not installed/exercised) and Verification contract."
        )
    raise SystemExit(f"missing evidence labels for {canonical_id}")


def g1_rows() -> list[dict[str, str]]:
    return [
        {
            "item_id": "G1-01",
            "inventory_pass7d6_g1_id": "G1-01",
            "owner_decision": "D-01",
            "assessment_area": "Five partial algorithm feature-set exports",
            "source_or_gap": "Nine feature-set PDFs supply 33 physical pages against 75 printed pages indicated by footers; partial exports #108904, #108906, #108909, #108911 and #108912 omit 42 printed pages in aggregate",
            "approved_disposition": "Audit visible supplied pages only; the 42 absent printed pages remain excluded from the bounded corpus; no reconstruction permitted",
            "retained_scope": "All 33 supplied physical pages across the nine PDFs, including four complete exports (#108903, #108905, #108907, #108908) and the visible pages of the five partial exports",
            "excluded_scope": "42 absent printed pages across the five partial exports",
            "status": "ACCEPTED_OWNER_APPROVED_LIMITATION",
            "evidence_note": "Owner approval recorded in §162.1 applying D-01; known limitation LIM-01",
            "inventory_reference": "§159.1; §161.2 G1-01; §162.1; §162.3",
            "register_provenance": PASS11_G1_REGISTER_PROVENANCE,
        },
        {
            "item_id": "G1-02",
            "inventory_pass7d6_g1_id": "G1-02",
            "owner_decision": "D-02",
            "assessment_area": "Feature #108910 exact note 24",
            "source_or_gap": "Training #108882 links to http://projects.allerin.com/issues/108910#note-24; supplied Feature #108910 PDF covers printed pages 1/19–3/19 only",
            "approved_disposition": "Exclude the unavailable linked note from the current corpus; retain the supplied three-page Feature #108910 brief as a separate reviewed source; do not infer note content",
            "retained_scope": "Three-page Feature #108910 brief (printed 1/19–3/19) as a reviewed source",
            "excluded_scope": "Exact content of note 24",
            "status": "ACCEPTED_OWNER_APPROVED_LIMITATION",
            "evidence_note": "Pass 11 retrieval check on 2027-01-01 redirected to a Cloudflare Access login page; no note content returned. Exclusion remains D-02; known limitation LIM-02",
            "inventory_reference": "§154.6; §156.2; §161.2 G1-02; §162.1; §163.4",
            "register_provenance": PASS11_G1_REGISTER_PROVENANCE,
        },
        {
            "item_id": "G1-03",
            "inventory_pass7d6_g1_id": "G1-03",
            "owner_decision": "D-03",
            "assessment_area": "Module 1 — Ruby Tests missing original pages",
            "source_or_gap": "12 supplied physical pages of a 16-page export (printed 4/16–15/16); original pages 1–3 and 16 absent",
            "approved_disposition": "Accept the 12 supplied pages as the available excerpt; keep four pages excluded; retain as Ruby algorithm/OOP assessment evidence with testing-workstream handoff and do not misclassify as an RSpec/Minitest tutorial",
            "retained_scope": "12 supplied pages, including Ruby assessment and narrow framework-neutral testing handoff",
            "excluded_scope": "Original pages 1–3 and 16",
            "status": "ACCEPTED_OWNER_APPROVED_LIMITATION",
            "evidence_note": "Owner approval recorded in §162.1 applying D-03; known limitation LIM-03",
            "inventory_reference": "§160.3; §161.2 G1-03; §162.1; §162.3",
            "register_provenance": PASS11_G1_REGISTER_PROVENANCE,
        },
        {
            "item_id": "G1-04",
            "inventory_pass7d6_g1_id": "G1-04",
            "owner_decision": "D-04",
            "assessment_area": "Clean Code Chapters 2 and 4",
            "source_or_gap": "Clean Code, 1st ed. (2008), Chapter 2 Meaningful Names (printed pp.17–30; training #108845) and Chapter 4 Comments (printed pp.53–74; training #108842); chapter text absent",
            "approved_disposition": "Exclude direct chapter-text extraction from mandatory scope; preserve bibliographic identity, ticket citations, learner/reviewer statements actually present, and supported secondary guidance; do not attribute unseen chapter text",
            "retained_scope": "Bibliographic identification, ticket citations, actual learner/reviewer statements and supported secondary guidance",
            "excluded_scope": "Direct text of Clean Code 1st-edition Chapters 2 and 4",
            "status": "ACCEPTED_OWNER_APPROVED_LIMITATION",
            "evidence_note": "Owner approval recorded in §162.1 applying D-04; known limitation LIM-04",
            "inventory_reference": "§154.4; §156.3; §161.2 G1-04; §162.1; §163.1",
            "register_provenance": PASS11_G1_REGISTER_PROVENANCE,
        },
        {
            "item_id": "G1-05",
            "inventory_pass7d6_g1_id": "G1-07",
            "owner_decision": "D-05",
            "assessment_area": "Unnumbered inline-example discovery and coverage",
            "source_or_gap": "Formal numbered artifacts and chapter-group audits exist within bounded scopes; not every prose-embedded snippet has a separate row and not every example was executed",
            "approved_disposition": "Adopt the seven-point finite criterion in §162.2: (1) every formally numbered listing, figure and table in the declared source set has a source locator, canonical mapping where applicable, disposition and review status; (2) every chapter-level inline-example group has a declared chapter/page range and audit status; (3) every discovered inline-code candidate represented in extraction or review registers has a disposition (runtime-tested, statically reviewed, visually reviewed, framework/dependency blocked, historical-only, duplicate/cross-reference, or excluded with reason); (4) every known truncation, absent page, unavailable external link, incomplete export, destructive example, framework-dependent example and unverified historical transcript is recorded as a limitation; (5) runtime execution is selective and risk-based; (6) a claim that all examples were executed is prohibited unless a separate exhaustive execution manifest and reproducible environment demonstrate it; (7) audit status remains distinct across text extraction, visual inspection, static review, runtime execution, official-documentation verification and cross-version testing",
            "retained_scope": "Bounded coverage counts recorded per source in PASS11_INLINE_EXAMPLE_COVERAGE.csv",
            "excluded_scope": "Exhaustive per-snippet census or execution of every prose code token, historical screenshot or framework-dependent example",
            "status": "ACCEPTED_OWNER_APPROVED_LIMITATION",
            "evidence_note": "Owner approval recorded in §162.1 and seven-point finite criterion adopted in §162.2; known limitation LIM-05",
            "inventory_reference": "§156.6; §161.2 G1-07; §161.3; §162.1; §162.2",
            "register_provenance": PASS11_G1_REGISTER_PROVENANCE,
        },
        {
            "item_id": "G1-06",
            "inventory_pass7d6_g1_id": "G1-05",
            "owner_decision": "D-06",
            "assessment_area": "review_fw scope routing",
            "source_or_gap": "24,380-byte plain-text implementation-planning/process guide",
            "approved_disposition": "Keep as supplementary SDLC process/governance evidence outside the Ruby language/design registry; routing handoff is sufficient for Ruby G1; any future SDLC skill decision belongs to the SDLC workstream",
            "retained_scope": "Curated SDLC handoff produced in Pass 7D5",
            "excluded_scope": "Ruby canonical rule authority or a new Ruby canonical ID",
            "status": "ACCEPTED_ROUTING_DECISION_NOT_COUNTED_AMONG_SEVEN_SOURCE_LIMITATIONS",
            "evidence_note": "Owner approval recorded in §162.1 applying D-06; source content is supplied and routed, so this is recorded in the G1 register but not as a source-loss limitation row",
            "inventory_reference": "§160.4; §161.2 G1-05; §162.1",
            "register_provenance": PASS11_G1_REGISTER_PROVENANCE,
        },
        {
            "item_id": "G1-07",
            "inventory_pass7d6_g1_id": "G1-06",
            "owner_decision": "D-07",
            "assessment_area": "Ruby Style Guide identity and version",
            "source_or_gap": "Live supplementary guide at https://rubystyle.guide/; training #108836 linked it; historical 2020 wording/snapshot not supplied",
            "approved_disposition": "Accept rubystyle.guide as the identified live supplementary guide; record exact repository commit SHA or content digest and retrieval date at authoring time; exclude the missing 2020 historical snapshot and make no 2020-wording claim",
            "retained_scope": "Current guide identity and Pass 11 pin: site retrieval 2027-01-01, content SHA-256 and repository commit recorded in PASS11_SOURCE_IDENTITY_REGISTER.csv",
            "excluded_scope": "Historical 2020 snapshot/wording",
            "status": "ACCEPTED_OWNER_APPROVED_LIMITATION",
            "evidence_note": "Owner approval recorded in §162.1 applying D-07; known limitation LIM-06; current identity pin recorded in SRC-01",
            "inventory_reference": "§154.3; §156.4; §161.2 G1-06; §162.1; §164.4",
            "register_provenance": PASS11_G1_REGISTER_PROVENANCE,
        },
        {
            "item_id": "G1-08",
            "inventory_pass7d6_g1_id": "G1-08",
            "owner_decision": "D-08",
            "assessment_area": "Design Patterns in Ruby source scope",
            "source_or_gap": "Supplied Design Patterns in Ruby.pdf is a three-page Refactoring.Guru catalogue of 22 pattern intents, not a full technical book; no separate technical book title/author/edition supplied",
            "approved_disposition": "Accept the supplied three-page Refactoring.Guru catalogue and its 22 pattern intents as the complete intended supplied source; full technical Design Patterns in Ruby book is not required; any later full-book study is a separately approved scope expansion",
            "retained_scope": "Three-page Refactoring.Guru catalogue; Section 112 reconciliation of all 22 pattern intents",
            "excluded_scope": "Unprovided full technical book or pattern implementations outside the supplied catalogue",
            "status": "ACCEPTED_OWNER_APPROVED_LIMITATION",
            "evidence_note": "Owner approval recorded in §162.1 applying D-08; known limitation LIM-07; source identity recorded in SRC-04",
            "inventory_reference": "§154.5; §156.5; §161.2 G1-08; §162.1",
            "register_provenance": PASS11_G1_REGISTER_PROVENANCE,
        },
    ]


def limitation_rows() -> list[dict[str, str]]:
    return [
        {
            "limitation_id": "LIM-01",
            "owner_decision": "D-01",
            "limitation": "Five partial algorithm feature-set exports omit 42 printed pages",
            "approved_boundary": "Visible supplied pages only across #108904, #108906, #108909, #108911, #108912; 42 absent printed pages excluded",
            "retained_evidence": "33 supplied physical pages across nine feature PDFs; four complete exports (#108903, #108905, #108907, #108908) plus visible pages of the five partial exports",
            "excluded_or_unavailable": "42 printed pages absent from the five partial exports",
            "owner_approval_record": "Owner approval in conversation dated 2026-12-30: \"Yes please i approve we can mark them as known things\"; applied to D-01 in §162.1",
            "inventory_reference": "§159.1; §161.2 G1-01; §162.1; §162.3; §163.1",
            "register_provenance": PASS11_LIMITATION_REGISTER_PROVENANCE,
        },
        {
            "limitation_id": "LIM-02",
            "owner_decision": "D-02",
            "limitation": "Feature #108910 note 24 is unavailable",
            "approved_boundary": "Exclude the exact linked note; retain the three-page Feature #108910 brief; do not reconstruct note content",
            "retained_evidence": "Three-page Feature #108910 brief (printed 1/19–3/19); training ticket cross-reference text",
            "excluded_or_unavailable": "Exact note 24 content; 2027-01-01 retrieval redirected to Cloudflare Access login",
            "owner_approval_record": "Owner approval recorded 2026-12-30; applied to D-02 in §162.1",
            "inventory_reference": "§154.6; §156.2; §161.2 G1-02; §162.1; §163.1",
            "register_provenance": PASS11_LIMITATION_REGISTER_PROVENANCE,
        },
        {
            "limitation_id": "LIM-03",
            "owner_decision": "D-03",
            "limitation": "Module 1 — Ruby Tests excerpt omits original pages 1–3 and 16",
            "approved_boundary": "Accept the 12-page excerpt (printed 4/16–15/16); retain as Ruby algorithm/OOP assessment evidence and narrow testing handoff; not an RSpec/Minitest tutorial",
            "retained_evidence": "12 supplied physical pages",
            "excluded_or_unavailable": "Original pages 1–3 and 16",
            "owner_approval_record": "Owner approval recorded 2026-12-30; applied to D-03 in §162.1",
            "inventory_reference": "§160.3; §161.2 G1-03; §162.1; §162.3",
            "register_provenance": PASS11_LIMITATION_REGISTER_PROVENANCE,
        },
        {
            "limitation_id": "LIM-04",
            "owner_decision": "D-04",
            "limitation": "Clean Code 1st-edition Chapters 2 and 4 direct text is excluded",
            "approved_boundary": "Bibliographic identity, training-ticket citations and actually present learner/reviewer guidance retained; unseen chapter text not attributed",
            "retained_evidence": "Bibliographic identity (Robert C. Martin, 2008, ISBN 978-0-13-235088-4); Ch.2 Meaningful Names printed pp.17–30; Ch.4 Comments printed pp.53–74; ticket citations #108845/#108842 and secondary guidance",
            "excluded_or_unavailable": "Direct text of Chapters 2 and 4",
            "owner_approval_record": "Owner approval recorded 2026-12-30; applied to D-04 in §162.1",
            "inventory_reference": "§154.4; §156.3; §161.2 G1-04; §162.1; §163.1",
            "register_provenance": PASS11_LIMITATION_REGISTER_PROVENANCE,
        },
        {
            "limitation_id": "LIM-05",
            "owner_decision": "D-05",
            "limitation": "Unnumbered inline examples are bounded by a finite coverage criterion rather than exhaustive snippet census/execution",
            "approved_boundary": "Formal artifacts have locator/disposition; chapter groups have range/audit status; discovered candidates dispositioned; known omissions explicit; selective risk-based execution; no 'all examples executed' claim without exhaustive reproducible manifest",
            "retained_evidence": "Bounded coverage counts recorded per source in PASS11_INLINE_EXAMPLE_COVERAGE.csv",
            "excluded_or_unavailable": "Exhaustive per-row census or execution of every prose code token and every historical/framework-dependent example",
            "owner_approval_record": "Owner approval recorded 2026-12-30; criterion adopted in §162.2 under D-05",
            "inventory_reference": "§156.6; §161.2 G1-07; §161.3; §162.1; §162.2",
            "register_provenance": PASS11_LIMITATION_REGISTER_PROVENANCE,
        },
        {
            "limitation_id": "LIM-06",
            "owner_decision": "D-07",
            "limitation": "Ruby Style Guide historical 2020 snapshot/wording is excluded",
            "approved_boundary": "Use current rubystyle.guide identity with retrieval-time commit/digest pinning; do not claim reproduction of 2020 wording",
            "retained_evidence": "Current identity and Pass 11 pin recorded in SRC-01 (2027-01-01 page digest and repository commit)",
            "excluded_or_unavailable": "Historical 2020 snapshot/wording",
            "owner_approval_record": "Owner approval recorded 2026-12-30; applied to D-07 in §162.1",
            "inventory_reference": "§154.3; §156.4; §161.2 G1-06; §162.1; §164.4",
            "register_provenance": PASS11_LIMITATION_REGISTER_PROVENANCE,
        },
        {
            "limitation_id": "LIM-07",
            "owner_decision": "D-08",
            "limitation": "Design Patterns source scope is the supplied 22-pattern catalogue, not a full technical book",
            "approved_boundary": "Three-page Refactoring.Guru catalogue accepted as complete intended supplied source; full technical book not required; expansion requires named title/author/edition and separate approval",
            "retained_evidence": "Three-page Refactoring.Guru 'The Catalog of Ruby Examples' with 22 pattern intents; Section 112 reconciliation",
            "excluded_or_unavailable": "Unprovided full technical Design Patterns in Ruby book and full pattern articles/implementations",
            "owner_approval_record": "Owner approval recorded 2026-12-30; applied to D-08 in §162.1",
            "inventory_reference": "§154.5; §156.5; §161.2 G1-08; §162.1",
            "register_provenance": PASS11_LIMITATION_REGISTER_PROVENANCE,
        },
    ]


def inline_coverage_rows() -> list[dict[str, str]]:
    return [
        {
            "source_title": "The Well-Grounded Rubyist",
            "completed_scope_within_defined_boundary": "84/84 formal numbered artifacts (55 listings, 10 figures, 19 tables) have bounded item-level audits across Sections 64–70",
            "explicit_limitation": "Prose-embedded unnumbered snippets are not a one-row-per-snippet inventory; not every snippet/listing was executed verbatim",
            "approved_criterion": "D-05 finite criterion (§162.2)",
            "limitation_ref": "LIM-05",
            "inventory_reference": "§156.6; §161.3",
            "register_provenance": PASS11_INLINE_REGISTER_PROVENANCE,
        },
        {
            "source_title": "Practical Object-Oriented Design",
            "completed_scope_within_defined_boundary": "200/200 formal numbered artifacts (158 listings, 41 figures, 1 table) audited within recorded chapter batches",
            "explicit_limitation": "No exhaustive one-row-per-inline-fragment inventory; execution was selective",
            "approved_criterion": "D-05 finite criterion (§162.2)",
            "limitation_ref": "LIM-05",
            "inventory_reference": "§156.6; §161.3",
            "register_provenance": PASS11_INLINE_REGISTER_PROVENANCE,
        },
        {
            "source_title": "Clean Ruby",
            "completed_scope_within_defined_boundary": "Seven of seven chapter groups audited in Sections 71–77; no formal numbered artifact index",
            "explicit_limitation": "Selected examples executed; not every historic snippet replayed verbatim; framework-specific examples remain in testing scope",
            "approved_criterion": "D-05 finite criterion (§162.2)",
            "limitation_ref": "LIM-05",
            "inventory_reference": "§156.6; §161.3",
            "register_provenance": PASS11_INLINE_REGISTER_PROVENANCE,
        },
        {
            "source_title": "Programming Ruby 3.3",
            "completed_scope_within_defined_boundary": "71 discovered inline-code candidate records dispositioned; 30 chapters accounted for, with Chapter 13 routed to testing",
            "explicit_limitation": "Candidate detection is not proof of every prose-embedded code fragment; supplied PDF has ellipses/abridged passages",
            "approved_criterion": "D-05 finite criterion (§162.2)",
            "limitation_ref": "LIM-05",
            "inventory_reference": "§156.6; §161.3",
            "register_provenance": PASS11_INLINE_REGISTER_PROVENANCE,
        },
        {
            "source_title": "The Ruby Workshop",
            "completed_scope_within_defined_boundary": "Ten of ten Ruby chapters have page/figure reconciliation; 366 figure records",
            "explicit_limitation": "Figures/output captures are not equivalent to 366 independently executed source programs",
            "approved_criterion": "D-05 finite criterion (§162.2)",
            "limitation_ref": "LIM-05",
            "inventory_reference": "§156.6; §161.3",
            "register_provenance": PASS11_INLINE_REGISTER_PROVENANCE,
        },
        {
            "source_title": "Training archive and routed supplementary material",
            "completed_scope_within_defined_boundary": "59 archive members classified/routed; 24 original assessments plus #108893 audited; eight Ruby language tickets extracted in Pass 7D2; #108902 and nine feature sets/Module 1 audited within supplied pages; Rails/testing/SDLC material routed",
            "explicit_limitation": "Selected tests/examples only; bounded exclusions D-01/D-02/D-03 apply; no exhaustive execution of historical snippets and no recovery of missing source text",
            "approved_criterion": "D-05 finite criterion (§162.2); D-01/D-02/D-03 bounded source scope",
            "limitation_ref": "LIM-01;LIM-02;LIM-03;LIM-05",
            "inventory_reference": "§156.6; §159.1; §160.1–§160.6; §162.1–§162.2",
            "register_provenance": PASS11_INLINE_REGISTER_PROVENANCE,
        },
    ]


def source_identity_rows() -> list[dict[str, str]]:
    return [
        {
            "source_id": "SRC-01",
            "source_name": "Ruby Style Guide",
            "identity_reference": "https://rubystyle.guide/ ; repository https://github.com/rubocop/ruby-style-guide",
            "version_or_digest": "Live page 'Last updated 2026-11-26 12:49:37 UTC'; site content SHA-256 b8cd95aa31191c12bd47a6c7943121559afd33a6ef29cc85fd8ffa195ebd55ef; repository HEAD e12be30ff9f94d171dbeef4da27cfa6d87ced49e (2026-11-26T12:49:24Z)",
            "retrieval_or_review_date": "2027-01-01",
            "observed_result": "HTTP 200; 512829 bytes; content digest computed and repository HEAD verified",
            "disposition": "CURRENT_IDENTITY_PINNED_FOR_PASS11; historical 2020 snapshot/wording excluded under D-07",
            "limitation_ref": "LIM-06",
            "review_basis": "Pass 11 live retrieval and GitHub commit check; historical facts from inventory §154.3/§156.4",
            "register_provenance": PASS11_SOURCE_IDENTITY_REGISTER_PROVENANCE,
        },
        {
            "source_id": "SRC-02",
            "source_name": "Feature #108910 note 24",
            "identity_reference": "http://projects.allerin.com/issues/108910#note-24",
            "version_or_digest": "Exact note content unavailable; supplied Feature #108910 PDF contains only printed pages 1/19–3/19 of the issue export",
            "retrieval_or_review_date": "2027-01-01",
            "observed_result": "GET redirected to a Cloudflare Access login page for projects.allerin.com; no issue/note content returned",
            "disposition": "EXCLUDED_UNDER_D-02; three-page Feature #108910 brief retained as separate source",
            "limitation_ref": "LIM-02",
            "review_basis": "Pass 11 retrieval attempt; inventory §154.6/§156.2",
            "register_provenance": PASS11_SOURCE_IDENTITY_REGISTER_PROVENANCE,
        },
        {
            "source_id": "SRC-03",
            "source_name": "Clean Code: A Handbook of Agile Software Craftsmanship",
            "identity_reference": "Robert C. Martin, 1st edition (2008), ISBN 978-0-13-235088-4; training references #108845 (Ch.2) and #108842 (Ch.4)",
            "version_or_digest": "Chapter 2 Meaningful Names printed pp.17–30; Chapter 4 Comments printed pp.53–74; chapter text not supplied",
            "retrieval_or_review_date": "2026-12-30 inventory review; consolidated in Pass 11 on 2027-01-01",
            "observed_result": "Bibliographic identity and chapter mapping resolved from publisher first-edition catalog; no direct chapter text extracted",
            "disposition": "SUPPLEMENTARY_BIBLIOGRAPHIC_REFERENCE_ONLY; direct chapter text excluded under D-04",
            "limitation_ref": "LIM-04",
            "review_basis": "Inventory §154.4/§156.3; Pass 11 consolidation without attributing unseen text",
            "register_provenance": PASS11_SOURCE_IDENTITY_REGISTER_PROVENANCE,
        },
        {
            "source_id": "SRC-04",
            "source_name": "Design Patterns in Ruby.pdf supplied scope",
            "identity_reference": "Refactoring.Guru 'The Catalog of Ruby Examples' (three physical pages)",
            "version_or_digest": "22 pattern intents across creational, structural and behavioral groups; footer © 2014–2024; no full pattern articles or Ruby implementations supplied",
            "retrieval_or_review_date": "2026-12-30 inventory review; consolidated in Pass 11 on 2027-01-01",
            "observed_result": "Supplied catalogue identified as complete for its actual scope; no separate technical book title/author/edition supplied",
            "disposition": "ACCEPTED_AS_COMPLETE_SUPPLIED_SCOPE_UNDER_D-08",
            "limitation_ref": "LIM-07",
            "review_basis": "Inventory §154.5/§156.5; Pass 11 consolidation",
            "register_provenance": PASS11_SOURCE_IDENTITY_REGISTER_PROVENANCE,
        },
        {
            "source_id": "SRC-05",
            "source_name": "Feature #108910 training brief",
            "identity_reference": "Supplied three-page PDF with printed footer pages 1/19–3/19",
            "version_or_digest": "Brief/description only; note 24 absent",
            "retrieval_or_review_date": "2026-12-30 inventory review; consolidated in Pass 11 on 2027-01-01",
            "observed_result": "Retained as its own reviewed source distinct from note 24",
            "disposition": "RETAINED_WHILE_NOTE_24_EXCLUDED_UNDER_D-02",
            "limitation_ref": "LIM-02",
            "review_basis": "Inventory §154.6/§156.2/§162.3",
            "register_provenance": PASS11_SOURCE_IDENTITY_REGISTER_PROVENANCE,
        },
        {
            "source_id": "SRC-06",
            "source_name": "Module 1 — Ruby Tests",
            "identity_reference": "Partial PDF excerpt of a 16-page export; supplied printed pages 4/16–15/16 (12 physical pages)",
            "version_or_digest": "Original pages 1–3 and 16 absent",
            "retrieval_or_review_date": "2026-12-30 inventory review; consolidated in Pass 11 on 2027-01-01",
            "observed_result": "Accepted as Ruby algorithm/OOP assessment evidence with narrow framework-neutral testing handoff; not an RSpec/Minitest tutorial",
            "disposition": "ACCEPTED_EXCERPT_UNDER_D-03",
            "limitation_ref": "LIM-03",
            "review_basis": "Inventory §160.3/§162.1",
            "register_provenance": PASS11_SOURCE_IDENTITY_REGISTER_PROVENANCE,
        },
        {
            "source_id": "SRC-07",
            "source_name": "Partial feature-set exports (#108904, #108906, #108909, #108911, #108912)",
            "identity_reference": "Nine feature-set PDFs: 33 supplied physical pages against 75 printed pages indicated by footers",
            "version_or_digest": "Five partial exports; 42 printed pages absent in aggregate",
            "retrieval_or_review_date": "2026-12-30 inventory review; consolidated in Pass 11 on 2027-01-01",
            "observed_result": "Visible supplied pages inventoried; missing pages not reconstructed",
            "disposition": "VISIBLE_CONTENT_ONLY_UNDER_D-01",
            "limitation_ref": "LIM-01",
            "review_basis": "Inventory §159.1/§162.1",
            "register_provenance": PASS11_SOURCE_IDENTITY_REGISTER_PROVENANCE,
        },
        {
            "source_id": "SRC-08",
            "source_name": "review_fw",
            "identity_reference": "24,380-byte plain-text implementation-planning/SDLC guide",
            "version_or_digest": "Supplied text routed via curated SDLC handoff; no Ruby canonical IDs created",
            "retrieval_or_review_date": "2026-12-30 inventory review; consolidated in Pass 11 on 2027-01-01",
            "observed_result": "Routing disposition completes Ruby-scope treatment; future SDLC skill decision belongs to SDLC workstream",
            "disposition": "ROUTED_OUTSIDE_RUBY_SCOPE_UNDER_D-06",
            "limitation_ref": "",
            "review_basis": "Inventory §160.4/§162.1; D-06 recorded in G1 register but not among seven source/scope limitation rows",
            "register_provenance": PASS11_SOURCE_IDENTITY_REGISTER_PROVENANCE,
        },
    ]


def build_rule_registers() -> None:
    text = INVENTORY.read_text(encoding="utf-8")
    registry = parse_registry(text)
    cards = parse_cards(text)

    registry_rows: list[dict[str, str]] = []
    provenance_rows: list[dict[str, str]] = []
    crosswalk_rows: list[dict[str, str]] = []
    acceptance_rows: list[dict[str, str]] = []

    for item in registry:
        canonical_id = item["canonical_id"]
        card = cards[canonical_id]
        family = canonical_id.split("-")[1]
        provenance_field, source_provenance = extract_provenance(
            card["block"], card["section"]
        )
        evidence_labels = extract_evidence(card["block"], canonical_id)
        limitation_refs = LIMITATION_REFS_BY_RULE.get(canonical_id, "")
        provenance_precision = (
            "EVIDENCE_LINE_AT_RECORDED_PRECISION_NO_SEPARATE_SOURCE_MAP"
            if card["section"] == "149.3"
            else "SOURCE_MAP_AT_RECORDED_PRECISION"
        )

        if canonical_id == "RUBY-CORE-010":
            scope_note = (
                "Authoritative registry scope correction (§152.3/§163.3): break, next, redo, "
                "block/method return-target semantics and brace/do-end precedence; retry is "
                "excluded from CORE-010 and owned by CORE-011."
            )
            editorial = "REVISE_SCOPE_THEN_ACCEPT"
            final = "APPROVED_AFTER_SCOPE_CORRECTION"
            pass11_note = "CORE-010 scope correction applied; historical §32.2 synopsis preserved only as history."
        elif canonical_id == "RUBY-CORE-011":
            scope_note = (
                "Authoritative scope includes retry from a rescue clause alongside raise, rescue, "
                "re-raise, exception hierarchy, ensure interaction and diagnostic context (§152.3/§163.3)."
            )
            editorial = "ACCEPT_WITH_BOUNDARY"
            final = "APPROVED_WITH_BOUNDARY"
            pass11_note = "CORE-011 owns rescue-clause retry semantics; no ID renamed, merged, split or reused."
        elif canonical_id == "RUBY-QUALITY-003":
            scope_note = "Accepted using actual supplied sources; excluded Clean Code chapter text is not attributed."
            editorial = "ACCEPT_WITH_BOUNDARY"
            final = "APPROVED_WITH_SOURCE_LIMIT"
            pass11_note = (
                "Historical §151.2 unresolved-style-guide label is superseded for scoped current use by "
                "§154.3/§156.4/D-07 and the Pass 11 identity pin (SRC-01); historical 2020 wording remains "
                "excluded (LIM-06), and Clean Code Ch.2/4 text remains unattributed (LIM-04)."
            )
        else:
            scope_note = ""
            editorial = "ACCEPT_WITH_BOUNDARY"
            final = "APPROVED_WITH_BOUNDARY"
            pass11_note = ""

        registry_rows.append(
            {
                "canonical_id": canonical_id,
                "title": item["title"],
                "family": family,
                "historical_section_32_2_synopsis": item["synopsis"],
                "adjudicated_scope_note": scope_note,
                "normative_definition_locator": (
                    "docs/inventory/Ruby_Engineering_Knowledge_Inventory_Pass5R_Pass9D.md "
                    f"§{card['section']}"
                ),
                "provenance_field_used": provenance_field,
                "source_provenance_as_recorded": source_provenance,
                "evidence_labels_as_recorded": evidence_labels,
                "editorial_disposition_pass7c7": editorial,
                "final_g2_adjudication": final,
                "provenance_precision": provenance_precision,
                "applicable_known_limitation_refs": limitation_refs,
                "limitation_refs_basis": PASS11_LIMITATION_REFS_BASIS,
                "pass11_notes": pass11_note,
                "register_provenance": PASS11_RULE_REGISTER_PROVENANCE,
            }
        )

        provenance_rows.append(
            {
                "canonical_id": canonical_id,
                "title": item["title"],
                "normative_definition_locator": (
                    "docs/inventory/Ruby_Engineering_Knowledge_Inventory_Pass5R_Pass9D.md "
                    f"§{card['section']}"
                ),
                "provenance_field_used": provenance_field,
                "source_provenance_as_recorded": source_provenance,
                "evidence_labels_as_recorded": evidence_labels,
                "provenance_precision": provenance_precision,
                "exact_claim_page_status": "PARTIAL_NOT_CERTIFIED_COMPLETE",
                "applicable_known_limitation_refs": limitation_refs,
                "limitation_refs_basis": PASS11_LIMITATION_REFS_BASIS,
                "skill_authoring_provenance_rule": SKILL_AUTHORING_PROVENANCE_RULE,
                "register_provenance": PASS11_RULE_REGISTER_PROVENANCE,
            }
        )

        targets = DOC_TARGETS[canonical_id]
        crosswalk_rows.append(
            {
                "canonical_id": canonical_id,
                "title": item["title"],
                "documentation_baseline": "Ruby 4.0 version-pinned documentation baseline (docs.ruby-lang.org/en/4.0/); external tool docs pinned by consuming repository at authoring time",
                "documentation_targets": ";".join(targets),
                "target_scope_note": DOC_SCOPE_NOTES.get(
                    canonical_id,
                    "Version-pinned Ruby 4.0 documentation targets; links are reference targets, not per-runtime test results or certification.",
                ),
                "pass11_url_verification": "All listed targets returned HTTP 200 on 2027-01-01 (see validate_pass11.py --check-urls).",
                "register_provenance": PASS11_RULE_REGISTER_PROVENANCE,
            }
        )

        acceptance_status = {
            "APPROVED_AFTER_SCOPE_CORRECTION": "ACCEPTED_AFTER_SCOPE_CORRECTION",
            "APPROVED_WITH_SOURCE_LIMIT": "ACCEPTED_WITH_SOURCE_LIMIT",
            "APPROVED_WITH_BOUNDARY": "ACCEPTED_WITH_BOUNDARY",
        }[final]
        acceptance_rows.append(
            {
                "canonical_id": canonical_id,
                "title": item["title"],
                "registry_row_present": "YES",
                "editorial_disposition_pass7c7": editorial,
                "final_g2_adjudication": final,
                "provenance_row_present": "YES",
                "official_documentation_targets_present": "YES",
                "known_limitation_refs": limitation_refs,
                "limitation_refs_basis": PASS11_LIMITATION_REFS_BASIS,
                "g2_acceptance_status": acceptance_status,
                "skill_package_status": "DRAFT_NOT_TECHNICALLY_CERTIFIED_G4_OPEN",
                "register_provenance": PASS11_RULE_REGISTER_PROVENANCE,
            }
        )

    write_csv(
        OUT_DIR,
        "PASS11_G1_SOURCE_DISPOSITION_REGISTER.csv",
        [
            "item_id",
            "inventory_pass7d6_g1_id",
            "owner_decision",
            "assessment_area",
            "source_or_gap",
            "approved_disposition",
            "retained_scope",
            "excluded_scope",
            "status",
            "evidence_note",
            "inventory_reference",
            "register_provenance",
        ],
        g1_rows(),
    )
    write_csv(
        OUT_DIR,
        "PASS11_KNOWN_LIMITATIONS_REGISTER.csv",
        [
            "limitation_id",
            "owner_decision",
            "limitation",
            "approved_boundary",
            "retained_evidence",
            "excluded_or_unavailable",
            "owner_approval_record",
            "inventory_reference",
            "register_provenance",
        ],
        limitation_rows(),
    )
    write_csv(
        OUT_DIR,
        "PASS11_INLINE_EXAMPLE_COVERAGE.csv",
        [
            "source_title",
            "completed_scope_within_defined_boundary",
            "explicit_limitation",
            "approved_criterion",
            "limitation_ref",
            "inventory_reference",
            "register_provenance",
        ],
        inline_coverage_rows(),
    )
    write_csv(
        OUT_DIR,
        "PASS11_SOURCE_IDENTITY_REGISTER.csv",
        [
            "source_id",
            "source_name",
            "identity_reference",
            "version_or_digest",
            "retrieval_or_review_date",
            "observed_result",
            "disposition",
            "limitation_ref",
            "review_basis",
            "register_provenance",
        ],
        source_identity_rows(),
    )
    write_csv(
        OUT_DIR,
        "PASS11_47_RULE_CANONICAL_REGISTRY.csv",
        [
            "canonical_id",
            "title",
            "family",
            "historical_section_32_2_synopsis",
            "adjudicated_scope_note",
            "normative_definition_locator",
            "provenance_field_used",
            "source_provenance_as_recorded",
            "evidence_labels_as_recorded",
            "editorial_disposition_pass7c7",
            "final_g2_adjudication",
            "provenance_precision",
            "applicable_known_limitation_refs",
            "limitation_refs_basis",
            "pass11_notes",
            "register_provenance",
        ],
        registry_rows,
    )
    write_csv(
        OUT_DIR,
        "PASS11_47_RULE_PROVENANCE_REGISTER.csv",
        [
            "canonical_id",
            "title",
            "normative_definition_locator",
            "provenance_field_used",
            "source_provenance_as_recorded",
            "evidence_labels_as_recorded",
            "provenance_precision",
            "exact_claim_page_status",
            "applicable_known_limitation_refs",
            "limitation_refs_basis",
            "skill_authoring_provenance_rule",
            "register_provenance",
        ],
        provenance_rows,
    )
    write_csv(
        OUT_DIR,
        "PASS11_OFFICIAL_DOCUMENTATION_CROSSWALK.csv",
        [
            "canonical_id",
            "title",
            "documentation_baseline",
            "documentation_targets",
            "target_scope_note",
            "pass11_url_verification",
            "register_provenance",
        ],
        crosswalk_rows,
    )
    write_csv(
        OUT_DIR,
        "PASS11_G2_ACCEPTANCE_REGISTER.csv",
        [
            "canonical_id",
            "title",
            "registry_row_present",
            "editorial_disposition_pass7c7",
            "final_g2_adjudication",
            "provenance_row_present",
            "official_documentation_targets_present",
            "known_limitation_refs",
            "limitation_refs_basis",
            "g2_acceptance_status",
            "skill_package_status",
            "register_provenance",
        ],
        acceptance_rows,
    )


def main() -> None:
    build_rule_registers()


if __name__ == "__main__":
    main()
