#!/usr/bin/env python3
"""Validate the new Pass 11 G1/G2 registers and source-identity records.

Static validation is the default. Pass --check-urls to re-request every
documentation target listed in PASS11_OFFICIAL_DOCUMENTATION_CROSSWALK.csv.
"""
from __future__ import annotations

import argparse
import csv
import re
import sys
import urllib.error
import urllib.request
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
INVENTORY = ROOT / "docs" / "inventory" / "Ruby_Engineering_Knowledge_Inventory_Pass5R_Pass9D.md"
MANIFEST = ROOT / "skills" / "ruby-agent-skills-pass8b" / "SKILL_MANIFEST.csv"

REGISTRY = HERE / "PASS11_47_RULE_CANONICAL_REGISTRY.csv"
PROVENANCE = HERE / "PASS11_47_RULE_PROVENANCE_REGISTER.csv"
CROSSWALK = HERE / "PASS11_OFFICIAL_DOCUMENTATION_CROSSWALK.csv"
ACCEPTANCE = HERE / "PASS11_G2_ACCEPTANCE_REGISTER.csv"
G1 = HERE / "PASS11_G1_SOURCE_DISPOSITION_REGISTER.csv"
LIMITATIONS = HERE / "PASS11_KNOWN_LIMITATIONS_REGISTER.csv"
INLINE = HERE / "PASS11_INLINE_EXAMPLE_COVERAGE.csv"
SOURCE_IDENTITY = HERE / "PASS11_SOURCE_IDENTITY_REGISTER.csv"

EXPECTED_G1 = [f"G1-{n:02d}" for n in range(1, 9)]
EXPECTED_LIMITATIONS = [f"LIM-{n:02d}" for n in range(1, 8)]
EXPECTED_SOURCES = [f"SRC-{n:02d}" for n in range(1, 9)]
EXPECTED_INVENTORY_G1 = {
    "G1-01": "G1-01",
    "G1-02": "G1-02",
    "G1-03": "G1-03",
    "G1-04": "G1-04",
    "G1-05": "G1-07",
    "G1-06": "G1-05",
    "G1-07": "G1-06",
    "G1-08": "G1-08",
}
LIMITATION_DECISIONS = {
    "LIM-01": "D-01",
    "LIM-02": "D-02",
    "LIM-03": "D-03",
    "LIM-04": "D-04",
    "LIM-05": "D-05",
    "LIM-06": "D-07",
    "LIM-07": "D-08",
}
EXPECTED_FINAL = {
    "APPROVED_WITH_BOUNDARY": 45,
    "APPROVED_AFTER_SCOPE_CORRECTION": 1,
    "APPROVED_WITH_SOURCE_LIMIT": 1,
}
SECTION_COUNTS = {
    "Source map (§148.3)": 9,
    "Evidence line only (§149.3; no separate Source map/Sources field)": 16,
    "Sources (§150.2)": 18,
    "Source mapping (§151.2)": 4,
}
EXPECTED_URL_COUNT = 76
EXPECTED_URL_MEMBERSHIPS = 121
EXPECTED_PROVENANCE = {
    G1: "PASS11_NEW_REGISTER_FROM_INVENTORY_SECTIONS_161_2_162_NOT_HISTORICAL_PASS7D8_CSV_OR_PASS7D9_CSV",
    LIMITATIONS: "PASS11_NEW_REGISTER_RECONSTRUCTED_FROM_SECTION_162_NOT_HISTORICAL_PASS7D9_CSV",
    INLINE: "PASS11_NEW_REGISTER_FROM_INVENTORY_SECTIONS_156_6_161_3_NOT_HISTORICAL_EVIDENCE",
    SOURCE_IDENTITY: "PASS11_NEW_REGISTER_FROM_PASS11_LIVE_RETRIEVAL_AND_INVENTORY_NARRATIVE_NOT_HISTORICAL_RECOVERED_ARTIFACT",
    REGISTRY: "PASS11_NEW_REGISTER_FROM_INVENTORY_SECTIONS_32_2_148_153_163_164_NOT_HISTORICAL_PASS7D8_CSV_OR_PASS7D9_CSV",
    PROVENANCE: "PASS11_NEW_REGISTER_FROM_INVENTORY_SECTIONS_32_2_148_153_163_164_NOT_HISTORICAL_PASS7D8_CSV_OR_PASS7D9_CSV",
    CROSSWALK: "PASS11_NEW_REGISTER_FROM_INVENTORY_SECTIONS_32_2_148_153_163_164_NOT_HISTORICAL_PASS7D8_CSV_OR_PASS7D9_CSV",
    ACCEPTANCE: "PASS11_NEW_REGISTER_FROM_INVENTORY_SECTIONS_32_2_148_153_163_164_NOT_HISTORICAL_PASS7D8_CSV_OR_PASS7D9_CSV",
}
SOURCE_MAP_REGEX = re.compile(r"^https://docs\.ruby-lang\.org/en/4\.0/")


def fail(message: str) -> None:
    raise SystemExit(f"FAIL: {message}")


def load_csv(path: Path) -> list[dict[str, str]]:
    if not path.is_file():
        fail(f"missing file: {path.relative_to(ROOT)}")
    with path.open(newline="", encoding="utf-8") as handle:
        rows = list(csv.DictReader(handle))
    if not rows:
        fail(f"empty CSV: {path.name}")
    if None in rows[0]:
        fail(f"extra unnamed columns in {path.name}")
    for index, row in enumerate(rows, start=2):
        if any(value is None for value in row.values()):
            fail(f"short row {index} in {path.name}")
    return rows


def require_order(rows: list[dict[str, str]], field: str, expected: list[str], name: str) -> None:
    actual = [row[field] for row in rows]
    if actual != expected:
        fail(f"{name} {field} order/coverage mismatch: {actual}")


def require_nonempty(rows: list[dict[str, str]], fields: list[str], name: str) -> None:
    for row in rows:
        for field in fields:
            if not row.get(field, "").strip():
                key = next((value for value in row.values() if value), "?")
                fail(f"{name}: empty field {field} (row starts {key!r})")


def check_provenance(rows: list[dict[str, str]], path: Path) -> None:
    expected = EXPECTED_PROVENANCE[path]
    for row in rows:
        value = row.get("register_provenance", "")
        if value != expected:
            fail(f"{path.name}: unexpected register_provenance {value!r}")
        if not value.startswith("PASS11_NEW_"):
            fail(f"{path.name}: provenance does not declare new Pass 11 artifact")
        if "NOT_HISTORICAL" not in value:
            fail(f"{path.name}: provenance does not declare non-historical status")


def check_g1() -> None:
    rows = load_csv(G1)
    require_order(rows, "item_id", EXPECTED_G1, G1.name)
    require_nonempty(
        rows,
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
        ],
        G1.name,
    )
    for row in rows:
        item = row["item_id"]
        expected_decision = f"D-{int(item.split('-')[1]):02d}"
        if row["owner_decision"] != expected_decision:
            fail(f"{item}: owner_decision should be {expected_decision}")
        if row["inventory_pass7d6_g1_id"] != EXPECTED_INVENTORY_G1[item]:
            fail(f"{item}: inventory G1 mapping mismatch")
        expected_status = (
            "ACCEPTED_ROUTING_DECISION_NOT_COUNTED_AMONG_SEVEN_SOURCE_LIMITATIONS"
            if item == "G1-06"
            else "ACCEPTED_OWNER_APPROVED_LIMITATION"
        )
        if row["status"] != expected_status:
            fail(f"{item}: unexpected status {row['status']}")
    if "D-06" not in rows[5]["owner_decision"]:
        fail("G1-06 must retain D-06 routing decision")
    if "seven-point finite criterion" not in rows[4]["approved_disposition"]:
        fail("G1-05 must record all seven §162.2 criterion points")
    check_provenance(rows, G1)


def check_limitations() -> None:
    rows = load_csv(LIMITATIONS)
    require_order(rows, "limitation_id", EXPECTED_LIMITATIONS, LIMITATIONS.name)
    require_nonempty(
        rows,
        [
            "limitation_id",
            "owner_decision",
            "limitation",
            "approved_boundary",
            "retained_evidence",
            "excluded_or_unavailable",
            "owner_approval_record",
            "inventory_reference",
        ],
        LIMITATIONS.name,
    )
    for row in rows:
        if row["owner_decision"] != LIMITATION_DECISIONS[row["limitation_id"]]:
            fail(f"{row['limitation_id']}: owner decision mismatch")
        if "2026-12-30" not in row["owner_approval_record"]:
            fail(f"{row['limitation_id']}: owner approval date missing")
    if any(row["owner_decision"] == "D-06" for row in rows):
        fail("D-06 routing decision must not be one of the seven limitation rows")
    if "Yes please i approve we can mark them as known things" not in rows[0]["owner_approval_record"]:
        fail("LIM-01 must preserve the owner approval wording")
    check_provenance(rows, LIMITATIONS)


def check_inline_and_identity() -> None:
    inline = load_csv(INLINE)
    require_nonempty(
        inline,
        [
            "source_title",
            "completed_scope_within_defined_boundary",
            "explicit_limitation",
            "approved_criterion",
            "limitation_ref",
            "inventory_reference",
        ],
        INLINE.name,
    )
    if len(inline) != 6:
        fail(f"{INLINE.name}: expected 6 source/boundary rows, found {len(inline)}")
    check_provenance(inline, INLINE)

    identity = load_csv(SOURCE_IDENTITY)
    require_order(identity, "source_id", EXPECTED_SOURCES, SOURCE_IDENTITY.name)
    require_nonempty(
        identity,
        [
            "source_id",
            "source_name",
            "identity_reference",
            "version_or_digest",
            "retrieval_or_review_date",
            "observed_result",
            "disposition",
            "review_basis",
        ],
        SOURCE_IDENTITY.name,
    )
    src1 = identity[0]
    for token in (
        "https://rubystyle.guide/",
        "e12be30ff9f94d171dbeef4da27cfa6d87ced49e",
        "b8cd95aa31191c12bd47a6c7943121559afd33a6ef29cc85fd8ffa195ebd55ef",
        "2027-01-01",
    ):
        if token not in " ".join(src1.values()):
            fail(f"SRC-01 missing current identity pin token: {token}")
    if "LIM-06" != src1["limitation_ref"]:
        fail("SRC-01 must reference LIM-06")
    src2 = identity[1]
    if "Cloudflare" not in src2["observed_result"]:
        fail("SRC-02 must record the Cloudflare redirect/block result")
    if identity[7]["source_id"] != "SRC-08" or identity[7]["limitation_ref"]:
        fail("SRC-08 must be the routed non-limitation review_fw entry")
    check_provenance(identity, SOURCE_IDENTITY)


def check_rules() -> list[str]:
    registry = load_csv(REGISTRY)
    provenance = load_csv(PROVENANCE)
    crosswalk = load_csv(CROSSWALK)
    acceptance = load_csv(ACCEPTANCE)

    manifest_rows = load_csv(MANIFEST)
    manifest_ids: list[str] = []
    for row in manifest_rows:
        manifest_ids.extend(part.strip() for part in row["canonical_ids"].split(";"))
    if len(manifest_rows) != 28 or len(manifest_ids) != 47 or len(set(manifest_ids)) != 47:
        fail("skill manifest does not map 28 skills to 47 unique canonical IDs")
    if set(manifest_ids) != set(row["canonical_id"] for row in registry):
        fail("registry canonical IDs do not match skill manifest canonical IDs")
    if len(registry) != 47:
        fail(f"registry expected 47 rows, found {len(registry)}")
    expected = [row["canonical_id"] for row in registry]
    if len(set(expected)) != 47:
        fail("registry contains duplicate canonical IDs")
    titles = {row["canonical_id"]: row["title"] for row in registry}
    for rows, name in (
        (provenance, PROVENANCE.name),
        (crosswalk, CROSSWALK.name),
        (acceptance, ACCEPTANCE.name),
    ):
        require_order(rows, "canonical_id", expected, name)
        for row in rows:
            if row["title"] != titles[row["canonical_id"]]:
                fail(f"{name}: title mismatch for {row['canonical_id']}")
    valid_limitations = set(EXPECTED_LIMITATIONS)
    for rows, name in (
        (registry, REGISTRY.name),
        (provenance, PROVENANCE.name),
        (acceptance, ACCEPTANCE.name),
    ):
        for row in rows:
            raw_refs = row.get(
                "applicable_known_limitation_refs",
                row.get("known_limitation_refs", ""),
            )
            refs = [ref for ref in raw_refs.split(";") if ref]
            if any(ref not in valid_limitations for ref in refs):
                fail(f"{name}: invalid limitation reference for {row['canonical_id']}")
            if row.get("limitation_refs_basis") != (
                "PASS11_NEW_ANNOTATION_FROM_RECORDED_RULE_LIMITS_AND_163_4_"
                "NOT_HISTORICAL_PASS7D9_COLUMN"
            ):
                fail(f"{name}: limitation reference basis not labeled as new Pass 11")

    require_nonempty(
        registry,
        [
            "canonical_id",
            "title",
            "family",
            "historical_section_32_2_synopsis",
            "normative_definition_locator",
            "provenance_field_used",
            "source_provenance_as_recorded",
            "evidence_labels_as_recorded",
            "editorial_disposition_pass7c7",
            "final_g2_adjudication",
            "provenance_precision",
            "limitation_refs_basis",
        ],
        REGISTRY.name,
    )
    require_nonempty(
        provenance,
        [
            "canonical_id",
            "title",
            "normative_definition_locator",
            "provenance_field_used",
            "source_provenance_as_recorded",
            "evidence_labels_as_recorded",
            "provenance_precision",
            "exact_claim_page_status",
            "limitation_refs_basis",
            "skill_authoring_provenance_rule",
        ],
        PROVENANCE.name,
    )
    require_nonempty(
        crosswalk,
        [
            "canonical_id",
            "title",
            "documentation_baseline",
            "documentation_targets",
            "target_scope_note",
            "pass11_url_verification",
        ],
        CROSSWALK.name,
    )
    require_nonempty(
        acceptance,
        [
            "canonical_id",
            "title",
            "registry_row_present",
            "editorial_disposition_pass7c7",
            "final_g2_adjudication",
            "provenance_row_present",
            "official_documentation_targets_present",
            "limitation_refs_basis",
            "g2_acceptance_status",
            "skill_package_status",
        ],
        ACCEPTANCE.name,
    )

    if Counter(row["provenance_field_used"] for row in registry) != Counter(SECTION_COUNTS):
        fail("registry provenance field/section counts differ from 9/16/18/4")
    if Counter(row["provenance_field_used"] for row in provenance) != Counter(SECTION_COUNTS):
        fail("provenance field/section counts differ from 9/16/18/4")
    for row in registry:
        expected_precision = (
            "EVIDENCE_LINE_AT_RECORDED_PRECISION_NO_SEPARATE_SOURCE_MAP"
            if row["provenance_field_used"].startswith("Evidence line only")
            else "SOURCE_MAP_AT_RECORDED_PRECISION"
        )
        if row["provenance_precision"] != expected_precision:
            fail(f"{row['canonical_id']}: provenance precision mismatch")
    for row in provenance:
        if row["exact_claim_page_status"] != "PARTIAL_NOT_CERTIFIED_COMPLETE":
            fail(f"{row['canonical_id']}: exact claim page status overclaimed")
        if row["provenance_precision"] not in {
            "SOURCE_MAP_AT_RECORDED_PRECISION",
            "EVIDENCE_LINE_AT_RECORDED_PRECISION_NO_SEPARATE_SOURCE_MAP",
        }:
            fail(f"{row['canonical_id']}: unexpected provenance precision")

    final_counts = Counter(row["final_g2_adjudication"] for row in acceptance)
    if final_counts != Counter(EXPECTED_FINAL):
        fail(f"final G2 disposition counts mismatch: {dict(final_counts)}")
    if Counter(row["final_g2_adjudication"] for row in registry) != Counter(EXPECTED_FINAL):
        fail("registry/acceptance final G2 disposition counts disagree")
    expected_acceptance = {
        "APPROVED_WITH_BOUNDARY": "ACCEPTED_WITH_BOUNDARY",
        "APPROVED_AFTER_SCOPE_CORRECTION": "ACCEPTED_AFTER_SCOPE_CORRECTION",
        "APPROVED_WITH_SOURCE_LIMIT": "ACCEPTED_WITH_SOURCE_LIMIT",
    }
    for row in acceptance:
        if (
            row["registry_row_present"] != "YES"
            or row["provenance_row_present"] != "YES"
            or row["official_documentation_targets_present"] != "YES"
        ):
            fail(f"{row['canonical_id']}: acceptance presence flag is not YES")
        if row["g2_acceptance_status"] != expected_acceptance[row["final_g2_adjudication"]]:
            fail(f"{row['canonical_id']}: acceptance status mapping mismatch")
        if row["skill_package_status"] != "DRAFT_NOT_TECHNICALLY_CERTIFIED_G4_OPEN":
            fail(f"{row['canonical_id']}: G4 status misstated")

    by_id = {row["canonical_id"]: row for row in registry}
    core010 = by_id["RUBY-CORE-010"]
    if core010["final_g2_adjudication"] != "APPROVED_AFTER_SCOPE_CORRECTION":
        fail("RUBY-CORE-010 must carry the scope-correction disposition")
    if core010["editorial_disposition_pass7c7"] != "REVISE_SCOPE_THEN_ACCEPT":
        fail("RUBY-CORE-010 editorial disposition mismatch")
    if (
        "retry is excluded from CORE-010 and owned by CORE-011"
        not in core010["adjudicated_scope_note"]
    ):
        fail("RUBY-CORE-010 scope correction does not exclude retry")
    if "`retry`" not in core010["historical_section_32_2_synopsis"]:
        fail("RUBY-CORE-010 historical §32.2 synopsis was not preserved as history")
    core011 = by_id["RUBY-CORE-011"]
    if "retry from a rescue clause" not in core011["adjudicated_scope_note"]:
        fail("RUBY-CORE-011 scope does not own rescue-clause retry semantics")
    if core011["final_g2_adjudication"] != "APPROVED_WITH_BOUNDARY":
        fail("RUBY-CORE-011 final disposition mismatch")
    quality003 = by_id["RUBY-QUALITY-003"]
    if quality003["final_g2_adjudication"] != "APPROVED_WITH_SOURCE_LIMIT":
        fail("RUBY-QUALITY-003 must carry APPROVED_WITH_SOURCE_LIMIT")
    if set(quality003["applicable_known_limitation_refs"].split(";")) != {"LIM-04", "LIM-06"}:
        fail("RUBY-QUALITY-003 must reference LIM-04 and LIM-06")
    if "superseded" not in quality003["pass11_notes"]:
        fail("RUBY-QUALITY-003 must record the current style-guide supersession boundary")

    targets_by_rule: dict[str, list[str]] = {}
    memberships = 0
    for row in crosswalk:
        if "Ruby 4.0" not in row["documentation_baseline"]:
            fail(f"{row['canonical_id']}: documentation baseline is not Ruby 4.0")
        targets = row["documentation_targets"].split(";")
        if not targets or any(not target.strip() for target in targets):
            fail(f"{row['canonical_id']}: empty documentation target")
        targets_by_rule[row["canonical_id"]] = targets
        memberships += len(targets)
        for target in targets:
            if not target.startswith(("https://", "http://")):
                fail(f"{row['canonical_id']}: non-URL target {target}")
            if "docs.ruby-lang.org/en/master" in target:
                fail(f"{row['canonical_id']}: moving master documentation target {target}")
            if "docs.ruby-lang.org/en/" in target and not SOURCE_MAP_REGEX.match(target):
                fail(f"{row['canonical_id']}: Ruby docs target not version-pinned to 4.0: {target}")
    unique_targets = sorted({target for targets in targets_by_rule.values() for target in targets})
    if memberships != EXPECTED_URL_MEMBERSHIPS:
        fail(f"expected {EXPECTED_URL_MEMBERSHIPS} URL memberships, found {memberships}")
    if len(unique_targets) != EXPECTED_URL_COUNT:
        fail(f"expected {EXPECTED_URL_COUNT} unique URL targets, found {len(unique_targets)}")

    sys.path.insert(0, str(HERE))
    import build_pass11_registers as builder

    builder_targets = {cid: list(values) for cid, values in builder.DOC_TARGETS.items()}
    if builder_targets != targets_by_rule:
        fail("crosswalk targets differ from build_pass11_registers.DOC_TARGETS")

    check_provenance(registry, REGISTRY)
    check_provenance(provenance, PROVENANCE)
    check_provenance(crosswalk, CROSSWALK)
    check_provenance(acceptance, ACCEPTANCE)
    return unique_targets


def check_urls(urls: list[str]) -> None:
    failures = []
    for index, url in enumerate(urls, start=1):
        request = urllib.request.Request(
            url,
            headers={"User-Agent": "pass11-validator/1.0"},
        )
        try:
            with urllib.request.urlopen(request, timeout=30) as response:
                status = response.status
                if status != 200:
                    failures.append((url, status))
        except (urllib.error.URLError, TimeoutError, OSError) as error:
            failures.append((url, str(error)))
        if index % 10 == 0 or index == len(urls):
            print(f"checked {index}/{len(urls)} URLs")
    if failures:
        details = "; ".join(f"{url} -> {failure}" for url, failure in failures)
        fail(f"URL verification failed: {details}")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--check-urls",
        action="store_true",
        help="request every crosswalk documentation target and require HTTP 200",
    )
    args = parser.parse_args()

    check_g1()
    check_limitations()
    check_inline_and_identity()
    urls = check_rules()
    print(f"G1 register: 8/8 items (7 approved limitations + 1 routing-only decision)")
    print("Known limitations: 7/7 rows (D-01, D-02, D-03, D-04, D-05, D-07, D-08)")
    print("Inline/source-identity registers: 6 inline boundary rows; 8 source rows")
    print("Rule registers: 47/47 unique canonical IDs across 4 rule registers")
    print("Provenance: 9 §148.3 + 16 §149.3 evidence-only + 18 §150.2 + 4 §151.2")
    print("Final G2 dispositions: 45 WITH_BOUNDARY, 1 AFTER_SCOPE_CORRECTION, 1 WITH_SOURCE_LIMIT")
    print("Documentation crosswalk: 121 memberships, 76 unique version-pinned/qualified URLs")
    print("Provenance labels: all rows declare new Pass 11 registers, not historical recovery")
    if args.check_urls:
        check_urls(urls)
    print("PASS: Pass 11 validation succeeded")


if __name__ == "__main__":
    main()
