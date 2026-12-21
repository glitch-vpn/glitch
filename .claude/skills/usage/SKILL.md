---
name: usage
description: Account for agent work on a Glitch task. Record each run and its outcome in the private usage journal, summarize the task in usage.md, and prepare the public Cost section at close.
---

# Agent usage

The coordinator records its own work and every agent attempt, including reviews, resumed rounds, and attempts that stop early. Use a single long-lived SQLite journal on this machine, outside the checkout and task scratchpads. Keep the task's `usage.md`, runner logs and rate files in private scratch. Place a machine-specific journal path in `AGENTS.local.md` if useful.

## Record a run

Use a unique run ID across tasks and keep it for retries of the same entry. Record the actual CLI, stage, model and effort. Take the round, escalation and finding counts from the handoff or review. Keep the outcome, rework and limit notes short. Use `N/A` for unknown labels and omit unknown numeric fields. Use `0` for a measured zero. A replacement run or a new review round gets its own ID.

Run the Python 3.12 standard-library helper from the checkout. This example records an independent Codex invocation with a dedicated rollout. Replace paths, labels and counts with the observed ones.

```sh
python .claude/skills/usage/usage.py record --journal "<private usage.sqlite3>" --task-dir "<task scratch>" --task B-0000 --run-id B-0000-build-1 --role fullstack --cli codex --stage build --model gpt-model --effort medium --codex "<rollout.jsonl>" --duration-ms 300000 --round 1 --outcome completed
```

- **Codex.** Use the specific run's rollout under the CLI session directory. The helper takes the latest explicit cumulative `token_count`, with cached input counted within input and reasoning counted within output. It counts tool requests in `response_item` events and deduplicates tool IDs. Measure elapsed time at launch and close. The helper keeps only numbers from the last rate-window observation in the interval.
- **Resumed or shared Codex.** Run `python .claude/skills/usage/usage.py snapshot --codex "<rollout.jsonl>"` before and after the task or round. Pass the returned line numbers as `--start` and `--end`. The helper subtracts the cumulative checkpoint at the start and rejects overlaps with another entry from that session. For a fresh dedicated rollout the start is `0`. For a fork, put the start after any inherited events. Take the end after the final usage has been written. If no attributable before/after checkpoints exist, leave the affected metrics `N/A` or supply explicit totals from the runner. Reset counters and missing fields yield `N/A` when their deltas cannot be attributed.
- **Claude Code.** Pass the output from one `--output-format json` or `--output-format stream-json` invocation as `--claude "<result file>"`. The helper reads the single terminal result, adds cache read and cache creation to Claude's uncached input, and uses the result's elapsed duration. Tool calls come from an explicit count or the assistant events in stream output. With result-only JSON, use the reported tool count if available and leave it `N/A` otherwise. If the invocation ended without a result, record the available metrics manually.
- **Manual or hosted runs.** Omit the source flags and pass only measured metrics with `--input-tokens`, `--output-tokens`, `--cache-read-tokens`, `--cache-write-tokens`, `--reasoning-tokens`, `--tool-calls` and `--duration-ms`. Input is the combined input including cache and output includes reasoning. Manual figures may also fill gaps in a parsed run. Correcting a Claude cache count requires the corrected total input including both cache counts. In a shared session with an aggregate that includes child agents, record that aggregate once and leave overlapping measurements `N/A` on their role rows. For interleaved tasks with no separable counters, leave task-level token figures `N/A`.

Optional flags include `--round`, `--escalations`, `--findings`, `--blocking-findings`, `--rework`, `--details`, and `--limit-note`. Run `record --help` for the full list. For an invocation with one rate schedule, a `--rates` file can give USD per million tokens by category (`uncached_input_tokens`, `cache_read_tokens`, `cache_write_tokens`, `output_tokens`). The helper leaves the estimate `N/A` if any needed price or token count is unknown. The estimate is an API equivalent. Use the provider's bill for actual charges.

The helper adds an entry to the journal and rebuilds the task's `usage.md` from its rows. An identical retry is safe. A run ID with different data is rejected. The private totals cover all runs, each CLI and stage, and the attempts marked with `--rework`. Each sum shows how many runs supplied the metric. Limit observations include explicit notes and measured windows. A measured change needs observations from the same pool and reset window, and can include other concurrent work on that pool. A fresh rollout's first reading can follow the first turn. Its delta covers only the observed interval. Track daily caps from the first reading of the day in the same pool and reset window. Never add overlapping deltas. Keep prompts, messages, credentials, full limit messages, and transcript paths out of notes.

## Close

```sh
python .claude/skills/usage/usage.py public --journal "<private usage.sqlite3>" --task B-0000
```

Use this `## Cost` section in the authorized task close. It contains the role, tooling, token and tool counts, elapsed minutes, rounds, escalations, finding counts and outcome for each run. Keep `usage.md`, the journal, rate and limit observations, and private notes local. Review the labels before posting.

## Test the helper

```sh
python -B -m unittest discover -s .claude/skills/usage
```
