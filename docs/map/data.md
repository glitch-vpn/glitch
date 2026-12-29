<!-- ABOUT: The data domain: the encrypted database, the parsers, the subscription transport, the repositories,
and the published provider contract they are held to. Its rules and traps, then its map. -->

# data

The contract providers integrate against is published in the `glitch-vpn/docs` repository, under
`docs/providers/`, and served at `glitch-vpn.github.io/docs`. This repository's `docs/` holds
development documentation only.

## Rules and traps

### A long job keeps its results in memory and writes the store once

The store lives on the UI isolate. A job that produces results over time keeps them in memory, shows them
from there, and writes the store once when it ends. Auto waits for that write before showing pings,
since a run without a reply leaves the stored numbers alone. Each other ping run
keeps its results in `UnstoredPings` (`data_providers.dart`). The groups stay the store's; the badge of one
server reads that server's result and shows it over the stored number. The run publishes a few times a
second at most, and drops each result once the store has emitted the write that stored it, whatever
the row holds then: a later write may have cleared the ping, and the store's value is the one to draw.

### The watch and on-demand reads share the committed config snapshot

`ConfigRepository` reads providers and servers in one transaction on first use. Server reads page by id,
with an event-loop turn between pages, and the snapshot keeps the store's provider and server order.
A write to `servers` or `providers` goes through `AppDatabase.writeConfigRows` with the row IDs or the
range it changed, and Drift carries that notice with the write's table updates after commit; every row
the write changes must be among those it names. The refresh of the snapshot reads those rows and keeps
untouched rows, providers and lists by identity. An update with no notice, a statement of an outer
transaction beside a named write included, reads the full snapshot again, so a write that forgets to
name its rows is slow and never wrong.

The same serial read serves `watchProviders` and `loadProviders`, including the add confirmation. Each
read starts by asking SQLite for `PRAGMA data_version`, which moves for another connection's commit and
never for this one's, so the Android background refresh is read with no signal to say it wrote. The
question queues behind a write of this connection that is still open, so a load made during a large
refresh answers after it: a load sees every write that has finished and none still on its way. A watch
that was paused gets the latest list when it resumes, not each one of the pause.

Inserts and deletes run in bounded portions within the transaction. A reader sees the complete change
after commit. A failure rolls back the portions together. The first fetch still leaves an empty
subscription for the normal retry when the fetch does not land.

### A live stream is held as state, never relayed to a screen

Flutter pauses the listener of a screen another route covers or a tab hides, and Riverpod then pauses a
`StreamProvider`'s `StreamSubscription`. A paused subscription queues every event it misses: a stats
stream at one reading a second held a minute of readings, and the screen replayed them all on return,
first drawing the value it had left. A core stream that is only worth its newest value
(`onStatusChanged`, `onStatsChanged`) is therefore a keep-alive notifier that listens by hand and keeps
`state` (`ReportedStatus`, `ReportedStats` in `live_session.dart`), so nothing queues and a returning
screen reads the current value as it builds. A stream whose every record matters (logs, routes) is
listened to the same way by its controller, which keeps its own capped list.
A service that owns a `ValueListenable` (`HotspotService.snapshot`) is held the same way: a keep-alive
notifier (`ReportedHotspot`) adopts the listenable's value as its state and removes its listener on dispose.

### Stored links drive pool calculations

`configGroupsProvider` exposes the repository snapshot. Link checks compare the ordered links and
fingerprints per provider, and pool calculations also track server ids. Favourites pools track stars,
and named routes track the names they can target. `StoredLinkCache` keeps exact link text and drops links
that leave the store. It warms uncached links on a worker when a large group arrives, and keeps what the
worker parsed for a store that changed meanwhile. Link checks reuse those parses and yield between
portions of large lists; subscription Auto waits for the warm-up and ranks the whole at once. Every pool
tracks ping failures and measurement times for the engine choice. A pool the cap cuts also tracks the
delay that decides which servers stay. The Auto rows, which show the pings, track them all. A subscription
refresh batches server writes and skips rows whose stored values match.

Stored names and hosts, those a link's transport settings name included, update the VPN record
redactor. A large update builds both in portions, and from the moment the service remembers the new
store the redactor masks every host and name until the new one is ready. Between an add's commit and the snapshot's publication the previous redactor still
answers, as it did before the snapshot existed, so a record taken in that window shows a new host.

### Where a server comes from

A provider is a source of servers, and every server came from one:

1. **A subscription URL** answering a base64 or plain list of links. Its `subscription-userinfo`
   header becomes the provider card's limit and expiry — the de-facto standard of Marzban,
   Remnawave, 3x-ui and v2rayNG.
   A header whose bytes are UTF-8 reads as that text, any other as Latin-1
   (`subscription_client.dart`), and `base64:` is decoded after that.
2. **A Clash or mihomo YAML** subscription, or **Xray JSON**, one configuration or a list of them.
   sing-box JSON is refused.
3. **Single links** — `vless://`, `vmess://` (v2rayN's base64 JSON and the URI form), `ss://`,
   `trojan://`, `hysteria2://` / `hy2://`, `hysteria://`, `mieru://` / `mierus://`, `tuic://`,
   `anytls://`, `awg://`, `vpn://` (AmneziaVPN and 3x-ui),
   `amneziawg://` (INCY), `wireguard://` / `wg://` (v2rayNG, v2rayN and
   Hiddify spellings), `socks://`, `socks5://`, `socks5h://`, `http://` and `https://` proxies — and raw
   AmneziaWG INI (`[Interface]`): the «My own» tab.

   A Trojan, Hysteria, TUIC or AnyTLS link that names no port uses 443. A Hysteria2 port list in
   the address is shown by its first port, one in `mport` by the address's own, which is what the core reports. Each server
   in the active mieru profile gets its own row and link, with all its bindings and profile settings.
   A single server keeps its original link. The first binding supplies the port and transport.
   Protobuf hosts are literal addresses or domain names. The log mask includes every endpoint.
   Sharing writes the name to the active profile and its selector, or the simple link's `profile` query. A VLESS
   link must name it. VLESS, Trojan, TUIC and AnyTLS links with no credential are refused. An `ss://` link
   is SIP002's (user info base64 or percent-encoded, an optional `/` and query after the port) or the
   whole-base64 one, read as the core's `sharelink.ParseShadowsocks` reads it: a `/` that panels write in
   the user info is part of it, but an `@` before that `/` leaves two hosts to read and the link is
   refused. The core judges a link that asks for a `plugin`. A Clash `ss` proxy keeps its plugin and options in a mihomo document.
   A stored server whose link is refused, and an Auto left with none that reads, read as not supported at
   Connect (`NoEngineCarriesGroup`). A name never costs a server: a `%` in it that starts no escape is a `%`.

   The core cuts the WireGuard, socks and http links by hand (`sharelink.Split`), and the app reads them
   the same way (`share_link.dart`, `share_link_server.dart`), not through `Uri`: the userinfo runs to
   the last `@` before the query, and one holding `/` or `@` is read only as bare base64 of a login (or of
   a 32-byte WireGuard key), else the link is refused, so the app names the host the core dials. A
   WireGuard link keeps the INI path's naming: any AmneziaWG key makes it `awg`, otherwise `wg`. An INI is read
   as the core's `ParseINI` and `PrimaryPeer` read it (`wireguard_config.dart`): exact section names, the last
   value of a repeated key, and of several peers the one with the widest route, so the host shown is the one
   the core dials. Import rejects
   `socks4://`, `socks4a://` and `masque://` (counted as a provider's own unread
   line), an `https` proxy asking to skip verification, a login that is neither `user:pass` nor its
   base64. An `http(s)://` line is a server only in the strict shape of a proxy link (explicit port, empty
   path or `/`, no query but `sni` and `pcs`), and then only in a subscription body a provider vouched for
   (a subscription header or a metadata line): `parseSubscriptionBody` keeps those in `signedOnly` and the
   refresher drops them (`withoutSignedOnlyServers`) from an unsigned body, where they are an unreadable
   line like a captive portal's page. A pasted `http(s)://` line is a server only with a login or a
   `#name`; otherwise it is a subscription address (`importedLinkFrom`). An address whose
   query carries a `glitch://`, `happ://` or `incy://` link, as the page behind a bot's button does, is read as the
   first such link that can be used, and the page is never fetched. A link that leads to one more page is not used, so
   the address shown is the one fetched. Out of a pasted message `pastedLinkFrom` takes
   the one link or config letter by letter, less the sentence's own punctuation and the brackets or marks that open
   before it, Telegram's own pages aside; an address ends at a full-width mark (`。`, `，`, `）`) too, which stands
   unescaped only in the name after `#`. Several links of which one is a subscription are
   `ImportedSeveral`, for the user to keep one. A Clash `socks5` or `http` proxy uses the same link when it carries every option.
   `ParsedServer.security` names the TLS layer chosen by a VLESS, VMess or Trojan link. Any of them can
   name `reality`; Trojan defaults to `tls`. `ParsedServer.isUnencrypted` marks a
   plain SOCKS or HTTP proxy and VLESS links with neither a recognized TLS layer nor a non-empty
   `encryption` option other than `none`. For stored links, the core's link check determines what
   each engine can carry. See [Engine selection](vpn.md#choosing-an-engine).

   AmneziaVPN's `vpn://` holds a Qt-compressed JSON export. Each WireGuard or AmneziaWG
   container with a client `last_config.config` becomes an `awg://` link, with the default
   container first. A full-access key with a host, username and password is refused as such,
   even with a client config. Other containers and service
   activation keys use the existing unsupported-format counts and messages. Service keys
   are classified locally. 3x-ui's `vpn://` and INCY's `amneziawg://` wrap a plain
   config. A fragment supplies the name when present, followed by the AmneziaVPN description
   or the 3x-ui remark above the first peer, which moves to the stored link's name.
   Comments that disable a setting stay in the config.
   The tuning of a `[Device]` section, where AmneziaWG's documentation and INCY write it, moves into the first
   `[Interface]` from every form of a config, a raw `.conf` too: over the same key there, unless it has no value. The
   stored text has no `[Device]`, so an edit has one place for each key and a config copied out and pasted back is the
   same server. A config that sets a key of the numbered families no version read here has (`S5`, `H5`, `I6`, `J4`)
   is refused as unsupported; an empty one or a padding of zero sets nothing. Any other unknown key is passed over: files written for other clients, WireSock's first, hold
   keys of their own and connect. The original schemes are masked in logs, and the stored link carries the name and
   country flag for sharing.

   These links use the same parser for files, pastes, scans, deep links, device transfer
   and subscription lists. The Windows file picker includes `.vpn` text exports.
   A list needs no provider signature to carry these servers. The original
   and stored links obey the link length limit. An export is capped at 1 MiB inflated,
   32 JSON levels and 32 containers, within the shared payload budget for all exports in
   a body. A malformed export or container is counted and the other entries still read.
4. **Deep links**: the app's own `glitch://`, which the Android manifest and the Windows installer
   register, plus imports of `happ://` and `incy://`.

A provider may ship its own routing rules and its own `geoip.dat` / `geosite.dat` addresses with the
subscription: one profile per subscription, which any later one replaces whatever its `name`, labelled with that
`name` (the provider's own name when the profile has none).
They appear under «Providers rules» as a group the user can switch off, move and edit, apart from the
user's own rules; the next update puts the provider's rules back. A `glitch://routing/add/` link belongs to no subscription: its rules, geo
addresses, resolvers and domain strategy become a group of the user's own, named by them in a drawer,
because a link bound to a subscription could pass any page's rules off as the provider's. A profile with no rules is accepted when it carries DNS or a domain strategy, and applies those: the
group then holds no rule. Geo addresses count only alongside rules, since no rule would read the file. A profile that carries nothing, once every resolver and any domain strategy the engine does not list are dropped, is refused and the group stands: a provider takes its group
back by withdrawing (`off`, `routing-enable: 0`), never by an empty profile. An entry of a provider's profile the app
will not apply is left out and the rest applies: one the parser cannot type, a matcher the core refuses, an `app` sent to
`reject`, a resolver or domain strategy it may not name (or of the wrong type), an IPv4 address written as IPv6
(`::ffff:1.2.3.4`: xray and mihomo read it differently, and `::ffff:1.2.3.4/128` fails every xray connect) and, in
`direct`, a block of prefix length zero (`0.0.0.0/0`, `1.2.3.4/0`, `::/0`: both engines read it as the whole family),
blocks that together with the ranges that carry no public traffic cover a family (IPv4: the IANA special-purpose
blocks, local networks, multicast and reserved space; IPv6: everything outside `2000::/3`), however they are split
and with no size threshold, a negated `geoip:!…`, a one-character keyword and a keyword or regular expression
matching every one of several unrelated sample hostnames. A geo address it may not dial
(or that is not text, or blank) is left out alone: the rules that named it stay and read the default geo files, as the
rules of a group naming no address do, so a tag may hold other records there, and one the default lacks is not caught
at parse (the tag check has no inventory for a group naming no address). A profile whose only content is left-out
entries is refused as one that carries nothing. The site check samples each pattern separately, with
and without regard to case, since mihomo ignores it, and leaves out one that Dart cannot read as the engines do. Only address
blocks are measured together, and the check does not read the contents of geo files.
This holds for a `routing` header and an `autorouting` profile alike, in either shape. How many were left out is
`rule_groups.dropped_entry_count`, written with the group and zero on a withdrawal and on a group of the user's own, for the
interface to show; `readProviderProfile` counts what the parser and the matcher check leave out on the worker that reads
the profile, and `_dialableContent` adds the addresses, resolvers and strategy, so nothing is read again on the interface's
side. A structural fault (not JSON, not an object, a rule list that is not a list, a `routes` that does not read)
refuses the profile whole. A group delivered on a `routing` header lands
enabled: the user added the subscription, so they trust the provider, and the protection is the
precedence setting and switching the group off by hand. A provider's new routing replaces the old in its group (the
profile's rules, DNS, strategy, geo addresses and its per-app list) whether or not the user has switched
the group off, and a delivery never writes the switch (the person, 2026-11-11): a group switched off
dials its `autorouting` address, takes the profile and the list, and stays off, and switching it on puts
exactly what is stored in force at the next connect. A withdrawal empties it the same way.

A provider's `per-app-proxy-mode` and `per-app-proxy-list` (header or `#` lines) are read apart from the
profile, on every response that applies a body, `200` and `402`; a `304` reads no headers and leaves them. `bypass`
and `on` act: each listed app becomes an `app:` rule in the provider's group, made when none exists, with the
outcome direct for `bypass` (the app leaves the tunnel) and proxy for `on` (the app goes through it in `direct-all`), marked
`rules.from_app_list` so a new profile replaces the profile's rules and keeps these
and a response without the list removes these and keeps the profile's. `off`, an unknown word and a missing mode
give no rules: `off` is not an explicit instruction. The list is untrusted text: split on
commas, spaces and brackets trimmed, at most 500 apps, an entry only if it is an Android package name (two
or more dot-joined segments of `[A-Za-z][A-Za-z0-9_]*`, 255 characters at most); the rest give no rules, and the
first dropped entry is named on the status line. The app's own package ids are kept out of the split tunnel whatever names them
(`docs/map/vpn.md`). The text is read in
one linear scan and a list over 500 x 256 characters is refused unread. A group the user switched off takes the list like any other, and stays
off; a write that failed is set aside: the stored validators stay, so the next refresh reads the headers again. How `on` reaches the tunnel is
`docs/map/vpn.md`, *`app` rules and `process` rules take different paths*. Windows stores the rules and the assembler skips every `app:`
rule there (`RoutingRulesService._supported`, no split tunnel off Android), so they have no effect.

The subscription's row keeps the `autorouting` address the last response named, to show it and to
read it again: a refresh dials it whether the subscription answered `200` or `304`, since a
provider changes its rules at that address without touching the subscription. A response that names
none, or withdraws its rules, clears it. An address is kept only if the app may dial it, and is
judged against the origin that answered each time it is dialled, so a stored address widens
nothing. A failed fetch of it is tried again on the next refresh.

A group's geo files are fetched in the background (`GeoGroupFetcher`, through `refreshSource`, so with the
150 MB ceiling, the stored validators and the cut to the categories the rules read:
`docs/map/vpn.md`, *The geo databases are ours*), never in the way of a refresh or a connect: when a profile
arrives, on every later refresh of that provider (an unchanged file costs a validator, and one behind a
redirect too, since the validators go on every hop), when a change of the user's leaves a rule waiting for its
file (a rule added, a group switched on, an address edited), once a session a person
pressed for is up (`docs/map/vpn.md`, *A press asks for the files its session lacks*), and on the
scheduler's tick for the user's groups once a file was last checked more than twelve hours ago, a check that
found it unchanged (a `304` or a matching digest) included, or at once while the held file lacks a category a rule
reads. A fetch the user did not ask for (the tick, the settle at the start, a provider's refresh) takes only an
address that a rule reads in a group that is on, whether the user typed the address, the first run wrote it (`_seedUserRuleGroup`)
or it stands blank. Nothing is fetched for a group switched off: switching it on fetches at once, and its rules say so
(the person, 2026-12-23). With no geo rule the app contacts no geo host, as PRIVACY.md says. The tag verdict runs on each
fetched inventory, for a group that names no address against the file it reads (`geoAddresses`), and `watchRules` fetches again when a rule reads a category the held file lacks. Each
address is judged again against the origin that answered, as at delivery; on the watch path, which has no
answer in hand, a provider's stored address is judged against the stored subscription address
(`storedGeoAddressAllowed`), as `docs/map/vpn.md` says. A failed fetch keeps the file already held. A record of a file whose code cannot be told for certain, one with two codes or a
group in it, is left out and the rest of the file stands. A geo code longer than 93 characters is refused where a rule or profile
names it (`maximumGeoCodeLength`), and a rule stored before that is never waited on. A source refused for size
by the schema step keeps the digest of the file held before it as its upstream digest.

No provider icon exists. Provider and server names carry emoji instead. Happ percent-encodes emoji
in a server name but takes them literally in a subscription header: read both. A flag emoji in a
server's name becomes its country and is stripped from the name, or it draws twice; a delimiter
(`|`, `-`, `–`, `—`, `·`, `:`, `/`, with its spaces) that followed a leading flag goes with it. A refresh
keeps a subscription's row when the link is the same, or when a dropped row and a new link read the
same without their names (`linkWithoutName`: the fragment, VMess `ps` with it, or the mieru profile name), and
that text belongs to one dropped row and one new link, none other on either side (`pairRefreshedServers`). Up to schema 52
a Clash entry was stored with only some of its options, so its row is found on the first refresh by the link that
those versions made of the same entry (`ParsedServer.formerLink`, written by `_formerLink` in `clash_document.dart`), under the same rule. Once a group holds a document, that link
is not asked for. `test/fixtures/refresh_pairs.jsonl` holds the answers of the old code, a renamed VMess server aside, and
`clash_upgrade.jsonl` the links it stored, for entries with inactive options too. More than 500 servers are
paired on an isolate of their own. The kept row keeps its id, so the selection and rules that name it survive a provider's
rename. It takes the fresh link, name, protocol, transport, host and port from the parse: where the
link reads as another address than the row holds, the row's last ping goes. A flag in the fresh name
sets the country; without a flag the row keeps its country while the host is the same. A changed credential, host,
port or option is another server, and an ambiguous pair is two deletions and two inserts: never guess which
id became which link. A refresh never rewrites or pairs a row of the user's own.
A server whose link carries no flag takes the country of the session's exit, which the core's echo names with
the address (`ExternalAddresses.country`: the IPv4's, else the IPv6's, lower-cased). `exitCountryLearning`
(`lib/data/exit_country_learning.dart`) stores it in `servers.country_code` through
`ConfigRepository.learnCountry` on each echo answer, never on a change of the live node, which after a balancer
re-pick names the new pick while the answer held is still the previous pick's. A later answer replaces an
earlier country, so one that moves is followed; an answer naming none keeps what is stored. Whether the link
names a country is read from the link itself (`parseLink`), not from the stored column, which may hold an
exit's country. The write holds only while the row still holds the link the session runs:
`learnCountry` matches that link in the same update. A name-only change is still that server, so the
carried link follows the row; an edit that changes anything else matches no row. A refresh that brought a
flag is not overwritten, because the new link names its own country. A pool whose pick the core reports
learns like any saved server; a node with no saved row learns nothing. Nothing is looked up on the
device, and nothing is fetched for it.
A `304` rewrites nothing, so a change in how names are read reaches stored rows only through a
schema step that clears the stored validators.

The traffic limit and the expiry are shown, never enforced: the app carries traffic past both, and an
expired plan reads «Expired» in `danger`. A provider's site and support links are shown only when
they are valid addresses.

The user's default rule group is permanent (`rule_groups.is_default`, seeded at the first launch and
marked by the schema-16 step on the one group with no provider), labelled from i18n and typed into by
the user. Beside it the user keeps any number of groups of their own, each made from a routing link,
named by them, with no provider: they are renamed, deleted and switched on or off, they sit after the
default group in the order they were made, and a name that another group answers to, a provider's group
included, is refused without regard to case. A provider's group is never renamed or deleted by the user.

All groups, the user's and the providers', are one list ordered by `rule_groups.position`: a new group takes
the next place, and `RuleRepository.reorderGroups` writes the whole order (a group the list leaves out follows
it). A provider's group applies to its own provider's servers only. A group of the user's own, the default
one included, applies to «All servers» or to a set of server groups: `rule_groups.scoped_to_server_groups` says
which, and `rule_group_scopes(group_id, provider_id)` holds the set, the user's own servers being a provider like
any other. The flag is the only way to tell an empty set, which applies nowhere, from «All servers»; both
sides of the link table cascade, so deleting a provider takes it out of every set and a set left empty is never
widened. `RuleGroupWithRules.serverGroupIds` is null for «All servers» and for every provider's group, else the set
(`appliesNowhere` when empty). `setGroupAppliesToAllServers`, `setGroupAppliesToServerGroups` and `toggleGroupServerGroup`
(one server group in or out of the stored set, so quick taps all hold) write it and
refuse a provider's group (`RuleGroupScopeFixed`); no response, withdrawal or refresh writes it.
`createGroupCopyingRules` makes a group of the user's own from another group's rules once, route targets
included, on «All servers»; the source's geo addresses, resolvers and strategy stay behind, and an `app:` rule
is a rule like any other, so a provider's app list comes across as ordinary rules. Any group's rules and DNS
fields are editable by the user, a provider's included.

A provider's routing profile, its per-app list and their withdrawal apply at once, whatever the subscription's
transport: the user consented to everything that provider sends over it when they added the subscription, the add
flow warns about an `http` one, and removing the provider's own rules is part of that. There is no tap and nothing
waits. A delivery replaces the group's rules, geo addresses, DNS and strategy together
(`RuleRepository.replaceProviderGroup`), a `304` reads no profile, and a withdrawal empties the group
(`clearProviderGroup`), each in one transaction. A write the store refuses leaves the group as it was and keeps the
stored validators, so the next refresh is answered in full and tries again. A provider's group is named by the provider's own name: the delivered profile's `name` where
it carries one (`rule_groups.name`), else the provider's name (`RuleGroupWithRules.label`); a name that clamps to
nothing is no name, and the app never makes one up, a group made from a per-app list included.

Each group of the user's own may carry resolvers and a domain strategy of its own (a link brings
them); which group's answer a session uses is the order of the user's groups in
`docs/map/vpn.md`, *Both rule sets always reach the engine*: the group read first wins, the default
group, when included, always setting both from the setting. That section also says which kinds of rule
honour the order of groups and which do not. A name taken includes the default group's own title in
the language of the interface, which the caller passes, since the group holds no name.

The user's own configs are the user's to add, rename, replace and delete. Replacing one writes the
new config onto the same row (`ConfigRepository.replaceServerConfig`), so its id, the name the user
gave it, its place, its Favourites mark and when it was added stay, and a selection or a rule that
names the row still does. The last ping is cleared only when the host or the port changed. A flag
in the new config sets the country; with no flag the row keeps its country when the host is the
same, and the country is cleared when the host changed, since it was learned from the old
endpoint's exit. A subscription's servers are the provider's: the user cannot rename, replace or
delete one, and a
subscription's own name is its `profile-title`, so the repository refuses to rename it and the group's
menu does not offer Rename. A provider that carries the live connection is not deleted. Only the user removes a
subscription's last copy. A refresh that drops the connected server keeps it until the session ends or another replaces it, and the
removal is swept after. Nothing sees the end of a session that Android, a force stop or the tile ended with no
interface up, so `settleUnseenSessionEnd` sweeps at launch and before a start with no interface connects. At a session's
end the sweeper listens for the record to be released as well as the core's disconnect. On an error the core can
clear its pool report just after the status arrives, so the sweeper checks again on the next turn. It joins subscriptions at
the same address before removing pending servers, since a listed twin can keep a star or selection. A kept row
left in the store would join the next Auto pool and be kept for that session too. Which servers a session is on,
`ActiveConnection.carries` reads by id from the connect's record, which a tile's start and an earlier process leave too.
The core's report names them by host, port and protocol, which a provider can give to every server it has, so it
counts only while no record names the running session: a record cleared for a replace the process did not outlive, one
the store could not give, a switch the core has not confirmed, or a core mark that is another session's.

### The published pages are the spec

The pages under `docs/providers/` in `glitch-vpn/docs` are the specification the app is aimed at,
written to cover the whole scope before it is built, so they describe behaviour that is not built
yet. Where the code and a page disagree, the page is right by default and the difference is app
work: raise it, file it, and leave the page alone. Rewriting a page to match the code destroys the
only record of what was decided, and no test can catch it. Several fixtures quote those pages by
path and two claim to be verbatim; `test/conformance/` was written line by line against
`responses.md` and `subscription.md`.

Three edits to a page are legitimate, and no others: the page is stale against a decision settled
later (find the decision first — "why is this ignored?" is usually "it is scheduled"); a parameter or
behaviour that is built and the page never covered; a contract change the person asked for. Anything
else is a question. Where the contract needs the plugin changed, changing the plugin is the answer,
not designing round it.

The provider pages do not describe the user's own rules: a provider defines, updates and withdraws
its own group, and how the user manages theirs, and whose wins an overlap, is the user's business.
State a provider's limits — its rules are visible, can be switched off and cannot be hidden — and
stop. The `x-hwid` switch is the exception: a provider has to know the identifier can stop arriving
and that nothing it sends brings it back.

How each response is handled — an empty `200` or `204`, `402`, the `4xx` retries, `410`,
`fallback-url` — is `responses.md`'s, and the conformance suite holds the app to it; this file does not
copy it.

The site is mkdocs-material on GitHub Pages, published by a workflow (the Pages source is set to
GitHub Actions by hand), `site_url` carrying the `/docs` subpath, `mkdocs build --strict` on every pull
request without a deploy. It is English only, `lang="en"`: a translation widget would report every
reader to a third party, on a privacy tool's documentation, and a machine-translated routing
instruction costs a reader their traffic. A page edit — one of the three above — keeps its writing
rules: the user's half carries no implementation detail (no engine names, no FFI); the provider's half
states exact behaviour, every ignored parameter with its reason; every limit a reader can hit appears
in the reader's terms; screenshots come from the goldens, one theme; terms follow `en.i18n.json`.

### What a provider may set

- `new-url`, `new-domain` and `fallback-url` are honoured. Every
  `hide-*` parameter is ignored.
- **A new address is held to the fetch that named it.** `judgeMove` (`net/subscription_move.dart`) reads a
  response's `new-url` (else `new-domain`, the stored address with its host replaced and nothing else
  of it) against the stored address and the `NamingSource` of the fetch that carried it (the host that
  answered, a fallback included, and the hops it took), as every other address a response names is
  judged (*The subscription transport*), and answers the target or nothing. A stored address or an
  answering host on `http` moves nothing. The target is taken only by the rules a pasted address meets
  (`isFetchableUrl`, a length cap, an ASCII host) and the link host grammar (`hasWellFormedAuthority`),
  with no `%` in its host and no trailing `..`. A target on the user's network that the stored address
  and the fetch are not both on moves nothing, since storing it would unlock local `autorouting`, geo
  and `fallback-url` addresses for that provider. So does a target whose scheme the fetch's security
  would not follow, such as `http` under `https`, an address equal to the stored one, and anything the
  transport would refuse.
- **A subscription moves when the new address delivers servers.** A refresh reads the two headers
  on any answer, including a refusal, a backup and the first redirect. In their absence the leading
  run of `301` and `308` redirects from the primary or a proposed address can name another host.
  A temporary hop ends that run. A permanent redirect that already supplied the list costs no second
  request. One without servers cannot displace an earlier name.
- `subscriptions.move_url` holds the pending address across restarts, separately from the backup.
  Only a primary list with servers that names no move withdraws it. The refresh follows up to five
  distinct addresses, even after a `304`. It commits one move per update. A further name in the new
  list waits for the next update. A pending move keeps an empty list from clearing servers, a refusal
  from stopping retries and a missing backup header from withdrawing the backup.
  Only a destination with servers supersedes an accepted answer, including a `304`
  or an empty `402`. The accepted answer decides notices, the next try and the routing fetch.
- `SubscriptionRepository.whileAt` compares the stored revision inside each write transaction.
  Changing the link or pending address, writing a list or fetch result (including a `304`), and
  joining another subscription advance that revision in the same transaction. Even within one
  second, an older answer cannot clear a newly joined list. The scheduler ignores an overtaken result.
  An error rolls back the whole write. Selection and update route changes are announced only after commit.
  The move and the list land together, with validators, backup, profile address and fetch time cleared.
  A stop before the remaining details land leaves a full update due immediately. After a list or a `304`, the
  refresher asks `joinSameAddress` to retry at the current address, since a new profile can resolve
  a routing conflict. A failed join leaves the committed result standing and does not
  prevent the pending server sweep. Home uses the surviving group for the result and the original id for Stop.
- A provider's text reaches the user in one place: its `announce` appears in the notification centre
  (F8's inbox) as plain text, marked as the provider's, at most 300 characters (`Subscriptions.announceLimit`).
  A link in it is the markup's `[text](address)` with an http or https address and opens only through the
  interface's warning (`NoticeText`, `docs/map/app-ui.md`); anything else shows as text. The user can turn a provider's notices off in
  Settings (`announceEnabled`, on by default, written by no response). The data layer keeps the text as a
  notice (*Notices*, below) and reads no link in it.
  Third-party text in the client is a channel for advertising and for "your subscription
  expired, pay here", which these limits keep narrow. INCY's banner and push surface (`banner-*`,
  `sub-info-*`, `sub-expire*`, `premium-url`, `announce-url`) stays ignored.
- The routing mode's catch-all, `disableIPv6` and `disableUDP` are the user's settings. A profile's
  `GlobalProxy` and kill-switch values are ignored, so a provider whose profile assumes direct-all sees
  all of the user's traffic — the pages tell providers so.
- A routing profile arrives in the app's own format or in Happ's or INCY's shape. The app's own exists
  because theirs cannot express `process:` rules, `app` rules, or `reject` for an app.
- A provider cannot set DNS `hosts`: a pin such as `bank.com → <its address>` is a redirect, so a
  profile's `dns.hosts` is dropped at parse. It may deliver `servers` and `directServers`.
- A provider's `servers`, `directServers` and `domainStrategy` are stored on its group like any group's
  and apply as that group's, in its place in the order (`docs/map/vpn.md`); there is no consent switch.
  A provider's resolver loses any `#…` fragment when the rules are assembled (mihomo reads it as the
  interface or proxy to dial through, and `#DIRECT` leaves the tunnel); the user's own resolvers keep
  theirs. Standard's choice of resolvers is `app_settings.standard_dns` (`StandardDns`, `setStandardDns`); Custom's
  addresses are the default group's `dns_servers`. Those are what Advanced shows and asks, so `setDesktopAdvanced` writes the
  preset's address there on the way in (none for Automatic and Provider) and reads the choice back on the way out, and in
  Advanced `setGroupDnsServers` on the default group stores the choice with the servers. `hosts` belongs to the user's own groups (`RuleRepository.setGroupDnsHosts` refuses a provider's,
  `RecordsNotInProviderGroup`), and fake-ip is the user's global setting.

### Notices

Everything the notification centre lists is one table, `notices` (`NoticeRepository`): a provider's
announcement, a refused update, a release of the app
(`NoticeKind`). A dismissed notice stays hidden in the table so the same text is not new again.
Withdrawal (`withdrawn_at`) ends a notice's run and keeps it as history.
`dedupe_key` says what makes two notices one (the announcement's text;
`refused`; the version), and a unique partial index
holds one standing notice per (kind, provider, key); every insert ignores a conflict, so the interface and a
background run cannot add one twice. `provider_id` cascades on a provider's delete and is null only for the
app's own `newVersion`.

- An announcement is recorded inside `applySuccess`'s transaction (`recordAnnouncement`): the standing text
  again changes nothing, another text withdraws the standing one and adds an unread one, a missing `announce`
  withdraws it, and `304` or a failure changes nothing. A text that returns after a withdrawal is a new item.
  The 20 newest announcements of each provider are kept, pruned in the inserting transaction, with no age
  limit, and the standing one is never pruned. A provider switched off still records; its notices are hidden,
  and `unpushed` decides them as not pushed, so an old text does not push when the switch comes back on.
- A definitive refusal of an update (a 4xx but 402, 408 and 429; a 402 is the subscription's state, not a notice) is `recordUpdateRefused`:
  the status code, the reason where one is known (`refusalReason`: a device limit, spent traffic, a past end)
  and the provider's plain message, cut to the same 300 characters as on an empty subscription.
  The page takes `NoServers.providerText` from the current answer, including an `announce` header
  ahead of the body, whether or not servers remain. With saved servers the answer has to match
  the stored revision. After a restart or a background refresh `SubscriptionRepository.watchAll`
  falls back to the standing notice's body even when dismissed. The words belong on the page only
  while the update is rejected or ended and the reason still matches. The notice and push use
  the body alone.
  The body decides even under an HTML content type. Markup contributes no message. A JSON object contributes
  only a string in `message`, `detail` or `error`. Each refusal replaces only the code, the reason and the text of the standing notice,
  preserving its arrival, read, dismissal and push times. A success (`applySuccess`, `touchFetched`) clears the run, so a later failure is new. A
  network error or a temporary code notes nothing.
- What a provider wrote is quoted whole (`refusalWords`, `SubscriptionDocument`), in the notice as on the provider page, for a
  refusal, a `402` and a signed `200`: both are on the person's own screen, so a link with their key in it stays, and so does an
  `announce`. Two things are not quoted:
  - a server's echo of the path it was asked (`Cannot GET /sub/token`), compared as plain text with `FetchResponse.asked`, the
    address and each redirect of that fetch. The same path inside a link is the provider's own word;
  - a body that reads as a list or a configuration, encoded or not, a server of an unknown scheme and an HTTP proxy with a login
    among them (`_listsServers`). A form nothing here reads, such as another client's INI or a cut base64 list, passes for a message.
- `recordNewVersion` keeps one standing release notice, replaced by a newer version, and
  `clearNewVersion` deletes it once installed.
- The record methods `applySuccess` calls take the time they are given and join its transaction, and throw;
  `recordNewVersion` and `clearNewVersion` are entry points of their own and return a
  `Result`. The user's own
  (`read`, `readAll`, `dismiss(ids)`, `markPushed`) read the clock; `restore(ids)` brings back exactly
  the dismissed ids it is given, as Undo after Clear all does. `NoticePusher` and `CarriedServers`
  are the interfaces a background run is built on: the first posts what no push was decided for, the second
  tells a refresh which servers a running tunnel carries without starting the core.

### A link from outside

`incomingLinkFrom` (`incoming_link.dart`, read on a worker by `readIncomingLink`) is what the OS
listener turns a `glitch://` link into: `IncomingSubscription` (the address, and the same masked
past its host, never with userinfo), `IncomingServer` (the parsed server and the fields its link sets,
each cleaned for display; a name empty after that is the address), `IncomingConfigs` (the payload for Add and the
parsed servers in payload order, used by the TV's confirmation), `IncomingRoutingProfile`, `IncomingDeviceLink` (`glitch://link/…`, the invitation of a device link, read as written: printable ASCII only, no trimming or case folding beyond ASCII), or `IncomingRefused` (unreadable, encrypted or containing only refused entries). A link over
`maximumIncomingLinkLength` (64 KiB), one holding a CR or LF, another scheme, a payload with no server that reads, and
`autorouting/` are refused. `serverShareLink` (or `serverShareLinkOrNull`, null for what it throws on) writes one server's link (several, a subscription address or nothing is an `ArgumentError`) as `glitch://import/<base64url>`, the form it reads back as `IncomingServer`. `linkWithFingerprint` sets or
drops a link's `fp` as text, so everything else of the link stays as it came. A document keeps its own, and offers no choice (`setsFingerprint`).

A refusal that names an unsupported server carries the parse failures. A scan
and a deep link use the same rejection count and format message as Add.

`readReceivedConfig` uses the same classification for a device transfer, under the config payload limit rather
than the OS link limit. It retains the imported config text separately from the facts shown in confirmation.

### A routing link

`glitch://routing/add/<base64>` is untrusted input from outside the app, and its profile passes every
check a provider's does, from the same code. `readImportedLink` peels it with routing delivery's own
peeler (`routing/add/` and `routing/onadd/`, whitespace and percent-encoding tolerated) into
`ImportedRoutingProfile`; `readRoutingLink` reads the parsed profile into a `RoutingLinkImport` on a
worker under the 8 MB cap (`readRoutingLinkOnWorker`); and `RuleRepository.createGroupFromRoutingLink`
writes it as a new group of the user's own under the name the user gave. Nothing about it reaches a
subscription, the default group or the settings.

- The group holds the profile's rules in its order, its geo addresses, its resolver lists and its
  domain strategy, in the group's own columns. A matcher the profile repeats keeps its first (`matcherKey`
  folds what the routing page publishes: `domain:.ru` is `domain:ru`, a trailing dot, `1.1.1.1` is
  `1.1.1.1/32`), the one the parser's reject, direct, proxy order lets win. The suggested name is the
  profile's own, else the host of its first geo address.
- The link has no subscription to vouch for it, so each address is held to the strictest case of a
  provider's: a geo address is `https` and off the user's network, a resolver is known to be public
  and, as under an `https` subscription, is not cleartext dialled outside the tunnel, and none of it
  is judged against an origin. A rule the core refuses (`ruleFault`, shared with the repository),
  a geo address that fails, or a profile that is not one or carries nothing refuses the whole profile (a link, unlike a
  provider's profile, is one payload the user is about to accept, so a partial one would mislead), as does one with
  `routes`, whose names belong to no subscription; it is named by
  the rule or by which geo address, never by the address. A resolver loses its `#…` fragment and a local or
  unreadable one is dropped; a domain strategy the engine does not list is dropped. Each is named on the
  import with the list it came from. `GlobalProxy` and `dns.hosts` are ignored, as for a provider. A rule that bypasses the VPN, one of prefix length zero included, is marked for the user to read before adding, not refused.
- The write runs in one transaction and judges the import again, since it waits in a drawer: a rule the
  core refuses, a geo address that is not `https` off the user's network, a resolver list that is not what
  `linkResolvers` keeps as written and a domain strategy the engine does not list each refuse it whole
  (`RuleEntryInvalid`, `GeoAddressRefused`, `ResolverListRefused`, `DomainStrategyRefused`), as do an empty
  name and a taken one (`RuleGroupNameEmpty`, `RuleGroupNameTaken`); a write the store refuses halfway
  leaves no group.
- The group's geo addresses are fetched like the user's: the write judged them (`importedGeoAddressAllowed`), so a
  stored address of any group of the user's own is dialled as it stands.

### A group's file

`RuleRepository.exportGroup` writes a group as the profile document a provider serves, and New group reads a file back
with `readRoutingFile` (`readRoutingFileOnWorker`) into the same `RoutingLinkImport`, `fromFile` set. A file does not say
whose it is, so it is let set more than a link for one reason: the panel shows each address and record of it whole before
Create (`RoutingFileContents`). A link, a provider's profile and `autorouting` keep their own readers.

- A file may set what the user may type: a geo address over `http` or on the home network, a resolver there or with a
  `#…`, DNS records (Happ's `DnsHosts` too). A geo address with a login is refused, since the request would carry it to a
  device of the home network, as is a resolver that does not read, a record that leads to no address or one whose name holds
  a `:`, an engine's matcher that can keep it from starting (`isDnsRecordDomain`, which holds typed names too); the panel says
  what was left out, in its place, and the rest is taken. A home or `http` address is fetched like one the user typed.
- Two keys only this reader takes, so every other reader sees an ordinary profile: `enabled` (written when off) and
  `appliesTo` (the names of providers; a provider's group is written for its own). A name that no provider here has, or
  that several have, adds none: the set is never widened, and one left empty applies nowhere. The group goes last, whatever
  its place was.
- The rules to a server, a provider's Auto or a chain stay out: found again by name they could go to another provider's
  server without a word. `ExportedGroup.rulesToServers` counts them for the question before the file is saved, and a group with nothing
  else gives no document. An app sent two ways is written once, by its first rule, which decides; a provider's resolver
  is written without its `#…`, as a session asks it.

### A rule that routes to a named target

A rule with the outcome `route` names where its traffic goes, in two tables beside `rules`:
`rule_targets` (one row per rule, deleted with it) holds the kind (`server`, `group`, `chain`,
`providerName`) and the reference, and `rule_target_hops` the servers of a chain, entry hop first. The
reference is `servers.id` for a server, `providers.id` for a provider's group (its Auto) and for a name
a provider's routing profile gave, and each hop's `servers.id`; deleting the row nulls it, so the rule
stays and its target reads as missing (`RouteTarget.isMissing`), with the label it had kept for the
list. A chain is two or three servers, none twice; `app` and `process` rules take no route
(`RuleFault.appCannotRoute`). Writing a rule's outcome away from `route` deletes its target. The text
view never reads or writes `route`, and an exported profile leaves it out.
The text view writes a group's rules as one list in the order the user wrote them
(`RuleRepository.replaceGroupRules`): a line equal to a stored rule leaves it in place, a new line is
inserted before the next rule that stays, a rule with no line goes, and a `route` rule keeps its place.

A provider's profile routes with `routes`, a list read the same in both shapes:
`{"server": "<name>", "match": [...]}` or `{"chain": ["<name>", "<name>"], "match": [...]}` (`_routesOf`). A `routes`
that is not a list (null included), holds more than 256 items or more than 10,000 different entries in their `match`
lists together, or has an item with neither or both of the keys `server` and `chain`, a chain that is
not two or three different names, or a `match` that is not a list refuses the profile, and the group stands: leaving
the route out would send its sites elsewhere. An entry inside `match` is left out and counted as in every list, and one
two items hold stays with the first, as the core would read them. A name
is cleaned like a server's, and stored as written, its flag included: a `providerName` target, or a `chain`
with `rule_targets.provider_id` set and the names as the hops' labels (`RouteTarget.namedChain`). The provider is the
one that sent the profile, never one the profile gives. `serversNamed` (`route_target_names.dart`) looks a name up
at each connect and each time a row is drawn, so a name keeps its rule when the key behind it changes: the cleaned
names are compared whole, one longer than a server's is drawn (`maximumDisplayedText`) matches nothing, a written flag
is compared with the one in the server's link rather than the learned country, and a row waiting for removal answers to
no name. The answer for a name is kept on the list of servers it was looked up in. A name several servers have is a group, and in a chain the first of them.

### The HWID

A random identifier made per install — nothing hardware-derived — sent as `x-hwid`, on by default.
The user can read it, switch it off or make a new one in Settings › Connection (K15); a provider can do neither. Since it is per install, a
reinstall uses up a device slot and two installs on one machine count as two devices; the pages tell
providers so. It is 32 characters `0-9a-f` without dashes, because a provider's own filter refuses a
UUID with dashes. It is one value for every
subscription, not one each: a per-subscription value would burn a device slot every time a link is
removed and added again, and keeping ids for deleted providers would keep correlation material after
the user asked to remove it. Correlation across providers is accepted, and a new value breaks it on
demand. It also crosses a redirect to another host — accepted: the subscription address already holds
a provider token, so a party reading the id learns less than it already has, and stripping it would
break device counting when a provider moves domains.

### The subscription transport

- Windows fetches a root only for a program that verifies a chain through it, and Dart's TLS does
  not, so on a fresh install a fetch fails until another program has brought the host's root. A
  browser does not: Edge and Chrome carry lists of their own. Before any fetch, on Windows, the app
  adds the certificates in `assets/certificates/common_roots.pem` to `SecurityContext.defaultContext`.
  Each root is taken from Mozilla's CA list and from nowhere else; the file names the extract.
  `defaultContext` is one per isolate, so a fetch made in another isolate needs the same call there.
  These roots stay trusted when an administrator removes one from Windows' stores, until a release
  drops it from the file. Dart does not read Windows' list of distrusted certificates either way.
- Only `301`, `302`, `303`, `307` and `308` are followed (`isFollowedRedirect`); every request is a
  GET, so a `303` is followed as the `302` is. A redirect from `https` to `http` is refused;
  an `https` target is always followed, an `http` one only from `http`, any other scheme never. Plain
  `http` the user typed is allowed. The refusal from `https` to `http` is an answer (`InsecureRedirect`), not a
  `TransportFailed`: its reason is `insecureRedirect`, kept beside the servers from before too, and the way on is
  another link. A backup that leads to `http` leaves the primary's own failure standing, and a primary that leads to
  `http` keeps that reason unless the backup brings servers.
- A subscription's `ETag` and `Last-Modified` belong to the exact address that supplied the list.
  Only the first request to the stored address sends them. A list from a redirect or backup clears
  both marks, so the next primary request asks for the full list even if both addresses use the same mark.
- A plain-http subscription is marked insecure, and only that boolean leaves the repository, never the
  address: the address is a credential, and plain `http` shows it to every hop.
- A fetched body is capped at 8 MB: a subscription is a list of links, and the cap is the guard
  against a hostile host. One link is capped at `maximumLinkLength` and a payload read on a
  worker (`parseOnWorker`, the `autorouting` profile's included) has the `parseDeadline`, after which
  the worker is killed and the payload counts as unreadable; every read of a link is linear in its length (`trimLikeGo` included).
- One answer gives at most 20,000 servers (`maximumAnsweredServers`) and one profile of a provider 50,000 rules
  (`maximumProfileRules`), counted on the worker, since every start reads them all again. An answer of more, like a body
  over the 8 MB, is `AnswerTooLarge`: the servers from before stay, it is recorded as a try, in the background too, the first
  fetch does not ask again, and the app waits a day (`RetryHolds`, with no status) unless the person presses. Add and Update say
  «Subscription is too large». One the worker could not finish, out of time or not started, is a failure that may
  pass. Lists that may be cut short add servers only up to the same number and still take none away. A profile with
  more than 50,000 rules or an `autorouting` answer over 8 MB is refused with the same wording through
  `routingRefused`. The existing profile stays in place and the server list is processed as usual. Of each resolver
  list the first 16 entries count, none longer than 512 characters, as in a file. The rest are left out and counted.
- Plain-http subscriptions stay in the automatic refresh. The insecure mark covers the `routing` header too.
  The checks on a provider's `direct` entries above apply on every transport.
- An address a response names may reach the user's own network only when the subscription itself
  lives there. That covers every address a response names — the `autorouting` address, a profile's
  geo addresses, `fallback-url`, a profile's resolvers — and every redirect hop of a subscription
  fetch or a geo download, judged against the origin rather than the previous hop. The transport
  reports what the hops were as two booleans on `FetchResponse`: whether every hop
  was on the user's own network, and whether any hop was `https`. The addresses themselves (`FetchResponse.asked`)
  serve only to find them in the provider's words, and are neither stored nor logged. What a response names is judged
  against the strictest of the origin and those hops (`NamingSource`). A failed fetch is judged by the hops it took, as
  a successful one is. So a local subscription that
  redirects out lends the host it lands on nothing, and an `https` hop under an `http` origin cannot
  name `http` addresses. A fetch made for a named address (the `autorouting` profile) tightens the
  source for what its own body names. Each is also held
  to the subscription's own transport (`docs/code-style.md` §4.7); a resolver is judged by
  `resolverAllowed`, and under an `https` subscription, or with no origin, one that is cleartext and
  dialled from the device outside the tunnel is refused: `http`, `h2c`, `tcp+local`, `udp+local`,
  `localhost`. A provider's stored resolvers are held to the same rules again
  when a session reads them (`RoutingRulesService`), against the subscription's origin, or the strictest
  one when there is none, so a row stored earlier does not outlive the policy. A user-typed geo or DNS address
  stays unrestricted. A fix that guards an address has the transport that dials it in scope: the hole
  is often one layer down.
- Anything carrying a scheme is read through `Uri`; only the forms `Uri` cannot take are read by
  hand, and percent-decoding happens in one place. A host with any code unit above 0x7f after
  decoding is unreadable and refused, never folded: the engines map `１９２.１６８.１.１`, circled
  digits, soft hyphens and variation selectors to ASCII before they dial, and Dart leaves them as they
  arrived. The same host is refused as a redirect or geo target (`isAsciiHost`).
  `Uri.decodeComponent` throws `ArgumentError` for a malformed escape and `FormatException` for a
  well-formed one that is not UTF-8: catch both.
- A hand-written parser that must agree with another one — `resolverIsLocal` with Go's authority
  grammar — is checked by sweeping the input alphabet against the other parser, not by examples.
  Examples show that a bypass exists; a swept space says when to stop looking.
- A saved server's host is stored in the core's spelling (`hostInCoreSpelling`: an IDN as Unicode,
  an IPv6 literal without brackets, a punycode host as written), since the core reports it so and
  the live-connection match compares them. That match puts both sides in this spelling, so a host
  saved in another spelling still matches, with no schema step.
- One provider's failure never ends the refresh of the providers after it.

- **A download goes the way the user chose** (`app_settings.update_route`, `update_proxy`, the four
  `update_*` selection columns; B-0315, B-0359). Both transports take an `UpdateRoutes`, which a download
  asks for its routes once, with its owner (`UpdateOwner`) and its address, and tries them in turn
  (`attemptAcross`; `RoutedHttpClient` builds the `HttpClient` of each route). Which failures send a
  download on to the next route is the transport's, and the same for a subscription and a geo file: whenever the
  route did not bring the whole answer, at whatever hop it broke, a redirect's host that is closed (GitHub serves a
  release's file from another one) and a body cut short or stalled included, and the next route starts from the first
  address (`RoutedHttpClient.fetch` follows the redirects for both). An HTTP error is a refusal, heard by its status
  even if its body stalls. By the direct route it ends the attempts. Through a server or a proxy it may be meant for that
  address alone, so the next server is tried, and it counts as the provider's only where every route tried was refused;
  beside a route that failed, the failure is the result. A `402` is no refusal: it brings a list by any route. A proxy's
  `407` is the proxy's own failure. A body over the ceiling, a disk error and a redirect the policy refuses end the
  attempts.
  A list with neither a length nor chunks (HTTP/1.0, a proxy with buffering off) ends when the connection closes, and a cut
  one looks the same (`FetchResponse.mayBeCut`). It is taken: it adds and changes servers and clears no list, and its
  validators are not kept, since a `304` would keep the rest of a cut one away. Where it lacks a server the
  subscription holds, the page is asked once more within the same time, and what both answers lack is removed. A
  download let past the kill switch is not asked again and removes nothing. A link that a cut shortened goes when the
  whole one comes.
  One subscription refresh has five minutes for route selection, connecting, redirects and reading.
  Each request gets an equal share of the time left among the known addresses still to ask. At each address, once the second route has begun, no other begins after thirty
  seconds.
  `DownloadRoutes` reads the stored choice at
  each download, so a change reaches the next one. `directly` dials the network as it is, ignoring the
  platform's proxy variables; on Android the app's own package is outside the tunnel (`docs/map/vpn.md`),
  so that is the device's own network whether or not a tunnel is up. `proxy` dials the address stored
  beside it, one line `scheme://[user:password@]host:port` with `http`, `https` or `socks5`
  (`ProxyAddress.parse`): an HTTP proxy through `findProxy` (its login is sent as Basic, so one holding `@`
  or a space is refused at parse), an `https` one through a TLS dial of the proxy, and SOCKS5 through
  `connectThroughSocks5`, which sends the target's name to the proxy so the lookup is its own. `server`
  goes through the selection stored with it (`AppPreferences.updateServer`, written with the choice by
  `setUpdateServer`; `setUpdateRoute` refuses it): one server's link, or those of a provider or
  of every provider, at most three tried in turn
  (`maximumServerAttempts`); none alive is `UnusableUpdateRoute`. A download needs a server that works, not the best one, so
  of a pool of any size eight are asked (`maximumCandidates`; the person, 2026-12-28: a subscription can hold 4,000):
  the one used last, those with the best stored pings, then others, of different hosts before several of one
  (`likeliestServersFirst`). They are pinged together (`VpnService.measurePingsOnEngines`), the first that answers
  is taken and the pings of the rest end; when it fails the rest are asked again. Where none answers the next eight follow,
  48 at the most (`maximumAsked`) and for half a minute of pings in all; a server that answers has the time of any download,
  ten seconds of silence, fifteen for a geo file. Only a press with the question about the kill switch behind it asks eight and has
  the ten seconds of one `ServerSearch` for pings, relays and connections, which stand still while a download comes; there a
  server that lets the connection hang has half of what is left, so those after it have their try. Each server is pinged and
  gone through on the engine a connect to it alone would take (`VpnService.enginesCarrying`, by the core's verdicts); left to
  the core, a link that Xray refuses for its `allowInsecure` is not tried on mihomo. One that no engine allowed here carries,
  the pinned one where one is, is passed over. Servers that did not answer
  or brought nothing are asked in turns of their own, since the first that answers is taken, and these alternate with turns of
  those not tried yet: a pool whose best eight are blocked is gone through, 24 new ones a download, and after a try without a
  network the servers that worked come by the second turn (a press before the question, with its one turn, alternates from one
  press to the next). Those not tried yet go by the last ping, and so do the first eight of those that gave nothing; behind
  these eight the longest ago asked come first, so that ones blocked for good do not hide the live ones after them (the person,
  2026-12-28). One server of a turn of those that gave nothing is tried where others follow. With those not tried yet
  stand the server the session is on, one that answered a ping after it gave nothing, and one that carried a download and has
  not failed one or been silent twice since. The memory is kept while the app runs; once all had their turn they begin anew. A server is reached through a loopback
  relay the core opens for its link (`ServerRelayRoutes`, the route `RelayedUpdates`): one for each server,
  shared by every download through it for as long as one is on it, then kept for 45
  seconds, inside the 60 the core keeps an unused one. Two at once would greet a WireGuard or AmneziaWG server with the same
  keys, and it answers only the last, so the first download would stall. Every download gives its route back
  (`letGo`), and the last one closes the relay where it failed. Which of a pool answered first is kept as long as a relay, so one refresh
  asks it once; that none did, or that the one which did failed, is not kept, since the next press may find the network back. An explicit choice never falls back to direct: a proxy that cannot be dialled fails
  the download, and a chosen proxy whose stored address reads as none, or a server no relay opens
  through, is `UnusableUpdateRoute`, which dials nothing. **`directly` falls back**, in Standard and in Advanced
  alike, since it is also what a person who chose nothing has: after a download the direct route failed, the
  owner's servers, asked as a pool is, one not measured only where none answered, at most three, stopping at the first that
  does not fail, and an owner with none leaves the failure as it was. The owner is the provider for its
  subscription, its `fallback-url`, its `autorouting` profile and the geo files its group names, and
  the user for the groups made from a routing link and the geo addresses the user typed (a subscription
  is always a provider's, and the user's servers are the ones of «My configs»). So under this
  fallback a provider's address never reaches another provider's server or the user's. The two built-in
  geo addresses and their `.sha256sum` (`isBuiltInGeoAddress`), when they are the user's to download, may go
  through any saved server, since they are the same for everybody and carry no token: the user's own
  first, then the others in their stored order, at most three in one download and none pinged for the
  sake of the route. A later download takes up after the servers that failed or answered with something
  that is no file (a `403`, a block page; `UpdateRoutes.broughtNoFile`), so three that cannot bring
  it do not stand in front of the rest, and one that carried it stays first; the place is kept
  while the app runs. An address the user typed, a routing link's and a provider's keep to their owner.
  An explicit «Through a server» is not held to that: it carries every download of every owner through the chosen
  server, so over plain `http` that server sees the subscription address, token included. That is the
  accepted property of choosing a server, and nothing here guards it. An address on the user's own
  network (`isLocalHost`: the private and loopback addresses, a name of one label such as `nas`, and
  the suffixes only a LAN carries, `.local`, `.lan`, `.home.arpa`, `.internal` and the like) is never
  offered a server, whatever the choice: the server would dial it on its own network. Under `directly` no fallback is tried for it, under an explicit server it
  fails, and the transports refuse it again at every hop of a relayed download. «Through my proxy»
  does carry such an address, since a proxy at home is meant to. What came through a relay or a proxy
  is never reported as having stayed on the user's network (`everyHopOnUsersNetwork`, from
  `routeAnswersFromUsersNetwork`: only a direct download), so the addresses it names are judged as
  strictly as a remote host's. The relay's address and the proxy's keep their login, so neither is in
  `toString` and neither is logged. A route failure carries only the choice in force at the first attempt
  (`chosenUpdateRouteLabel`). The update toast, the reason a subscription has no servers and the geo file's
  card and rule rows all read that choice. Update all names it only when every failure shares it.
  Automatic fallback, an offline device and a download let past the kill switch name no chosen route.
- **A choice whose server is gone moves on.** A server that is deleted, that a refresh stops listing or
  whose provider is deleted clears its column through the foreign key, which would leave `server` with
  nothing to go through. The writers that do it (`ConfigRepository.refreshServers`, `clearServers`,
  `dropPendingRemovals`, `deleteServer`, `deleteProvider`) call `moveAbandonedUpdateRoute` in their own
  transaction, so no reader sees that state: a provider's server goes to that provider's Auto
  (`update_server_provider_id` says whose), a server of the user's own or a provider that is gone to
  `directly`. Each move is announced once the write commits (`ConfigRepository.updateRouteResets`) and
  handed on by `UpdateRouteResetter`, started by `updateRouteResetterProvider`: it settles once, at
  launch, a choice an earlier run left naming nothing (`launched`, which a download awaits), and
  delivers each move as one `UpdateRouteReset` on `updateRouteResetsProvider`, held until its one
  listener arrives. An event equals no other, so two moves of one kind in a row are two events;
  `UpdateRouteReset.directly` gives a new one each time it is read. A provider's Auto and Auto across
  providers stay while their providers do.

- **A background download waits for an unmetered network only when the user asked it to**
  (`app_settings.background_wifi_only`, off by default). `GeoGroupFetcher` asks its
  `BackgroundDownloadGate` before a fetch nobody asked for: the scheduler's tick (`onlyDue`), the geo
  files of a provider's scheduled refresh (`refresh(background: true)`) and the settle `watchRules` runs
  when it starts, which is the first emission of the groups stream. A manual refresh, a rule or an
  address the user changed and a pressed connect never ask, and a subscription's own refresh is never held back. A
  subscription the person adds or refreshes brings the files its group reads at once, those of an
  address it does not name (the user's own or the built-in one) too, where they are not held. The files the app carries are not among them (`BuiltInGeoRenewal`). A file
  already downloading is not asked for beside it; what that download's categories leave lacking is fetched
  after it. The files
  stay due, so the tick after the network changes takes them. The gate reads the platform's answer
  through `NetworkMeter` (Android's connectivity service, `DeviceNetwork.kt`, over the channel `io.github.glitchvpn/network`;
  every other platform is unmetered), and an answer that cannot be had reads as unmetered.

### Downloads through a server past the Windows kill switch

- The switch refuses the app's own sockets, and the core's service opens the relay instead (`docs/map/vpn.md`,
  *The Windows kill switch*). `windowsDownloadsOut` says which way there is: freely, into a tunnel that lost its link, through
  servers alone, or none, and `DownloadRoutes` asks it before every step.
- «Through a server»: downloads go on, by a press and by the schedule, subscriptions and geo files, and nobody is
  asked: who chose the way has given the leave (the person, 2026-12-28). `windowsDownloadsAllowed` is the gate of what the app
  downloads by itself, `windowsDownloadsHeld` of what is refused and of every line that says so, and `letThroughOffered` is
  false: where the server does not answer, the failure names it and offers no way round.
- «Directly»: a press on Update tries the subscription's own servers first (`HomeController.refreshWithoutAsking`), never
  another provider's nor the user's. One that brings an answer to keep ends it; what did not come is not recorded and is asked
  about. All addresses of one refresh share one `ServerSearch` (`ProviderOwner.throughItsServers`). Under Update all
  three go at a time, since the service has four relays to give, and all of them share ten seconds: whatever has not begun to
  come by then is left to the one question. The schedule never does it, and an add has no servers to try.
- `carriesPastKillSwitch` says which servers count, for the routes, the gate and Update alike, of those that an engine
  allowed here carries (`VpnService.enginesCarrying`); one that does not count is not even
  pinged. It leaves out a server from which the network reads whom a download is from (the core's `pinger.SendsInTheClear`):
  SOCKS, plain HTTP, VLESS in the clear, Shadowsocks without a cipher. Of the rest a server counts only where its link
  holds nothing but settings known to be harmless (`holdsOnlyHarmlessSettings`, `harmless_settings.dart`): the raw text of
  every form is walked against a list of names, and a name not on it, a field said twice or a form not read there does not
  carry. So a setting the core learns to read costs a question until it is listed, and never a query nobody was asked about.
  An ECH key given in the link passes, one to be looked up does not: the link may name the DNS server for it
  (`ech=name+udp://address`), which would get a plain query, at home too. What the service never opens is not listed either:
  an Xray document with WireGuard, a mihomo one with `dns` or `realm-opts`. An XHTTP server with a download address of its own
  and a TUIC one with an `ip` carry, and that address is connected to as well, its name looked up. A WireGuard or
  AmneziaWG config with several peers carries too, and the address of every peer is looked up and connected to. An `extra` is read as it
  stands and decoded once more, as the core may take either, and each that reads has to be harmless. With only such a server chosen,
  and with «Through my proxy», the question stays.
- A relay past the switch is closed with its last download. One kept from before is dropped at every event 601 and when the
  way changes: the service ends its relays with either.
- A press starts a stopped service first (`startStoppedService`): only one that runs says whether it carries
  relays. A service older than that, or a turn-on not kept yet, holds as before.
- A press while a connect or a disconnect runs waits for it, its button turning, then goes by whatever way there is. An add
  waits so too, behind its loader and with nothing stored, and asks the question where the switch holds then.

### One download past the Windows kill switch

- While the switch holds with no VPN up and no server carries the download, an add and an update answer `KillSwitchHolding` before anything is stored or
  asked. With the person's leave for that one download (`FetchLeave`, `fetch_leave.dart`) the same calls go through:
  `addSubscription`, `replaceSubscriptionLink` and `refreshSubscription` take `letThrough`. The block itself stays as
  it is. Nothing scheduled carries a leave.
- Update all over several is one question and one leave for each subscription (`refreshEverySubscription(letThrough:)`),
  one download after another. Before each the notifier waits out a connect or a disconnect under way: once a VPN is up, or
  nothing can be let past, the rest go the ordinary way, the one the connect cut among them. A try of theirs that was cut
  too (`RefreshOutcome.wasCutOff`) is made once more when the
  VPN carries it, waited for 15 seconds at the most (`letOutWait`); its row reads as updating until then. Any other
  failure is told as it is. Cut is a try that got no answer while the way out ended or was not there, or that began before
  the new session was known to carry anything (`windowsDownloadsKnownToPass`, the core's first `linkUp`): until then Auto may lead to a dead server, and
  xray closes such a connection within some two seconds, with the link never read as down. All that the connect left has the time of one download together, and nothing is made again
  once the page of the press is closed (`stillWanted`). A subscription that has no
  leave (an address on the user's network) goes with that rest, and counts as not updated while the switch holds. The
  first `NoServiceAnswer` ends the round.
- A leave covers one download of one subscription, wherever its provider leads it over `https`: the address shown, the
  redirects, and the new address an answer names or the store remembers, asked as in any update (the person,
  2026-12-28: whoever answered the first address has seen the device's own already). `judgeMove` and `redirectTarget`
  refuse what they always do. Over plain `http` a leave reaches the origins it names alone (scheme, host and port): a
  redirect to another ends the fetch as `NeedsOrigin`, nothing is sent there, and the next question names it. Under Update
  all, where one of the addresses is `http` and the question said that not all is encrypted, a leave has `reachesAnyHttp`.
- The download has the limits of any update: five addresses of five redirects each (`maximumRedirects` bounds both), and
  the one `totalTimeout` for them all, which
  `FetchLeave.taken` measures without the waits for a turn. The refresher cancels the leave as it returns, landed or
  failed, so nothing is asked with it again; every press makes another. Where the first address brought servers and the
  service lets the new one through no more, the servers are stored and the move waits for the next update.
- After `NoServiceAnswer`, when nothing was sent, Try again makes a leave for the same origins without showing them
  anew. Once the service has connected a host (`FetchLeave.isUsed`, set at the reply to the CONNECT, before TLS), a service
  that is gone is `NotLetThrough`, which asks anew.
  A leave cancelled before it asks for a pass asks for none.
- The way is the service's: `VpnService.openFetchPass` gives a loopback SOCKS5 listener for one TCP connection to one
  public host, dialled outside the tunnel. The service limits neither what is sent on it nor who of the user's programs
  asks; that it carries one request is this transport's doing. The route chosen for downloads is not used. An
  installed copy starts a stopped service for it, as a connect does.
- The service asks the device's own DNS for the host. Where that gives no address (a computer whose only DNS server is a
  program of its own), it asks the servers a session on that provider's servers would take (`planDns`), and only where
  nobody chose any, Cloudflare and Google over HTTPS (the person, 2026-12-24). The app sends them with every pass, an
  empty list for none. One the core cannot ask (`h3://`, `udp://`) is sent too, and the DNS for direct traffic where
  that is all somebody set: left out, they would read as no choice. One its provider or link may not name counts as
  none, and so does one stored while the DNS setting in use does not read it.
- Allowed downloads take turns, since the service gives one pass at a time. A turn lasts until the leave is cancelled, from
  the first address to the last: a list in hand would otherwise wait unsaved behind another download. Each hop has a pass and a client of its own,
  closed before the next opens, and a refused pass is asked for once more. A byte sent before the reply to the CONNECT
  ends the pass. `FetchLeave.cancel` closes the socket at once, in the middle of the SOCKS or the TLS handshake as well:
  one left open would hold the only pass for up to two minutes. `SecureSocket` lets nobody close the socket it was given
  before TLS is done, so `connectThroughSocks5(closesDuringTls: true)` puts a loopback connection between.
- Nothing else goes with it: no `fallback-url`, no `autorouting` profile, no geo file, no retry, no validators. The
  routing profile of the answer waits too, so a landed one leaves neither `lastFetchAt` nor validators, and the next
  refresh, at the connect, is due and full. A `410` beside a fallback that was not asked ends nothing.
- That empty `lastFetchAt` is the mark of rules still owed. An ordinary try that ends `Transient` leaves it empty while
  the subscription holds servers, so every tick tries again (a `Retry-After` still holds it back); a `401`, `403` or
  `404` is an answer and waits its day.
- An ordinary update that got no answer, because the switch cut it off or stopped it from the start, is no fetch: it
  leaves `lastFetchAt` as it was (`applyFailure(countsAsFetch: false)`), so what was due is due at the connect, and
  `lastTryAt` tells of it until the next try. A `5xx` or a `429` is an answer and counts. The refresher tells a cut by
  `trafficSpell`, which changes when the VPN goes and comes back during the update too; the connect's sweep passes over
  such an update while it is open, so the scheduler asks once more as it ends. One that began before the new VPN was known
  to carry (`isKnownToPass`) is cut too, and is asked for again as the link reports up (`RefreshScheduler.downloadsPass`).
  The link may never report: only the first such failure of a subscription in one spell is no fetch, so a tick asks once
  more, and the next failure waits its hour.
- What the leave itself ended on is `FetchLeave.end`, written by the transport and nowhere in the store or the results:
  `NeedsOrigin`, `NotLetThrough` (the service refused), `NoServiceAnswer` (nothing was sent: the service did not start,
  or does not answer, as one older than the core) and `BrokenOff` (a cancel, or a connection cut after it was made, the
  TLS handshake included; the app cannot tell the service's cut from the host's). With it set, the refresh stores the
  new address it was told of and nothing else. A refused certificate is a TLS failure and an address that was not
  reached `unreachable`, as in any fetch; such a reason carries `NoServers.letThrough`.
- `letThroughOffered` (`let_through_offer.dart`) says when the service would let one through: Windows, a switch that is
  on and kept, a core with passes, and nothing connected or the link lost. `letThroughOriginOf` names no origin for an
  address on the user's network. An installed service older than the core is seen only at the CONNECT, as
  `NoServiceAnswer`.

### A subscription's first fetch, and how often one refreshes

- The add stepper's first fetch (`fetchFirstTime`) dials again after a `5xx`, a `429`, a connection that broke
  or an address that did not answer, at most twice (a timeout once, since each spends its own long budget),
  waiting the response's `Retry-After` when it is at most five seconds and two seconds when it names
  none; a longer `Retry-After` is not waited out. A `404`, any other `4xx` and a device with no network are
  said at once, and so is an answer too large. What the last try came to is `FetchFailure` on `RefreshOutcome`.
- A subscription's refresh interval is the user's (`subscriptions.refresh_interval_hours`,
  `RefreshInterval`; null is Auto), else the provider's `profile-update-interval`, else twelve hours.
  They apply to a subscription that holds servers; one that holds none has its own schedule, below. The stop of
  `ended` applies once a list has landed. `lastFetchAt` sets the cadence. `lastSuccessAt` dates the last
  replacement (including an explicit empty list) or validation. A plan accepted beside an unreadable
  body advances the attempt alone, so an initial unreadable answer cannot stop retries after a later 410.
  `SubscriptionRepository.setRefreshInterval` is the one writer; a response never writes the column.
- `401`, `403` and `404` leave the subscription `rejected`: its refresh slows to once a day
  (`rejectedRetryInterval`, or the subscription's own interval when that is longer) and never stops,
  since a `403` is often a middlebox and a block outlasts any window. Only `410` ends the automatic
  refresh, and only when no move waits.
- One address is one subscription: `createSubscription` answers with the row that asks it already (host case, the
  default port and the name after `#` aside), and `addSubscription` fetches that one anew. A new link for a
  subscription that still has no servers replaces its address (`replaceSubscriptionLink`; one whose old address brought
  some meanwhile keeps both, and the link is added on its own): the name goes back to the host, and the plan, the
  expiry, the provider's addresses, the routing rules it delivered and its standing notices go with
  the old link, since the new one may be another provider's. The user's interval, announcement switch and rule group
  switch stay. A provider's move keeps the subscription and applies the new list as an ordinary update.
- `storedAt` returns the lowest provider id at an address. While a session runs or starts, every copy stays.
  Once idle, `ConfigRepository.joinSameAddress` keeps that oldest id, place and fold. Each pair joins in one
  transaction. The latest successful row supplies the provider's details. The older row's interval and fingerprint
  win where both are set. Either pin stays and either announcement switch being off keeps announcements off.
  A joined subscription is due in full, with no validators or fetch time and an ended state reset to transient.
  The join moves unmatched servers with their ids and redirects choices, downloads, rules, hops and scopes.
  Matching links and unambiguous renames share the older server's id and either star. A name a route uses
  keeps its own row until the next full list. A chain through both copies of a server keeps the pair separate.
  The latest successful subscription's announcement wins when two stand. Notice history moves too,
  and dismissing either copy of the same standing notice hides both.
  What decides for a server after a move or a join is what its own address delivered or what the user made.
  `rule_groups.delivered_by_current_address` holds whose profile a provider's group has: the current address's
  (a withdrawal counts), a former one's, or nobody's. A profile the backup brought is its primary's. A move only marks
  the profile as a former address's, and the rules stay in force until the new address delivers or withdraws one.
  The app list is written with the move, so it is always the current address's.
  A join takes the profile the shared address delivered, the latest successful subscription's first, else the group
  that holds only the user's rules. An unedited profile of a former address goes and its group keeps the switch and the
  app list. `provider_content_edited` marks a profile the user changed, which no longer shows whose each rule is: a former
  address's keeps the pair separate until the shared address delivers or withdraws one, and so does an edit the other
  group lacks. An edited profile of the shared address outranks an older unedited one.
  The older group keeps its place in the rule order and either switch being off keeps it off.
  A group stored before schema 55 counts as an edited one of a former address until a profile arrives.
- The [fake-provider walk's debug override](../qa/fake-provider.md#walking-automatic-refresh) replaces
  the refresh and retry intervals and the foreground tick.
  It does not restart an ended subscription, bypass `Retry-After`, or reschedule the Android job.
- What a response with no server means — empty or unreadable, with a subscription header or without —
  is `responses.md`'s (`ResponseBody`, `_classify`). One mechanic is the app's: an answer no provider
  signed is a transient failure, so it tries the fallback. So is a `200` with a web page (a body that opens with `<`,
  none of whose lines is read as a server), whatever subscription headers
  came with it: over saved servers the update is told as failed, and of the headers only the support and account addresses are taken
  (`isWebPage`), so neither a device limit nor spent traffic beside a page is its reason. An unreachable fallback or an ordinary
  refusal there leaves a transient primary answer standing. Even a backup's `410` respects the
  primary's `Retry-After`. Without that wait or a pending move, a backup's `410` can end automatic
  updates of a subscription that worked before. A primary `410` beside a
  fallback that cannot be reached is told but ends nothing: both are asked again at the ordinary time.
  Only an applied primary answer changes `fallback-url`. Silence withdraws it unless a move waits. A backup's own
  header or its absence leaves that address available for the next update.

### A subscription with no servers: why, and when it is tried again

- Every try that brings no servers leaves one record of why, `NoServers` (`no_servers.dart`), whether or not
  servers from before still stand; one that brings servers, or a `304` to one that
  holds some, removes it. The refresher makes it, the
  write of the try's outcome carries it, `SubscriptionWithProvider.noServers` shows it, beside `lastTryAt`, the
  provider's support and account addresses and the traffic and expiry of the row. A screen reads it and works
  nothing out of a status.
- A reason is what the answer, or its absence, stated. `offline` is the system's word (`DeviceNetwork`: Android's
  networks, Windows' routes out of the device and its connectivity hint for each, both without a VPN's own),
  and where the system cannot say, the address is `unreachable`. The order of precedence is `noServersIn`'s,
  which follows K3's: a `5xx`, a `408` or a `429` goes before the header of a device limit.
- A device limit still explains a refusal when the previous servers remain selectable (`NoServers.keepsServers`).
  A header beside incoming servers gives no such reason.
- When an answer reports spent traffic, it carries its own refill and expiry dates. A past end wins.
  Once the refill date has come the traffic is no longer called spent, asked again or not: what else the answer stated is told
  (`NoServers.reasonAt` without a new list, `SubscriptionStateText.isRefilledAt` with one), for a refusal,
  a `402` and a `200` alike. A refill already past as the answer came is dropped.
  The saved allowance stays as it was. An earlier expiry fills in only when the refusal supplies no cause.
- A `402` alone means `paymentRequired`. A past end in the answer takes precedence, followed by
  spent traffic. With no servers, payment offers the same renewal and support steps as a past end.
- The device limit is a header. Remnawave (an empty `200`) and 3x-ui (a `404`) send `x-hwid-max-devices-reached:
  true` with that refusal alone. `x-hwid-limit: true` counts only without `x-hwid-not-supported`, since
  Remnawave sends the two together when the request named no device, and 3x-ui sends it with a full list whose
  last slot is taken, so it is read only where no servers came. PasarGuard sends no header: a `403` whose JSON
  `detail` says it, which is `refused` with the provider's words. (Read in the panels' sources, 2026-12-24.)
- Remnawave by default, and 3x-ui by a setting, put their words where servers belong, each link named by a line of
  text («Subscription expired»). In every format they are VLESS at `0.0.0.0:1` and SOCKS at `192.0.2.1:1` (`ParsedServer.isNote`).
  3x-ui's note on a subscription that is over stands at `127.0.0.1:1080`, where a person's own proxy can too: it counts only beside a
  `subscription-userinfo` that is spent. Its Xray JSON for a blocked device is a `blackhole` alone, which counts only when `announce` says its name.
  A list of nothing else, once the unsigned `http(s)://` lines are out of it, holds no server (`SubscriptionBody.placeholders`). It empties
  the saved list only when the answer is signed or the subscription's address is `https`; otherwise anybody on the way could have written it, and the list stands.
  The names are the provider's words, after its `announce` and before the text of its refusal, which a `402` has too. A page of markup is the web server's
  and is never shown as the provider's.
- A provider's own empty list clears saved servers unless a move waits. A server carrying the session
  always stays until release. An unreadable list, a refusal and a failed fetch leave the list standing. Any line that is no
  readable server makes a list unreadable, a broken link of a known kind (`vless://example.com`) as much as a kind the
  app does not know, and so does a `#` line that sets nothing. Only an answer that says it as a whole is empty: nothing in the body or
  only lines that set something, a Clash list that stands once and is empty with no `proxy-providers` beside it, or a list of notes with the
  built-ins their template adds. `SubscriptionDocument` distinguishes a page from a provider's words
  and a list. A page without a list is `noSubscription`. A signed message or comment keeps the provider's
  support step. Only lists contribute unreadable entries to an update toast, including bad lines beside
  good ones. A server format the app cannot read remains `unreadable`: a list whose links are all of an unknown scheme, or a
  broken Clash or WireGuard configuration. `http(s)://` and `tg://` lines, and prose with an address in it, are a message's.
  `direct` alone, `[]` and an empty `outbounds` say nothing, and the list stands.
- With servers, the subscription keeps the reason for an oversized answer, an insecure redirect, a device limit,
  a past end or a spent allowance. For spent traffic it also keeps the expiry and reset instants. The same write
  replaces or clears them with the outcome.
  After a restart and a background fetch the row supplies those facts even when a `410` stops the schedule.
  No provider text or address is part of that record. The refusal's notice keeps the same reason in its own row
  (`Notices.refusalReason`), so it says why after the update recovers.
- `SubscriptionState.ended` is the end of the automatic updates, not of the plan: a `410` reads as a refused update,
  and as expired only once the plan's date has passed. The end a definitive refusal names, past or ahead, replaces the
  saved one (`applyFailure`), so what the provider said last is what every place reads.
- Without servers the record lives with the process. `RefreshScheduler.start` tries again at once. Until that try answers,
  `noServers` is null and `fetchingSubscriptionsProvider` holds the id. Under a `Retry-After` that still stands
  nothing is asked, and the reason is made from the status it came with. So it is in the day after an answer too large.
- A subscription with no servers is asked with no validators, and the validators of an answer with none are not
  stored: a `304` would say that a list stands where there is none. One that comes all the same reads as `empty`.
  Its headers give no reason or message. It records a try and leaves the plan, the last success and any
  standing refusal alone.
- While the scheduler runs, such a subscription is tried when a network arrives, when the app returns to the
  screen (at most once a minute, but at once where the last try had no network and there is one now), and by the
  schedule 1, 5, 15, 30 and 60 minutes after the last try, then
  hourly (`noServersRetryLadder`, a timer to the nearest `nextTryAt`, since the tick is coarser). A press, an arrival
  and a return start the waits over. `Retry-After` holds all of them back but the press (`RetryHolds`, by provider id
  in `retry_after.json` of the support folder, so a restart and a run without the interface keep to it); the next
  answer replaces it, a try that reached nobody does not. With no network no
  hour is named, and after a `410` that ended a subscription that had worked only a press, an arrival or a return
  tries it. A run without the interface, which knows no reason, tries it hourly.
- A network arrives when the device had none; a change from one to another is no arrival, and on Windows a level
  short of the internet counts as none. Arrivals bring one round of tries, of all such subscriptions together, in
  ten seconds (`arrivalRetryInterval`); one that comes sooner is answered when they have passed. A try that was open
  when the network arrived is waited for, and made again only if it reached nobody.
- `RefreshScheduler._tryIfDue` alone decides whether a try of the app's own is made, and judges the row as it stands
  when its turn comes. The timer is set again after every fetch and every sweep, and both before and after the tries
  of a wake, since one of them can hang past another's hour.
- Whoever asks for a provider whose fetch is open gets the answer of that fetch. An address is therefore changed
  through `RefreshScheduler.changeAddress` (a new link): it waits for the open fetch, and the next one waits
  for the write.
- `RefreshScheduler.lastAnswer` keeps each provider's latest result, including unreadable entries.
  An update that joins two subscriptions answers for the survivor, including in Update all.
  An update of several providers drops a superseded answer and skips `ProviderMissing` when a deletion
  or a join takes a provider away during its fetch. One that goes later, while a slower provider is still
  asked, is left out of the toast (`toastRefusals`).
  The stored subscription supplies the status after every kind of update and on reopening the app.
  The toast also follows completed retries because a success can leave the stored facts unchanged.
  A stored success clears a download failure. Its own unreadable entries stay in the report until a new try.

### Failures

- A repository returns a typed failure — a sealed class, one variant per real cause. A raw
  exception does not cross the repository boundary, and `null` is never an error signal.
- A failure carries which entry failed. "Subscription update failed" is useless when one of 200
  entries was malformed.
- One bad entry never discards a good batch. Which of the three ways untrusted input degrades —
  refuse the payload, report per entry, drop the field — is `docs/code-style.md` §4.6.
- A failure carries structured fields only; its words are copy's (`docs/map/README.md`, *Failures
  and their words*).
- A repository resolves what it needs from the database, not from a stream a screen owns: a write
  made from another destination would wait on a provider disposed in the same turn.

### Parsers

Parsers are pure functions over strings, live in `lib/data/sources/`, and are tested with real
payloads, redacted of live keys. A parse failure becomes a readable error on that entry and never
drops a subscription silently. A Clash or mihomo document is read whole before a blob is split into
lines; a blob that merely contains `proxies:` falls back to the line reader. A blob with a line that is a link is a
list whatever else is in it (`holdsLinkLine`): an `[Interface]` among links is one entry of it, up to the next link. A subscription body, a
paste and a deep link's payload are each parsed on a worker isolate (`payload_limit.dart`) under
the same 8 MB cap. Subscription and received-document bytes are decoded there too. A payload over
the cap reads as unreadable, and a test that calls `addConfigs` inside
`testWidgets` runs it in `tester.runAsync`, since the test clock never completes a worker.
Clash reads YAML events so quoted text, exact decimal digits, duplicate keys and merge order survive
until each proxy can be judged by name. Indentation above `clashMaxIndentation` is refused before
parsing. A container deeper than `clashMaxNesting` is skipped and refuses the entry it stands in. The reader holds an
alias to the text it stands for: its length counts towards its entry's limit and, among the servers, towards the payload
budget, its depth towards `clashMaxNesting`, so nothing that walks the servers needs a bound of its own. Aliases under the
other root keys, such as groups that each list every server, spend nothing of that budget: only the keys their merges copy
count, towards one of their own. Read no other root key deeper than its entries' own fields without counting its aliases.
Stored links have a payload budget too.

What the row and the import sheet say of a `mihomo://` document is what the core does with it (`runsReality`): it refuses
a REALITY on a protocol other than VLESS, VMess and Trojan, over WebSocket and HTTP/3 and with TLS turned off, and turns
TLS on where the entry says nothing of it. A link and an `xray://` document are held to the same transports
(`carriesReality`). What XHTTP downloads over is a second connection, in all three forms (`downloadProxy`, `downloadStream`):
the server is marked by the weaker of the two (`withDownload`). Xray takes the download from `extra` where there is one, and
one that names no security is in the clear.

`EntryReader` (`entry_reader.dart`) is the one place that keeps an entry to itself. The Clash, Xray and line readers all
read through it: whatever an entry holds, an error its reader throws included, it is counted as refused and the others are
read. An outbound without a protocol counts as a server that did not
read. A document from which no server came is a refusal unless it says that it has none (`EntryReader.hasNoServer`). `test/data/sources/broken_entries_test.dart` breaks the fixtures at random in every
field, with healthy neighbours and without. Text that is not YAML or JSON
at all has no entries: it is unreadable as a whole, and the saved list stands.

A refused entry is told by its name on the person's own screen, as its provider wrote it, or by a link's scheme where the scheme is a known one
(`schemeOrEmpty`). `ParseFailure.toString` holds neither: a name can hold a key, and nothing about it is guessed. What a log or a report
is ever to say of an entry is its place in the answer.

**What a reader of a format promises.** For a format read next too, and for whoever reviews one:

- It reads what the panels of the fixtures write, their notes, and what connected before. Every row an older version stored for these is
  found by the first refresh, with its star, the choice and the rules.
- A saved list is not lost by accident, to an answer real software writes or one that was not understood; one made to clear it can. Of an
  unread entry only the name is shown, on the person's own screen, never in a log, a report or a share. Nothing crashes or hangs, an entry
  costs no other, and a server never dials another host, or with less protection, than its entry says.
- Not mended: a key or a type said twice, or a field of a wrong kind, costs its entry, or goes unsaid beside servers that read, as does a
  ring of hops. A number without quotes is read as the engine reads it (`0443` is 291). A server the core refuses is a row that says so: the
  reader does not forecast it. A list whose servers all read and none works replaces the old one.

A Clash proxy keeps its share link when the type's table covers every option, including nested fields. An option
that changes nothing makes no document: a default written out, a null or an empty value, a name mihomo does not read
for the type (`_silentKeysOfType`), or what only tunes this device (`_deviceKeys`: `tfo`, `ip-version`, the
pace of keepalives, windows). TUIC's 0-RTT and early data that no word says are the server's to take, and make one. An option a
share link has a word for goes into the link by that word (early data as `?ed=`, `uot`, `up` and `down`, `pcs`, `ech`),
even where the core does not read the word yet: a document costs the server the Xray engine. XHTTP with options is
a document. VMess over mKCP is always a link: mihomo's client of it goes on sending after a stop, so the core runs it on Xray alone.
`test/fixtures/clash_panels.jsonl` holds the entries the panels write and what each becomes. The core runs an HTTP
proxy on Xray alone, so headers or a certificate name make it an `xray://` document.
An entry is read as mihomo reads it (`_optionsRead`): the options of a transport it does not name and a REALITY without a
key are none. Where mihomo fills in a name that the core's reader of links fills in otherwise, the link says it
(`_impliedNames`).
A quoted port of a server is decimal, hops and Xray JSON included, XHTTP's `download-settings` not (`withPlainPorts`): mihomo would read `"0443"` as octal.
Options are matched in any case and with `_` for `-`, as mihomo does. Other options travel in a `mihomo://` document as defined in libglitchcore's
`docs/stored-outbound-links.md`. The first outbound is the server, followed by its unique
`dialer-proxy` targets in order. A missing, ambiguous, cyclic or unsupported target refuses the
whole chain. The array holds at most 16 entries and counts toward the 32-container depth limit.
The encoded link including its name fits in 64 KiB. The core judges whether it can run the link.
WireGuard and AmneziaWG keep every peer in one `awg://` link. A dialer, an AmneziaWG option the INI has no key for or
a second peer without routes refuses the entry. The rest that the INI cannot carry is the session's or has no effect
on a UDP tunnel, and is left out. A false AmneziaWG 3 switch is left out too: the core picks the 3.x device by the key's presence.
`direct`, `dns` and `reject` do not count as servers. An entry that others dial through stays a server: the list offers it.

Xray JSON gives the outbounds that are servers. Routing, DNS and inbounds are the session's own and are not read. A
configuration's only server is named by `remarks`, and several are told apart by their tags after it. An outbound that an
other dials through, by `dialerProxy` (its download's too) or `proxySettings`, is no server of that configuration, whether or not the other one
reads: a relay offered alone would let the person out where the provider never meant. A host with a configuration of its own is a server by that one.
A configuration that gives no server is refused by its name.
A server is kept whole as an `xray://` document, which Xray alone runs. Only a Hysteria2 server that its link says whole becomes one, since mihomo alone hops between ports. A `freedom` hop that only cuts packets becomes a
mask. Any other `freedom` hop, `proxySettings` and a target that is missing, repeated or empty
refuse the server.
`test/fixtures/xray_panels.jsonl` holds the configurations the panels write.

The stored reader checks both `mihomo://` and `xray://` against the core's vectors. The first
outbound supplies the row and its protection marks. Log masks cover every hop, including
transport hosts and paths. A document that no engine carries leaves the rest of its provider's
servers usable; one picked by itself goes to the core, as a link does.

Schema 53 clears subscription validators once so a full answer can restore options the
stored share links omitted.

A rule matcher is held to what the core refuses and no more (`isWellFormedMatcher`,
`lib/data/sources/rule_values.dart`; the list is in `docs/map/vpn.md`, *What the core refuses in a
matcher*): a user's rule is refused as it is entered and a provider's profile carrying one has that entry
left out and counted (a routing link carrying one is refused whole, the entry named, `RuleEntryInvalid`), while a `{2,5}` quantifier is taken.

A group (`ServerGroup`, `server_group.dart`) is the one type the interface reads for a group of servers: a
`GroupKey` (a provider's id, or Favourites), a kind that sets what it offers (`ServerGroupKind`: a subscription's
group, the user's own «Мои серверы», the built-in Favourites), and members that are its own servers or references
to servers another group owns. Favourites is the group of references, read through `ReferenceMembership` from
the server's favourite mark (the settle, the pool and the list all read it there). `serverGroupsProvider` lists
Favourites after Auto across all from the first star and while open, chosen or in use by the session.
My servers appears from the first server and stays while open or offering Undo. Subscriptions keep
their place even with no servers. `listedServerGroups` leaves stored order and pool membership intact.
`listedProvidersProvider` uses the same provider rule on first run and when picking a routing
target or update server. Routing's Applies to reads every stored provider, including an empty
My servers, so the rule can cover servers added later.

A selection (`ServerSelection`) is one of three, stored in `app_settings` and never two at once: a
server (`selected_server_id`), a group's balancer (`SelectedBalancer(GroupKey)`: a provider's,
`selected_balancer_provider_id`, or Favourites', `selected_favourites`, a flag since it names no row), or
Auto across every provider (`selected_all_providers`, a flag, since it names no row and both id columns
are foreign keys). A chosen server also carries the group it was picked from (`SelectedServer.pickedFrom`,
`selected_server_from_favourites`): null is its own provider's group, Favourites is the only other. Schema
37 adds both columns, false for every stored choice, so one stored earlier restores as it was. Two server
choices that differ only in where they were picked from are one session (`sameSessionAs`): the node is the same.
A server picked from Favourites that loses its star stays chosen and is read at once as picked from its own
group (the same server, so nothing reconnects). Favourites' Auto outlives its last star while a session is live,
since the engine keeps the pool it was given (`ActiveConnection.isLive`, read after `restored`); once no
session is live, at launch, at the session's end, or at the write that took the last favourite away (a toggle, a
refresh, a delete), `ConfigRepository.settleUnseenSessionEnd` and the writers move it to Auto across all and fire
`selectionInputChanges`. That announcement belongs to the write that made it (it travels in the write's zone),
so overlapping writes cannot take one another's. A committed join first reports the two provider ids and
the server pairs on `subscriptionJoins` so Home can follow the same choice through a change of id. A refresh that drops the chosen server leaves its provider's
Auto and clears the Favourites mark with it. Route to and Download updates do not take a group whose kind is not
`isOfferedAsRouteTarget`, Favourites among them: `setUpdateServer` throws `ArgumentError`. Auto across every
provider and a group that pools several providers (`poolsAcrossProviders`) pool every member's servers, the user's
own included. The connect hands the core at most the 50 best of that pool
(`docs/map/vpn.md`, *Choosing an engine*). A row kept only for the running session joins a new pool only where the pool
has nothing else, so that a reconnect never ends a VPN that works: an Auto's, a rule's provider group's, that of Download
updates and the servers `directly` falls back to (`serversToPool`, `sourcesToPool`). Its group goes on listing it until
that session ends.
The balancer strategy is one per engine for the app, `app_settings.balancer_strategy` (xray's) and
`mihomo_balancer_strategy` (null is the engine's own): every Auto, one provider's or the pool's,
connects under the one of the engine it starts, and a pinned server under none. The schema-18 step adds
mihomo's; the first column keeps its SQL name. The schema-15 step collapsed the former
per-provider column and `all_providers_balancer_strategy` into it, taking the all-providers value when
set, else the one most providers carried, and dropped both. A selection that points at nothing left is dropped, which for Auto is the last server
going; the home state then holds Auto again, stored, as soon as any server exists. A selected server that a refresh removes (`_replaceServers`, and the sweep of a row the tunnel
carried, `dropPendingRemovals`) becomes its own provider's balancer instead, inside the same
transaction, and the home state follows (`ConfigRepository.selectionInputChanges`, a stream the write fires once it commits, which also fires after a server is added or subscriptions join). A
deleted group, and a deleted server, still drop it. «Through a server» for downloads keeps a selection of
its own in four `update_*` columns, shaped the same and held to the same check, and moved by the writer
that takes the server away, in its transaction.

The live server is named by its position in the pool the connect passed, read against the ids the
connect recorded (`docs/map/vpn.md`, *Reattach, and what the core owns*). `ActiveConnection` holds
that record and reads it back from the store at launch, once the core has replayed, and only if a
tunnel is up. A refresh or delete waits for that (`restored`) to protect the live row, and a replace
waits so it can restore the running choice if the core refuses it. The record keeps the ordered
server ids, the choice that started the session and what it took of the routing (`SessionRouting`) together, so a
switch the core rolls back brings the old routing back with the old servers. A launch with no tunnel clears it.
`disconnectedByHand` is the process's memory (`packages/hand_disconnect`), set only by
`stoppedByUser`; a new process starts clear, and a new activity in the same process reads it because
`main` runs again on the new engine. The delete guard
carries a row if its id is in the record, the session being prepared or the session a start is replacing.
It also carries a row when the core's reported pool names its host (without regard to case), port and
protocol, folding `wireguard` into `awg`: the core names the protocol it carries a link as, not the
scheme it was written with. A row a refresh added afterwards is outside the recorded pools.

### The encrypted database

- On Windows, the database and its key, in the folder `database_key`, use the roaming application
  support folder. `windows/runner/Runner.rc` supplies the company and product names for
  `%APPDATA%\app.glitch.vpn.debug\Glitch` in a Debug or Profile build and
  `%APPDATA%\app.glitch.vpn\Glitch` in Release. The key is sealed with
  DPAPI for the Windows account, so a copy of the folder opens on no other account.
- Drift owns the schema, the migrations and the queries. Every schema change bumps `schemaVersion`
  and ships a migration and a migration test; the SQL of an existing migration never changes.
- **A stored enum value the code no longer names is migrated, not read.** `EnumNameConverter` throws on a
  name it does not know, so removing a value of `EngineMode` takes a step that rewrites the stored one:
  schema 23 sets `app_settings.engine_mode = 'auto'` where it was `'awg'`, which `EngineMode` does not name.
  An older version installed over a newer database meets the same: one server of a protocol it does not name (`hysteria`,
  `mieru`, `shadowsocksR` before schema 54) fails the read of all, and Home shows no servers until the app is updated again.
  Nothing is deleted. Windows lets an older installer run over a newer app; Android does not.
- Schema 31 drops `rule_groups.pending_profile` and `profile_sha256`: a group holding a profile parked by v25 to v30 gets it
  written first, exactly as parked (the text is read in `app_database.dart`, not through `RuleGroupContent`), the rules of a
  per-app list only when the parked text has `appRules`.
- Schema 32 adds `app_settings.check_addresses`, a JSON list of the addresses a diagnostics run requests through
  each server (`lib/data/net/check_addresses.dart`). Null is the six defaults and `[]` is no checks. At most 10
  addresses (`maxCheckAddresses`): the eleventh is refused on write. An address that fails `isValidCheckAddress`
  (fetchable, ASCII, public host, no credentials) is refused on write and dropped on read.
- Schema 33 adds `app_settings.probe_address`, the one address the core's probes and every ping request
  (`lib/data/net/check_addresses.dart`, `decodeProbeAddress`). Null is `defaultProbeAddress`, the first of the
  diagnostics' defaults; it shares `isValidCheckAddress` with the list and is kept apart from it.
- Schema 35 adds `app_settings.servers_table_column_widths`, a JSON object of the widths the user gave the advanced
  servers table's Ping, Protocol and Updated columns, in design pixels before the interface scale
  (`TableColumnWidths` of `StoredTable.servers`). Null and a column with no entry are
  the default; an entry that is no column or no positive number is dropped on read. The server column has none.
- Schema 36 adds `servers.favourite`, the user's mark on a server (`ConfigRepository.toggleServerFavourite`, one `UPDATE` that flips the stored value; the UI reads it through the Favourites group of `serverGroupsProvider`). It lives on the row,
  so it follows the identity a refresh keeps (including a link paired with its document): a refresh that keeps the server keeps the
  mark, and one that deletes the row takes it along. Favourites form the group server selection lists after Auto,
  in the store's order (pinned groups, then `sort_index`, then id; servers by `sort_index`), not the phone's last-used
  order.
- Schema 41 replaces `app_settings.play_home` (schema 40) with two settings of their own, K43. `home_style` is the
  Home the app opens, a text enum (`HomeStyle { button, list, table }`, not null, `button`); `connect_look` is what the
  connect button wears, a nullable text enum (`ConnectLookChoice { glitchDog, powerComet }`), null until the person
  chooses. `play_home` is dropped and no value carries over. `AppPreferences.homeStyle` / `connectLook` and
  `SettingsRepository.setHomeStyle` / `setConnectLook` hold the stored values only. `homeStyleProvider`
  (`lib/app/home_style.dart`) resolves the Home in force and `connectLookChoiceProvider`
  (`lib/app/connect_look_provider.dart`) the look in force. A stored `table` reads as `button` on every shell but the
  desktop's, and an unset look is Power Comet on the television and Glitch Dog elsewhere. `desktopAdvanced` is the
  usage mode and chooses no shell: the desktop's Advanced shell, which draws the servers table, is Home style Table.
  `home_style` is read by Home with Play's gate in `HomeShell` and by its Settings row, as «is it List». The look
  drawn is `connectLookProvider`, which follows Reduce motion; `connectLookChoiceProvider` is read by no drawing.
- Schema 42 adds `app_settings.inspector_column_widths`, the Routing Inspector's widths in the same form as the servers
  table's. Both are one mechanism: `StoredTable` names a table and the ids of its resizable columns, `TableColumnWidths` holds
  the widths in design pixels, `SettingsRepository.watchTableColumnWidths` / `setTableColumnWidths` take the table, and
  `tableColumnWidthsProvider(table)` streams them. A new table is a `StoredTable` value, a column and a schema step.
- Schema 45 adds `app_settings.app_update_checks` (default on: Settings › Notifications › App updates, which decides both
  the daily check and its notice), `last_app_update_check_at` and `app_update_shown_version`. `AppUpdateChecker`
  (`data/updates/`) reads `release.json` through `fetchReleaseAnswer` (https, 10 s, 64 KB, no identifier).
  `checkDaily` runs at most once a day while the switch is on. It stores the time before the fetch,
  skips the check if the write fails and treats a future time as due. Overlapping calls share one fetch.
  On Windows a failed automatic check outside the tunnel gets one more try when the tunnel connects,
  while automatic traffic is allowed. Neither proxy mode routes Dart's HTTP client through the VPN.
  Android keeps the app outside its own VPN. «Check now» works whatever the setting (`checkNow`).
  A successful manual check settles a pending retry. A failed one leaves it due.
  A newer version is recorded through `NoticeRepository.recordNewVersion`, the running one clears it;
  an install from Google Play (`package_info_plus`' `installerStore`, `com.android.vending`) is told only when the file's
  `play` is true. `runDailyUpdateCheck(container)` in `app_update.dart` is the one call the Android background job makes; a version found there keeps its notes in the notice's `body` (`ReleaseManifest.storedNotes`), which `NoticeItem.releaseNotes` carries and `text` does not.
- Schema 56 adds `app_settings.test_versions`, Settings › Notifications › Test versions. Null, as nobody chose, follows
  the version that runs (`offersTestVersions`): on in a pre-release, off in a full one. On, the check reads the
  releases' feed (`releases.atom`, 512 KB) in place of the latest release, sorts its full releases and `-rc.` candidates by version, ten at most, and takes the first
  above the running one whose `release.json` is published. The feed names the tag of a draft too, whose
  `release.json` answers 404 with no redirect: the next version down is tried, as on a Play install when `play` is false. A feed with no usable tag, or a
  description of another version, is a failed check. The switch itself asks nothing: a test version's notice goes at
  the next check after it is off.
- Schema 46 adds `app_settings.ending_notices`, which nothing reads, and `announcements_enabled` (default on: All
  providers in the Announcements list). `app_settings` keeps `ending_notices`, `notices` keeps `ends_at` and
  `subscriptions` keeps `expires_at_seen_at` unread. Opening the database deletes the notices of the kinds
  `subscriptionEnding` and `subscriptionEnded`. With `announcements_enabled` off `watchVisible`, the listed count and
  `unpushed` treat every announcement
  as hidden, and a hidden notice is decided as not pushed; each provider's own `announce_enabled` is untouched, so on
  again the list is as the user left it.
- Schema 47 adds `app_settings.start_with_system` and `connect_on_launch` (both default off), the
  Start automatically and Connect on launch switches. `AppPreferences` and
  `SettingsRepository.setStartWithSystem` and `setConnectOnLaunch` hold them. Turning the first
  on turns the second on, and turning the second off turns the first off, so no system start waits for a connect
  that will not come (Windows' Launch at sign-in is its own setting and stays apart). Schema 48 drops
  `tunnel_left_up`: a boot or a replaced package connects when Connect on launch is on
  (`docs/map/vpn.md`, *Reattach, and what the core owns*).
- Schema 49 adds `automatic_starts`, the last 20 times the client connected by itself or an
  automatic start declined (`AutomaticStartRepository`). A row is the time, the trigger
  (`connect on launch`, `boot`, `app update`, `service restart`, `always-on`, `tile or shortcut`) and either that it
  connected or the reason it declined. The reason names no address and no server. Inserting deletes
  older rows in the same transaction. Info › Logs merges them with the core's lines by time, at every
  log level (`docs/map/app-ui.md`).
- Schema 50 drops `app_settings.vpn_consent_granted`. Whether the VPN disclosure is due is
  `GlitchVpnCore.vpnPermissionGranted`, read by `vpnConsentProvider`
  (`docs/map/app-ui.md`, *The permission screens*).
- Schema 51 adds the proxy modes' settings to `app_settings`: `connection_mode` (`ConnectionMode`: `vpn`, `proxy`,
  `systemProxy`; default `vpn`), `proxy_port` (10808), `proxy_auth` (on), `proxy_login` and `proxy_password` (null), and
  `connected_proxy`. `AppPreferences.connectionMode` and `AppPreferences.proxy` (`ProxySettings`) read them, and
  `SettingsRepository` writes them (`proxy_settings.dart` holds the rules). The port is 1024–65535, else
  `setProxyPort` throws `ArgumentError`. A login and a password exist together, trimmed, each 1–255 characters of
  `A-Z a-z 0-9 - . _ ~` (`isValidProxyCredential`, `isProxyCredentialCharacter`): what a URL leaves as it is, so a value is
  its own percent-encoding in every language, no `:` or `&` splits it where a header or a line joins fields, and none starts
  like a redaction mark; one character is one byte under SOCKS5's length byte. `setProxyCredentials` writes the
  half it is given and leaves the stored other one, minting it where none is stored; it throws
  `ArgumentError`, with no value in the message, and `ProxyCredentials` prints none. `setConnectionMode` mints both once, in the same transaction, the first
  time a proxy mode is chosen and the pair is missing or blank. `ensureProxyCredentials` does the same for a start that finds none: a 12-character login holding a digit (so it is no ordinary word
  and cutting it from a log cuts nothing else) and a 16-character password, from the hotspot's alphabet and
  `Random.secure`. Later choices keep them; the password sits in the encrypted database as the servers' keys do.
  A stored `systemProxy` read on a system other than Windows is the proxy mode, and its login applies. Windows reads it as system proxy.
  A television has the VPN alone: `SettingsRepository(television:)` reads any stored mode as `vpn`, in a
  start with no interface too (`docs/map/platform.md`, `packages/television`).
  `connected_proxy` is the running session's `SessionProxy` (mode and port, as JSON, no login and no address: the
  listener is 127.0.0.1 always). `setConnectedServerIds(ids, proxy:)` writes it with `connected_server_ids` in one
  statement. `readConnectedSession` reads both from one row snapshot. `ActiveConnection` restores them together on
  Android from the kind the plugin reports, using the stored port or else the settings', drops a Windows proxy record at relaunch, and clears both when the
  connection ends. During a session its port and mode come from the handover, even if the user edits the saved settings.
  `RecordRedactor` takes the pairs (`proxyCredentials`) and cuts each login and password from every line, record and
  report as given and as `login:password` in base64, padded and not, last of all (after the host pass of a report), and only where no letter or digit touches the value.
  `VpnService.rememberProxyCredentials` keeps every pair it was told this process, so a pair the user replaced is cut
  for as long as a record that carries it can be shown; `vpnStoredRecordsProvider` tells it. The `always-on` start stays
  Android's always-on VPN; `tile or shortcut` (`AutomaticStartTrigger.quickAction`) is its own trigger for the tile and
  the shortcut.
- Schema 52 makes the default group's geo addresses blank where they hold the text the app seeded up to v51, each on its
  own. Blank means the files the app carries, whichever release that is; the seeded text would pass for an address the user typed. A user who typed that very address cannot be told apart and gets the app's own file, which is renewed. An
  address of a provider's or a link's group stays, and the rules that read the default group's files are judged again. The
  first run writes both blank. It also adds `geo_sources.next_try_at` and
  deletes the rows at the two addresses of the app's own files, which can name a cut where the whole release belongs.
  A country the wizard offers, stored in the default group as `geoip:ru` beside `geosite:ru` in one list, gets the names of
  `countrySiteRules` in that list instead of the second, where the file it reads lacks the category: the rule's mark says so, or,
  with no mark, the app's own file is known to. One that has it, or a file of the user's own not read yet, stays. A pair in two
  lists gets the names in both, so Block wins by name as it does by address. A name the user had typed stays in their list alone.
- Key material of an installed copy never lands in a plain column or file: an encrypted column, or `database_key/sealed` for the
  database's own key.
- **The database key is a literal in `PRAGMA key`, and that is not a bug to fix.** SQLite binds no
  parameter for a pragma, so the key is inlined — and a `SqliteException` on that statement
  stringifies with the key in it, and one on a write stringifies with the bound `raw_link`, a whole
  config, AmneziaWG private key included. The key lives only in `database_key/sealed`, sealed by the Android
  Keystore or DPAPI, which is what makes a stolen `glitch.db` inert; logging it undoes that.
  A portable copy's database has no key (the person, 2026-12-15), so anyone with the drive can read it.
  Each open sets `PRAGMA secure_delete = ON` so SQLite overwrites deleted rows.
- So the statement never leaves its closure — `setup:` turns the exception into
  `DatabaseKeyRejected` — and no raw store error is logged or shown: only a type name and sqlite's
  result code (`_describe` in `lib/data/repositories/store_failure.dart`), and, after the code, a
  `SqliteException`'s own `message` when it is exactly `no such column: <identifier>`,
  `no such table: <identifier>` or, from an insert, `table <identifier> has no column named <identifier>`
  (`[A-Za-z_][A-Za-z0-9_.]*`), so a write refused on a device whose schema lags the code can be diagnosed
  without a probe build. Never `toString()`, the statement or its
  arguments; any other message (a `near "…"` fragment, quotes or spaces in the name) logs the code alone. `debugPrint` survives a
  release build and lands in logcat. `test/data/repositories/store_failure_test.dart` holds both.
- **The key read waits `databaseKeyReadTimeout` (60 s), because a failed open is never retried.** drift's
  `LazyDatabase` keeps the first open's failed future for the life of the process, so a read abandoned at 10 s
  on a 1 GB Android TV stick's first launch failed every query until a restart or Retry, although the key had been
  written. The bound stays only so that a platform channel that never answers ends in `DatabaseKeyUnavailable`.
  `test/data/db/open_slow_keystore_test.dart` holds both.
- **A read of the key never writes, and the key is made only when no key and no `glitch.db` exist.** Losing it loses
  every server and subscription. `DatabaseKey.obtain` takes a file for missing only when the system says that the file
  or its folder is not there and the data folder is (`_isAbsence`): Dart's `PathNotFoundException` stands for a dead
  network path too. A missing key, ERROR_INVALID_DATA, permanent invalidation or a failed authentication tag
  offers Start over. Through Android 11 a null lookup needs a working temporary key and another null lookup.
  Try again stands before it wherever the sealed bytes are there and refused, since the file or the account can
  come back; NTE_BAD_KEY_STATE adds the password hint. A missing file or keystore key has Start over alone. Timeouts, locked devices, thrown lookups,
  unknown errors and failures making or checking an unpublished key offer only Try again.
  `KeyProtection` (`key_protection.dart`) seals and opens through DPAPI over
  FFI on Windows, in an isolate of its own, `packages/database_key` on Android, where every
  sealing makes a keystore key of its own, named in the sealed bytes. No key replaces another engine's, and
  calls run side by side, so one that hangs holds up neither the timeout nor a Retry. No library: `flutter_secure_storage` deletes its Windows file on one failed read, in 4.2.2 of
  its Windows part too (read on 2026-12-23).
- **A damaged store offers Start over too.** `SQLITE_CORRUPT` or `SQLITE_NOTADB`, extended codes included, on an
  open, a migration or a read becomes `DatabaseDamaged` (`_DamageWatch`, `app_database.dart`), a portable copy's as
  well. Its reset closes the store, takes the exclusive lock and repeats what failed: any answer but the same code
  deletes nothing. A busy store, a full disk, a refused write and every other code offer only Try again. Sealed
  bytes cut short are refused as damaged ones are: ERROR_INVALID_PARAMETER on Windows, `RejectedSealingKey` on
  Android. `test/data/db/damaged_store_test.dart` holds both.
  Damaged notices never close the store: the clean-up of old kinds at each open passes over `SQLITE_CORRUPT`.
  Limit: when only `app_settings` is damaged, the servers can still be read, yet nothing opens without the settings
  and Start over deletes the servers too. Nothing saves them first.
- **A failed read does not repeat itself.** Riverpod's pause and resume while a provider rebuilds would make drift
  read again at once, for ever and without a frame. `reportingReadFailures` keeps the pause from drift after a
  failure; the next read comes from a table change or Riverpod's timed retry.
- **Delete data needs the same closed store.** Connections share a SQLite lock on `glitch.db.lock`
  from before the key read through close. Only a busy lock blocks opening. Delete data needs the exclusive lock
  to recheck the sealed bytes and the refusal. For a lost key the size and modification time of the database,
  journal and WAL must match too; a damaged store, which the app may still write to, is read again instead.
  Android cleanup is best effort (`platform.md`). Unfinished key publications and retry times go first, then
  the sealed file, SQLite side files and database. A lone sealed file goes last. Interruption leaves a closed
  store that can be confirmed again or a fresh start. Every attempt reopens. Portable copies skip the key.
- **`database_key/sealed` is published by renaming a finished folder, so it is never replaced.** The sealed bytes are
  opened again first, and no system renames a folder over one that is not empty: of two engines that start at once,
  one publishes and the other opens what is there. An empty folder, as a sync client leaves, is removed first. The key
  is published before the database is made, so an engine that finds a database looks for the key once more before it
  calls it missing, and one that sealed a new key meanwhile writes nothing. The file is flushed, its folder's rename is
  not: a sudden power cut can still lose the key.
- **Every Android engine that opens the database needs the key's channel**, the core plugin's headless one for a system start and a
  Disconnect as well as the activity's and the background refresh's. It is a Flutter plugin for that, which each
  `FlutterEngine(context)` registers by itself; a channel set up in `MainActivity` would leave the others with `DatabaseKeyUnavailable`.
- What the key survives: a changed or removed screen lock (the keystore's key asks for no authentication) and a Windows
  password its owner changes. A local account's password that an administrator resets locks DPAPI until the old one is
  back, and the key waits; a domain account's keys are recovered by its domain controller. Files copied to another phone
  or account do not open: Android backs up nothing, and servers move by the device link. DPAPI binds to the account and
  not to the PC: a roaming profile takes the account's DPAPI keys along, and the files can open on another PC there.
- The cipher is asserted on open (`PRAGMA cipher`), not assumed: an unknown pragma is ignored
  silently, so a build that lost sqlite3mc would write every config in plaintext and say nothing.
- `sqlite3` stays at 3.9.2 or later: with the cipher library of 3.4.0 to 3.9.1, on F2FS, which many
  phones keep their data on, a transaction larger than the page cache (about 2 MB) that is rolled back or killed
  can leave the database malformed (error 11). Emulators and the TV stick keep data on ext4 and never show it, a loop-mounted
  `make_f2fs` image does, and `encryption_test.dart` holds the build option behind it (`SQLITE_ENABLE_BATCH_ATOMIC_WRITE`).
- A schema step sqlite refuses fails with the same generic code as every other, and the exception that
  names the statement carries the key and cannot be logged: so each step names itself in the failure
  it reports. In `app_database.dart` every step runs inside `_step`, named `create`, `upgrade-to-N` or
  `open`, which turns the `SqliteException` into `DatabaseStepFailed(step, resultCode)`.
- Adding a column and bumping the version are not one write on every build. A run killed between
  them leaves the column in place at the old version, and sqlite then refuses to add it again, which
  stops the app at startup. A step that adds a column checks `pragma_table_info` first: from v8 on,
  every added column goes through `_addColumnOnce`, and its migration test opens a database that
  already has it. A drop goes through `_dropColumnOnce` for the same reason. A step that touches a
  column the live table no longer declares names that version's table
  (`SchemaN`), never a hand-written `ALTER TABLE`. The steps to v7 are left as they shipped.
- A schema version names one shape, the committed one. A build whose schema change is not committed is
  not installed over data that is kept: it stamps the version on its own shape, the committed step of
  that version never runs there, and a write to a column the shape lacks fails at prepare. The stick
  stood at v39 with a `simple_mode` column, renamed before the commit, and refused every write of
  `reduce_motion` (2026-12-01). Such a build runs under a scratch application id or where the data can go.
- A step that reads a table through its Dart class reads it as the latest schema has it, columns a
  later step adds included, and fails on a database that has not got them yet. Such a read runs after
  the last step (`record-geo-tag-checks`), never inside the step of the version it belongs to.
- Android backup and transfer are off, because a restored database is one nothing can decrypt: `docs/map/platform.md`,
  *Android*.

### The device link

`lib/data/net/device_link/` moves one payload between two of the user's devices on a LAN: a config to a TV,
or a TV's report, logs or Inspector rows to a phone or a desktop. It is the app's own, in Dart, not the core's.
The link opens as soon as the code is read, names both ends, and only then moves what the user chose.

- **The TV listens** (`LinkListener.receive` for a config in, `LinkListener.send` for a report out; each
  returns a `Result`; a listener that cannot open is `LinkCannotListen`). `outcome` ends in `LinkReceived`
  (payload and the sender's name) or `LinkSent` (the receiver's name), or a `LinkFailure`. `peerNames`
  announces a peer that proved the code and named itself, and null when it left without a transfer;
  `closesAt` is when the listener stops, for the TV's countdown. A sending listener is handed a callback
  and asks it when a proven peer wants the payload, so what it holds is current at that moment and a
  switch on the TV's screen needs no new code.
  A screen holds a listener as `ListeningLink` (`code`, `direction`, `address`, `port`, `closesAt`, `peerNames`, `outcome`, `close`),
  which a test stands in for without a socket. The convention for a screen that holds a link, at either end: the
  interface and its opener type sit beside the class in `device_link/` (`ListeningLink` with `ListeningLinkOpener`
  beside `LinkListener`; `SendingLink` with `SendingLinkOpener` beside `LinkSendConnection`, `ReceivingLink` with
  `ReceivingLinkOpener` beside `LinkReceiveConnection`; both client interfaces extend `ClosableLink`, the peer's name,
  the listener's end and `close`), a generated provider hands the screen the real opener, and a test overrides that
  provider with a fake that settles its link by hand; no test opens a socket. The four, by who opens what:

  | Opens | Opener type (beside the class) | Provider | Fake |
  |---|---|---|---|
  | a listener that receives (the TV, a config in) | `ListeningLinkOpener<LinkReceived>`, as `ConfigReceiverOpener` | `configReceiverOpenerProvider` (finds the LAN address and the device's name) | `FakeConfigReceiver` |
  | a listener that sends (the TV, a report, logs or rows out) | `SendingListenerOpener` (`link_listener.dart`) | `sendingListenerOpenerProvider` (`core/ui/sending_listener_opener.dart`) | `FakeSendingListener` |
  | a connection that sends (the phone or desktop, a config out) | `SendingLinkOpener`, as `ConfigSenderOpener` | `configSenderOpenerProvider` | `FakeLinkOpener.sending` |
  | a connection that receives (the phone or desktop, from a TV) | `ReceivingLinkOpener` | `receivingLinkOpenerProvider` (`app/receive_from_tv/receiving_link_opener.dart`) | `FakeLinkOpener.receiving` |

  The listener fakes hand the screen a `FakeListeningLink`, the connection fakes a `FakeSendingLink` or
  `FakeReceivingLink`; the two connection openers are one `FakeLinkOpener<Link>`.
- **What a phone or desktop sends is UTF-8 config text.** A WireGuard or AmneziaWG file has no name
  field, so `config_transfer.dart` can put the saved server name in a leading `# Glitch server name: `
  comment in the same encrypted payload. The name is cleaned for display, and the sender omits
  the comment if it would put the file over the parser's link limit. A TV that only reads INI keeps the
  comment inside the config it stores and names the server by its endpoint; the core skips `#` lines
  (`awgconfig`), so that config still connects. A file without the comment opens and uses the endpoint as its name. A TV that
  reads the name separates it before parsing, shows it on confirmation, and stores it separately from
  the original config text on Add. Server links and subscription addresses keep their own format.
- **What a TV sends is an envelope** (`link_envelope.dart`): the kind's name (`report`, `logs` or `connections`),
  a line feed, then the body, which is exactly what the phone's own Save or Share of the same thing writes: the
  report's file, the shared log text, the shared connections text. Every sender writes through
  `writeLinkEnvelope` (`pushTvLinkSend` does, for the report's Send and for `pushTvTextSend`), and the receiver
  reads through `readLinkEnvelope`: nothing is told apart by what a body looks like. `readReceivedBytes`
  (`data/vpn/received_document.dart`) then reads the body on a worker, strictly, and refuses what is not the kind
  it says or is more than a TV can make:
  - **Logs and routes are text, never read as lines.** A message may hold a line break, a control character
    or an empty field, so the body is kept whole, with each unsafe character spelled `\uXXXX`
    (`spellUnsafeCharacters`), and that is what the preview shows and Copy and Share hand over. The count of
    lines is held to `VpnService.logCapacity` for logs and `inspectorCapacity` for routes, and the drawing
    is bounded too, since a line with no place to break lays out in more than linear time: no line over
    `maximumDocumentLine` (4096 code units, in `untrusted_input.dart`) and no text over `maximumDocumentText` (512 KiB) once spelled.
    The preview lays out only the lines in view (`GlitchRecordPreview`), so the text cap guards memory and the link:
    a log line the app writes is about 150 code units (14 sample lines of the design's share text, 126 to 191), so
    2000 lines come to about 300 KB and arrive whole. Measured through `showReceiveFromTv` on the phone's shell,
    a body at the caps (127 lines of 4096) drew its first frame in 124 ms when the lines alternate `a` and `א`, in
    50 ms when they are ASCII, and 2000 short lines in 91 ms. The TV writes within them
    (`clippedToDocumentLimits`, in `pushTvTextSend`): each line clipped, the oldest lines dropped to fit.
  - **A report is rebuilt from the fields read, and written by the writer that owns its format.** Each decoded
    string is checked (`holdsUnsafeCharacter`, over the app's own format-character list), not the raw text, since
    a JSON escape only becomes the character once it is decoded; a port is 1 to 65535 and a time is not
    negative; at most `maximumReportServers` servers, a number chosen for the panel's first frame, which builds
    all the report's rows. The reader builds the run's `ServerCheck`s with their log lines and the
    `ReportContext`, and `DiagnosticsReport.of` writes the file, so what Save and Share write is that document:
    a key the TV added, however deeply nested, never goes out, and the format exists once, in the writer.
- **The phone or desktop connects** (`openLinkToSend`, `openLinkToReceive`), each yielding a
  `LinkSendConnection` or `LinkReceiveConnection` with the peer's name. The code is proven and both names are
  known before anything is chosen; `send` or `receive` then moves the one payload, and `close` at any point
  ends the link with nothing delivered and no receipt sent. Once a peer is proven, the listener's lifetime
  stops counting and the transfer has `linkTransferDeadline` (two minutes) for the person to choose; a peer
  that leaves costs nothing and the lifetime resumes, but all the time proven peers hold it still is capped
  at `linkMaximumPausedTime` (ten minutes). `endedBeforeTransfer` completes with why the link ended before a
  transfer begins, so the screen can say so while the person is still choosing, and a screen that
  leaves closes its open connection. Which end yields which failure is in `link_failure.dart`: `LinkCodeExpired`
  reaches a client only as a clean end of the stream while idle (and the TV's own refusal of the code, with no
  tries left, reads the same on the form); a socket error, a deadline, an answer that does not verify or a
  byte out of turn is `LinkClosed`, the link lost, and so is a peer that closes
  while a write is still queued: the socket can leave its flush pending after
  the stream has ended; a refused connection (a mistyped port is refused too), no
  route, no answer, or a drop before the listener answers is `LinkPeerNotReached`.
- **A client never connects to this device's own address.** Both openers refuse an address that is one of this
  device's interfaces (`listOwnAddresses`, `NetworkInterface.list`) as `LinkPeerNotReached`, with nothing
  connected, as they do any address `isLinkAddress` does not allow; the list is read for each link under
  `connectionDeadline`, and a list that fails or does not answer in time refuses too.
- **Device names** travel as frames inside the encrypted channel after the handshake, never in the clear, and are
  cleaned on both ends (`cleanLinkName`): controls and format characters become a space, a character keeps at most
  `maximumCombiningMarks` (two) combining marks, and the name is cut to `maximumNameCharacters`, since a name
  with stacked marks would run through the address drawn under it. `platformDeviceName` is Android's device name through the
  `io.github.glitchvpn/device` channel (the model when none is set) and the computer name elsewhere.
- **An `IncomingDeviceLink` only fills a screen.** Any app or web page can fire the link and its author knows the
  code, so CPace is no gate against them: Send to TV or Receive from TV takes the address, port and direction
  from it, shows them decoded, with the peer's name beside the address and never instead of it, and nothing
  connects until the person taps.
- **One read and one write** for what the screens exchange: `link_invitation.dart` holds the QR's text
  (`glitch://link/to-listener/192.168.1.24:41873/K7QM2X`: direction, address, port and code, a link a phone's
  camera opens in the app, read by `incomingLinkFrom` as `IncomingDeviceLink`; the address rule is the client's, applied when the link is used) and the typed
  address (`192.168.1.24:41873`). The address is matched as four plain numbers and rebuilt from them, since
  `InternetAddress.tryParse` stops at a NUL and its `address` keeps the rest, which would reach the screen.
- The key exchange is CPace on CPACE-X25519-SHA512 (draft-irtf-cfrg-cpace-21), `cpace.dart`, step by step as the
  draft reads, with the draft's appendix B vectors in `cpace_test.dart`. The password is the six-symbol code
  (`link_code.dart`, Crockford's alphabet, 30 bits), the channel identifier binds the protocol and the direction
  (`LinkDirection`), so a peer in the wrong direction never agrees on a key and looks like a wrong code. X25519,
  ChaCha20-Poly1305 and HKDF come from the `cryptography` package, SHA-512 from `crypto`. Every key of a
  session encrypts one message (`LinkKeyPurpose`), so a connection carries one transfer.
- Every heavy step runs on a worker through `LinkComputation` (`link_isolate.dart`, `Isolate.run`): the
  generator, the share, the shared key, and each tag and frame of a session. A debug build on a TV stick
  spends seconds on them, so none runs on the UI isolate. A secret crosses as bytes, never as a string; the
  copy made for the worker is wiped by the worker and by its caller (`runWithSecrets`), and a session is wiped
  on every exit of a handshake, a deadline that lands while a worker runs included: each end checks after its
  last worker that its caller still waits. A computation's closure holds bytes only, never a socket. The
  sockets and the deadlines stay on the main isolate, and the runner is a seam (`compute`), filled by tests
  that delay a step and count the sessions left open (`link_isolate_test.dart`).
  A client works out its generator and its share before it connects, so the share leaves at once and never spends
  the listener's `linkShareDeadline`; that work counts against `connectionDeadline`, and its scalar is held across
  the connect and wiped on every path out, a failed, timed-out or abandoned connect included.
- Both ends prove the code with a tag over the transcript, the client first, so a listener answers a guess
  with a status byte and nothing keyed. Every guess that gets an answer is counted; three refused close the
  listener (`LinkAttemptsExhausted`); the count and the close are decided before the status is written, with
  no await since the check that this connection is still the one served, and the status is never zero. A
  connection that drops or stalls before its tag costs nothing, since it learned nothing, and neither does a
  proven peer that leaves: a connection has a short time for its share (`linkShareDeadline`), then for its
  proof (`linkTagDeadline`), inside the handshake deadline (`linkConnectionDeadline`), and a client waits for
  its turn for `linkQueueDeadline`. The deadlines both ends read are in `link_channel.dart`.
- The seams that could loosen a security property (`code`, `attemptLimit`, `addressRule`, `random`,
  `maximumPausedTime`, the handshake deadlines) are `@visibleForTesting`: `docs/code-style.md` §5.7.
- Connections are accepted into a short queue, and up to `linkMaximumHandshaking` run their handshake at once: a stalled
  connection holds one place for its deadline beside the others, so a host with many addresses costs the
  right peer its deadline beside the others, not after them. Only what follows a verified tag is taken one connection at a time, by a turn (`_takeTurn`): the
  count of refusals, the decision to close, the names and the transfer, so three wrong proofs close the
  listener however many were made at once, and the rest are cut unanswered. A turn waits within the
  connection's own deadline, and a close or the expiry cuts every connection running, waiting for a turn or
  queued; the outcome is settled before a peer is told its payload was taken.
  An address has two connections waiting and a third drops its oldest, so one host cannot fill the queue and
  make a client read a refusal; a full queue stops accepting, so a newcomer waits in the operating system's
  queue instead of being dropped. The operating system's queue is bounded as well (`_acceptBacklog`, derived in
  `link_listener.dart` from `linkQueueDeadline`, `linkTagDeadline` and the handshake count), so what waits
  ahead of a newcomer, the app's queue included, fits in a client's wait. A host that stalls connections
  from more addresses than that can still keep the queue full: a connection the full queue refuses or
  delays costs the right peer a retry, never a try of the code, and the code's lifetime ends the listener.
  A host that holds the phone's own address can delay it by the tag deadline too. Each end overwrites a connection's scalar, generator and key after use, and
  the frame a payload was sealed into; the listener overwrites its own generator when it ends and keeps no
  copy of what it sends. The payload is one frame whose length prefix is checked against
  `maximumPayloadBytes` before the body is read, and a payload over it is `LinkPayloadTooLarge` on either end;
  the receiver sends a receipt tag.
- Both ends take a private IPv4 address only (`isLinkAddress`; loopback is refused too, since a scanned code
  could aim the phone at its own local ports, and tests reach loopback through `addressRule`): a listener on `::ffff:0.0.0.0`
  would answer on every interface, and a client sent to a public address by a scanned code would leave from
  the device's real address (on Android the app is outside its tunnel). The client answers
  `LinkPeerNotReached` without connecting. Errors carry no code or payload.
- The client also refuses an address of this device's own interfaces, its LAN address and its virtual
  adapters' (`listOwnAddresses`, `NetworkInterface.list` with loopback and link-local, read for each link
  and passed as `ownAddresses`, which tests fill with `noOwnAddresses`): a private address on this device
  reaches a service of its own. A list that cannot be read refuses the link. The rule lives in the client, so a
  link from outside meets it too; the listener binds its own address on purpose and takes no such rule.
  A virtual machine on this device behind a host-only switch (WSL, Docker, Hyper-V) is another host on the network,
  not this device: the link reaches its address as it reaches any LAN host, which the feature does by design, and a
  wrong code ends it after one handshake message (the person, 2026-12-06, B-0555).
- The listener binds the device's own LAN address, never the unspecified one: `findLinkAddress` serves the TV
  only and takes a private IPv4 address of an interface whose name is not a tunnel or a cellular link (the TUN's
  10.0.0.2 is private too), `wlan` and `eth` before a hotspot or Wi-Fi Direct interface; it is null when none
  is held or the platform will not list. Dart's `NetworkInterface.list` lists interfaces on Android 13 (a Redmi Note 10 Pro: `wlan0` and its IPv4), where Go's
  `net.Interfaces` fails.
- The link needs the LAN outside the tunnel (`docs/map/vpn.md`, *The device link depends on
  `localNetworksDirect`*).

### Its tests

New logic here ships with tests: link and subscription parsers, the transport and its address rule,
and every migration, with `migrateAndValidate` over each version to the latest.
`test/conformance/subscription_conformance_test.dart` drives the real transport against a scripted
loopback server, one test per row of `responses.md`;
`test/conformance/subscription_page_conformance_test.dart` does the same for each claim of
`subscription.md`. A claim the app does not meet keeps its test, skipped with the card that tracks it.

```sh
flutter test test/data/sources
flutter test test/data/db
flutter test test/conformance
```

## Map

Areas: `docs/map/areas/data.yaml`.

### Where it is

- `lib/data/db/` — `app_database.dart` (`openEncryptedDatabase`, the migrations), `tables.dart`,
  `database_key.dart`, `key_protection.dart`, `schema_versions.dart` (generated by `drift_dev schema steps`);
  `drift_schemas/` the dumps.
- `lib/data/sources/` — `link_parser.dart` (`parseLink`), `link_label.dart` (`relabelLink`: the link a share sends, with the
  name the user gave; a VMess JSON payload is rewritten as text in `vmess_link.dart`, so every other byte survives), `config_blob.dart` (`parseConfigBlob`,
  which sends a pasted blob to the Clash, the Xray or the link reader), `entry_reader.dart`, `subscription_body.dart`
  (`parseSubscriptionBody`), `clash_document.dart` (`parseClashProxies`), `clash_yaml.dart`,
  `xray_document.dart` (`parseXrayConfigurations`), `refresh_identity.dart`, `mihomo_document.dart`,
  `stored_document.dart`, `document_server.dart`,
  `subscription_metadata.dart`, `wireguard_config.dart`,
  `routing_profile.dart`, `routing_delivery.dart`, `routing_link_import.dart`, `rule_values.dart`, `rule_text.dart`,
  `import_link.dart` (`readImportedLink`, `pastedLinkFrom`), `incoming_link.dart`, `payload_limit.dart`, `deep_link_schemes.dart`,
  `flexible_base64.dart`, `share_link.dart` (the core's `Split`), `share_link_server.dart` (the
  WireGuard, socks and http readers),
  `parse_failure.dart`.
- `lib/data/net/device_link/` — the device link (see *The device link*).
- `lib/data/net/` — `subscription_client.dart`, `fetch_leave.dart`, `response_policy.dart`, `address_policy.dart`
  (`redirectTarget`, the local-address rule), `update_route.dart`, `update_routes.dart`, `download_routes.dart`, `server_relay_routes.dart`, `routed_http_client.dart`, `socks5_connector.dart`, `background_download_gate.dart`, `device_network.dart`, `subscription_refresher.dart`, `no_servers.dart`, `retry_holds.dart`, `first_fetch.dart`,
  `refresh_scheduler.dart`; `lib/data/geo/geo_group_fetcher.dart` starts the
  geo fetches of a group.
- `lib/data/repositories/` — `config_repository.dart`, `subscription_join.dart`, `subscription_repository.dart`,
  `rule_repository.dart`, `geo_repository.dart`, `settings_repository.dart`, `hotspot_repository.dart`, `active_connection.dart`,
  `carried_servers.dart`, `notice_repository.dart`, `notice_pusher.dart`,
  `server_selection.dart`, `update_route_resetter.dart`, `store_failure.dart` (`guardedRead`, `guardedWrite`),
  `repository_failure.dart`.
- `lib/data/data_providers.dart` — the providers the app reads the data layer through;
  `lib/data/pending_removal_sweeper.dart`; `lib/data/exit_country_learning.dart` (stores the exit's country on each
  echo answer); `lib/data/live_session.dart` — the providers of the live
  session (`reportedStatusProvider`, `reportedStatsProvider`, `liveConnectionProvider`, `externalAddressesControllerProvider`,
  `connectionPhaseProvider`), read by the home and the Info destination alike. `sessionStartProvider` is
  the one owner of a start in flight, a fresh one or one that replaces the running session
  (`docs/map/vpn.md`, *A reconnect is one replace*): the home `begin`s and `end`s it, and while it holds, the phase is
  `connecting` whatever the core reports, but for a `connected` a fresh start has brought. A disconnect the user
  asks for `cancel`s it, and nothing still preparing starts a session. `ServiceResume` (`docs/map/vpn.md`) holds the phase at
  `connecting` the same way while it waits for the Windows service.
- `lib/core/utils/untrusted_input.dart` — `resolverIsLocal` and the other readers of addresses that
  arrived over the wire.

### Talks to

- vpn — rule groups, preferences, geo sources; `ActiveConnection`; `VpnService.openRelay` and
  `measurePings` for the downloads that go through a server; `VpnService.openFetchPass` for one let past the
  Windows kill switch.
- copy — failures through `lib/core/l10n/failure_text.dart`.
- app-ui — the notifiers watch `data_providers.dart`.
- The provider contract in `glitch-vpn/docs`.

### Tests

- `test/data/{db,sources,net,repositories}/`, `test/data/pending_removal_sweeper_test.dart`.
- `test/conformance/`, `test/fixtures/` (real configs, redacted).
- `test/data/db/schema/` — generated by `drift_dev schema generate`.
- `test/support/fake_transport.dart`, `fake_fetch_passes.dart`, `localhost_certificate.dart`, `scripted_server.dart`, `subscription_harness.dart` (the
  conformance suites' setup), `fixtures.dart`, `results.dart`, `provider_container.dart`.
