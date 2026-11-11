# B-0370: The phone's Mode setting is a row that opens a sheet, with each mode described

Domain: design, app-ui, copy
Kind: idea
Weight: gets in the way
Found: 2026-11-06, the person's walk of the phone build in Russian
Related: B-0020, B-0354, B-0369

## What happens

Mode is the first row of INTERFACE, a two-way segmented control at the right of its title. In Russian
the segments «Стандартный» and «Расширенный» take the width and the title «Режим» is cut to «Ре…». The
control does not say what the two modes change, and nothing says which one is on but the plate.

## What should happen

Mode is a row with the active mode as its value line, as Language is; a tap opens a sheet on the phone
(a drawer on the desktop) listing the modes, each with its name and a short description of what it
shows, the active one marked. Language's container (B-0354) is the model.

## How to see it

Phone, language Russian, Settings › INTERFACE.

## Evidence

`phone_settings.dart` draws the row as `GlitchSettingsRow(label: labels.mode.title, control:
ModeControl(advanced: …, plate: true))`; `ModeControl` is in `settings_controls.dart`. `desktop_settings.dart`
draws its own Mode row (line 162) and was not read for this.

## Notes

The descriptions are new copy in six locales (the `copywriter`) and say what Standard hides and
Advanced shows, so they follow B-0368's decision. The pages draw the control today, so design first.

2026-11-11, the person chose one description per mode, the same on the phone and the desktop: EN «Essential settings and simple route setup» / «Full control over routing, DNS and connection», RU «Основные настройки и понятная настройка маршрутов» / «Полный контроль над маршрутами, DNS и подключением»; `settings.mode.description.{standard,advanced}` in six locales replace the four per-platform keys.
