// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package main

import (
	"net"
	"net/netip"

	"github.com/amnezia-vpn/amneziawg-go/v3/conn"
	"github.com/amnezia-vpn/amneziawg-go/v3/device"
	"github.com/amnezia-vpn/amneziawg-go/v3/tun/netstack"
)

// startCurrent runs the device of AmneziaWG 3.1, which speaks 2.0 and 3.0 where a config has no more than theirs.
func startCurrent(socket udpSocket, uapi string) (net.Listener, error) {
	page := netip.MustParseAddr(pageAddress)
	tun, stack, err := netstack.CreateNetTUN([]netip.Addr{page}, nil, tunnelMTU)
	if err != nil {
		return nil, err
	}
	server := device.NewDevice(tun, &bind[conn.Endpoint, conn.ReceiveFunc]{
		udpSocket: socket,
		endpoint:  func(address netip.AddrPort) conn.Endpoint { return &conn.StdNetEndpoint{AddrPort: address} },
	}, device.NewLogger(device.LogLevelError, ""))
	if err := server.IpcSet(uapi); err != nil {
		return nil, err
	}
	if err := server.Up(); err != nil {
		return nil, err
	}
	return stack.ListenTCPAddrPort(netip.AddrPortFrom(page, 80))
}
