#!/usr/bin/env python3
"""
Log Analyzer
============
Parses a log file and produces:
  1. Count of entries per log level (INFO, WARN, ERROR, DEBUG, etc.).
  2. Top 5 most frequent ERROR messages.
  3. Time gaps > 5 minutes between consecutive log entries (potential downtime).

Usage:
  python log_analyzer.py <logfile> [--format text|json]
  python log_analyzer.py --help

Expected log format (one entry per line):
  2025-03-15 10:23:45 INFO  Application started successfully
  2025-03-15 10:23:46 ERROR Database connection refused: timeout after 30s
"""

import argparse
import json
import re
import sys
from collections import Counter
from datetime import datetime, timedelta
from typing import NamedTuple


# ---------------------------------------------------------------------------
# Data structures
# ---------------------------------------------------------------------------
class LogEntry(NamedTuple):
    timestamp: datetime
    level: str
    message: str


# ---------------------------------------------------------------------------
# Regex for common log format:  YYYY-MM-DD HH:MM:SS LEVEL message…
# ---------------------------------------------------------------------------
LOG_PATTERN = re.compile(
    r"^(\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2})\s+"  # timestamp
    r"(DEBUG|INFO|WARN|WARNING|ERROR|CRITICAL|FATAL)\s+"  # level
    r"(.+)$",                                              # message
    re.IGNORECASE,
)

TIMESTAMP_FORMAT = "%Y-%m-%d %H:%M:%S"
GAP_THRESHOLD = timedelta(minutes=5)


# ---------------------------------------------------------------------------
# Parsing
# ---------------------------------------------------------------------------
def parse_log_file(path: str) -> list[LogEntry]:
    """Read a log file and return a list of parsed LogEntry objects."""
    entries: list[LogEntry] = []
    with open(path, "r", encoding="utf-8") as fh:
        for lineno, raw_line in enumerate(fh, start=1):
            line = raw_line.strip()
            if not line:
                continue
            match = LOG_PATTERN.match(line)
            if not match:
                # Skip malformed lines silently
                continue
            ts_str, level, message = match.groups()
            try:
                ts = datetime.strptime(ts_str, TIMESTAMP_FORMAT)
            except ValueError:
                continue
            entries.append(LogEntry(timestamp=ts, level=level.upper(), message=message))
    return entries


# ---------------------------------------------------------------------------
# Analysis helpers
# ---------------------------------------------------------------------------
def count_by_level(entries: list[LogEntry]) -> dict[str, int]:
    """Count log entries per level."""
    counter: Counter = Counter()
    for e in entries:
        # Normalise WARNING → WARN for consistency
        level = "WARN" if e.level == "WARNING" else e.level
        counter[level] += 1
    return dict(counter.most_common())


def top_errors(entries: list[LogEntry], n: int = 5) -> list[tuple[str, int]]:
    """Return the top-N most frequent ERROR messages."""
    error_messages = [e.message for e in entries if e.level in ("ERROR", "CRITICAL", "FATAL")]
    return Counter(error_messages).most_common(n)


def find_time_gaps(entries: list[LogEntry], threshold: timedelta = GAP_THRESHOLD) -> list[dict]:
    """Find consecutive entries whose timestamps differ by more than *threshold*."""
    gaps = []
    for i in range(1, len(entries)):
        delta = entries[i].timestamp - entries[i - 1].timestamp
        if delta > threshold:
            gaps.append({
                "from": entries[i - 1].timestamp.isoformat(),
                "to": entries[i].timestamp.isoformat(),
                "gap_seconds": delta.total_seconds(),
            })
    return gaps


# ---------------------------------------------------------------------------
# Output formatters
# ---------------------------------------------------------------------------
def format_text(level_counts, errors, gaps) -> str:
    """Human-readable text output."""
    lines = []
    lines.append("=" * 60)
    lines.append("LOG ANALYSIS REPORT")
    lines.append("=" * 60)

    lines.append("\n--- Entries per log level ---")
    for level, count in level_counts.items():
        lines.append(f"  {level:<10} {count}")

    lines.append("\n--- Top 5 most frequent ERROR messages ---")
    if errors:
        for i, (msg, count) in enumerate(errors, start=1):
            lines.append(f"  {i}. [{count}x] {msg}")
    else:
        lines.append("  (no errors found)")

    lines.append("\n--- Time gaps > 5 minutes (potential downtime) ---")
    if gaps:
        for g in gaps:
            minutes = g["gap_seconds"] / 60
            lines.append(f"  {g['from']}  →  {g['to']}  ({minutes:.1f} min)")
    else:
        lines.append("  (no significant gaps detected)")

    lines.append("")
    return "\n".join(lines)


def format_json(level_counts, errors, gaps) -> str:
    """JSON output."""
    data = {
        "level_counts": level_counts,
        "top_errors": [{"message": msg, "count": cnt} for msg, cnt in errors],
        "time_gaps": gaps,
    }
    return json.dumps(data, indent=2)


# ---------------------------------------------------------------------------
# CLI
# ---------------------------------------------------------------------------
def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Analyze a log file: counts per level, top errors, and time gaps.",
    )
    parser.add_argument("logfile", help="Path to the log file to analyze.")
    parser.add_argument(
        "--format",
        choices=["text", "json"],
        default="text",
        help="Output format (default: text).",
    )
    return parser


def main() -> int:
    parser = build_parser()
    args = parser.parse_args()

    try:
        entries = parse_log_file(args.logfile)
    except FileNotFoundError:
        print(f"Error: file not found: {args.logfile}", file=sys.stderr)
        return 1
    except PermissionError:
        print(f"Error: permission denied: {args.logfile}", file=sys.stderr)
        return 1

    if not entries:
        print("Warning: no valid log entries found.", file=sys.stderr)
        return 0

    level_counts = count_by_level(entries)
    errors = top_errors(entries)
    gaps = find_time_gaps(entries)

    if args.format == "json":
        print(format_json(level_counts, errors, gaps))
    else:
        print(format_text(level_counts, errors, gaps))

    return 0


if __name__ == "__main__":
    sys.exit(main())
