# B-0535: A server change while connected flashes «Not connected» and the old session's timer

Domain: vpn, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-23, the walk of oss on the phone and the stick
Related: B-0534

## What happens

On the phone (oss 5726b0d3, the core v0.2.33, plugin v0.2.35), changing the server while connected shows Home's «ПОДКЛЮЧИТЬ / Не подключено» for about 0.4 s before «Подключение» and «Подключено» (4 of 4, xray and mihomo); then «Подключено» shows the previous session's timer (11–29 s) for about a second before it restarts at 1 s; a fresh connect also shows the last session's timer for about a second.

## What should happen

A server change reads as a reconnect: no «Not connected» between the two sessions, and the timer starts from the new session.

## Notes

B-0534's fix (the core reporting Disconnected only for a stop no later start overtook) may remove the flash: check after it lands. The timer is the app's own: where the elapsed time is kept between sessions. Not compared with an older build. Screenshots: the walk's scratch (switch1.png, switch2.png).
