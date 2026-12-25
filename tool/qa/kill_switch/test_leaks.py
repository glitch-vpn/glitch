# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

"""What leaks.py takes for a leak: python tool/qa/kill_switch/test_leaks.py"""

import contextlib
import io
import ipaddress
import os
import struct
import sys
import tempfile
import unittest
from unittest import mock

import leaks

OWN_MAC = "70a8a524e976"
OWN = "10.1.0.37"
OWN_IPV6 = "2001:db8::2"
SYN, CLOSE, RESET, PUSH = 0x02, 0x11, 0x14, 0x18


def frame(destination, protocol, port, *, source=None, source_port=50000, flags=PUSH, data=b"", mac=OWN_MAC):
    to = ipaddress.ip_address(destination)
    sender = ipaddress.ip_address(source or (OWN if to.version == 4 else OWN_IPV6))
    if protocol == 6:
        segment = struct.pack(">HHIIBBHHH", source_port, port, 0, 0, 5 << 4, flags, 0, 0, 0) + data
    else:
        segment = struct.pack(">HHHH", source_port, port, 8 + len(data), 0) + data
    if to.version == 4:
        header = struct.pack(">BBHHHBBH", 0x45, 0, 20 + len(segment), 0, 0, 64, protocol, 0)
        ether_type = 0x800
    else:
        header = struct.pack(">IHBB", 6 << 28, len(segment), protocol, 64)
        ether_type = 0x86DD
    ethernet = bytes.fromhex("123456789abc" + mac) + struct.pack(">H", ether_type)
    # Ethernet's own padding is no data.
    return (ethernet + header + sender.packed + to.packed + segment).ljust(60, b"\0")


def question(name):
    labels = b"".join(bytes([len(label)]) + label.encode() for label in name.split("."))
    return bytes(12) + labels + bytes([0, 0, 1, 0, 1])


class Leaks(unittest.TestCase):
    def verdict(self, *frames, before=(), listed="", servers="203.0.113.9", direct=""):
        """The exit code and the output, over a window that starts between before and frames."""
        packets = [(100.0, each, len(each)) for each in before] + [(200.0, each, len(each)) for each in frames]
        listing = tempfile.NamedTemporaryFile("w", suffix=".txt", delete=False, encoding="utf-8")
        self.addCleanup(os.remove, listing.name)
        with listing:
            listing.write(listed)
        output = io.StringIO()
        command = ["leaks.py", "a.pcapng", OWN_MAC, servers, "00:02-99", "--open-before", listing.name, "--direct", direct]
        with (
            mock.patch.object(sys, "argv", command),
            mock.patch.object(leaks.pcap, "read_packets", lambda path: packets),
            mock.patch.object(leaks.pcap, "clock_text", lambda seconds: f"00:0{seconds / 100:.3f}"),
            contextlib.redirect_stdout(output),
        ):
            return leaks.main(), output.getvalue()

    def assert_leak(self, *frames, **options):
        code, output = self.verdict(*frames, **options)
        self.assertEqual(code, 1, output)

    def assert_no_leak(self, *frames, **options):
        code, output = self.verdict(*frames, **options)
        self.assertEqual(code, 0, output)

    def test_a_packet_to_the_internet_is_a_leak_on_both_families(self):
        for destination in ("1.1.1.1", "2606:4700:4700::1111"):
            for protocol in (6, 17):
                with self.subTest(destination, protocol=protocol):
                    self.assert_leak(frame(destination, protocol, 443))

    def test_the_server_and_the_local_network_are_none(self):
        self.assert_no_leak(frame("203.0.113.9", 6, 443), frame("192.168.1.1", 6, 80), frame("ff02::16", 17, 9))

    def test_what_another_machine_sends_proves_nothing(self):
        self.assertEqual(self.verdict(frame("1.1.1.1", 17, 443, mac="001122334455"))[0], 2)

    def test_a_question_to_the_local_resolver_is_a_leak_over_udp_tcp_and_tls(self):
        self.assert_leak(frame("192.168.1.1", 17, 53, data=question("A-Site.Glitch.Test")))
        self.assert_leak(frame("192.168.1.1", 6, 53, flags=SYN))
        self.assert_leak(frame("fe80::1", 6, 853, flags=SYN))

    def test_the_lookup_of_the_server_is_none(self):
        lookup = frame("192.168.1.1", 17, 53, data=question("vpn.example.net"))
        self.assert_no_leak(lookup, servers="203.0.113.9,vpn.example.net")
        self.assert_leak(lookup)

    def test_only_a_local_name_may_be_asked_of_the_local_network(self):
        self.assert_no_leak(frame("224.0.0.251", 17, 5353, data=question("printer.local")))
        self.assert_leak(frame("224.0.0.252", 17, 5355, data=question("a-site.glitch.test")))

    def test_a_domain_a_rule_sends_directly_is_none_and_nothing_else_there_is(self):
        name = "jobs.example.net"
        lookup = frame("168.63.129.16", 17, 53, data=question(name))
        # A CNAME first, as such names have.
        records = b"\xc0\x0c" + struct.pack(">HHIH", 5, 1, 60, 2) + b"\xc0\x0c"
        records += b"\xc0\x0c" + struct.pack(">HHIH", 1, 1, 60, 4) + ipaddress.ip_address("198.51.100.7").packed
        header = struct.pack(">HHHHHH", 1, 0x8180, 1, 2, 0, 0)
        answer = frame(OWN, 17, 50000, source="168.63.129.16", source_port=53, mac="123456789abc",
                       data=header + question(name)[12:] + records)
        self.assert_no_leak(lookup, answer, frame("198.51.100.7", 6, 443), direct="example.net")
        self.assert_leak(lookup, answer, frame("198.51.100.7", 6, 443))
        self.assert_leak(lookup, answer, frame("198.51.100.7", 6, 80), direct="example.net")
        self.assert_leak(frame("198.51.100.7", 6, 443), direct="example.net")
        self.assert_leak(frame("168.63.129.16", 17, 53, data=question("notexample.net")), direct="example.net")

    def test_an_empty_end_of_a_connection_made_before_is_listed_apart(self):
        for flags in (RESET, CLOSE):
            with self.subTest(flags=flags):
                end = frame("1.1.1.1", 6, 443, flags=flags)
                self.assert_no_leak(end, before=[frame("1.1.1.1", 6, 443)])
                self.assert_no_leak(end, listed="50000 1.1.1.1 443\n")

    def test_any_other_end_is_a_leak(self):
        before = [frame("1.1.1.1", 6, 443)]
        for flags in (RESET, CLOSE):
            with self.subTest(flags=flags):
                end = frame("1.1.1.1", 6, 443, flags=flags)
                self.assert_leak(end)
                self.assert_leak(end, before=[frame("1.1.1.1", 6, 443, source_port=50001)])
                self.assert_leak(frame("1.1.1.1", 6, 443, flags=flags, data=b"told"), before=before)
                self.assert_leak(frame("1.1.1.1", 6, 443, flags=SYN), end, before=before)


if __name__ == "__main__":
    unittest.main()
