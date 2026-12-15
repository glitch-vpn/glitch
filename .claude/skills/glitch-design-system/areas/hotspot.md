# Wi-Fi hotspot (flow H)

Part of the `glitch-design-system` skill; read `../SKILL.md` first. The pages win over this digest.

**Flow H — Wi-Fi hotspot.** Windows only (B-0486; the strings are drafts). Windows shares the tunnel through its
own Mobile Hotspot, which runs while its switch is on, whatever the tunnel does: a server change drops the tunnel for a
moment and the Wi-Fi stays (the person, 2026-11-16). While the tunnel is up a client's traffic goes through it and the
user's routing; while it is down the «Block connections without VPN» switch on the screen decides: no internet, or out
directly. The switch is the last
row of the mode's block in Settings › Connection (K15, flow N step 73); while it is on, the rail carries the hotspot's
item (`wifi_tethering`, K2) before Settings, and its screen (K37) is a settings page in the 640 column: the hotspot's
block (the state row with its action, the network as one F19 facts row, the «Block connections without VPN» switch),
then DEVICES. The values
change in the «Wi-Fi network» drawer and the code that joins the network is in the «Share Wi-Fi» drawer, both over the
same screen. Windows cannot disconnect a device: the block is the app's own, a blocked device's traffic is dropped, it
stays in the list, and the list is kept. Frames: simple HS1–HS7 (744 × 730, a rail of three — home, hotspot, settings —
and the status bar below), advanced HP1 and HP2 (1180 × 730, a rail of four, no status bar). Cards: K37, the switch row
in K15, the rail item in K2.

| step | name | frames |
|---|---|---|
| 1 | Running, devices on the network | HS1, HP1 |
| 2 | Running, nobody | HS2 |
| 3 | Running, the VPN off | HS3 |
| 4 | Starting | HS4 |
| 5 | Did not start | HS5 |
| 6 | Unavailable | NS12, NS15, NP35, NP36 (flow N) |
| 7 | Network: panel | HS6, HP2 |
| 8 | Share Wi-Fi | HS7 |

Step rules:

1. **Running, devices on the network.** The switch is on (NS14), the VPN connected — the tunnel is up. The hotspot's block:
   the state row «Wi-Fi hotspot» with «Running» as its second line in `accent-green-fg` and, at its end, the F1 secondary
   «Share Wi-Fi» (`qr_code`); under it the network as one F19 facts row — Network name, Password («********»)
   and Band (Auto, 2.4 GHz, 5 GHz — only the bands the adapter has; with one band there is no Band line), a line per fact, one ›
   at the right, no fields on the screen; the third row is the switch «Block connections without VPN», on. 24 under it DEVICES, «3 of 8» at the end of the overline (Windows allows 8, a blocked
   device on the network holds a place), the devices in one F19 block: the host name in row-title («Unnamed device» when
   the lease gives none), the address and the MAC in code-s as the second line, the F1 secondary compact «Block» at the
   row's end; a blocked one stands last, «Blocked» in place of the address and «Unblock». The row itself does nothing
   and takes no hover; the button does. HS1 has «Block» of PS5-0A3C under the pointer; HP1 has 5 GHz and the network
   row under the pointer.
2. **Running, nobody.** Under DEVICES one line «No devices connected» (body, `muted-fg`), no block and no count (HS2).
   «Share Wi-Fi» stays, so that somebody can join.
3. **Running, the VPN off.** The hotspot runs while its switch is on, whatever the tunnel does. With no tunnel the state
   line says what the devices get, in the words of a warning (`warning-fg`): «Running without internet» — the switch
   «Block connections without VPN» is on (the default), the Wi-Fi is there and the internet is not; «Running without VPN» —
   it is off, the devices go out directly. «Share Wi-Fi» stays: the network is on the air. The devices are on the
   network and in the list with a count (HS3 — the block is on); the simple status bar reads not connected. In Proxy and
   System proxy there is never a tunnel, and this is the same state.
4. **Starting.** The switch has just been turned on and Windows is raising the hotspot: «Starting…» in `warning-fg`,
   «Share Wi-Fi» at 0.4
   in its place so the row does not change when the network comes up (HS4). The same after Save in the network panel of
   a running hotspot: Windows restarts it and the devices join again. There is no DEVICES section while it does not
   run and nothing is blocked.
5. **Did not start.** «Couldn't start: Wi-Fi is off» in `danger-fg` and the F1 secondary «Retry», 32 high, at the
   row's end in place of «Share Wi-Fi» (HS5). The reason is Windows' tethering status in a few words («Wi-Fi is off»,
   «Wi-Fi adapter is busy», «No Wi-Fi adapter») or the message Windows gives with it. Retry starts it again, and so does
   the next VPN connection. The rail item stays: the switch is on.
6. **Unavailable.** Where Windows gives no hotspot it cannot be turned on: the toggler in Connection is 0.4 and off, the
   reason as the second line (K15). In Proxy and System proxy the switch is available: there is no tunnel there, and
   the block without VPN on the hotspot's screen applies (NS12, NP35). No rail item.
7. **Network: panel.** The network's facts row opens the F12 drawer «Wi-Fi network» over the same screen,
   built as the Proxy panel (NS13): one F19 block — Network name (F2 app-input with its message line, up to 32 bytes),
   Password (F2 field in code, show, reset, copy), Band (K14 segments); the focus is in Network name. The footer is the F1 secondary «Save»: Windows restarts a running hotspot on every write, so everything is written
   at once, one restart. HS6 — the name changed, Save enabled. HP2 — the password corrected to shorter than 8: «At least 8 characters», Save 0.4. ×, Esc and the scrim close it without applying.
8. **Share Wi-Fi.** «Share Wi-Fi» opens the F12 drawer «Share Wi-Fi» over the same screen (×, Esc, scrim; no footer):
   the K29 code, 240, centred, carrying `WIFI:T:WPA;S:<name>;P:<password>;;` — a phone's camera joins the network by
   it; 24 under it one F19 block — Network name (body) and Password whole (code 14/20, typed with a remote), each with
   copy; the button itself confirms the copy, no toast. HS7 — the password just copied.
9. **Under the kill switch** (K37 and K15, the person's q179, 2026-12-10; approved 2026-12-10, B-0701; HS8). While the kill switch is on the guests too go out only through the VPN, so
   «Block connections without VPN» is held on and disabled, its reason «Kill switch is on» as the row's line, as the hotspot's switch in Connection writes its own; with the VPN off the
   state reads «Running without internet». The kill switch off gives the switch back as it was.
