// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package main

import (
	"net"
	"net/netip"

	"github.com/amnezia-vpn/amneziawg-go/conn"
	"github.com/amnezia-vpn/amneziawg-go/device"
	"github.com/amnezia-vpn/amneziawg-go/tun/netstack"
)

// startLegacy runs the last device of the project that knows J1-J3 and Itime, which every later one refuses.
func startLegacy(socket udpSocket, uapi string) (net.Listener, error) {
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
