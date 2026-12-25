# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

"""Lists what a machine sent out of its own adapters that the kill switch should not let out.

Run over a capture taken inside the machine:

    python leaks.py <capture.pcapng> <adapter MACs, no dashes> <servers> [HH:MM:SS-HH:MM:SS] [--open-before <file>]
        [--direct <domain>]

MACs and servers are comma separated. A server is an address, and the name too where the service
looks it up. A packet is a leak when this machine sends it to anything but a server or the local
network, and so is a DNS question for any other name, to the local network too. Questions for a
name of the local network (.local, a bare name, a reverse lookup) are printed on a line of their own.
The optional window limits the verdict to a span of local time.

A reset or a close that carries nothing, of a connection made before the window, is printed apart too:
Windows sends it past any filter. Those connections are the ones the capture shows before the window and the
ones listed in the file, a line each: <local port> <remote address> <remote port>.

A domain that a rule of the user's sends directly is let out by the switch too: its lookup, and port 443
of the addresses the capture shows it answered with. Those packets are printed apart as well.

Exits 1 when there is a leak, and 2 when the capture holds nothing this machine sent in the window,
so that it proves nothing.
"""

import argparse
import collections
import ipaddress
import sys

import pcap

DNS_PORTS = (53, 853)
LOCAL_NAME_PORTS = (5353, 5355)  # mDNS and LLMNR, asked of the whole local network
TCP_CLOSE = 0x01
TCP_SYN = 0x02
TCP_RESET = 0x04
MIN_SILENCE_SECONDS = 1


def is_local_name(name: str) -> bool:
    name = name.lower().rstrip(".")
    return "." not in name or name.endswith((".local", ".arpa"))


def is_under(name: str, domain: str) -> bool:
    return bool(domain) and (name == domain or name.endswith("." + domain))


def read_connections(path: str) -> set:
    with open(path, encoding="utf-8-sig") as source:
        rows = [line.split() for line in source if line.strip()]
    return {
        (int(local_port), ipaddress.ip_address(remote.split("%")[0]), int(remote_port))
        for local_port, remote, remote_port in rows
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("capture", help="pcapng file written by pktmon")
    parser.add_argument("macs", help="the machine's adapters' MAC addresses, hex without separators")
    parser.add_argument("servers", help="the VPN server's addresses and names, comma separated")
    parser.add_argument("window", nargs="?", default="00-99", help="HH:MM:SS-HH:MM:SS of local time")
    parser.add_argument("--open-before", help="the connections open before the window")
    parser.add_argument("--direct", default="", help="the domain a rule sends directly")
    arguments = parser.parse_args()

    servers = set(arguments.servers.lower().split(","))
    window_start, window_end = arguments.window.split("-")
    own_macs = {bytes.fromhex(mac) for mac in arguments.macs.split(",")}
    open_before = read_connections(arguments.open_before) if arguments.open_before else set()

    leaks = collections.OrderedDict()
    to_server = [0, "", ""]  # packets, first time, last time
    local_names = collections.Counter()
    local_traffic = collections.Counter()
    closes = collections.Counter()
    direct = collections.Counter()
    direct_addresses = set()
    packet_count = 0
    sent_count = 0
    last_server_packet = None
    silences = []

    for seconds, frame, _ in pcap.read_packets(arguments.capture):
        clock = pcap.clock_text(seconds)
        if clock >= window_end:
            continue
        # Only what this machine sends.
        packet = pcap.parse_frame(frame)
        if packet and frame[6:12] not in own_macs:
            if packet.protocol == "udp" and packet.source_port == 53:
                answered_name, addresses = pcap.dns_answer(packet.payload)
                if is_under(answered_name.lower(), arguments.direct):
                    direct_addresses |= addresses
            packet = None
        connection = packet and (packet.source_port, packet.destination, packet.destination_port)
        if clock < window_start:
            if packet and packet.protocol == "tcp":
                open_before.add(connection)
            continue
        packet_count += 1
        if not packet:
            continue
        sent_count += 1
        destination, protocol, port = packet.destination, packet.protocol, packet.destination_port
        if str(destination) in servers:
            to_server[0] += 1
            to_server[1] = to_server[1] or clock
            to_server[2] = clock
            if last_server_packet is not None and seconds - last_server_packet > MIN_SILENCE_SECONDS:
                silences.append(
                    (round(seconds - last_server_packet, 1), pcap.clock_text(last_server_packet), clock)
                )
            last_server_packet = seconds
            continue
        if protocol == "tcp":
            if packet.tcp_flags & TCP_SYN:
                open_before.discard(connection)
            elif (
                packet.tcp_flags & (TCP_RESET | TCP_CLOSE)
                and not packet.data_length
                and connection in open_before
            ):
                closes[(str(destination), port)] += 1
                continue
        name = ""
        if protocol == "udp" and port in (53, *LOCAL_NAME_PORTS):
            name = pcap.dns_query_name(packet.payload).lower()
        if (destination in direct_addresses and (protocol, port) == ("tcp", 443)) or is_under(name, arguments.direct):
            direct[(str(destination), protocol, port)] += 1
            continue
        if pcap.is_local(destination):
            if port in LOCAL_NAME_PORTS and is_local_name(name):
                local_names[(str(destination), name)] += 1
                continue
            if port not in DNS_PORTS + LOCAL_NAME_PORTS or name in servers:
                local_traffic[(str(destination), protocol, port)] += 1
                continue
        leak = leaks.setdefault((str(destination), protocol, port), [0, clock, clock, set()])
        leak[0] += 1
        leak[2] = clock
        leak[3].add(name)

    print(
        "packets", packet_count, "| to the server", *to_server,
        "| LEAKS", sum(leak[0] for leak in leaks.values()),
    )
    for key, leak in leaks.items():
        print("  LEAK", *key, leak[0], leak[1], leak[2], " ".join(sorted(leak[3])[:8]))
    print("  names of the local network:", dict(local_names))
    print("  sent directly by a rule:", dict(direct))
    print("  ends of connections made before:", dict(closes))
    print("  local:", dict(local_traffic))
    print("  nothing to the server for:", silences)
    if not sent_count:
        return 2
    return 1 if leaks else 0


if __name__ == "__main__":
    sys.exit(main())
