# Log Analyzer

## Overview

A Python script that analyzes log files and produces:

1. **Count of entries per log level** (INFO, WARN, ERROR, DEBUG, etc.)
2. **Top 5 most frequent ERROR messages**
3. **Time gaps > 5 minutes** between consecutive entries (potential downtime indicators)

## Usage

```bash
# Text output (default)
python log_analyzer.py sample.log

# JSON output
python log_analyzer.py sample.log --format json

# Help
python log_analyzer.py --help
```

## Expected Log Format

Each line must match:

```
YYYY-MM-DD HH:MM:SS LEVEL message text
```

Example:

```
2025-03-15 08:00:01 INFO  Application starting up
2025-03-15 08:03:00 ERROR Database connection refused: timeout after 30s
```

Supported levels: `DEBUG`, `INFO`, `WARN`, `WARNING`, `ERROR`, `CRITICAL`, `FATAL`.

## Sample Output

```
============================================================
LOG ANALYSIS REPORT
============================================================

--- Entries per log level ---
  INFO       30
  ERROR      12
  WARN       6
  DEBUG      1

--- Top 5 most frequent ERROR messages ---
  1. [5x] Database connection refused: timeout after 30s
  2. [3x] Unexpected null value in user.email field
  3. [2x] Failed to process request: service unavailable
  4. [2x] TLS certificate expiring in 7 days

--- Time gaps > 5 minutes (potential downtime) ---
  2025-03-15T08:21:05  →  2025-03-15T08:30:00  (8.9 min)
```

## Requirements

- Python 3.10+ (no external dependencies)
