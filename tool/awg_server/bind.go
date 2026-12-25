// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package main

import (
	"errors"
	"fmt"
	"net"
	"net/netip"
)

// udpSocket is the one address the server answers at. The devices' own socket takes every address of the machine, which
// Windows' firewall asks the person about.
type udpSocket struct {
	*net.UDPConn
	datagrams bool
}

// bind is [udpSocket] as a device's conn.Bind. Each AmneziaWG module names the same types its own.
type bind[Endpoint interface{ DstToString() string }, Receive ~func([][]byte, []int, []Endpoint) (int, error)] struct {
	udpSocket
	endpoint func(netip.AddrPort) Endpoint
}

func (b *bind[Endpoint, Receive]) Open(uint16) ([]Receive, uint16, error) {
	return []Receive{b.receive}, b.LocalAddr().(*net.UDPAddr).AddrPort().Port(), nil
}

func (b *bind[Endpoint, Receive]) receive(packets [][]byte, sizes []int, from []Endpoint) (int, error) {
	size, address, err := b.ReadFromUDPAddrPort(packets[0])
	if errors.Is(err, net.ErrClosed) {
		return 0, err
	}
	// Windows reports a client that has gone as an error of the next read.
	if err != nil {
		return 0, nil
	}
	if b.datagrams {
		fmt.Printf("%x\n", packets[0][:size])
	}
	sizes[0], from[0] = size, b.endpoint(address)
	return 1, nil
}

func (b *bind[Endpoint, Receive]) Send(packets [][]byte, to Endpoint) error {
	address, err := netip.ParseAddrPort(to.DstToString())
	if err != nil {
		return err
	}
	for _, packet := range packets {
		if _, err := b.WriteToUDPAddrPort(packet, address); err != nil {
			return err
		}
	}
	return nil
}

func (b *bind[Endpoint, Receive]) ParseEndpoint(address string) (Endpoint, error) {
	parsed, err := netip.ParseAddrPort(address)
	return b.endpoint(parsed), err
}

// Close keeps the socket: a device closes its bind before it first opens it, and this one serves until the program ends.
func (b *bind[Endpoint, Receive]) Close() error { return nil }

func (b *bind[Endpoint, Receive]) SetMark(uint32) error { return nil }
func (b *bind[Endpoint, Receive]) BatchSize() int       { return 1 }
