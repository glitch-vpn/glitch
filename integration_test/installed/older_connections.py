# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

"""A program that was online before Connect, for installed.Tests.ps1.

    python -u older_connections.py <the PC's own address> <stop file>

It keeps three things open and uses each every second: `tcp`, a connection to the internet, `udp`, a
connected socket to it, and `local`, a connection to an address of the local network. A connection
that broke is opened anew. A `udp` that hears nothing for 3 seconds gets a second socket beside it, and the
first one goes on sending. Once the stop file is there, all are closed and `again`, a new socket on
the first one's port, asks for an answer.

A line each: HH:MM:SS.mmm <name> opened from <address> | answered | broke <error>.
"""

import datetime
import os
import socket
import sys
import threading
import time

# It answers a page on a connection that stays open, and over UDP any QUIC version it does not know.
FAR_END = "1.1.1.1"
PAGE_REQUEST = b"GET / HTTP/1.1\r\nHost: 1.1.1.1\r\n\r\n"
# A first packet of 1200 bytes, as QUIC asks: the version, an 8-byte id of the server's, none of ours.
QUIC_REQUEST = (b"\xc0\x1a\x2a\x3a\x4a\x08" + b"older-us" + b"\x00").ljust(1200, b"\x00")
SILENCE_SECONDS = 3

own_address, stop_file = sys.argv[1:]


def is_stopped() -> bool:
    return os.path.exists(stop_file)


def say(name: str, what: str) -> None:
    print(f"{datetime.datetime.now():%H:%M:%S.%f}"[:12] + f" {name} {what}\n", end="")


def keep_connection(name: str, far_end: tuple[str, int], request: bytes) -> None:
    while not is_stopped():
        try:
            with socket.create_connection(far_end, 3) as connection:
                say(name, f"opened from {connection.getsockname()[0]}")
                while not is_stopped():
                    connection.sendall(request)
                    if not connection.recv(4096):
                        raise ConnectionError
                    say(name, "answered")
                    time.sleep(1)
        except OSError as error:
            say(name, f"broke {type(error).__name__}")
            time.sleep(1)


def open_udp(name: str, port: int = 0) -> socket.socket:
    opened = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    opened.settimeout(1)
    if port:
        opened.bind(("", port))
    opened.connect((FAR_END, 443))
    say(name, f"opened from {opened.getsockname()[0]}")
    return opened


def ask_over_udp(name: str, asked: socket.socket) -> bool:
    try:
        asked.send(QUIC_REQUEST)
        asked.recv(2048)
    except OSError:
        return False
    say(name, "answered")
    return True


def keep_udp() -> int:
    """Gives the port of the first socket."""
    first = open_udp("udp")
    port = first.getsockname()[1]
    second = None
    heard_at = time.monotonic()
    while not is_stopped():
        asked_at = time.monotonic()
        if ask_over_udp("udp", first):
            heard_at = time.monotonic()
        elif second:
            ask_over_udp("udp", second)
        elif time.monotonic() - heard_at > SILENCE_SECONDS:
            second = open_udp("udp")
        time.sleep(max(0, asked_at + 1 - time.monotonic()))
    first.close()
    if second:
        second.close()
    return port


def answer_locally(listener: socket.socket) -> None:
    client, _ = listener.accept()
    while request := client.recv(4096):
        client.sendall(request)


def main() -> None:
    listener = socket.create_server((own_address, 0))
    threading.Thread(target=answer_locally, args=(listener,), daemon=True).start()
    kept = [
        threading.Thread(target=keep_connection, args=arguments)
        for arguments in (
            ("tcp", (FAR_END, 80), PAGE_REQUEST),
            ("local", listener.getsockname(), b"still here"),
        )
    ]
    for thread in kept:
        thread.start()
    port = keep_udp()
    for thread in kept:
        thread.join()
    again = open_udp("again", port)
    for _ in range(5):
        if ask_over_udp("again", again):
            break


if __name__ == "__main__":
    main()
