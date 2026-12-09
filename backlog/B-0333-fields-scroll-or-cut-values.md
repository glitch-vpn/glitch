# B-0333: Fields on the pages scroll or cut the values the user must check

Domain: design, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-04, the field audit the person asked for after B-0332 (every field on «Cross-platform app» measured)
Related: B-0332
Milestone: B-0072 (M6)

## What happens

Measured on the pages: K26 check addresses (DS2, DM2) cut 4 of 6 defaults on the phone; the K16 rule
input (NP3, NP5, NP8) is the narrowest piece of its row (280 at 1180), and rule values read back cut with
an ellipsis (desktop 280, phone 170); the phone log/inspector search (IM2–IM5) leaves 133 for a host;
rename in the servers table (SP1–SP4) leaves 140; the rules toolbar search shrinks to 96; K19's DNS
server field breaks a DoH URL mid-word and has no message line, and the hosts JSON field has neither a
message line nor a height cap; the add-config field (K7) has no height cap; the step-4 link line (AM6)
is cut; error lines under rule rows are cut; search placeholders have no margin for Cyrillic.

## What should happen

Each of the above redrawn as the audit proposes (wrap at token boundaries, the field on its own line with
controls under it, stacked DNS cards, record rows for hosts, a height cap with «Show all» on K7, errors
never cut), and an F2 rule on the UI-kit that keeps it from coming back — the rule's text waits on the
person's approval.

## The F2 rule, approved by the person 2026-11-04

```
Ширина и перенос
— Поле не прокручивается внутри и не режет значение. URL, ссылка, адрес DNS, правило, ключ — всё, что пользователь вводит или должен проверить глазами, видно целиком: такое поле многострочное и растёт строками по 20. Перенос — на границе токена (/ . : , пробел), не посреди слова.
— Многоточие — только у search и у имени в строке списка; поле ввода значения его не получает.
— Ширина текста не меньше: URL, адрес, правило — 400 на десктопе, вся колонка на телефоне (334); имя — 200; search — 200. Не помещается — поле встаёт на свою строку, а кнопки и селекты уходят под него, а не сжимают его.
— Рядом с полем в строке — не больше одной icon-btn 32. Остальное — на строку ниже или в шапку экрана.
— Одна строка (config · одна строка) — только для значения, которое целиком влезает в ширину поля во всех шести локалях.
Сообщение
— У каждого поля, значение которого проверяется, есть своя строка сообщения; поле без места для ошибки не рисуется. Бюджет строки считается по ширине самого поля, а не контейнера; ошибка не обрезается.
— Плейсхолдер укладывается в ширину поля по кириллице.
```

Order: the design files are split first (B-0334), then the rule goes on F2 and the frames are redrawn.

## Drawn, 2026-11-04

All twelve items redrawn on «Cross-platform app» (the F2 replica in `system.jsx` wraps at `/ . : ,`, keeps
`://` and short hyphenated pieces together, and caps at 5 lines plus «Show all N lines»); draft strings
«Show all N lines», «Add record», «Not an http or https address», «Not a DNS server address», «Not an IP
address». Left: the SM3 search placeholder in Russian with 1000+ servers needs 313 of 310 (a copy
decision); phone fields with a delete button have 270 of text, below the rule's 334; rename in K10–K12
has no message line for its counter. Then: the UI-kit F2 specimens, design-system-sync, the build.

## Decided, 2026-11-04

The server search placeholder names no count: en «Search by name, protocol or country», ru «Поиск по
имени, протоколу или стране» — the list shows how many servers there are, and the count made the text
grow with it. On the phone a row whose value is a field (a DNS server, a rule) gives the field the whole
column and puts «Delete» in the row's menu, so no field falls below the rule's 334.

Revised the same day, after seeing ⋮ drawn on a line of its own under every field: on the phone a list
of field rows (check addresses, DNS records) has an «Edit» mode opened from its group's header; only in
that mode does each row show ×, and the field narrows for as long as the mode lasts. Delete removes at
once with an undo toast, as rules do in K16 — no dialog.

## Card
Goal: Fields show the whole value the user must check, as the F2 rule approved on 2026-11-04 says (B-0333's *The F2 rule* and *Decided*), and the advanced Geo files block reads as one wrapping address (B-0332).
Out of scope: the config editor (B-0339).
Domains: app-ui (`lib/core/ui` field widgets and their users).
Contract: none.
Design: F2 (its *Ширина и перенос* rule), K17; the pages win.
Copy: none.
Flows: from `dart run tool/areas.dart --files <changed>`.
Done when: a long address, resolver and proxy value wrap rather than scroll or cut in every field the rule names; goldens moved looked at; analyze clean; areas' tests green.
Base: oss at 5d0bf71b
