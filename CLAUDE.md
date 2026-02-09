# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

A Ruby CLI application that visualizes how many weeks of life you've lived and how many remain, displayed as an 80-row × 52-column ASCII grid. Uses Dutch language for all user-facing text. Zero external dependencies — pure Ruby stdlib only.

## Running

```bash
ruby life_weeks.rb
# or directly (has shebang)
./life_weeks.rb
```

The program prompts for a birthdate in DD-MM-YYYY format and displays colored terminal output. Type `exit` or `quit` to close.

## Syntax Check

```bash
ruby -c life_weeks.rb
```

There is no test suite, linter, or build step configured.

## Architecture

Single-file application (`life_weeks.rb`, ~330 lines) organized into these sections:

- **Constants** — Life expectancy (80 years), retirement age (67 years 9 months, Dutch standard), weeks per year
- **Colors module** — ANSI escape codes for terminal coloring (green=lived, yellow=current, gray=working, light_gray=retirement)
- **Input validation** — `parse_birthdate` validates DD-MM-YYYY with bounds checking; `get_birthdate_from_user` runs the input loop
- **Calculations** — `calculate_life_stats` returns a hash with weeks lived/remaining, retirement breakdown, percentage, and current age
- **Display** — Four output functions: text stats summary, the year×week grid, a symbol legend, and a progress bar
- **Main** — Orchestrates the flow: welcome banner → input → calculate → display

Grid symbols: `●` lived, `◐` current week, `○` remaining. Each row is one year of life.
