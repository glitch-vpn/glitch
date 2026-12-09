# B-0415: A pasted config that does not parse is called a link

Domain: copy, app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-14, M9's walk on the phone
Milestone: B-0401 (M9)

## What happens

Pasting text that is neither a link nor a supported config (an xray JSON, which `parseConfigBlob` does not read)
into the add field says «Не удалось разобрать ссылку» / «Could not parse the link» — the text is not a link.

## What should happen

The message names what was pasted in the field's words (a config or a link), as the add flow's frames draw the
error.

## Done

20b06d29: the add field says «unsupported format» (`addConfig.unsupportedFormat`, six locales) for a paste that is
neither a link nor a config the app reads; `malformedLink` stays for a link that is malformed.
