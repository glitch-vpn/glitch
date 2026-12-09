# B-0389: The app names a country by its code where the pages write its name

Domain: copy, app-ui
Kind: decision
Weight: gets in the way
Found: 2026-11-11, the M7 K22 build (`lib/features/connection_info/`)
Related: B-0063, B-0125

## What happens

The connection strip and card (K22) show a server's country as its code («NL») where IP1–IM1 write
«Netherlands». There is no source of country names in six locales: the Add rule wizard holds 15 names in
settings copy (`standard_routing_rows.dart` `countryName`), and a server without a code shows nothing.

## What should happen

Every country a server or rule names reads by its name in the app's language, from one source shared by
the connection info, the server lists and the wizard. Where the names come from is the person's choice:
a licence-checked package with localized names, the platform's own display names (Android's
`Locale.getDisplayCountry` in the app's locale; Windows lacks a per-app equivalent), or the copy
writing ~250 names in six locales.

## Decided, 2026-11-11

The person: a licence-checked package with localized country names (option 1).

## Done, 2026-11-11

12dfbfea..6a095303: `common_locale_data` 2.2.1 (MIT and the Unicode licence v3, CLDR data bundled, no network code; pinned below 2.3.0, which needs Dart 3.12), read through `lib/core/l10n/country_names.dart` by the connection strip and card, the Add rule wizard and the routing rows; the wizard's fifteen copy keys are gone. Its licence reaches the in-app licences with B-0158.
