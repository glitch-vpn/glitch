# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

"""Summarises the probe's log (client.cs) as runs of ok and fail per probe.

Run on the host, over the log the probe wrote inside the walk machine:

    python timeline.py <log>

Each probe prints its runs with their first and last time. The HTTPS probe's run is named by the
"exit-" tag it saw, which tells the tunnel's exit from the direct way. The last line lists every
stretch longer than a second in which no probe passed.
"""

import argparse
import collections

MAX_RUNS_PER_PROBE = 40
MIN_GAP_SECONDS = 1


def seconds_of_day(clock: str) -> float:
    hours, minutes, seconds = clock.split(":")
    return int(hours) * 3600 + int(minutes) * 60 + float(seconds)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("log", help="the log client.exe wrote")
    arguments = parser.parse_args()

    with open(arguments.log) as source:
        rows = [fields for fields in (line.split() for line in source) if len(fields) == 5]

    attempts_by_probe = collections.OrderedDict()
    for clock, probe, result, detail, _ in rows:
        state = detail if probe == "https" and result == "ok" else result
        attempts_by_probe.setdefault(probe, []).append((clock, state))

    for probe, attempts in attempts_by_probe.items():
        print("##", probe)
        runs = []  # [state, first time, last time, attempts]
        for clock, state in attempts:
            if runs and runs[-1][0] == state:
                runs[-1][2] = clock
                runs[-1][3] += 1
            else:
                runs.append([state, clock, clock, 1])
        for state, first, last, count in runs[:MAX_RUNS_PER_PROBE]:
            duration = seconds_of_day(last) - seconds_of_day(first)
            print("  %-12s %s - %s  n=%d  %.1fs" % (state, first, last, count, duration))

    passes = sorted(
        (seconds_of_day(clock), clock) for clock, _, result, _, _ in rows if result == "ok"
    )
    gaps = [
        (round(after[0] - before[0], 1), before[1], after[1])
        for before, after in zip(passes, passes[1:])
        if after[0] - before[0] > MIN_GAP_SECONDS
    ]
    print("## nothing passed for (s):", gaps)


if __name__ == "__main__":
    main()
