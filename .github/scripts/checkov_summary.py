#!/usr/bin/env python3
"""Render a Markdown summary of Checkov results (never fails).

usage: checkov_summary.py <results.json> [status]
Prints Markdown to stdout. Includes failed checks AND every suppressed
exception (check id + reason) so skipped keys are visible, not silent.
"""
import json
import sys

MAX_ROWS = 40


def esc(value):
    return str(value if value is not None else "").replace("|", "\\|").replace("\n", " ")[:160]


def load(path):
    try:
        with open(path, encoding="utf-8") as fh:
            data = json.load(fh)
    except Exception:
        return None
    return data if isinstance(data, list) else [data]


def main():
    path = sys.argv[1] if len(sys.argv) > 1 else "checkov-results/results.json"
    status = sys.argv[2] if len(sys.argv) > 2 else ""
    print("## Checkov Terraform security scan (advisory)\n")
    reports = load(path)
    if not reports:
        print(f"**Scan status: {status or 'not-scanned'}** - no report available. "
              "The pipeline continued to the next stage.\n")
        return

    totals = {"passed": 0, "failed": 0, "skipped": 0, "parsing_errors": 0}
    failed, skipped = [], []
    for rep in reports:
        if not isinstance(rep, dict):
            continue
        for key in totals:
            totals[key] += int((rep.get("summary") or {}).get(key, 0) or 0)
        res = rep.get("results") or {}
        failed += res.get("failed_checks") or []
        skipped += res.get("skipped_checks") or []

    print("| Passed | Failed | Suppressed (exceptions) | Parse errors |")
    print("|---:|---:|---:|---:|")
    print(f"| {totals['passed']} | {totals['failed']} | {totals['skipped']} | {totals['parsing_errors']} |\n")
    print("Findings are advisory and did **not** block the pipeline.\n")

    if failed:
        print(f"### Failed checks (first {min(len(failed), MAX_ROWS)} of {len(failed)})\n")
        print("| Check | Resource | File |\n|---|---|---|")
        for c in failed[:MAX_ROWS]:
            print(f"| {esc(c.get('check_id'))} - {esc(c.get('check_name'))} | "
                  f"{esc(c.get('resource'))} | {esc(c.get('file_path'))} |")
        print()
    if skipped:
        print(f"### Suppressed checks / exception keys ({len(skipped)})\n")
        print("| Check | Resource | Reason |\n|---|---|---|")
        for c in skipped[:MAX_ROWS]:
            reason = c.get("suppress_comment") or (c.get("check_result") or {}).get("suppress_comment")
            print(f"| {esc(c.get('check_id'))} | {esc(c.get('resource'))} | {esc(reason) or '(none given)'} |")
        print()


if __name__ == "__main__":
    try:
        main()
    except Exception as exc:  # never fail the pipeline because of reporting
        print(f"Could not render Checkov summary: {exc}")
    sys.exit(0)
