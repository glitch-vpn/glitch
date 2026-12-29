// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

// An AmneziaWG server of the version named, or a plain WireGuard one, with one page behind it that only its VPN
// opens. The devices are the AmneziaWG project's own, over a network stack in this process: no adapter, no rights,
// no route changed.
//
//	awg_server [-address 127.0.0.1] [-port 0] [-datagrams] [-files folder] 1.0|1.5|2.0|3.0|3.1|WireGuard
//
// It makes its keys as it starts, prints the client's config, and serves until it is stopped. With -files the page gives
// the files of that folder by their names, and prints "gave <name>" for each: /list, or /list?seconds=3 for one that
// takes three seconds to come.
//
// For a walk on a phone it runs on the phone, where no firewall stands between them: built with CGO_ENABLED=0 GOOS=linux
// GOARCH=arm64, pushed to /data/local/tmp and started over adb with the phone's own Wi-Fi address. The page takes
// every path, so the app's ping address is set to it too.
package main

import (
	"crypto/ecdh"
	"crypto/rand"
	"encoding/base64"
	"encoding/hex"
	"flag"
	"fmt"
	"log"
	"net"
	"net/http"
	"net/netip"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"time"
	"unicode"
)

const (
	pageAddress   = "203.0.113.1"
	clientAddress = "203.0.113.2"
	tunnelMTU     = 1280
)

// version is what the two ends of one version hold: both write shared the same, own is the client's alone.
type version struct {
	start       func(bind udpSocket, uapi string) (net.Listener, error)
	shared, own []string
	// protected has a HeaderProtectionKey, made at the start as every key.
	protected bool
}

var (
	junk    = []string{"Jc = 4", "Jmin = 40", "Jmax = 70"}
	ranges  = []string{"H1 = 100000-200000", "H2 = 300000-400000", "H3 = 500000-600000", "H4 = 700000-800000"}
	timings = []string{
		"ContentPaddingAddition = 8-32", "RekeyAfterTime = 100-140", "RekeyTimeout = 4-6", "RejectAfterTime = 170-200",
		"KeepaliveTimeout = 8-12", "MaxHandshakeAttempts = 15-20",
	}
	paddings  = []string{"S1 = 15", "S2 = 18", "S3 = 20", "S4 = 23"}
	signature = []string{"I1 = <b 0xc0ff01><r 16>", "I2 = <b 0xc0ff02><t>"}
)

var versions = map[string]version{
	"1.0": {
		start:  startLegacy,
		shared: []string{"S1 = 86", "S2 = 57", "H1 = 1148001", "H2 = 1148002", "H3 = 1148003", "H4 = 1148004"},
		own:    junk,
	},
	"1.5": {
		start:  startLegacy,
		shared: []string{"S1 = 86", "S2 = 57", "H1 = 1148001", "H2 = 1148002", "H3 = 1148003", "H4 = 1148004"},
		own: join(junk, signature, []string{
			"I3 = <b 0xc0ff03><rc 8>", "I4 = <b 0xc0ff04><rd 8>", "I5 = <b 0xc0ff05>",
			"J1 = <b 0xc0fe01><r 16>", "J2 = <b 0xc0fe02>", "J3 = <b 0xc0fe03>", "Itime = 60",
		}),
	},
	"2.0": {start: startCurrent, shared: join(paddings, ranges), own: join(junk, signature)},
	"3.0": {start: startCurrent, shared: join(paddings, ranges), own: join(junk, signature, timings), protected: true},
	"3.1": {
		start:     startCurrent,
		shared:    join(paddings, ranges, []string{"RandomTrailers = true", "DisableCookies = true"}),
		own:       join(junk, signature, timings),
		protected: true,
	},
	"WireGuard": {start: startCurrent},
}

func join(parts ...[]string) (all []string) {
	for _, part := range parts {
		all = append(all, part...)
	}
	return all
}

func main() {
	address := flag.String("address", "127.0.0.1", "this machine's address the client dials")
	port := flag.Int("port", 0, "the UDP port, any free one by default")
	datagrams := flag.Bool("datagrams", false, "print every datagram that comes, in hex")
	files := flag.String("files", "", "a folder whose files the page gives by their names")
	flag.Parse()
	kind, known := versions[flag.Arg(0)]
	if !known || flag.NArg() != 1 {
		flag.Usage()
		os.Exit(2)
	}
	if err := serve(kind, *address, *port, *datagrams, *files); err != nil {
		log.Fatal(err)
	}
}

func serve(kind version, address string, port int, datagrams bool, files string) error {
	ip, err := netip.ParseAddr(address)
	if err != nil {
		return err
	}
	socket, err := net.ListenUDP("udp", net.UDPAddrFromAddrPort(netip.AddrPortFrom(ip, uint16(port))))
	if err != nil {
		return err
	}
	server, client := newKey(), newKey()
	shared := kind.shared
	if kind.protected {
		shared = join(shared, []string{"HeaderProtectionKey = " + inBase64(newKey().Bytes())})
	}
	listener, err := kind.start(udpSocket{socket, datagrams},
		"private_key="+hex.EncodeToString(server.Bytes())+"\n"+inUAPI(shared)+
			"public_key="+hex.EncodeToString(client.PublicKey().Bytes())+"\nallowed_ip="+clientAddress+"/32\n")
	if err != nil {
		return err
	}
	fmt.Printf(`[Interface]
PrivateKey = %s
Address = %s/32
MTU = %d
%s

[Peer]
PublicKey = %s
AllowedIPs = 0.0.0.0/0
Endpoint = %s
PersistentKeepalive = 25
# Serving http://%s
`, inBase64(client.Bytes()), clientAddress, tunnelMTU, strings.Join(join(kind.own, shared), "\n"),
		inBase64(server.PublicKey().Bytes()), socket.LocalAddr(), pageAddress)
	return http.Serve(listener, http.HandlerFunc(func(answer http.ResponseWriter, request *http.Request) {
		name := strings.TrimPrefix(request.URL.Path, "/")
		if files != "" && filepath.IsLocal(name) && filepath.Base(name) == name {
			if file, err := os.ReadFile(filepath.Join(files, name)); err == nil {
				seconds, _ := strconv.ParseUint(request.URL.Query().Get("seconds"), 10, 16)
				if give(answer, file, time.Duration(seconds)*time.Second) == nil {
					fmt.Printf("gave %s\n", name)
				}
				return
			}
		}
		fmt.Fprint(answer, "from the server of "+flag.Arg(0))
	}))
}

// give spreads the file evenly over that long.
func give(answer http.ResponseWriter, file []byte, over time.Duration) error {
	const pause = 50 * time.Millisecond
	answer.Header().Set("Content-Length", strconv.Itoa(len(file)))
	part := len(file)/int(over/pause+1) + 1
	for len(file) > part {
		if _, err := answer.Write(file[:part]); err != nil {
			return err
		}
		_ = http.NewResponseController(answer).Flush()
		file = file[part:]
		time.Sleep(pause)
	}
	_, err := answer.Write(file)
	return err
}

func newKey() *ecdh.PrivateKey {
	key, err := ecdh.X25519().GenerateKey(rand.Reader)
	if err != nil {
		log.Fatal(err)
	}
	return key
}

func inBase64(key []byte) string { return base64.StdEncoding.EncodeToString(key) }

// inUAPI writes the lines of a config as the devices read them: header_protection_key=<hex>.
func inUAPI(lines []string) string {
	var uapi strings.Builder
	for _, line := range lines {
		name, value, _ := strings.Cut(line, " = ")
		for i, letter := range name {
			if i > 0 && unicode.IsUpper(letter) {
				uapi.WriteByte('_')
			}
			uapi.WriteRune(unicode.ToLower(letter))
		}
		if name == "HeaderProtectionKey" {
			key, _ := base64.StdEncoding.DecodeString(value)
			value = hex.EncodeToString(key)
		}
		uapi.WriteString("=" + value + "\n")
	}
	return uapi.String()
}
