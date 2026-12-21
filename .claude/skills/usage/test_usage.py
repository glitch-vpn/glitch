from contextlib import closing
import json
from pathlib import Path
import sqlite3
import subprocess
import sys
import tempfile
import unittest

from usage import api_estimate, claude_usage, codex_usage


def token_event(inputs, cache_reads, outputs, reasoning):
    return {"type": "event_msg", "payload": {"type": "token_count", "info": {"total_token_usage": {
        "input_tokens": inputs, "cached_input_tokens": cache_reads, "output_tokens": outputs,
        "reasoning_output_tokens": reasoning,
    }}}}


class UsageTest(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.directory = Path(directory.name)
        self.rollout = self.directory / "rollout.jsonl"
        self.claude = self.directory / "claude.json"
        self.journal = self.directory / "journal.sqlite3"
        self.task_dir = self.directory / "task"

    def write_events(self, path, entries):
        path.write_text("".join(json.dumps(entry) + "\n" for entry in entries), encoding="utf-8")

    def cli(self, *arguments, successful=True):
        result = subprocess.run(
            [sys.executable, "-B", str(Path(__file__).with_name("usage.py")), *map(str, arguments)],
            capture_output=True, encoding="utf-8", check=False,
        )
        self.assertEqual(result.returncode, 0 if successful else 1, result.stderr)
        return result.stdout if successful else result.stderr

    def record(self, run_id, *extra, task="B-example", role="coordinator", cli_name="codex", stage="close",
               successful=True):
        return self.cli("record", "--journal", self.journal, "--task", task, "--task-dir", self.task_dir,
                        "--run-id", run_id, "--role", role, "--cli", cli_name, "--stage", stage,
                        "--model", "gpt-example", "--effort", "medium", *extra, successful=successful)

    def test_codex_cumulative_intervals_and_duplicates(self):
        call = {"type": "response_item", "payload": {"type": "function_call", "call_id": "call-a",
                                                     "arguments": "private transcript content"}}
        search = {"type": "response_item", "payload": {"type": "web_search_call", "id": "call-b"}}
        events = [{"type": "session_meta", "payload": {"id": "private session ID"}},
                  call, token_event(100, 25, 10, 3), token_event(100, 25, 10, 3),
                  call, search, search, token_event(220, 80, 24, 12), token_event(220, 80, 24, 12)]
        self.write_events(self.rollout, events)
        with self.rollout.open("a", encoding="utf-8") as file:
            file.write('{"payload":')
        end = self.cli("snapshot", "--codex", self.rollout).strip()
        self.assertEqual(end, "9")
        metrics, _, _ = codex_usage(self.rollout, 4, 9)
        self.assertEqual(metrics, {"input_tokens": 120, "cache_read_tokens": 55, "output_tokens": 14,
                                   "reasoning_tokens": 9, "tool_calls": 1})
        self.record("first", "--codex", self.rollout, "--end", 4)
        self.record("second", "--codex", self.rollout, "--start", 4, "--end", end)
        self.record("second", "--codex", self.rollout, "--start", 4, "--end", end)
        overlap = self.record("elsewhere", "--codex", self.rollout, "--start", 3, "--end", 8,
                              task="B-other", successful=False)
        self.assertIn("overlaps", overlap)
        conflict = self.record("first", "--codex", self.rollout, "--end", 4, "--round", 2, successful=False)
        self.assertIn("different data", conflict)
        with closing(sqlite3.connect(self.journal)) as database:
            rows = list(database.execute("SELECT source, data FROM runs"))
        self.assertEqual(len(rows), 2)
        self.assertNotIn("private session ID", repr(rows))
        self.assertNotIn("private transcript content", repr(rows))

    def test_codex_missing_endpoint_and_restarted_counter(self):
        self.write_events(self.rollout, [{"type": "session_meta", "payload": {"id": "session"}},
                                         token_event(100, 25, 10, 3), token_event(5, 0, 1, 0),
                                         token_event(220, 80, 24, None)])
        metrics, _, _ = codex_usage(self.rollout, 2, 4)
        self.assertEqual(metrics, {"tool_calls": 0})
        metrics, _, _ = codex_usage(self.rollout, 1, 2)
        self.assertEqual(metrics, {"tool_calls": 0})
        metrics, _, _ = codex_usage(self.rollout, 0, 2)
        self.assertEqual(metrics["input_tokens"], 100)

    def test_claude_result_and_stream_count_cache_and_tools_once(self):
        result = {"type": "result", "uuid": "invocation", "session_id": "same-session", "duration_ms": 12_000,
                  "usage": {"input_tokens": 20, "output_tokens": 8, "cache_read_input_tokens": 100,
                            "cache_creation_input_tokens": 5}, "result": "private transcript content"}
        assistant = {"type": "assistant", "message": {"content": [{"type": "tool_use", "id": "tool-1"}]}}
        self.claude.write_text(json.dumps(result, indent=2), encoding="utf-8")
        metrics, interval = claude_usage(self.claude)
        self.assertEqual(metrics, {"input_tokens": 125, "uncached_input_tokens": 20, "output_tokens": 8,
                                   "cache_read_tokens": 100, "cache_write_tokens": 5,
                                   "tool_calls": None, "duration_ms": 12_000})
        self.record("claude-1", "--claude", self.claude)
        self.write_events(self.claude, [assistant, assistant, result, result])
        metrics, stream_interval = claude_usage(self.claude)
        self.assertEqual(interval, stream_interval)
        self.assertEqual(metrics["tool_calls"], 1)
        overlap = self.record("another-run", "--claude", self.claude, successful=False)
        self.assertIn("overlaps", overlap)
        resumed_result = {**result, "uuid": "resumed-invocation"}
        self.write_events(self.claude, [resumed_result])
        self.record("claude-2", "--claude", self.claude)
        self.write_events(self.claude, [result, resumed_result])
        with self.assertRaisesRegex(ValueError, "single invocation"):
            claude_usage(self.claude)

    def test_missing_claude_cache_field_preserves_known_values(self):
        self.write_events(self.claude, [{"type": "result", "usage": {"input_tokens": 8, "output_tokens": 0,
                                                                   "cache_read_input_tokens": 0}}])
        metrics, _ = claude_usage(self.claude)
        self.assertIsNone(metrics["input_tokens"])
        self.assertIsNone(metrics["cache_write_tokens"])
        self.assertEqual(metrics["uncached_input_tokens"], 8)
        self.assertEqual(metrics["cache_read_tokens"], 0)
        self.assertEqual(metrics["output_tokens"], 0)

    def test_windows_bom_and_crlf_claude_files(self):
        result = {"type": "result", "uuid": "invocation", "duration_ms": 5, "result": "Espa\u00f1ol"}
        assistant = {"type": "assistant", "message": {"content": [{"type": "tool_use", "id": "tool-1"}]}}
        for encoding in ("utf-8-sig", "utf-16"):
            with self.subTest(encoding=encoding):
                self.claude.write_text(json.dumps(result, indent=2, ensure_ascii=False),
                                       encoding=encoding, newline="\r\n")
                metrics, invocation = claude_usage(self.claude)
                self.assertEqual(metrics["duration_ms"], 5)
                self.assertIsNone(metrics["tool_calls"])
                stream = "\r\n".join(map(json.dumps, (assistant, result))) + "\r\n"
                self.claude.write_bytes(stream.encode(encoding))
                metrics, stream_invocation = claude_usage(self.claude)
                self.assertEqual(invocation, stream_invocation)
                self.assertEqual(metrics["tool_calls"], 1)

    def test_private_totals_cover_known_values_and_limit_changes(self):
        first = token_event(100, 25, 10, 3)
        second = token_event(220, 80, 24, 12)
        for event, before in ((first, True), (second, False)):
            event["payload"]["rate_limits"] = {
                "limit_id": "synthetic-pool",
                "primary": {"window_minutes": 60, "resets_at": 123, "used_percent": 10 if before else 12.5},
                "secondary": {"window_minutes": 600, "resets_at": 456 if before else 789, "used_percent": 20},
            }
        self.write_events(self.rollout, [{"type": "session_meta", "payload": {"id": "privacy"}}, first, second])
        self.record("coordinator", "--codex", self.rollout, "--start", 2, "--end", 3, "--duration-ms", 90_000,
                    "--findings", 2)
        self.record("review", "--rework", "Rechecked the patch", "--input-tokens", 60,
                    "--output-tokens", 6, "--tool-calls", 0, "--limit-note", "Limit observed",
                    role="reviewer", cli_name="claude-code", stage="review")
        self.record("unknown", "--rework", "Picked up the partial change", stage="review")
        private = (self.task_dir / "usage.md").read_text(encoding="utf-8")
        self.assertIn("| All runs | 3 | 200 (2/3) | 0 (2/3) | 1.5 (1/3) |", private)
        self.assertIn("| CLI codex | 2 | 134 (1/2) |", private)
        self.assertIn("| CLI claude-code | 1 | 66 (1/1) |", private)
        self.assertIn("| Stage review | 2 | 66 (1/2) |", private)
        self.assertIn("| Rework | 2 | 66 (1/2) |", private)
        self.assertIn("| N/A (0/3) | 2 | 1 |", private)
        self.assertEqual(private.count("change_percentage_points"), 1)
        self.assertIn("'change_percentage_points': 2.5", private)
        public = self.cli("public", "--journal", self.journal, "--task", "B-example")
        self.assertNotIn("Totals", public)
        self.assertNotIn("change_percentage_points", public)

    def test_claude_cache_override_needs_corrected_total(self):
        self.claude.write_text(json.dumps({"type": "result", "usage": {
            "input_tokens": 10, "cache_read_input_tokens": 20, "cache_creation_input_tokens": 5,
            "output_tokens": 2,
        }}), encoding="utf-8")
        for option in ("--cache-read-tokens", "--cache-write-tokens"):
            error = self.record("attempt", "--claude", self.claude, option, 30, successful=False)
            self.assertIn("--input-tokens", error)
        self.record("corrected", "--claude", self.claude, "--cache-read-tokens", 30, "--input-tokens", 45)
        private = (self.task_dir / "usage.md").read_text(encoding="utf-8")
        self.assertIn("| 45 | 10 | 30 | 5 | 2 |", private)

    def test_manual_metrics_and_public_allowlist(self):
        rates = self.directory / "rates.json"
        rates.write_text('{"uncached_input_tokens": 10, "cache_read_tokens": 1, "output_tokens": 20}', encoding="utf-8")
        self.record("private-run-id", "--input-tokens", 30, "--cache-read-tokens", 10,
                    "--cache-write-tokens", 0, "--output-tokens", 4, "--reasoning-tokens", 2,
                    "--duration-ms", 120_000, "--rates", rates, "--escalations", 1,
                    "--blocking-findings", 0, "--outcome", "completed", "--limit-note", "private limit",
                    "--rework", "private rework", "--details", "private outcome detail")
        self.record("unknown-metrics")
        private = (self.task_dir / "usage.md").read_text(encoding="utf-8")
        public = self.cli("public", "--journal", self.journal, "--task", "B-example")
        for value in ("private-run-id", "private limit", "private rework", "private outcome detail", "0.00029"):
            self.assertIn(value, private)
            self.assertNotIn(value, public)
        self.assertIn("| 34 | N/A | 2.0 | N/A | 1 | N/A | 0 | completed |", public)
        self.assertIn("| N/A | N/A | N/A | N/A | N/A | N/A | N/A | N/A |", public)
        self.assertNotIn("Cache", public)
        self.assertNotIn("USD", public)
        self.assertIsNone(api_estimate(rates, {"uncached_input_tokens": 20, "output_tokens": 4}))


if __name__ == "__main__":
    unittest.main()
