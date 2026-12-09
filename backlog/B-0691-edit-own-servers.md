# B-0691: A server in My servers can be edited

Domain: app-ui, data, design, copy
Kind: idea
Weight: blocks a release
Found: 2026-12-08, the person, after their AmneziaWG server changed its address («мы редактирование не сделали своих серверов»)
Related: B-0688

## What happens
A server the user added by hand (My servers) cannot be changed. When its address, port or keys change, the only way is
to delete it and add it again, which loses its name, its place in Favourites and anything that points at it.

## What should happen
A server in My servers opens its config in the editor the add flow already uses (K7's field, `GlitchField.configEditor`),
filled with what the server holds. Saving parses it as an add would and replaces the server in place, keeping its id, so
its name, Favourites and references stay. A server from a subscription is not editable: the next update would overwrite
it. Drawn on the pages first (the entry point in the server's menu or details, on the phone, the desktop, the tablet and
the TV), its strings in six locales.

## Notes
Weighed: right; clients of this kind let the user edit a server they added (v2rayNG with a form per protocol, Hiddify
and NekoBox as raw config), and a moved server is the ordinary case. Raw editing through the existing editor is the one
mechanism the tree already has; a form per protocol would be a second path and much more to build. The editor shows
the config's keys, as the add flow already does.

## Decision, 2026-12-08 (the person)
Before v1, right after the repository opens (B-0684): «это прям то за что нас будут ругать после релиза».
Weighed: right; people who add their own servers run their own WireGuard or AmneziaWG, whose addresses and keys change
often, and delete-and-add-again on every change is the first complaint a release would collect.

## Card
Goal: A server the user added by hand can have its config edited, and keeps its place: its id, name, Favourites mark,
sort position and everything that points at it.
Out of scope: editing a subscription's server (the next update would overwrite it); a form per protocol; renaming,
which `ConfigRepository.renameServer` already does.
Domains: data first — the contract below, built and merged alone. Then design (the entry point in the server's menu or
details on the phone, the desktop, the tablet and the TV, and the editor opened filled), copy, and app-ui, each a run of
its own on the merged contract.
Contract: `ConfigRepository.replaceServerConfig(int serverId, String text, {String? wireguardConfigName})`, the add
path's mechanism with an update instead of an insert. It reads `text` with `readConfigBlob` as `addConfigs` does, and
returns a sealed result with structured fields and no words: replaced (the updated `SavedServer`), unreadable (the
parse failures), several (the count, when the text holds more than one server), duplicate (another server of the same
group already holds that `rawLink`), or a `RepositoryFailure` (`ServerMissing`, `ServerIsManaged` for a server whose
provider is not `ProviderKind.manual`, a store failure). On replaced, one update of the row writes `rawLink`,
`protocol`, `transport`, `host`, `port` and `countryCode`; it keeps `id`, `providerId`, `name` (the user's, renamed or
not), `sortIndex`, `addedAt` and `favourite`, and clears `lastPingMs`, `lastPingAt` and `alive` when the host or the
port changed. A replaced server that is the selection announces the move as the add path does
(`_announcingMoves`), so a connected tunnel can say the change applies on the next connection.
Design: none for the contract; the design run comes after B-0686's flow translation merges, which holds the servers
screens.
Copy: none for the contract; the UI run's strings go through the copywriter (the action, the editor's title and Save,
each result's words).
Flows: AF for adding a config and the servers list, named when the UI run is carded.
Done when: `flutter test test/data/repositories/config_repository_test.dart` passes with new cases for every result,
the kept and the cleared columns, a WireGuard or AmneziaWG config and a link; `flutter analyze` is clean;
`dart run tool/merge_task.dart <branch> --dry-run --no-tests` passes.
Base: oss at 192a075e8.
Decided by the coordinator, 2026-12-09: the name stays the user's on an edit. Weighed: renaming is its own action here,
and a config's own name (a link's fragment, a WireGuard file's name) would silently undo a rename; clients that edit
raw config (NekoBox) keep the name in a field apart from the config too.

## Decision, 2026-12-09 (the person, the design and the copy)
The design on the pages (`proposal B-0691`): «Edit config» after Rename in an own server's menu on the phone (SM23),
the desktop (SS16, SP13), the tablet (TB34) and the TV (TV51); the add flow's editor opened filled (SM47–SM53,
SS33–SS35, SP26–SP27, TB35), each refusal under the field as the add flow does, a save that closes with no toast as
Rename does, and «Applies on next connection» with «Reconnect» when the server edited is the one connected. The TV has
no editor: it waits for the new config from a phone or a computer through Send to TV and confirms it without showing
the text (TV162–TV164).
Weighed: right; the config holds the server's keys, which a TV would show to the room (TV152 avoids that for Share),
and sixteen lines are not typed with a remote; TV clients of this kind do not edit a config on the screen, and Send to
TV already carries a config to it.
The strings, approved: `serverSelection.serverMenu.editConfig` and `editConfig.title` «Edit config» / «Изменить
конфиг»; `editConfig.severalServers` «$n servers found, keep one» / «Найдено серверов: $n, оставьте один»;
`editConfig.duplicate` «Already in @:serverSelection.myOwnServers» / «Уже в «@:serverSelection.myOwnServers»»;
`editConfig.discard.title` «Discard changes?» / «Отбросить изменения?», `.body` «The server keeps its config.» /
«Сервер сохранит прежний конфиг.», `.verb` «Discard» / «Отбросить». Reused: `common.save`, `common.cancel`, the add
flow's Paste, `addConfig.unsupportedFormat`, `settings.routing.appliesOnNextConnection` and `.reconnect`,
`deviceLink.chooseSendToTv`, `deviceLink.sameNetwork`.
Weighed: right; «конфиг» is the word the add field already uses and «Изменить» is `common.edit`; «Отбросить» says the
edits are dropped where «Удалить» would read as the server deleted; the duplicate line links the group's name, so a
rename of the group is one line.

## Done
Pull request #3, merged 2026-12-09: `ConfigRepository.replaceServerConfig` and its sealed result (the row keeps its id,
name, place, Favourites mark and added time; the ping clears when the host or port moves and is measured again; the
country follows a flag, or stays for the same host); «Edit config» in an own server's menu on every surface; the add
flow's editor filled on the phone, the desktop and the tablet, held open while a save runs; the TV taking the new
config from a phone or computer through Send to TV, a refusal opening a new code. Reviewed by Claude twice (data and
UI; the TV part), every should-fix fixed; CI green on Ubuntu and Windows. Not walked on a device yet.

## Cost
Grok 4.7 in Cursor built the data (two rounds), the phone/desktop/tablet UI, the TV part (stopped once for memory and
continued), two review rounds and the TV goldens; the designer and the copywriter ran in Claude Code (Opus, Sonnet);
two Claude reviewers. No blocking finding in either review.
