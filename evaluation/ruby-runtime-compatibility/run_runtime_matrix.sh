#!/usr/bin/env bash
# Pass 7E4: local G3 acceptance runner.
# Run this on the user's machine after provisioning exact MRI Ruby targets.
# PASS7E4_OUTPUT_DIR is required and must name a new or empty directory so
# existing certification evidence cannot be overwritten.
set -uo pipefail

HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if [[ -z "${PASS7E4_OUTPUT_DIR:-}" || -z "${PASS7E4_OUTPUT_DIR//[[:space:]]/}" ]]; then
  printf 'ERROR: PASS7E4_OUTPUT_DIR is required; refusing implicit default output directory.\n' >&2
  printf 'Usage: PASS7E4_OUTPUT_DIR=/path/to/fresh-or-empty-dir %s\n' "$0" >&2
  exit 64
fi

SUITE_TIMEOUT_SECONDS="${PASS7E4_SUITE_TIMEOUT_SECONDS:-120}"
if [[ ! "$SUITE_TIMEOUT_SECONDS" =~ ^[0-9]+([.][0-9]+)?$ ]] || [[ "$SUITE_TIMEOUT_SECONDS" =~ ^0+([.]0+)?$ ]]; then
  printf 'ERROR: PASS7E4_SUITE_TIMEOUT_SECONDS must be a positive number of seconds.\n' >&2
  exit 64
fi
if ! command -v timeout >/dev/null 2>&1; then
  printf 'ERROR: timeout command is required for bounded suite execution.\n' >&2
  exit 69
fi

# Strip trailing slashes (except "/") so bash -L checks the symlink itself, not its target.
OUT="$PASS7E4_OUTPUT_DIR"
while [[ "$OUT" != "/" && "$OUT" == */ ]]; do
  OUT="${OUT%/}"
done
if [[ -L "$OUT" ]]; then
  printf 'ERROR: PASS7E4_OUTPUT_DIR must not be a symlink: %s\n' "$OUT" >&2
  exit 73
fi
if [[ -e "$OUT" ]]; then
  if [[ ! -d "$OUT" ]]; then
    printf 'ERROR: PASS7E4_OUTPUT_DIR exists and is not a directory: %s\n' "$OUT" >&2
    exit 73
  fi
  if ! first_entry="$(find "$OUT" -mindepth 1 -maxdepth 1 -print -quit)"; then
    printf 'ERROR: cannot inspect PASS7E4_OUTPUT_DIR: %s\n' "$OUT" >&2
    exit 73
  fi
  if [[ -n "$first_entry" ]]; then
    printf 'ERROR: PASS7E4_OUTPUT_DIR must be new or empty; refusing to overwrite existing evidence: %s\n' "$OUT" >&2
    exit 73
  fi
else
  if ! mkdir -p -- "$OUT"; then
    printf 'ERROR: cannot create PASS7E4_OUTPUT_DIR: %s\n' "$OUT" >&2
    exit 73
  fi
fi

CSV="$OUT/runtime_results.csv"
SUMMARY="$OUT/summary.txt"
JSON="$OUT/summary.json"

printf 'runtime,suite,status,exit_code,version,log\n' > "$CSV"
: > "$SUMMARY"

SUITES=(
  "security_runtime_smoke.rb"
  "core_object_semantics_smoke.rb"
  "callables_data_io_smoke.rb"
  "quality_tooling_smoke.rb"
  "cross_version_contracts.rb"
  "security_controls_smoke.rb"
)

resolve_binary() {
  local requested="$1"
  if [[ "$requested" == */* ]]; then
    [[ -x "$requested" ]] && { printf '%s' "$requested"; return 0; }
    return 1
  fi
  command -v "$requested" 2>/dev/null
}

overall_fail=0
overall_blocked=0
total_suites=0
passed_suites=0
failed_suites=0
blocked_suites=0

run_runtime() {
  local target="$1" requested="$2" binary version suite log status rc
  if ! binary="$(resolve_binary "$requested")"; then
    printf '%s: BLOCKED — executable not found: %s\n' "$target" "$requested" | tee -a "$SUMMARY"
    for suite in "${SUITES[@]}"; do
      log="$OUT/${target}_$(basename "${suite%.rb}").log"
      printf 'BLOCKED: runtime executable unavailable\n' > "$log"
      printf '%s,%s,BLOCKED,,,%s\n' "$target" "$suite" "$log" >> "$CSV"
      blocked_suites=$((blocked_suites + 1))
      total_suites=$((total_suites + 1))
    done
    overall_blocked=1
    return
  fi

  version="$("$binary" -e 'print RUBY_VERSION' 2>/dev/null || true)"
  if [[ "$version" != "$target" ]]; then
    printf '%s: FAIL — expected exact %s, got %s\n' "$target" "$target" "${version:-UNKNOWN}" | tee -a "$SUMMARY"
    for suite in "${SUITES[@]}"; do
      log="$OUT/${target}_$(basename "${suite%.rb}").log"
      printf 'FAIL: exact runtime mismatch; expected %s, observed %s\n' "$target" "${version:-UNKNOWN}" > "$log"
      printf '%s,%s,FAIL,VERSION_MISMATCH,%s,%s\n' "$target" "$suite" "${version:-UNKNOWN}" "$log" >> "$CSV"
      failed_suites=$((failed_suites + 1))
      total_suites=$((total_suites + 1))
    done
    overall_fail=1
    return
  fi

  local bindir
  bindir="$(dirname -- "$binary")"
  printf '%s: runtime detected (%s)\n' "$target" "$version" | tee -a "$SUMMARY"
  for suite in "${SUITES[@]}"; do
    log="$OUT/${target}_$(basename "${suite%.rb}").log"
    total_suites=$((total_suites + 1))
    # Clear caller Ruby/gem env so target interpreter and its bundled gems are isolated.
    # Bound each suite in wall-clock time; timeout terminates the suite process group.
    if timeout --signal=TERM --kill-after=5 "$SUITE_TIMEOUT_SECONDS" \
        env -u GEM_HOME -u GEM_PATH -u MY_RUBY_HOME -u RUBY_VERSION -u IRBRC \
        PATH="$bindir:/usr/local/bin:/usr/bin:/bin" \
        PASS7E2_EXPECTED_VERSION="$target" \
        "$binary" "$HERE/$suite" >"$log" 2>&1; then
      status="PASS"; rc=0
      passed_suites=$((passed_suites + 1))
    else
      rc=$?
      status="FAIL"
      failed_suites=$((failed_suites + 1))
      overall_fail=1
      if [[ $rc -eq 124 ]]; then
        printf '\nTIMEOUT: suite exceeded %s seconds\n' "$SUITE_TIMEOUT_SECONDS" >> "$log"
      fi
    fi
    printf '%s,%s,%s,%s,%s,%s\n' "$target" "$suite" "$status" "$rc" "$version" "$log" >> "$CSV"
    printf '  %-48s %s (exit %s)\n' "$suite" "$status" "$rc" | tee -a "$SUMMARY"
  done
}

RUBY_4010_BIN="${RUBY_4010_BIN:-ruby-4.0.10}"
RUBY_410_BIN="${RUBY_410_BIN:-ruby-4.1.0}"

run_runtime "4.0.10" "$RUBY_4010_BIN"
run_runtime "4.1.0" "$RUBY_410_BIN"

{
  echo
  echo "Suite totals: total=$total_suites pass=$passed_suites fail=$failed_suites blocked=$blocked_suites"
  if [[ "$overall_fail" -ne 0 ]]; then
    echo "G3_MATRIX=FAIL"
  elif [[ "$overall_blocked" -ne 0 ]]; then
    echo "G3_MATRIX=BLOCKED"
  else
    echo "G3_MATRIX=RUNTIME_SUITE_PASS_REQUIRES_REVIEW"
  fi
} | tee -a "$SUMMARY"

python3 - "$CSV" "$JSON" "$SUMMARY" <<'PY'
import csv, json, sys
csv_path, json_path, summary_path = sys.argv[1:]
with open(csv_path, newline='', encoding='utf-8') as f:
    rows = list(csv.DictReader(f))
counts = {}
for row in rows:
    counts[row['status']] = counts.get(row['status'], 0) + 1
payload = {
    "runner": "Pass 7E4",
    "results_csv": csv_path,
    "summary_txt": summary_path,
    "counts_by_status": counts,
    "certification_claim": False,
    "note": "Passing test suites are necessary but not sufficient for G3; security residuals and evidence review remain."
}
with open(json_path, "w", encoding="utf-8") as f:
    json.dump(payload, f, indent=2)
    f.write("\n")
PY

if [[ "$overall_fail" -ne 0 ]]; then exit 1; fi
if [[ "$overall_blocked" -ne 0 ]]; then exit 2; fi
exit 0
