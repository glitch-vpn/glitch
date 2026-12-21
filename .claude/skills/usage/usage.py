"""Record local agent usage from explicit CLI events and run notes."""

import argparse
from codecs import BOM_UTF16_BE, BOM_UTF16_LE
from contextlib import closing
from datetime import datetime, timezone
from decimal import Decimal, InvalidOperation
from hashlib import sha256
from io import TextIOWrapper
import json
import os
from pathlib import Path
import re
import sqlite3
from tempfile import NamedTemporaryFile


CODEX_TOKENS = {
    "input_tokens": "input_tokens",
    "output_tokens": "output_tokens",
    "cache_read_tokens": "cached_input_tokens",
    "reasoning_tokens": "reasoning_output_tokens",
}
METRICS = (*CODEX_TOKENS, "cache_write_tokens", "tool_calls", "duration_ms")
TOOL_ITEMS = {
    "function_call", "custom_tool_call", "local_shell_call", "shell_call",
    "web_search_call", "image_generation_call", "computer_call", "mcp_call",
}
OUTCOMES = ("completed", "partial", "failed", "stopped", "blocked", "skipped", "N/A")


def count(value):
    return value if type(value) is int and value >= 0 else None


def mapping(value):
    return value if isinstance(value, dict) else {}


def digest(value):
    data = json.dumps(value, sort_keys=True, ensure_ascii=True, separators=(",", ":"))
    return sha256(data.encode()).hexdigest()


def events(path, end=None):
    with path.open("rb") as source:
        # Windows PowerShell can write redirected streams as UTF-16 with a BOM.
        prefix = source.peek(2)[:2]
        lines = TextIOWrapper(source, encoding="utf-16") if prefix in (BOM_UTF16_BE, BOM_UTF16_LE) else source
        for line_number, line in enumerate(lines, 1):
            if end is not None and line_number > end:
                break
            if not line.strip():
                continue
            try:
                event = json.loads(line)
            except (UnicodeDecodeError, json.JSONDecodeError):
                if line[-1:] in (b"\n", "\n"):
                    raise ValueError(f"Invalid event at line {line_number}.") from None
                break  # An active writer can leave a partial final event.
            if not isinstance(event, dict):
                raise ValueError(f"Expected an event object at line {line_number}.")
            yield line_number, event


def codex_usage(path, start, end):
    session = None
    baseline, latest = {}, {}
    reset, earlier_calls, calls = set(), set(), set()
    last_line = 0
    initial_limits, final_limits = {}, {}
    initial_pool, final_pool = None, None
    for line_number, event in events(path, end):
        last_line = line_number
        payload = mapping(event.get("payload"))
        if event.get("type") == "session_meta" and isinstance(payload.get("id"), str):
            if session is None:
                session = payload["id"]
            elif session != payload["id"]:
                raise ValueError("Expected a rollout for a single Codex session.")
        if event.get("type") == "event_msg" and payload.get("type") == "token_count":
            totals = mapping(mapping(payload.get("info")).get("total_token_usage"))
            snapshot = {name: value for name, field in CODEX_TOKENS.items()
                        if (value := count(totals.get(field))) is not None}
            if snapshot:
                if line_number <= start:
                    baseline = snapshot
                else:
                    previous = latest or baseline
                    reset.update(name for name, value in snapshot.items() if value < previous.get(name, value))
                    latest = snapshot
            if isinstance(payload.get("rate_limits"), dict):
                limits = codex_limits(payload["rate_limits"])
                pool = payload["rate_limits"].get("limit_id")
                if limits and (line_number <= start or not initial_limits):
                    initial_limits, initial_pool = limits, pool
                if limits and line_number > start:
                    final_limits, final_pool = limits, pool
        if event.get("type") == "response_item" and payload.get("type") in TOOL_ITEMS:
            call = payload.get("call_id") or payload.get("id")
            target = earlier_calls if line_number <= start else calls
            target.add(call if isinstance(call, str) else line_number)
    end = last_line if end is None else end
    if not session:
        raise ValueError("No Codex session ID. Use the rollout file or record manual metrics.")
    if not start < end <= last_line:
        raise ValueError("Codex boundaries must select a nonempty interval of complete events.")
    metrics = {
        name: value - baseline.get(name, 0)
        for name, value in latest.items()
        if name not in reset and (start == 0 or name in baseline) and value >= baseline.get(name, 0)
    }
    metrics["tool_calls"] = len(calls - earlier_calls) if calls or latest else None
    if final_limits is not initial_limits and initial_pool and initial_pool == final_pool:
        for name, after in final_limits.items():
            before = initial_limits.get(name, {})
            if ("used_percent" in before and "used_percent" in after
                    and all(key in before and before[key] == after.get(key)
                            for key in ("resets_at", "window_minutes"))):
                after["change_percentage_points"] = round(after["used_percent"] - before["used_percent"], 2)
    return metrics, ("codex:" + digest(session), start, end), final_limits


def codex_limits(rate_limits):
    windows = {}
    for name in ("primary", "secondary"):
        window = mapping(rate_limits.get(name))
        fields = {key: window[key] for key in ("resets_at", "window_minutes")
                  if count(window.get(key)) is not None}
        percent = window.get("used_percent")
        if type(percent) in (int, float) and 0 <= percent <= 100:
            fields["used_percent"] = percent
        if fields:
            windows[name] = fields
    return windows


def claude_usage(path):
    try:
        result = json.loads(path.read_bytes())
    except (UnicodeDecodeError, json.JSONDecodeError):
        result = None
    if isinstance(result, dict):
        entries = [result]
    elif isinstance(result, list):
        entries = result
    else:
        entries = (event for _, event in events(path))
    result, calls, assistant_seen = None, set(), False
    for entry in entries:
        event = mapping(entry)
        if event.get("type") == "result":
            if result is not None and event != result:
                raise ValueError("Claude input must contain a single invocation result.")
            result = event
        if event.get("type") == "assistant":
            content = mapping(event.get("message")).get("content")
            if isinstance(content, list):
                assistant_seen = True
                for item in content:
                    if (isinstance(item, dict) and item.get("type") == "tool_use"
                            and isinstance(item.get("id"), str)):
                        calls.add(item["id"])
    if result is None:
        raise ValueError("No Claude result event. Record unavailable metrics manually.")
    usage = mapping(result.get("usage"))
    uncached = count(usage.get("input_tokens"))
    cache_read = count(usage.get("cache_read_input_tokens"))
    cache_write = count(usage.get("cache_creation_input_tokens"))
    inputs = (uncached, cache_read, cache_write)
    tool_calls = count(result.get("num_tool_calls"))
    metrics = {
        "input_tokens": sum(inputs) if None not in inputs else None,
        "uncached_input_tokens": uncached,
        "output_tokens": count(usage.get("output_tokens")),
        "cache_read_tokens": cache_read,
        "cache_write_tokens": cache_write,
        "tool_calls": len(calls) if tool_calls is None and assistant_seen else tool_calls,
        "duration_ms": count(result.get("duration_ms")),
    }
    invocation = result.get("uuid") or result
    return metrics, ("claude:" + digest(invocation), 0, 1)


def api_estimate(path, metrics):
    rates = mapping(json.loads(path.read_bytes()))
    categories = ("uncached_input_tokens", "cache_read_tokens", "cache_write_tokens", "output_tokens")
    prices = {}
    for category in categories:
        if category in rates:
            try:
                price = Decimal(str(rates[category]))
            except InvalidOperation:
                raise ValueError(f"Invalid rate for {category}.") from None
            if not price.is_finite() or price < 0:
                raise ValueError(f"Invalid rate for {category}.")
            prices[category] = price
    amount = Decimal(0)
    for category in categories:
        tokens = metrics.get(category)
        if tokens is None or (tokens > 0 and category not in prices):
            return None
        amount += tokens * prices.get(category, 0)
    return str(amount / 1_000_000)


def display(value):
    if value is None:
        return "N/A"
    return str(value).replace("|", "&#124;").replace("\r", " ").replace("\n", " ")


def total_tokens(run):
    inputs, outputs = run.get("input_tokens"), run.get("output_tokens")
    return inputs + outputs if inputs is not None and outputs is not None else None


def minutes(duration_ms):
    return round(duration_ms / 60_000, 2) if duration_ms is not None else None


def markdown_table(columns, rows):
    return ["| " + " | ".join(map(display, row)) + " |"
            for row in (columns, ["---"] * len(columns), *rows)]


def private_totals(runs):
    def subtotal(values, format_total=str):
        known = [value for value in values if value is not None]
        amount = format_total(sum(known)) if known else "N/A"
        return f"{amount} ({len(known)}/{len(values)})"

    groups = [("All runs", runs)]
    for key, title in (("cli", "CLI"), ("stage", "Stage")):
        buckets = {}
        for run in runs:
            buckets.setdefault(run[key], []).append(run)
        groups.extend((f"{title} {name}", group) for name, group in sorted(buckets.items()))
    groups.append(("Rework", [run for run in runs if run.get("rework")]))

    rows = []
    for scope, group in groups:
        estimates = [Decimal(value) if (value := run.get("api_estimate_usd")) is not None else None for run in group]
        limit_runs = sum(bool(run.get("limits")) for run in group)
        comparable_runs = sum(any("change_percentage_points" in mapping(window)
                                  for window in mapping(run.get("limits")).values()) for run in group)
        row = [scope, len(group), subtotal([total_tokens(run) for run in group]),
               subtotal([run.get("tool_calls") for run in group]),
               subtotal([run.get("duration_ms") for run in group], minutes)]
        row += [subtotal([run.get(metric) for run in group]) for metric in ("escalations", "findings", "blocking_findings")]
        row += [subtotal(estimates, lambda amount: format(amount, "f")), limit_runs, comparable_runs]
        rows.append(row)
    columns = ["Scope", "Runs", "Tokens", "Tool calls", "Agent-minutes", "Escalations", "Findings", "Blocking",
               "API-equivalent USD", "Limit observations", "Comparable limits"]
    return ["## Totals", "", "Sums use known values with coverage shown as (known/recorded runs). "
            "Agent-minutes add elapsed time across runs. Limit columns count runs with observations and comparable "
            "changes. Individual changes are in percentage points.", "", *markdown_table(columns, rows)]


def report(runs, private=False):
    columns = ["Role", "CLI", "Stage", "Model", "Effort", "Tokens", "Tool calls",
               "Minutes", "Round", "Escalations", "Findings", "Blocking", "Outcome"]
    if private:
        columns += ["Run", "Source", "Input", "Uncached input", "Cache read", "Cache write", "Output", "Reasoning",
                    "API-equivalent USD", "Limits observed", "Rework", "Details"]
    lines = ["# Usage" if private else "## Cost", ""]
    rows = []
    for run in runs:
        cells = [run[key] for key in ("role", "cli", "stage", "model", "effort")]
        cells += [total_tokens(run), run.get("tool_calls"), minutes(run.get("duration_ms"))]
        cells += [run.get(key) for key in ("round", "escalations", "findings", "blocking_findings", "outcome")]
        if private:
            cells += [run.get(key) for key in (
                "run_id", "source", "input_tokens", "uncached_input_tokens", "cache_read_tokens", "cache_write_tokens",
                "output_tokens", "reasoning_tokens", "api_estimate_usd", "limits", "rework", "details")]
        rows.append(cells)
    if private:
        lines.extend([*private_totals(runs), "", "## Runs", ""])
    lines.extend(markdown_table(columns, rows))
    return "\n".join(lines) + "\n"


def task_runs(database, task):
    rows = database.execute("SELECT data FROM runs WHERE task = ? ORDER BY rowid", (task,))
    return [json.loads(data) for (data,) in rows]


def write_report(path, body):
    path.parent.mkdir(parents=True, exist_ok=True)
    with NamedTemporaryFile(dir=path.parent, mode="w", encoding="utf-8", newline="\n", delete=False) as file:
        temporary = Path(file.name)
        file.write(body)
    try:
        os.replace(temporary, path)
    finally:
        temporary.unlink(missing_ok=True)


def record(args):
    output = args.task_dir / "usage.md"
    paths = [path.resolve() for path in (args.journal, output, args.codex, args.claude, args.rates) if path]
    if len(paths) != len(set(paths)):
        raise ValueError("Use distinct paths for the journal, report, input, and rates.")
    metrics, source_interval, limits = {}, (None, 0, 0), {}
    if args.codex:
        metrics, source_interval, limits = codex_usage(args.codex, args.start or 0, args.end)
        source = "Codex rollout"
    elif args.claude:
        if args.input_tokens is None and (args.cache_read_tokens is not None or args.cache_write_tokens is not None):
            raise ValueError("Claude cache overrides require --input-tokens including the corrected cache.")
        metrics, source_interval = claude_usage(args.claude)
        source = "Claude result"
    else:
        source = "Manual"
    for metric in METRICS:
        if (value := getattr(args, metric)) is not None:
            metrics[metric] = value
        else:
            metrics.setdefault(metric, None)
    # Codex has no separate cache-write category in its input total or rates.
    cache_write = metrics["cache_write_tokens"]
    if args.codex and cache_write is None:
        cache_write = 0
    if not args.claude or any(getattr(args, name) is not None for name in (
            "input_tokens", "cache_read_tokens", "cache_write_tokens")):
        inputs = metrics["input_tokens"]
        cache_read = metrics["cache_read_tokens"]
        if inputs is not None and sum(value for value in (cache_read, cache_write) if value is not None) > inputs:
            raise ValueError("Cache tokens exceed input tokens.")
        metrics["uncached_input_tokens"] = (
            inputs - cache_read - cache_write if None not in (inputs, cache_read, cache_write) else None
        )
    if (metrics["reasoning_tokens"] is not None and metrics["output_tokens"] is not None
            and metrics["reasoning_tokens"] > metrics["output_tokens"]):
        raise ValueError("Reasoning tokens exceed output tokens.")
    estimate = api_estimate(args.rates, {**metrics, "cache_write_tokens": cache_write}) if args.rates else None
    metadata = ("run_id", "role", "cli", "stage", "model", "effort", "round", "escalations",
                "findings", "blocking_findings", "outcome", "rework", "details")
    run = {key: getattr(args, key) for key in metadata}
    run.update(metrics, source=source, api_estimate_usd=estimate,
               limits={**limits, **({"note": args.limit_note} if args.limit_note else {})} or None)
    save(args.journal, output, args.task, args.run_id, source_interval, run)


def save(journal, output, task, run_id, interval, run):
    journal.parent.mkdir(parents=True, exist_ok=True)
    source, start, end = interval
    with closing(sqlite3.connect(journal)) as database, database:
        database.execute("BEGIN IMMEDIATE")
        database.execute("""CREATE TABLE IF NOT EXISTS runs (
            id TEXT PRIMARY KEY, task TEXT NOT NULL, source TEXT, start INTEGER, end INTEGER,
            recorded_at TEXT NOT NULL, data TEXT NOT NULL)""")
        data = json.dumps(run, sort_keys=True)
        existing = database.execute("SELECT task, source, start, end, data FROM runs WHERE id = ?", (run_id,)).fetchone()
        if existing and existing != (task, source, start, end, data):
            raise ValueError("Run ID already recorded with different data.")
        if not existing:
            overlap = database.execute(
                "SELECT 1 FROM runs WHERE source = ? AND start < ? AND end > ?", (source, end, start)
            ).fetchone()
            if overlap:
                raise ValueError("Source overlaps a run already in the journal.")
            database.execute("INSERT INTO runs VALUES (?, ?, ?, ?, ?, ?, ?)",
                             (run_id, task, source, start, end, datetime.now(timezone.utc).isoformat(), data))
        write_report(output, report(task_runs(database, task), private=True))


def nonnegative(value):
    number = int(value)
    if number < 0:
        raise argparse.ArgumentTypeError("Expected a nonnegative integer.")
    return number


def label(value):
    if value != "N/A" and not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9._+@-]{0,127}", value):
        raise argparse.ArgumentTypeError("Expected a short role, stage, model, CLI, effort, or ID label.")
    return value


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    snapshot = commands.add_parser("snapshot", help="Print the last complete line number in a Codex rollout.")
    snapshot.add_argument("--codex", required=True, type=Path)
    public = commands.add_parser("public", help="Print the nonfinancial Cost section for a task.")
    entry = commands.add_parser("record", help="Record one invocation or session interval.")
    for command in (entry, public):
        command.add_argument("--journal", required=True, type=Path)
        command.add_argument("--task", required=True, type=label)
    entry.add_argument("--task-dir", required=True, type=Path)
    for field in ("run-id", "role", "cli", "stage", "model", "effort"):
        entry.add_argument("--" + field, required=True, type=label)
    sources = entry.add_mutually_exclusive_group()
    sources.add_argument("--codex", type=Path)
    sources.add_argument("--claude", type=Path)
    for field in (*METRICS, "start", "end", "round", "escalations", "findings", "blocking_findings"):
        entry.add_argument("--" + field.replace("_", "-"), type=nonnegative)
    entry.add_argument("--outcome", choices=OUTCOMES, default="N/A")
    for field in ("limit-note", "rework", "details"):
        entry.add_argument("--" + field)
    entry.add_argument("--rates", type=Path)
    args = parser.parse_args()
    try:
        if args.command == "snapshot":
            print(max((line for line, _ in events(args.codex)), default=0))
        elif args.command == "public":
            with closing(sqlite3.connect(args.journal.resolve().as_uri() + "?mode=ro", uri=True)) as database:
                runs = task_runs(database, args.task)
            if not runs:
                raise ValueError("No runs recorded for this task.")
            print(report(runs), end="")
        else:
            if args.codex is None and (args.start is not None or args.end is not None):
                raise ValueError("Boundaries require a Codex rollout.")
            record(args)
    except (OSError, ValueError, sqlite3.Error) as error:
        parser.exit(1, f"usage: {error}\n")


if __name__ == "__main__":
    main()
