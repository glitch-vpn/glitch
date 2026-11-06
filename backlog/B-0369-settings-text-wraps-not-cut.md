# B-0369: Settings titles, descriptions and values are cut with an ellipsis in Russian

Domain: design, app-ui, copy
Kind: defect
Weight: gets in the way
Found: 2026-11-06, the person's walk of the phone build in Russian
Related: B-0167, B-0333, B-0370

## What happens

In the ru locale many settings rows lose words to «…»: the title, the description and the value alike.
The person's examples:

- «Передавать HWID провайдерам»: the description «Позволяет провайдерам ограничивать число устройств»
  reads «Позволяет провайдерам ограничив…».
- The two balancer rows: «Стратегия балансировщика Xray» and «Стратегия балансировщика Mihomo» both end
  in «…», so the user cannot tell which engine a row is. The chosen value sits at the right and takes
  room from the title.
- «Отключить UDP»: the warning «Нарушает работу QUIC, DoH и WebRTC» reads «Нарушает работу QUIC, DoH и WebR…».
- «Фоновые загрузки только по Wi-Fi» also ends in «…».

## What should happen

Text a user must read wraps to the next line; nothing in a settings row is cut. Where a row holds a
chosen value, the value moves under the title as a second line, so the title keeps its width (the
balancer rows are the example). The pages say how tall a row may then be.

## How to see it

Phone, language Russian, Settings › Connection. d3c7fce1 (392 dp wide) shows all four above.

## Evidence

- `GlitchSettingsRow` (`lib/core/ui/glitch_settings_group.dart`) draws the label, the description and
  the value with `maxLines: 1`, `softWrap: false` and `TextOverflow.ellipsis`. `_StrategyRow` in
  `phone_settings.dart` passes the value as the row's `value`, which sits right of the title.
- The pages draw one line (F19 `ONE_LINE`; `glitch-design-system`, F2: «An ellipsis only in search and
  in a name in a list row»), so this is a change to the pages first, through the coordinator.
- The six locales: B-0167 was meant to walk every locale and has not been.

## Notes

Other rows with `maxLines: 1` in `lib/features/settings/presentation/` were counted, not each judged:
`standard_routing_rows.dart`, `routing_groups_list.dart`, `routing_import_panel.dart`,
`geo_settings_section.dart`, `app_choice_row.dart`, `about_tab.dart`. A name of a server, a provider or an
app stays one line with an ellipsis (F7); the person's rule is about settings text.
