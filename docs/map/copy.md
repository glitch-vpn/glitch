<!-- ABOUT: The copy domain: every string the product shows, as slang JSON in six locales, and the words
failures are given. Its rules and traps, then its map. -->

# copy

How a string reads: AGENTS.md, *How copy reads*, and the `glitch-design-system` skill's «Review
rules», *Copy*.

## Rules and traps

### Six locales, one change

That every string is a key in all six locales, added in one change, and who approves which:
AGENTS.md, *Every string is in six locales*. The keys are slang's nested JSON in
`lib/i18n/<locale>.i18n.json`. `fallback_strategy: base_locale` (`slang.yaml`) renders a missing key
in English instead of failing, so `test/i18n/translation_parity_test.dart` is what catches one. The
`copywriter` agent writes all six. After editing the JSON, `dart run slang`.

### How a string is built

- Never inline a user-facing string in a widget: `t.<section>.<key>`.
- Never concatenate translated fragments; use slang's parameters and plurals.
  `lib/core/l10n/plural_resolvers.dart` supplies the plural rules slang lacks for some locales.
- Punctuation the layout draws — a cell's dash where a value is absent — is the widget's, never text
  inside a translated string.
- slang reads `{…}` in a value as interpolation, so a JSON example cannot be a key's text.
- **The product's name is one key, `appName`, in each locale.** A string that names the client links it —
  `"Exit @:appName?"`, Turkish `"@:appName'ten"` — and never writes the name out, so a rename is one line per locale
  (the person, 2026-12-08, after renaming meant rewriting about forty strings each). Outside slang each platform names
  it once, and the comment at each copy names the others: `clientName` in `lib/core/client_name.dart`
  (where no translation is in reach), `app_name` in `android/app/src/main/res/values/strings.xml`, `MyAppName` in
  `installer/inno/glitch_vpn.iss`, `kGlitchWindowTitle` in `windows/runner/win32_window.h`, FileDescription and
  ProductName in `windows/runner/Runner.rc`, `kRunValue` in `windows/runner/windows_tray.cpp`, and
  `CFBundleDisplayName` and `CFBundleName` in
  `ios/Runner/Info.plist`.
- `lib/data/` holds no user-facing text. A failure carries structured fields, and
  `lib/core/l10n/failure_text.dart` gives it words; `balancer_text.dart` does the same for balancer
  strategies. A `message` getter returning English from a repository or a parser is the thing this
  rule exists to prevent.

### A fact and a button

What the app says is a fact, and the step from it is the button: «Address unreachable» with «Try again». A failure is a
noun phrase. No advice, no «ask» or «try», no second line that repeats the first: one stands only where it carries another
fact (a host, a date, a code). The app's own words come before new ones: look for a key that says it already (the person,
2026-12-24). Where the app cannot do the step, the exceptions are «Connect or turn off Kill switch» over the button
that leads to the switch, «Restart the computer» where Windows does not start the service, and the Windows password
hint before deleting saved data (OS6). The hint offers a chance of recovery, never a promise.

- `connectFailure.other` («VPN failed to start») is a start that failed. A failed change of server keeps
  `connectFailure.couldNotSwitch`.
- `subscription.triedAtNext` names the last and the next try, `subscription.triedAt` the last alone, where no hour
  brings the next.
- «No subscription at this link» goes with Paste link for a page without servers. A provider's signed
  message or comment keeps «No servers» and the support action. «Unsupported server format» means
  the answer names servers the app cannot read.
- While servers stand, a passing page leaves K10's fact and K11's retry line in place. A device limit
  or spent allowance can explain a refusal on both. K11 dates the next reset beside spent traffic.
- Update all names failed downloads separately from the providers of unreadable entries.
  Reserve room for the counts before fitting names and entry details. A whole name may wrap.
  Skip a name that cannot fit and try the next. Where none fit the count stands alone.
  Offline, «No internet» covers all the downloads that had no network.

### Terms

- German uses «Abo» for a subscription, including in the message about a link with none.

The field's own words, the same everywhere: Routing mode, Bypass VPN, Domain / IP / Country,
«Overridden by …» and «Not set by provider». A changed setting says nothing of a connection: the app reconnects by
itself (`docs/map/vpn.md`, *A reconnect is one replace*). The
design's annotations are not product copy.

- **Favourites** («Избранное»), with the actions «Add to favourites» and «Remove from favourites»; the
  screen-reader labels are `accessibility.addFavourite` and `removeFavourite`.
- **Update** («Обновить») refreshes a subscription: «Update», «Update all». **Refresh**
  (`common.refresh`) is for anything else.
- **Exit** («Выйти») leaves the TV app, never «Quit» or «Close»; the dialog says «The VPN stays on.»
- **The device link** (`deviceLink.*`): the TV is «ТВ» / «TV», and the other device «phone or computer»
  («телефон или компьютер»). The TV's actions are «Receive from phone or computer» and «Send to phone or
  computer»; the phone's and the computer's are «Send to TV» and «Receive from TV». The fields are
  «Address» and «Code» («Адрес», «Код»), the button that closes a code's wait «New code», and what
  reached the other end «Sent to …». A failure is worded where it stands: «Wrong code, 2 tries left»,
  «Code expired», «TV not reached», «Too large to transfer», «Connection closed». «Link» stays the word
  for a URL, never for this connection.
- **Route** («маршрут») is one row of the Routing Inspector: a host and the outcome the rules gave it
  (`inspector.routes`, `routeCount`, `noRoutes`). «Connection» stays for the tunnel and the network, never
  for an Inspector row.
- **Reduce motion** («Меньше анимации», `settings.reduceMotion`) is the toggle for the still wordmark and
  the power button. Never «Simple mode», «Lite», «Light mode» or «Performance mode»: «Simple» reads as the
  Standard / Advanced interface mode, and «Light» is the themes' word.
- **Glitch Dog** and **Power Comet** (`settings.connectButton.*`) are the names of the connect button's looks,
  product names like «Fast Weather» and «Easy Cam»: the same in all six locales, never translated. A look added
  later is named the same way.
- **Proxy** and **System proxy** name the connection modes beside VPN on the phone, the tablet and the desktop (a TV has
  the VPN alone: no string names a mode there), and a running session is named by its mode
  wherever its state is read — Home, Info, a server's row, the tray, Android's notification — with the address where there
  is room: «Proxy 127.0.0.1:10808». Never «Connected», «protected» or the VPN's words: a proxy carries only the apps set
  to use it (the person, 2026-12-18). Not connected is «Proxy not running». A setting's line that promises protection
  is not shown in a proxy mode: Disable IPv6 has no «Prevents IPv6 leaks» there (2026-12-22, #34).
- **Auto** (`serverSelection.auto.title`) selects the automatic pool for the current list. Advanced
  settings name the strategy separately for each engine.
- **The general Auto** («общее Авто») is Auto across all providers, named so only beside one provider's own:
  `settings.routing.outOfForce` says that a group's rules are «Not in force» under it, or for the chosen servers, and
  offers «This provider's Auto».
- **Connection mode** (`proxy.mode.*`) is VPN, Proxy or System proxy. The proxy's panel uses Auth, No auth,
  Login, the port's own words (`proxy.port.*`) and what a login and a password take (`proxy.characters`). `proxy.scope` is Standard's one line under both proxy modes: it
  names what goes past the proxy, never a leak or protection. The password's label and the new-password action reuse
  the hotspot's «Password», «New password» and «At most 255 characters»; the port's label is the record's «Port»; turning auth off
  uses the kill switch's «Turn off».

### How a translation reads

The person, 2026-11-11: each locale reads as an app's interface written in that language, not as a
translation of the English. Where the phrase would be said differently in the language, say it that
way rather than word for word. Keep the terms the field uses untranslated as its users say them —
VPN, DNS, IPv6, UDP, proxy, geo-файлы, HWID, TLS, the log levels Error / Info / Debug, inbound / outbound; a word the language has its own interface word
for — «Авто» for Auto — takes that word. No chat tone and no
filler: no «Отлично!», no addressing the user with explanations, no sentence where a label does; a
line says what the control does in the fewest words a settings screen would use.

### A translation fits the design

When a translation overruns its slot, rephrase it. Never shrink the type, wrap, ellipsise or widen
the frame: the design's sizes are the product, and a label a size smaller in one language is a
visible defect that hides the cheap fix, the wording. Measure before choosing a word —
`RenderParagraph.getMaxIntrinsicWidth` against the slot, from a throwaway per-locale test kept outside
the tree. The Russian settings tab «Маршрутизация» needed 118.2 of a 113.6 slot and became «Маршруты».

A field's status line holds one line, and a container's title wraps to two lines at most; the
character budget for each is in the `glitch-design-system` skill. A translation is written to that
budget.

### Product text outside slang

The installer's messages (`installer/inno/glitch_vpn.iss`) are written where they live; no check reads
them.

The tunnel notification's words are slang keys (`notification.*`), built into the plugin's
`VpnNotificationTexts` from the global `t` in the home notifier (`notificationTexts`,
`lib/core/l10n/notification_texts.dart`), since a system start has no widget tree to read them from.
The notification uses `home.status.switching` for the plugin's switching phase.

A server change uses `home.status.switching` («Switching» / «Переключение» / «Wechsel» / «Cambiando» /
«Geçiliyor» / «正在切换»), `home.status.switchingTo` and `tray.status.switching` («Switching to $server»
and the same shape in the other locales), `accessibility.disconnect`, and
`connectFailure.couldNotSwitch` («Couldn't switch. Still on $server.» / «Не удалось переключиться.
Работает прежний сервер: $server.») when the previous session was restored. An unconfirmed
outcome uses `connectFailure.switchUnconfirmed`.

### Commands

```sh
dart run slang                                   # after any lib/i18n/*.i18n.json change
flutter test test/i18n/translation_parity_test.dart
flutter test test/core/l10n
```

## Map

Areas: `docs/map/areas/copy.yaml`.

### Where it is

- `lib/i18n/{en,ru,tr,zh,es,de}.i18n.json` — the strings; `lib/i18n/translations*.g.dart`, generated by
  `dart run slang`.
- `slang.yaml` — base locale, input and output, the fallback.
- `lib/core/l10n/failure_text.dart`, `balancer_text.dart`, `plural_resolvers.dart`.

### Talks to

- app-ui — every screen reads `t`.
- data — the failure types `failure_text.dart` words.
- design — the app's frames quote the English from `en.i18n.json`.

### Tests

- `test/i18n/translation_parity_test.dart`; `test/core/l10n/`.
