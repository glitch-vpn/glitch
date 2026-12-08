# B-0691: A server in My servers can be edited

Domain: app-ui, data, design, copy
Kind: idea
Weight: gets in the way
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
