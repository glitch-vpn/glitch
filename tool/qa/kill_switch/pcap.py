# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

"""Reads the packet captures pktmon writes (pcapng), for leaks.py.

A module, not a program: `import pcap`. It yields the captured packets with their times and splits
an Ethernet frame into addresses, protocol, ports and payload.
"""

import datetime
import ipaddress
import struct
from collections.abc import Iterator
from typing import NamedTuple

PCAPNG_INTERFACE_BLOCK = 1
PCAPNG_ENHANCED_PACKET_BLOCK = 6
OPTION_TIMESTAMP_RESOLUTION = 9

# What the kill switch lets stay on the local network: private, link-local, multicast and
# broadcast ranges, and their IPv6 counterparts.
LOCAL_NETWORKS = [
    ipaddress.ip_network(text)
    for text in (
        "10.0.0.0/8",
        "172.16.0.0/12",
        "192.168.0.0/16",
        "169.254.0.0/16",
        "224.0.0.0/4",
        "255.255.255.255/32",
        "0.0.0.0/32",
        "fe80::/10",
        "fc00::/7",
        "ff00::/8",
        "::/128",
    )
]

PROTOCOL_NAMES = {6: "tcp", 17: "udp", 1: "icmp", 58: "icmp6", 2: "igmp"}


def read_blocks(path: str) -> Iterator[tuple[int, bytes]]:
    """Yields (block type, block body) for each pcapng block of the file."""
    with open(path, "rb") as source:
        data = source.read()
    offset = 0
    while offset + 12 <= len(data):
        block_type, block_length = struct.unpack_from("<II", data, offset)
        if block_length < 12:
            break
        yield block_type, data[offset + 8 : offset + block_length - 4]
        offset += block_length


def read_packets(path: str) -> Iterator[tuple[float, bytes, int]]:
    """Yields (seconds since the epoch, captured bytes, original length) per packet."""
    ticks_per_second = 10**6
    for block_type, body in read_blocks(path):
        if block_type == PCAPNG_INTERFACE_BLOCK:
            offset = 8
            while offset + 4 <= len(body):
                code, length = struct.unpack_from("<HH", body, offset)
                if code == 0:
                    break
                if code == OPTION_TIMESTAMP_RESOLUTION:
                    resolution = body[offset + 4]
                    if resolution & 128:
                        ticks_per_second = 2 ** (resolution & 127)
                    else:
                        ticks_per_second = 10**resolution
                offset += 4 + (length + 3) // 4 * 4
        if block_type == PCAPNG_ENHANCED_PACKET_BLOCK:
            _, high, low, captured, original = struct.unpack_from("<IIIII", body, 0)
            yield ((high << 32) | low) / ticks_per_second, body[20 : 20 + captured], original


def is_local(address: ipaddress.IPv4Address | ipaddress.IPv6Address) -> bool:
    return any(
        address in network
        for network in LOCAL_NETWORKS
        if network.version == address.version
    )


class Packet(NamedTuple):
    source: ipaddress.IPv4Address | ipaddress.IPv6Address
    destination: ipaddress.IPv4Address | ipaddress.IPv6Address
    protocol: str
    source_port: int  # 0 for a protocol without ports, as the next one
    destination_port: int
    tcp_flags: int
    payload: bytes  # from the UDP or TCP header on, as far as it was captured
    data_length: int  # what TCP carried, whether it was captured or not


def parse_frame(frame: bytes) -> Packet | None:
    """None for a frame that is not IPv4 or IPv6."""
    if len(frame) < 34:
        return None
    ether_type = struct.unpack_from(">H", frame, 12)[0]
    if ether_type == 0x800:
        header_length = (frame[14] & 15) * 4
        protocol = frame[23]
        source = ipaddress.ip_address(frame[26:30])
        destination = ipaddress.ip_address(frame[30:34])
        payload_offset = 14 + header_length
        end = 14 + struct.unpack_from(">H", frame, 16)[0]
    elif ether_type == 0x86DD:
        protocol = frame[20]
        source = ipaddress.ip_address(frame[22:38])
        destination = ipaddress.ip_address(frame[38:54])
        payload_offset = 54
        end = 54 + struct.unpack_from(">H", frame, 18)[0]
    else:
        return None
    source_port = destination_port = tcp_flags = data_length = 0
    if protocol in (6, 17) and len(frame) >= payload_offset + 4:
        source_port, destination_port = struct.unpack_from(">HH", frame, payload_offset)
    if protocol == 6 and len(frame) > payload_offset + 13:
        tcp_flags = frame[payload_offset + 13]
        data_length = end - payload_offset - (frame[payload_offset + 12] >> 4) * 4
    return Packet(
        source,
        destination,
        PROTOCOL_NAMES.get(protocol, str(protocol)),
        source_port,
        destination_port,
        tcp_flags,
        frame[payload_offset:],
        data_length,
    )


def clock_text(seconds: float) -> str:
    """The local time of day as HH:MM:SS.mmm, which compares as text."""
    return datetime.datetime.fromtimestamp(seconds).strftime("%H:%M:%S.%f")[:-3]


def dns_query_name(payload: bytes) -> str:
    """The first question's name of a DNS message over UDP, or "?" when it does not parse."""
    try:
        index = 8 + 12
        labels = []
        while payload[index]:
            labels.append(payload[index + 1 : index + 1 + payload[index]].decode())
            index += payload[index] + 1
        return ".".join(labels)
    except Exception:
        return "?"


def dns_answer(payload: bytes) -> tuple[str, set]:
    """The name a DNS answer over UDP is for, and the addresses it gives."""
    message = payload[8:]
    addresses = set()

    def after_name(index: int) -> int:
        while message[index]:
            if message[index] >= 0xC0:
                return index + 2
            index += message[index] + 1
        return index + 1

    try:
        index = after_name(12) + 4
        for _ in range(struct.unpack_from(">H", message, 6)[0]):
            index = after_name(index)
            kind, _, _, length = struct.unpack_from(">HHIH", message, index)
            index += 10
            if kind in (1, 28) and len(message) >= index + length:
                addresses.add(ipaddress.ip_address(message[index : index + length]))
            index += length
    except (IndexError, struct.error):
        pass  # Cut short by the capture: the addresses before the cut stand.
    return dns_query_name(payload), addresses
