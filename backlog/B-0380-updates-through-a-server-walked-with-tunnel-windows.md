# B-0380: A download through a server is walked on Windows with a tunnel up

Domain: vpn, platform, data
Kind: idea
Weight: blocks a release
Found: 2026-11-09, the person's cut of B-0359's walk
Related: B-0359, B-0188
Milestone: B-0077 (M12)
Depends on: B-0359
Size: S

## What happens

B-0359's relay was walked on Windows with no tunnel and beside a proxy-mode session. With a tunnel up the
relay's dial enters the TUN like any other process's and leaves through the session's server; that is read
from the code, not run, since a tunnel needs an administrator session and a real server.

## What should happen

On Windows, with a tunnel up through server A, a subscription refresh «Through a server» B arrives, and one
more arrives after a disconnect and a connect to server C with the relay still open. A link that sends its
login in the clear (vless without TLS, socks) sends it to its own server only, which is what resolving
the server's name at each dial is for.

## How to see it

An elevated session on a Windows machine with a real provider: connect, open Settings › Connection ›
Download updates › Through a server, refresh a subscription; read the connection inspector for where the
refresh's connections went; connect to another server and refresh again.

## Notes

The mihomo bridge answers the system's DNS with fake-ip addresses (`198.19.0.0/16`) while a session runs,
and the xray relay used to fix such an address once, on opening. The relay now resolves the name at each
dial (`BuildConfigResolvingAtDial`, libglitchcore v0.2.15).
