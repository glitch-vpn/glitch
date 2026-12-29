# Glitch privacy policy

Updated 29 December 2026 · Windows and Android

Glitch is a VPN client. It connects to servers you add, from a provider's subscription or from your own configuration.
The app sends the Glitch maintainers no usage analytics, telemetry or crash reports. Your VPN provider operates the
servers and sets its own logging and retention policies.

Two defaults to know about:

- Glitch sends subscription providers a random installation ID. See [Device identification](#device-identification).
- The Windows portable ZIP keeps its database, with your connection details, unencrypted. See
  [What stays on your device](#what-stays-on-your-device).

## What your provider can see

When you connect, your server receives the connection from your network and handles the traffic your rules send through
it. Its operator can see the connecting IP address, timing, traffic volume and destinations, and can read content that is
not encrypted, such as plain HTTP. Traffic your routing rules send directly bypasses the VPN. In Proxy and System proxy
mode, only apps that use the proxy send traffic through the server. In System proxy mode, other programs and other
accounts on the computer can use the proxy without a login.

When you add or refresh a subscription, Glitch requests its URL, which can contain a private access token. Each recipient
sees the source IP address, the app version and operating system, and your installation ID if sharing is on.
To check whether a saved server list has changed, Glitch may send the stored `ETag` and `Last-Modified` values
to the saved subscription URL. It omits them when following redirects or trying a backup or proposed new address.
Over plain HTTP, others on the network can read the request and change the response.

## Device identification

**Share HWID with providers** is on by default. Glitch generates a random value, stores it, and sends it in the `x-hwid`
header of subscription requests so providers can count devices. The value does not come from your hardware.

All subscriptions in the installation share the value. It also goes to the fallback address, any new subscription
address the provider sends and every host the request is redirected to. Recipients who compare their records could
link requests from the same installation.
It is not sent with routing profiles, geo files or update checks.

To stop sending it, turn on **Advanced settings** in Settings, then turn off **Share HWID with providers** under
Connection. On Android TV, the setting is always shown under Connection. To do this before the first subscription
request, skip adding servers at first launch. Turning it off does not erase a provider's earlier records, and a provider
may refuse requests without the ID. The stored value stays the same if you turn it on again. Clearing the app's data
removes it.

## Other connections

Every site that receives a request sees the IP address it came from, the time and the address requested.

On Windows, while the kill switch blocks the internet, updates go on if **Download updates** is set to **Through a
server**: your network sees encrypted connections to that server and the lookup of its name, not the sites the updates
come from. If you chose several servers, some of them may be tried first, and your network sees those too. A server may
have more addresses in its settings, and your network sees the connections to those and the lookups of their names as well. When it is set to **Direct** and you press **Update**, Glitch first tries the servers of that subscription the
same way. Otherwise it asks before it updates a subscription, all of them or adds
one without the VPN. If you agree, your network sees the addresses of the sites the download goes to, those a provider
redirects to included, and the sites see your network's IP address. Over an address that starts with http your network
can read the request and the answer too, and the question says so. The sites' names are looked up
outside the VPN too, by your device's DNS server. If that has no answer, the DNS setting in use decides
who is asked: only the DNS servers it names, whether you, your provider or an imported routing profile set them, or
Cloudflare and Google where it names none. The download goes directly even if **Download updates** is set to use a
proxy, a server without encryption or one with settings Glitch does not recognise as safe for this. Nothing else is let through, and the next update asks again.

On Android, Glitch's own requests for subscriptions, routing profiles, geo files and app updates go outside the VPN,
even while it is connected, so the recipient sees your network's IP address. On Windows they are routed like those of
other apps. In Advanced settings, **Download updates** can send subscriptions, routing profiles and geo files through
your proxy or a server instead. While it is set to **Direct**, as it is by default, a request that does not bring a
whole answer may be retried through a server: a provider's address only through that provider's own servers. The
built-in address of the geo files may go through any of your servers, those you added yourself first, at most three in
one download.

| When | Destination and purpose | Your control |
|---|---|---|
| Subscription refresh, also in the background | The subscription URL, and any fallback, redirect or routing profile address the provider supplies | Set **Interval** in Subscription details. Remove the subscription to stop refreshes |
| A rule uses a geo category | The host of the geo files. Glitch carries its own and looks for newer ones on GitHub, about once a week for the list of sites and once a month for the addresses by country, or once a day while it cannot get them; a file at an address you, a provider's routing profile or a routing link set comes from there | Change the geo file addresses or remove the rules |
| Looking up a domain name | The DNS server in use: Cloudflare's 1.1.1.1 by default (also its IPv6 address, 2606:4700:4700::1111, where your WireGuard tunnel carries IPv6 only), or the one you or a routing profile set. It receives names Glitch has to look up itself. Queries for traffic that bypasses the VPN go outside it. The app's own requests use your device's DNS | Change the DNS server in Settings → Routing |
| Looking up your VPN server's name | Always outside the VPN. Depending on the protocol, your device's DNS or the DNS server you or a routing profile set. With none set, Cloudflare's 1.1.1.1 and Google's 8.8.8.8 are asked together, and your device's DNS if neither answers within a second. A ping on Android may ask Cloudflare and Google even if you set another DNS server. Android's **Private DNS** setting covers only the queries your device's DNS answers | Set a DNS server in Settings → Routing, or use a server given by its IP address |
| Checking your VPN server's certificate during a ping or connection on Windows | Windows may fetch a missing issuer certificate from the address in the server's certificate, a root certificate such as Google's, or Microsoft's list of trusted roots. Over plain HTTP, others on your network can read the request | Windows controls these downloads |
| Connecting to or pinging a server whose link hides the site name (ECH) and names a DNS server for the key | That DNS server, outside the VPN, on the same network as the connection to the server. It receives the name the key belongs to. The key is kept for that session or ping only, for up to ten minutes | Use a server whose link carries the key or does not use ECH |
| Before Auto connects with only part of your list, unless ten servers (all on a shorter list) answered in the last six hours. After you disconnect with the link down, Auto checks on each such start until a server answers. Also when Auto has a network but the connection stops responding for ten seconds | Glitch pings servers in your selection that your chosen engine can use. While reconnecting, it checks servers outside the current pool and waits five minutes before trying again. While the Windows Kill switch blocks traffic, the VPN service contacts only servers with settings known to be safe and looks up their names using your device's DNS | Choose a single server to skip these checks |
| Adding a subscription or server | Glitch can ping the whole list, so several servers can see your IP address before you connect | These pings are automatic |
| Changing a server's host or port | Glitch can ping the server at its new address | This ping is automatic |
| Choosing a server automatically for a download | Glitch can ping several servers to find one that answers | Select a single server under **Download updates** to skip these pings |
| Ping, and checks of the connection while connected | The ping address, reached through the server: `https://www.google.com/generate_204` by default | Change **Ping address** in Settings → Connection, with Advanced settings on. Android TV does not have this setting |
| Connecting to or pinging an AmneziaWG 3 server whose S4 setting is above zero | One empty UDP datagram inside the tunnel to a reserved address that belongs to nobody, `192.0.2.1` port 9, or `2001:db8::1` port 9 where the tunnel has no IPv4 address, sent once for each new tunnel device. The server may pass it on | None: it is sent automatically |
| On Windows with the VPN service not running: a ping, or a check while the Kill switch's filters are installed | An empty connection attempt to a reserved address that belongs to nobody, `192.0.2.1` or `2001:db8::1`, to learn whether the Kill switch blocks the internet | None: this check is automatic |
| Connecting, changing server or reconnecting | Cloudflare, or ipify if Cloudflare does not answer, through the server. They see and return the server's exit IP address; Cloudflare also returns its country | None: this check is automatic |
| App update check, at most once a day, or when you press **Check now**. On Windows, if the automatic check fails outside the VPN, Glitch tries once more when the VPN connects | GitHub Releases. The requests carry no identifier. With **Test versions** on, as it is by default in a test version, Glitch reads the list of releases first | Turn off **App updates** in Settings → Notifications to stop the automatic check |
| Downloading an update in the Android version from GitHub | GitHub Releases | Starts only when you press **Update** |
| Diagnostics | Glitch tests up to 50 servers from the list you choose. It requests the check addresses through those servers. By default these sites are Google, Cloudflare, Microsoft, Apple and ipify | Starts only when you run it. Review or change **Check addresses** first |

Support, account and other links open in your browser when you press them.

These services have their own policies: [Cloudflare](https://www.cloudflare.com/privacypolicy/),
[Cloudflare DNS](https://developers.cloudflare.com/1.1.1.1/privacy/public-dns-resolver/),
[Google Public DNS](https://developers.google.com/speed/public-dns/privacy),
[ipify](https://www.ipify.org/),
[GitHub](https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement),
[Google](https://policies.google.com/privacy),
[Microsoft](https://www.microsoft.com/en-us/privacy/privacystatement) and
[Apple](https://www.apple.com/legal/privacy/).

## What stays on your device

Glitch stores your subscriptions, server credentials, routing rules, settings, notification history, ping results and a
record of automatic starts on the device. Provider announcements arrive with subscription updates, not through a push
service.

- **Android and the installed Windows app.** The database is encrypted. Its key is protected by Android Keystore or by
  Windows data protection for your account. Files you export are not encrypted. Android's cloud backup and phone-to-phone copy do not
  include the app's data.
- **Windows portable ZIP.** The `userdata` folder beside `glitch.exe` contains an unencrypted database. Anyone who can
  read it can use your subscription links and credentials.
- **Installed apps.** Glitch reads the list of installed apps, and on Windows also running processes, so you can choose
  which apps a routing rule covers. The list is not sent anywhere.
- **Camera.** On Android, Glitch uses the camera, with your permission, to scan QR codes. It does not record.
- **Clipboard.** Glitch reads the clipboard only when you press Paste. Links and passwords copied by Glitch's Copy buttons
  are marked as sensitive, so Android hides them in the copy preview and Windows keeps them out of the clipboard history
  and its sync.
- **Windows hotspot.** While the hotspot runs, Glitch shows the names and network addresses of connected devices. It
  stores the hotspot's name and password, and the hardware address and name of each device you block.

On Android, Glitch also asks for permission to create the VPN and to show notifications. It can ask to run without
battery restrictions and, in the version from GitHub, to install an update.

## Logs, diagnostics and sharing

Logging is off each time the app starts. If you turn it on, the app keeps the latest 2,000 lines in memory. Routing
Inspector records only when you start it and shows destinations and routing decisions. A recording lasts up to five
minutes, and hiding the window or disconnecting does not end it early.

Diagnostics keep a separate log. The report includes the app version and any available OS and engine versions.
It names your provider and servers, lists hosts, ports and protocols, and can include timings, exit IP addresses
and redacted logs. For each check address it lists only the scheme, host and port.

Logs, recordings and reports leave the device only when you copy, save, share or send them. Glitch tries to delete
cached copies of shared files at startup and before you share another file of the same kind. A file held open by
another program can remain until a later cleanup.

**Send to TV** and **Receive from TV** connect two of your devices over the local network. The connection is encrypted
and opened with a code. The devices exchange their names and the configuration, report, logs or routes you choose to send.
Anyone who receives a configuration may be able to use it.

## Removing data

- **In the app:** remove the subscription or server.
- **Android:** clear the app's storage or uninstall it.
- **Installed Windows app:** select **Delete servers, subscriptions and settings too** in the uninstaller. Without it,
  the data stays.
- **Windows portable ZIP:** close the app and delete the `userdata` folder.

Exported files and copies on other devices are not removed. For records held by a provider or another service, contact
its operator. The Glitch maintainers have no access to your local data or to those records.

## Contact

For questions about your data, write to [privacy@glitch.zone](mailto:privacy@glitch.zone). For general questions, open a
[public issue](https://github.com/glitch-vpn/glitch/issues). Do not include subscription links, QR codes, keys or
diagnostic reports. Report a vulnerability as [SECURITY.md](SECURITY.md) describes.
