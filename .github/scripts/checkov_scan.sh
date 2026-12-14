#!/usr/bin/env bash
# Advisory Checkov scan of a Terraform directory.
#
# CONTRACT: this script ALWAYS exits 0. Whether Checkov is missing, crashes,
# finds nothing to scan, or finds vulnerabilities, the pipeline moves on to the
# next stage. The outcome is exposed as the step output "status":
#   scanned | skipped | not-scanned
#
# Exceptions ("skip keys") are honoured automatically by Checkov:
#   * inline:  #checkov:skip=CKV_AWS_18:reason   (inside the resource block)
#   * config:  .checkov.yaml / .checkov.yml in the repo root (skip-check: [...])
# Everything that was suppressed is listed in the report by checkov_summary.py.
set +e
set -u

TF_DIR="${1:-terraform}"
OUT_DIR="${2:-checkov-results}"
mkdir -p "$OUT_DIR"

emit() { [ -n "${GITHUB_OUTPUT:-}" ] && echo "$1=$2" >> "$GITHUB_OUTPUT"; }
finish() { emit status "$1"; echo "Checkov status: $1"; exit 0; }
valid_json() { [ -s "$1" ] && python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$1" 2>/dev/null; }

if [ ! -d "$TF_DIR" ]; then
  echo "::warning title=Checkov skipped::Directory '$TF_DIR' not found - nothing to scan, continuing."
  finish skipped
fi
if [ -z "$(find "$TF_DIR" -type f -name '*.tf' -print -quit 2>/dev/null)" ]; then
  echo "::warning title=Checkov skipped::No .tf files under '$TF_DIR' - continuing."
  finish skipped
fi
if ! command -v checkov >/dev/null 2>&1; then
  echo "::warning title=Checkov not scanned::Checkov is not installed - continuing without the scan."
  finish not-scanned
fi

# Attempt 1: console + JSON + SARIF (one output path per format - a mismatch crashes Checkov).
checkov -d "$TF_DIR" --framework terraform --soft-fail --quiet --skip-download \
  -o cli -o json -o sarif \
  --output-file-path "console,$OUT_DIR/results.json,$OUT_DIR/results.sarif"
echo "Checkov attempt 1 exit code: $?"

# Attempt 2 (fallback): plain JSON only, in case SARIF/CLI rendering crashed.
if ! valid_json "$OUT_DIR/results.json"; then
  echo "::warning title=Checkov retry::First attempt produced no valid report - retrying with JSON only."
  rm -f "$OUT_DIR/results.json" "$OUT_DIR/results.sarif"
  checkov -d "$TF_DIR" --framework terraform --soft-fail --quiet --skip-download \
    -o json --output-file-path "$OUT_DIR/results.json"
  echo "Checkov attempt 2 exit code: $?"
fi

if valid_json "$OUT_DIR/results.json"; then
  finish scanned
fi
echo "::warning title=Checkov not scanned::Checkov did not produce a report - continuing to the next stage."
finish not-scanned
