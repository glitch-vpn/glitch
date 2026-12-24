# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

"""Lists what a machine sent out of its own adapter that the kill switch should not let out.

Run on the host, over a capture taken inside the walk machine:

    python leaks.py <capture.pcapng> <adapter MAC, no dashes> <server address[,address]> [HH:MM:SS-HH:MM:SS]

A packet is a leak when this machine sends it to anything but a VPN server or the local network, and
a DNS question for a probe's name counts even when it goes to the local resolver. Questions for other
names to the local resolver (the service looking the server up) are printed on a line of their own,
and so are bare resets: Windows sends one when it closes a connection made before the switch went on.
The optional window limits the capture to a span of local time. Exits 1 when there is a leak,
and 2 when the capture holds nothing this machine sent, so that it proves nothing.
"""

import argparse
import collections
import sys

import pcap

PROBE_NAME_SUFFIXES = ("example.com", "example.org", "sslip.io", "cloudflare.com")
DNS_PORT = 53
TCP_RESET = 0x04
MIN_SILENCE_SECONDS = 1


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("capture", help="pcapng file written by pktmon")
    parser.add_argument("mac", help="the machine's adapter MAC address, hex without separators")
    parser.add_argument("servers", help="the VPN server's addresses, comma separated")
    parser.add_argument("window", nargs="?", default="00-99", help="HH:MM:SS-HH:MM:SS of local time")
    arguments = parser.parse_args()

    server_addresses = set(arguments.servers.split(","))
    window_start, window_end = arguments.window.split("-")
    own_mac = bytes.fromhex(arguments.mac)

    leaks = collections.OrderedDict()
    to_server = [0, "", ""]  # packets, first time, last time
    lookups_of_other_names = collections.Counter()
    local_traffic = collections.Counter()
    resets = collections.Counter()
    packet_count = 0
    sent_count = 0
    last_server_packet = None
    silences = []

    for seconds, frame, _ in pcap.read_packets(arguments.capture):
        clock = pcap.clock_text(seconds)
        if not window_start <= clock < window_end:
            continue
        packet_count += 1
        parsed = pcap.parse_frame(frame)
        if not parsed:
            continue
        source, destination, protocol, _, port, tcp_flags, payload = parsed
        # Only what this machine sends.
        if not pcap.is_local(source) or frame[6:12] != own_mac:
            continue
        sent_count += 1
        if str(destination) in server_addresses:
            to_server[0] += 1
            to_server[1] = to_server[1] or clock
            to_server[2] = clock
            if last_server_packet is not None and seconds - last_server_packet > MIN_SILENCE_SECONDS:
                silences.append(
                    (round(seconds - last_server_packet, 1), pcap.clock_text(last_server_packet), clock)
                )
            last_server_packet = seconds
            continue
        if port == DNS_PORT and protocol in ("udp", "tcp"):
            name = pcap.dns_query_name(payload, True) if protocol == "udp" else "tcp"
            if pcap.is_local(destination) and not name.endswith(PROBE_NAME_SUFFIXES):
                lookups_of_other_names[(str(destination), name)] += 1
                continue
        elif pcap.is_local(destination):
            local_traffic[(str(destination), protocol, port)] += 1
            continue
        elif protocol == "tcp" and tcp_flags and tcp_flags & TCP_RESET:
            resets[(str(destination), port)] += 1
            continue
        leak = leaks.setdefault((str(destination), protocol, port), [0, clock, clock, set()])
        leak[0] += 1
        leak[2] = clock
        if port == DNS_PORT:
            leak[3].add(name)

    print(
        "packets", packet_count, "| to the server", *to_server,
        "| LEAKS", sum(leak[0] for leak in leaks.values()),
    )
    for key, leak in leaks.items():
        print("  LEAK", *key, leak[0], leak[1], leak[2], " ".join(sorted(leak[3])[:8]))
    print("  dns to the local resolver, not the probes:", dict(lookups_of_other_names))
    print("  resets:", dict(resets))
    print("  local:", dict(local_traffic))
    print("  nothing to the server for:", silences)
    if not sent_count:
        return 2
    return 1 if leaks else 0


if __name__ == "__main__":
    sys.exit(main())
