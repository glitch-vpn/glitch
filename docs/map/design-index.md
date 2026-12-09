<!-- ABOUT: Where each UI-kit card is drawn, and each card, frame, component and flow step of the
Cross-platform design, with the cards and frames that use each component. Written by
tool/design/design_index.py; never edited by hand. -->

# Design index

Generated from `design/ui-kit/` and `design/cross-platform/` with the registry in each, `registry.json`,
by `python -I tool/design/design_index.py`. Rerun after changes to design files or golden tags. Line numbers
are 1-based. A component's users are the cards and frames that reach it, directly or through other components.
Each card and frame ends in its status: `proposal`, `approved` with the person's date and the card that records
it, `built` with its golden, or `unmarked`; only approved and built bind the code (`docs/map/design.md`, *Status*).

## UI-kit cards

In the registry's order: the system's sections S, then the cards F. A card a generator writes names it: change
that generator in `tool/design/cards/` and run `apply.py`, never the card's file.

- **S1** `design/ui-kit/palette.jsx:41` — Палитра — роли × 4 темы
- **S2** `design/ui-kit/type.jsx:32` — Типографика, геометрия, иконки, переносы
- **S3** `design/ui-kit/themes.jsx:11` — Один экран в четырёх темах — главная, подключено
- **F1** `design/ui-kit/buttons.jsx:58` — Кнопки — 7 типов × 6 состояний, «скопировано», compact, размеры десктопа; icon-btn ghost и tonal
- **F2** `design/ui-kit/fields.jsx:84` — Поля ввода — 5 типов × 7 состояний, search десктопа и compact; config переносится по токенам и растёт с содержимым, редактор конфига нумерует строки и подсвечивает INI, YAML и JSON, в одну строку — только короткое значение, которое влезает целиком
- **F3** `design/ui-kit/toggles.jsx:23` — Тоглер, чекбокс и радио
- **F16** `design/ui-kit/toggler-motion.jsx:4` — Тоглер — анимация; written by `tool/design/cards/f16.py`
- **F4** `design/ui-kit/connect-button.jsx:25` — connect-btn — маскот из кода расширения
- **F5** `design/ui-kit/cards.jsx:33` — Карточки, строки списка, навигация, сообщения
- **F17** `design/ui-kit/bottom-nav-motion.jsx:4` — Нижнее меню — анимация; written by `tool/design/cards/f17.py`
- **F6** `design/ui-kit/sheet.jsx:4` — Sheet — анатомия, виды, ограничения; written by `tool/design/cards/f6.py`
- **F7** `design/ui-kit/long-names.jsx:14` — Длинные имена — устройство и сервер
- **F8** `design/ui-kit/notification-components.jsx:3` — Уведомления — компоненты
- **F9** `design/ui-kit/notification-placement.jsx:3` — Уведомления — положение и стек
- **F10** `design/ui-kit/notification-behaviour.jsx:3` — Уведомления — интеракции и поведение
- **F11** `design/ui-kit/notification-motion.jsx:3` — Уведомления — анимации
- **F12** `design/ui-kit/drawer.jsx:4` — Drawer — правая панель на десктопе приложения: анатомия, виды, ограничения; written by `tool/design/cards/f12.py`
- **F13** `design/ui-kit/dialog.jsx:4` — Dialog — анатомия, виды, ограничения; written by `tool/design/cards/f13.py`
- **F14** `design/ui-kit/container-motion.jsx:4` — Контейнеры — анимации; written by `tool/design/cards/f14.py`
- **F15** `design/ui-kit/code-field.jsx:4` — Поле кода — авторизация и 2FA; written by `tool/design/cards/f15.py`
- **F18** `design/ui-kit/menu.jsx:4` — Меню ⋮ — анатомия, виды, ограничения; written by `tool/design/cards/f18.py`
- **F19** `design/ui-kit/settings-group.jsx:4` — Группа настроек — блок секции, строки, высокая строка, строка-значение, строка-сводка, состояния; written by `tool/design/cards/f19.py`
- **F20** `design/ui-kit/camera.jsx:4` — Камера — шторка «Scan QR code»: изображение, рамка наведения, строка сообщения, нет доступа; written by `tool/design/cards/f20.py`

## Cards

- **K1** `design/cross-platform/cards/K1-window-header.jsx:207` — Окно и шапка — win-header simple / advanced / под диалогом, шапка мобильного; rules `design/cross-platform/cards/K1-window-header.rules.md`; unmarked
- **K2** `design/cross-platform/cards/K2-rail.jsx:122` — Rail — 56 в advanced и simple, quick-theme-toggler; rules `design/cross-platform/cards/K2-rail.rules.md`; unmarked
- **K3** `design/cross-platform/cards/K3-empty-state.jsx:23` — Пустое состояние — No servers; rules `design/cross-platform/cards/K3-empty-state.rules.md`; unmarked
- **K4** `design/cross-platform/cards/K4-status-bar.jsx:215` — bottom-status-bar — статус подписки и футер advanced; rules `design/cross-platform/cards/K4-status-bar.rules.md`; unmarked
- **K5** `design/cross-platform/cards/K5-advanced-table.jsx:161` — Advanced — шапка таблицы серверов и детали подключения; rules `design/cross-platform/cards/K5-advanced-table.rules.md`; approved 2026-11-30 B-0595
- **K6** `design/cross-platform/cards/K6-supported-formats.jsx:83` — Supported formats — список форматов; rules `design/cross-platform/cards/K6-supported-formats.rules.md`; unmarked
- **K7** `design/cross-platform/cards/K7-add-stepper.jsx:188` — add-config-stepper — 7 шагов добавления; rules `design/cross-platform/cards/K7-add-stepper.rules.md`; unmarked
- **K8** `design/cross-platform/cards/K8-ping-protocol.jsx:197` — Пинг и протокол — пороги пинга, цвета протоколов, метка незашифрованного сервера; rules `design/cross-platform/cards/K8-ping-protocol.rules.md`; approved 2026-12-07 B-0675
- **K9** `design/cross-platform/cards/K9-mascot-status.jsx:204` — Статус под маскотом — desktop simple и mobile, четыре состояния и переподключение при потерянной связи; rules `design/cross-platform/cards/K9-mascot-status.rules.md`; approved 2026-12-03 B-0610
- **K10** `design/cross-platform/cards/K10-provider-choice.jsx:140` — Выбор провайдера — choose-provider: Auto, провайдеры, мета-строка; rules `design/cross-platform/cards/K10-provider-choice.rules.md`; unmarked
- **K11** `design/cross-platform/cards/K11-server-choice.jsx:209` — Выбор сервера — choose-server: сводка подписки, серверы; rules `design/cross-platform/cards/K11-server-choice.rules.md`; unmarked
- **K12** `design/cross-platform/cards/K12-servers-table.jsx:214` — Таблица серверов advanced — строки, группы, чип Automatic; rules `design/cross-platform/cards/K12-servers-table.rules.md`; unmarked
- **K13** `design/cross-platform/cards/K13-settings-page.jsx:74` — Страница настроек — вкладки, строки настроек desktop, группа настроек телефона (F19); rules `design/cross-platform/cards/K13-settings-page.rules.md`; unmarked
- **K14** `design/cross-platform/cards/K14-interface.jsx:302` — Интерфейс — режим, движок и стратегии балансировщика, язык, тема, масштаб, Mimic to app; rules `design/cross-platform/cards/K14-interface.rules.md`; approved 2026-12-02 B-0628
- **K15** `design/cross-platform/cards/K15-connection.jsx:97` — Подключение — HWID, IPv6, UDP, TLS fingerprint и Ping address (строка и дровер или шторка) на desktop и телефоне, Download updates (напрямую, свой прокси, сервер) в шторке и дровере; на телефоне Kill switch, движок и его стратегии балансировщика, фоновые загрузки только по Wi-Fi; rules `design/cross-platform/cards/K15-connection.rules.md`; unmarked
- **K16** `design/cross-platform/cards/K16-routing.jsx:5` — Маршрутизация — Standard: тулбар, секции списка, Block и Provider rules, DNS server, мастер Add rule, тост; Advanced: Catch All и FakeIp над группами, группы одним списком с тем, где применяются, шапка группы с ⋮, Applies to, New group, Delete, просмотр What applies, Rules, Add rule, дровер Add rule и Edit rule, текст; исход — сервер, группа, цепочка, выбор Route to; rules `design/cross-platform/cards/K16-routing.rules.md`; unmarked
- **K17** `design/cross-platform/cards/K17-geo-files.jsx:112` — Geo files — geodat: не скачан, загружен, скачивается, не скачался, встроенный адрес; строка Geo files со значением и тело её панели; rules `design/cross-platform/cards/K17-geo-files.rules.md`; unmarked
- **K18** `design/cross-platform/cards/K18-split-tunneling.jsx:162` — Раздельное туннелирование — тип правила, строка приложения, на Windows запущенные процессы, набранное имя и файл, дровер и шторка; rules `design/cross-platform/cards/K18-split-tunneling.rules.md`; unmarked
- **K19** `design/cross-platform/cards/K19-dns.jsx:217` — DNS — строка группы маршрутизации со значением и её панель: серверы, Domain Strategy, свои записи группы по умолчанию; Standard: секция DNS server в Routing; rules `design/cross-platform/cards/K19-dns.rules.md`; unmarked
- **K20** `design/cross-platform/cards/K20-about.jsx:283` — О приложении — версии, копирование и вход в диагностику Support, открытые лицензии; rules `design/cross-platform/cards/K20-about.rules.md`; unmarked
- **K21** `design/cross-platform/cards/K21-phone-routing.jsx:243` — Экран Routing на телефоне — шапка экрана, строка-переход, Advanced, правило, исход — сервер; rules `design/cross-platform/cards/K21-phone-routing.rules.md`; unmarked
- **K22** `design/cross-platform/cards/K22-connection-info.jsx:235` — Сведения о подключении — полоса advanced и карточка телефона: сервер, время, адреса, протокол, трафик, статус; rules `design/cross-platform/cards/K22-connection-info.rules.md`; unmarked
- **K23** `design/cross-platform/cards/K23-logs.jsx:112` — Логи — уровень, тулбар, таблица, строка; на телефоне строка в две линии; rules `design/cross-platform/cards/K23-logs.rules.md`; unmarked
- **K24** `design/cross-platform/cards/K24-inspector.jsx:249` — Routing Inspector — тулбар с вкладками исхода All | direct | proxy | reject, таблица маршрутов, строка, исход в цвете выхода; на телефоне строка в две линии; rules `design/cross-platform/cards/K24-inspector.rules.md`; rules `design/cross-platform/cards/K24-inspector-recording.rules.md`; unmarked
- **K25** `design/cross-platform/cards/K25-record-details.jsx:114` — Детали записи — колонка справа в advanced и шторка телефона: поля, сообщение, пометка движка, копирование; rules `design/cross-platform/cards/K25-record-details.rules.md`; unmarked
- **K26** `design/cross-platform/cards/K26-diagnostics-provider.jsx:88` — Диагностика, шаг 1 — провайдер строками K10 choice, адреса проверки, Run; rules `design/cross-platform/cards/K26-diagnostics-provider.rules.md`; unmarked
- **K27** `design/cross-platform/cards/K27-diagnostics-run.jsx:132` — Диагностика, шаг 2 — прогресс, шапка и строка сервера: ждёт, проверяется, готов, отказ; rules `design/cross-platform/cards/K27-diagnostics-run.rules.md`; unmarked
- **K28** `design/cross-platform/cards/K28-diagnostics-result.jsx:58` — Диагностика, шаг 3 — сводка, Save и Share, ссылка поддержки провайдера; rules `design/cross-platform/cards/K28-diagnostics-result.rules.md`; unmarked
- **K29** `design/cross-platform/cards/K29-share-server.jsx:95` — Поделиться своим сервером — QR-код, ссылка с копированием, системное «Поделиться»; rules `design/cross-platform/cards/K29-share-server.rules.md`; unmarked
- **K30** `design/cross-platform/cards/K30-notifications.jsx:66` — Центр уведомлений — объявление провайдера в карточке F8, бюджет 300 символов, пустой центр, переключатели провайдеров в Настройках; rules `design/cross-platform/cards/K30-notifications.rules.md`; unmarked
- **K31** `design/cross-platform/cards/K31-record-share.jsx:145` — Поделиться логами и маршрутами — превью того, что уйдёт, Hide app names, Copy и Share; дровер и шторка; rules `design/cross-platform/cards/K31-record-share.rules.md`; unmarked
- **K32** `design/cross-platform/cards/K32-tv-shell.jsx:165` — Android TV: оболочка и язык фокуса — холст и сетка, навигация F5 сверху, кольцо вплотную и по визору, растёт только плитка, Back; запись выбора фокуса; rules `design/cross-platform/cards/K32-tv-shell.rules.md`; approved 2026-12-03 B-0610
- **K33** `design/cross-platform/cards/K33-tv-home.jsx:102` — Android TV: Home — hero с маскотом, плитки провайдеров, серверы открытой плитки, ★ и пинг в строке, столбец стран; rules `design/cross-platform/cards/K33-tv-home.rules.md`; rules `design/cross-platform/cards/K33-tv-home-provider.rules.md`; unmarked
- **K34** `design/cross-platform/cards/K34-tv-link.jsx:243` — Android TV: связь с другим устройством — код, приём конфига, отправка отчёта и логов, безопасность; способы добавить; оверлей набора текста; rules `design/cross-platform/cards/K34-tv-link.rules.md`; rules `design/cross-platform/cards/K34-tv-link-typing.rules.md`; unmarked
- **K35** `design/cross-platform/cards/K35-tv-settings.jsx:408` — Android TV: Settings, диагностика и Info для пульта — разделы, раздел простым списком и выбор на месте, что остаётся, Logs и Inspector с отправкой; rules `design/cross-platform/cards/K35-tv-settings.rules.md`; approved 2026-12-01 B-0593
- **K36** `design/cross-platform/cards/K36-tablet.jsx:47` — Планшет: когда раскладка, сетка Home TV для пальца, строка с ★ и пингом, навигация, Settings и Info списком и деталью, drawer вместо шторки, портрет; rules `design/cross-platform/cards/K36-tablet.rules.md`; approved 2026-12-01 B-0477
- **K37** `design/cross-platform/cards/K37-hotspot.jsx:10` — Точка доступа Wi-Fi (Windows) — переключатель в Connection, пункт rail, экран: состояние и Share Wi-Fi, сеть строкой-сводкой и её панель, блокировка без VPN, код для входа, устройства и блокировка; rules `design/cross-platform/cards/K37-hotspot.rules.md`; unmarked
- **K38** `design/cross-platform/cards/K38-device-link.jsx:322` — Связь с ТВ на телефоне и компьютере — Send to TV и Receive from TV: адрес и код, ссылка в сканер, что отправить, отправлено, приём, сбои; rules `design/cross-platform/cards/K38-device-link.rules.md`; unmarked
- **K39** `design/cross-platform/cards/K39-auto-choice.jsx:3` — Auto без подписи стратегии; rules `design/cross-platform/cards/K39-auto-choice.rules.md`; approved 2026-11-27 B-0587
- **K40** `design/cross-platform/cards/K40-reduce-motion.jsx:350` — Меньше анимации — неподвижный логотип и неподвижный маскот в каждом состоянии на каждой оболочке; Power Comet — свой вид Connect: состояния, размеры, фокус на TV, комета вне режима (предложение B-0620); rules `design/cross-platform/cards/K40-reduce-motion.rules.md`; approved 2026-12-03 B-0610
- **K42** `design/cross-platform/cards/K42-play-home.jsx:349` — Главная с Play — круглая кнопка Play у нижней панели, состояние и выбранный сервер вверху, страны полосой, поиск серверов, строка в Settings; rules `design/cross-platform/cards/K42-play-home.rules.md`; approved 2026-12-01 B-0605
- **K43** `design/cross-platform/cards/K43-home-style.jsx:268` — Стиль главной и кнопка подключения — Home style (Button, List, Table) и Connect button (Glitch Dog, Power Comet) миниатюрами, переключатель Advanced settings отдельно; rules `design/cross-platform/cards/K43-home-style.rules.md`; approved 2026-12-02 B-0628
- **K44** `design/cross-platform/cards/K44-first-run.jsx:250` — Первый запуск — не больше трёх шагов, каждый пропускается: Add servers, Home style миниатюрами K43, Settings mode; телефон, планшет, desktop, TV; rules `design/cross-platform/cards/K44-first-run.rules.md`; approved 2026-12-03 B-0611
- **K45** `design/cross-platform/cards/K45-permissions.jsx:328` — Экраны разрешений — раскрытие VPN перед системным согласием, объяснение уведомлений перед запросом Android, после отказа и строка в Settings; rules `design/cross-platform/cards/K45-permissions.rules.md`; approved 2026-12-03 B-0611
- **K46** `design/cross-platform/cards/K46-notification-history.jsx:549` — Центр уведомлений с историей — объявления провайдеров и уведомления приложения (версия, срок подписки), Clear all, настройки уведомлений, каналы и уведомление Android, центр на TV; rules `design/cross-platform/cards/K46-notification-history.rules.md`; approved 2026-12-04 B-0651
- **K47** `design/cross-platform/cards/K47-app-update.jsx:491` — Обновления приложения — окно «новая версия» по источнику установки и его вариант для исправления безопасности, строка About с Check now, один переключатель в Notifications, самообновление сборки GitHub на Android (B-0149); rules `design/cross-platform/cards/K47-app-update.rules.md`; approved 2026-12-04 B-0149
- **K48** `design/cross-platform/cards/K48-notice-links.jsx:92` — Простая разметка и ссылки в тексте уведомления — курсив, полужирный, ссылки https и http, полный адрес до открытия, предупреждение с хостом и адресом, QR на TV, простой текст в шторке; rules `design/cross-platform/cards/K48-notice-links.rules.md`; approved 2026-12-04 B-0651
- **K49** `design/cross-platform/cards/K49-tray.jsx:243` — Окно и трей (Windows) — переключатели «Minimize to tray on close» и «Launch at sign-in», значок трея в четырёх состояниях, подсказка, меню по правому клику, уведомление первого закрытия; rules `design/cross-platform/cards/K49-tray.rules.md`; approved 2026-12-05 B-0147
- **K50** `design/cross-platform/cards/K50-own-traffic.jsx:140` — Собственный трафик приложения — одна настройка пути для обновлений, проверки выпуска и имён серверов: строка в обеих глубинах, выбор с одним раскрытым исключением, тост «не отвечает» и найденная строка (B-0460); rules `design/cross-platform/cards/K50-own-traffic.rules.md`; approved 2026-12-05 B-0460
- **K51** `design/cross-platform/cards/K51-autostart.jsx:176` — Автозапуск — переключатель «Start automatically» в Connection, выключен по умолчанию; под ним, пока включён, разрешения с состоянием из системы и путём к выдаче; две строки окна обновления (B-0672); rules `design/cross-platform/cards/K51-autostart.rules.md`; approved 2026-12-07 B-0672
- **K52** `design/cross-platform/cards/K52-repository-banner.jsx:122` — Баннер репозитория, social preview и экраны README — выдуманные ссылки конфигурации за знаком в глитче, под вуалью фона; баннер с петлёй в тёмной и светлой темах, кадр без движения, превью 1280 × 640 и экраны телефона, компьютера и телевизора в рамках устройств (B-0685); rules `design/cross-platform/cards/K52-repository-banner.rules.md`; proposal B-0685

## Frames

- **AS0** `design/cross-platform/screens/A-desktop-add.jsx:23` — A Добавление конфига · Desktop · simple · Нет серверов; built test/golden/goldens/add_stepper_as0_dark.png
- **AS1** `design/cross-platform/screens/A-desktop-add.jsx:24` — A Добавление конфига · Desktop · simple · Шаг 1 · пустое поле; built test/golden/goldens/add_stepper_as1_dark.png
- **AS2** `design/cross-platform/screens/A-desktop-add.jsx:25` — A Добавление конфига · Desktop · simple · Шаг 2.1 · вставлен конфиг; built test/golden/goldens/add_stepper_as2_dark.png
- **AS3** `design/cross-platform/screens/A-desktop-add.jsx:26` — A Добавление конфига · Desktop · simple · Шаг 2.2 · вставлена подписка; built test/golden/goldens/add_stepper_as3_dark.png
- **AS4** `design/cross-platform/screens/A-desktop-add.jsx:27` — A Добавление конфига · Desktop · simple · Шаг 2.3 · предупреждение; built test/golden/goldens/add_stepper_as4_dark.png
- **AS5** `design/cross-platform/screens/A-desktop-add.jsx:28` — A Добавление конфига · Desktop · simple · Шаг 3 · загрузка; built test/golden/goldens/add_stepper_as5_dark.png
- **AS13** `design/cross-platform/screens/A-desktop-add.jsx:31` — A Добавление конфига · Desktop · simple · Шаг 3.1 · загрузка не удалась; built test/golden/goldens/add_stepper_as13_dark.png
- **AS16** `design/cross-platform/screens/A-desktop-add.jsx:32` — A Добавление конфига · Desktop · simple · Шаг 3.1 → закрыть · диалог; built test/golden/goldens/add_stepper_as16_dark.png
- **AS6** `design/cross-platform/screens/A-desktop-add.jsx:29` — A Добавление конфига · Desktop · simple · Шаг 4 · подписка добавлена; built test/golden/goldens/add_stepper_as6_dark.png
- **AS7** `design/cross-platform/screens/A-desktop-add.jsx:30` — A Добавление конфига · Desktop · simple · Шаг 2.2 → закрыть · диалог; built test/golden/goldens/add_stepper_as7_dark.png
- **AP0** `design/cross-platform/screens/A-desktop-add.jsx:34` — A Добавление конфига · Desktop · advanced · Нет серверов; unmarked
- **AP1** `design/cross-platform/screens/A-desktop-add.jsx:35` — A Добавление конфига · Desktop · advanced · Шаг 1 · пустое поле; unmarked
- **AP2** `design/cross-platform/screens/A-desktop-add.jsx:36` — A Добавление конфига · Desktop · advanced · Шаг 2.1 · вставлен конфиг; built test/golden/goldens/add_stepper_ap2_dark.png
- **AP3** `design/cross-platform/screens/A-desktop-add.jsx:37` — A Добавление конфига · Desktop · advanced · Шаг 2.2 · вставлена подписка; unmarked
- **AP5** `design/cross-platform/screens/A-desktop-add.jsx:38` — A Добавление конфига · Desktop · advanced · Шаг 3 · загрузка; unmarked
- **AP11** `design/cross-platform/screens/A-desktop-add.jsx:40` — A Добавление конфига · Desktop · advanced · Шаг 3.1 · загрузка не удалась; built test/golden/goldens/add_stepper_ap11_dark.png
- **AP6** `design/cross-platform/screens/A-desktop-add.jsx:39` — A Добавление конфига · Desktop · advanced · Шаг 4 · подписка добавлена; unmarked
- **AM0** `design/cross-platform/screens/A-phone-add.jsx:20` — A Добавление конфига · Mobile · Нет серверов; built test/golden/goldens/add_stepper_am0_dark.png
- **AM1** `design/cross-platform/screens/A-phone-add.jsx:21` — A Добавление конфига · Mobile · Шаг 1 · пустое поле; built test/golden/goldens/add_stepper_am1_dark.png
- **AM2** `design/cross-platform/screens/A-phone-add.jsx:22` — A Добавление конфига · Mobile · Шаг 2.1 · вставлен конфиг; built test/golden/goldens/add_stepper_am2_dark.png
- **AM3** `design/cross-platform/screens/A-phone-add.jsx:23` — A Добавление конфига · Mobile · Шаг 2.2 · вставлена подписка; built test/golden/goldens/add_stepper_am3_dark.png
- **AM4** `design/cross-platform/screens/A-phone-add.jsx:24` — A Добавление конфига · Mobile · Шаг 2.3 · предупреждение; built test/golden/goldens/add_stepper_am4_dark.png
- **AM5** `design/cross-platform/screens/A-phone-add.jsx:25` — A Добавление конфига · Mobile · Шаг 3 · загрузка; built test/golden/goldens/add_stepper_am5_dark.png
- **AM15** `design/cross-platform/screens/A-phone-add.jsx:28` — A Добавление конфига · Mobile · Шаг 3.1 · загрузка не удалась; built test/golden/goldens/add_stepper_am15_dark.png
- **AM18** `design/cross-platform/screens/A-phone-add.jsx:29` — A Добавление конфига · Mobile · Шаг 3.1 → закрыть · диалог; built test/golden/goldens/add_stepper_am18_dark.png
- **AM6** `design/cross-platform/screens/A-phone-add.jsx:26` — A Добавление конфига · Mobile · Шаг 4 · подписка добавлена; built test/golden/goldens/add_stepper_am6_dark.png
- **AM7** `design/cross-platform/screens/A-phone-add.jsx:27` — A Добавление конфига · Mobile · Шаг 2.2 → закрыть · диалог; built test/golden/goldens/add_stepper_am7_dark.png
- **AS8** `design/cross-platform/screens/A-desktop-links-details.jsx:53` — A Добавление конфига · Desktop · simple — ссылки и детали · Ссылка извне · подписка; built test/golden/goldens/add_stepper_as8_dark.png
- **AS14** `design/cross-platform/screens/A-desktop-links-details.jsx:58` — A Добавление конфига · Desktop · simple — ссылки и детали · Ссылка извне · один сервер; built test/golden/goldens/add_stepper_as14_dark.png
- **AS17** `design/cross-platform/screens/A-desktop-links-details.jsx:59` — A Добавление конфига · Desktop · simple — ссылки и детали · Ссылка извне · подписка по http; built test/golden/goldens/add_stepper_as17_dark.png
- **AS15** `design/cross-platform/screens/A-desktop-links-details.jsx:63` — A Добавление конфига · Desktop · simple — ссылки и детали · Ссылка извне · шаг 3, адрес скрыт; built test/golden/goldens/add_stepper_as15_dark.png
- **AS9** `design/cross-platform/screens/A-desktop-links-details.jsx:54` — A Добавление конфига · Desktop · simple — ссылки и детали · Ссылка на маршрутизацию · имя группы; built test/golden/goldens/routing_import_filled_simple_dark.png
- **AS10** `design/cross-platform/screens/A-desktop-links-details.jsx:55` — A Добавление конфига · Desktop · simple — ссылки и детали · Шаг 4 · детали подписки; unmarked
- **AS11** `design/cross-platform/screens/A-desktop-links-details.jsx:56` — A Добавление конфига · Desktop · simple — ссылки и детали · Меню провайдера · Details; built test/golden/goldens/server_favourites_providers_menu_simple_dark.png
- **AS12** `design/cross-platform/screens/A-desktop-links-details.jsx:57` — A Добавление конфига · Desktop · simple — ссылки и детали · Детали из меню · адрес раскрыт, скопирован; built test/golden/goldens/subscription_details_simple_dark.png
- **AS18** `design/cross-platform/screens/A-desktop-links-details.jsx:60` — A Добавление конфига · Desktop · simple — ссылки и детали · Перенос подписки · подтверждение; built test/golden/goldens/subscription_move_simple_dark.png
- **AS19** `design/cross-platform/screens/A-desktop-links-details.jsx:61` — A Добавление конфига · Desktop · simple — ссылки и детали · Перенос подписки · локальный адрес, отказ; built test/golden/goldens/subscription_move_refused_simple_dark.png
- **AS20** `design/cross-platform/screens/A-desktop-links-details.jsx:62` — A Добавление конфига · Desktop · simple — ссылки и детали · Перенос подписки · пришёл по http; built test/golden/goldens/subscription_move_insecure_simple_dark.png
- **AP7** `design/cross-platform/screens/A-desktop-links-details.jsx:65` — A Добавление конфига · Desktop · advanced — ссылки и детали · Ссылка извне · подписка; unmarked
- **AP12** `design/cross-platform/screens/A-desktop-links-details.jsx:66` — A Добавление конфига · Desktop · advanced — ссылки и детали · Ссылка извне · подписка по http; built test/golden/goldens/add_stepper_ap12_dark.png
- **AP8** `design/cross-platform/screens/A-desktop-links-details.jsx:70` — A Добавление конфига · Desktop · advanced — ссылки и детали · Ссылка на маршрутизацию · имя группы; built test/golden/goldens/routing_import_filled_advanced_dark.png
- **AP9** `design/cross-platform/screens/A-desktop-links-details.jsx:71` — A Добавление конфига · Desktop · advanced — ссылки и детали · Меню группы · Details; built test/golden/goldens/advanced_home_options_group_dark.png
- **AP10** `design/cross-platform/screens/A-desktop-links-details.jsx:72` — A Добавление конфига · Desktop · advanced — ссылки и детали · Детали из меню; built test/golden/goldens/subscription_details_advanced_dark.png
- **AP13** `design/cross-platform/screens/A-desktop-links-details.jsx:67` — A Добавление конфига · Desktop · advanced — ссылки и детали · Перенос подписки · подтверждение; built test/golden/goldens/subscription_move_advanced_dark.png
- **AP14** `design/cross-platform/screens/A-desktop-links-details.jsx:68` — A Добавление конфига · Desktop · advanced — ссылки и детали · Перенос подписки · локальный адрес, отказ; built test/golden/goldens/subscription_move_refused_advanced_dark.png
- **AP15** `design/cross-platform/screens/A-desktop-links-details.jsx:69` — A Добавление конфига · Desktop · advanced — ссылки и детали · Перенос подписки · пришёл по http; built test/golden/goldens/subscription_move_insecure_advanced_dark.png
- **AS21** `design/cross-platform/screens/A-desktop-send-to-tv.jsx:9` — A Добавление конфига · Desktop · simple — Send to TV · Send to TV · адрес и код; built test/golden/goldens/send_to_tv_form_simple_dark.png
- **AS22** `design/cross-platform/screens/A-desktop-send-to-tv.jsx:10` — A Добавление конфига · Desktop · simple — Send to TV · Send to TV · неверный код; built test/golden/goldens/send_to_tv_wrongCode_simple_dark.png
- **AS26** `design/cross-platform/screens/A-desktop-send-to-tv.jsx:14` — A Добавление конфига · Desktop · simple — Send to TV · Send to TV · код истёк; built test/golden/goldens/send_to_tv_expired_simple_dark.png
- **AS25** `design/cross-platform/screens/A-desktop-send-to-tv.jsx:13` — A Добавление конфига · Desktop · simple — Send to TV · Send to TV · ТВ не ответил; built test/golden/goldens/send_to_tv_unreached_simple_dark.png
- **AS23** `design/cross-platform/screens/A-desktop-send-to-tv.jsx:11` — A Добавление конфига · Desktop · simple — Send to TV · Send to TV · выбран конфиг, отправка; built test/golden/goldens/send_to_tv_sending_simple_dark.png
- **AS24** `design/cross-platform/screens/A-desktop-send-to-tv.jsx:12` — A Добавление конфига · Desktop · simple — Send to TV · Send to TV · отправлено; built test/golden/goldens/send_to_tv_sent_simple_dark.png
- **AP16** `design/cross-platform/screens/A-desktop-send-to-tv.jsx:16` — A Добавление конфига · Desktop · advanced — Send to TV · Send to TV · что отправить; built test/golden/goldens/send_to_tv_choose_advanced_dark.png
- **AM24** `design/cross-platform/screens/A-phone-send-to-tv.jsx:11` — A Добавление конфига · Mobile — Send to TV · Send to TV · адрес и код, ссылка «Scan QR code»; built test/golden/goldens/send_to_tv_am24_mobile_dark.png
- **AM34** `design/cross-platform/screens/A-phone-send-to-tv.jsx:13` — A Добавление конфига · Mobile — Send to TV · «Scan QR code» из формы · ← к полям, камера запрещена; built test/golden/goldens/qr_scanner_am34_mobile_dark.png
- **AM25** `design/cross-platform/screens/A-phone-send-to-tv.jsx:14` — A Добавление конфига · Mobile — Send to TV · Send to TV · что отправить; built test/golden/goldens/send_to_tv_choose_mobile_dark.png
- **AM31** `design/cross-platform/screens/A-phone-send-to-tv.jsx:15` — A Добавление конфига · Mobile — Send to TV · Send to TV · ТВ без имени; built test/golden/goldens/send_to_tv_am31_mobile_dark.png
- **AM26** `design/cross-platform/screens/A-phone-send-to-tv.jsx:16` — A Добавление конфига · Mobile — Send to TV · Send to TV · отправлено; built test/golden/goldens/send_to_tv_sent_mobile_dark.png
- **AM29** `design/cross-platform/screens/A-phone-send-to-tv.jsx:20` — A Добавление конфига · Mobile — Send to TV · Send to TV · набран неверный код; approved 2026-11-18 B-0473
- **AM8** `design/cross-platform/screens/A-phone-scanner.jsx:11` — A Добавление конфига · Mobile — QR · QR · камера читает; built test/golden/goldens/qr_scanner_am8_mobile_dark.png
- **AM32** `design/cross-platform/screens/A-phone-scanner.jsx:12` — A Добавление конфига · Mobile — QR · QR · не код Glitch; built test/golden/goldens/qr_scanner_am32_mobile_dark.png
- **AM33** `design/cross-platform/screens/A-phone-send-to-tv.jsx:17` — A Добавление конфига · Mobile — QR · QR · код ТВ, связь открывается; built test/golden/goldens/qr_scanner_am33_mobile_dark.png
- **AM27** `design/cross-platform/screens/A-phone-send-to-tv.jsx:18` — A Добавление конфига · Mobile — QR · QR · код ТВ истёк; built test/golden/goldens/qr_scanner_am27_mobile_dark.png
- **AM28** `design/cross-platform/screens/A-phone-send-to-tv.jsx:19` — A Добавление конфига · Mobile — QR · QR · ТВ не ответил; built test/golden/goldens/qr_scanner_am28_mobile_dark.png
- **AM9** `design/cross-platform/screens/A-phone-scanner.jsx:13` — A Добавление конфига · Mobile — QR · QR · нет доступа к камере; built test/golden/goldens/qr_scanner_am9_mobile_dark.png
- **AM19** `design/cross-platform/screens/A-phone-scanner.jsx:14` — A Добавление конфига · Mobile — QR · QR · камера недоступна; built test/golden/goldens/qr_scanner_am19_mobile_dark.png
- **AM10** `design/cross-platform/screens/A-phone-links-details.jsx:39` — A Добавление конфига · Mobile — ссылки и детали · Ссылка извне · подписка; built test/golden/goldens/add_stepper_am10_dark.png
- **AM16** `design/cross-platform/screens/A-phone-links-details.jsx:45` — A Добавление конфига · Mobile — ссылки и детали · Ссылка извне · один сервер; built test/golden/goldens/add_stepper_am16_dark.png
- **AM20** `design/cross-platform/screens/A-phone-links-details.jsx:44` — A Добавление конфига · Mobile — ссылки и детали · Ссылка извне · подписка по http; built test/golden/goldens/add_stepper_am20_dark.png
- **AM17** `design/cross-platform/screens/A-phone-links-details.jsx:49` — A Добавление конфига · Mobile — ссылки и детали · Ссылка извне · шаг 3, адрес скрыт; built test/golden/goldens/add_stepper_am17_dark.png
- **AM11** `design/cross-platform/screens/A-phone-links-details.jsx:40` — A Добавление конфига · Mobile — ссылки и детали · Ссылка на маршрутизацию · имя группы; built test/golden/goldens/routing_import_filled_mobile_dark.png
- **AM12** `design/cross-platform/screens/A-phone-links-details.jsx:41` — A Добавление конфига · Mobile — ссылки и детали · Шаг 4 · детали подписки; unmarked
- **AM13** `design/cross-platform/screens/A-phone-links-details.jsx:42` — A Добавление конфига · Mobile — ссылки и детали · Меню провайдера · Details; built test/golden/goldens/server_favourites_providers_menu_mobile_dark.png
- **AM14** `design/cross-platform/screens/A-phone-links-details.jsx:43` — A Добавление конфига · Mobile — ссылки и детали · Детали из меню · выбор TLS fingerprint; built test/golden/goldens/subscription_details_mobile_dark.png
- **AM21** `design/cross-platform/screens/A-phone-links-details.jsx:46` — A Добавление конфига · Mobile — ссылки и детали · Перенос подписки · подтверждение; built test/golden/goldens/subscription_move_mobile_dark.png
- **AM22** `design/cross-platform/screens/A-phone-links-details.jsx:47` — A Добавление конфига · Mobile — ссылки и детали · Перенос подписки · локальный адрес, отказ; built test/golden/goldens/subscription_move_refused_mobile_dark.png
- **AM23** `design/cross-platform/screens/A-phone-links-details.jsx:48` — A Добавление конфига · Mobile — ссылки и детали · Перенос подписки · пришёл по http; built test/golden/goldens/subscription_move_insecure_mobile_dark.png
- **SS1** `design/cross-platform/screens/S-desktop-servers.jsx:69` — S Выбор сервера · Desktop · simple · Главная, не подключено; built test/golden/goldens/home_select_server_simple_dark.png
- **SS2** `design/cross-platform/screens/S-desktop-servers.jsx:70` — S Выбор сервера · Desktop · simple · Главная, подключено; unmarked
- **SS19** `design/cross-platform/screens/S-desktop-servers.jsx:113` — S Выбор сервера · Desktop · simple · Power Comet и Меньше анимации, главная, не подключено; built test/golden/goldens/reduce_motion_home_simple_disconnected_dark.png
- **SS20** `design/cross-platform/screens/S-desktop-servers.jsx:114` — S Выбор сервера · Desktop · simple · Power Comet и Меньше анимации, главная, подключение; built test/golden/goldens/reduce_motion_home_simple_connecting_dark.png
- **SS21** `design/cross-platform/screens/S-desktop-servers.jsx:115` — S Выбор сервера · Desktop · simple · Power Comet и Меньше анимации, главная, подключено; built test/golden/goldens/reduce_motion_home_simple_connected_dark.png
- **SS22** `design/cross-platform/screens/S-desktop-servers.jsx:116` — S Выбор сервера · Desktop · simple · Power Comet и Меньше анимации, главная, ошибка; built test/golden/goldens/reduce_motion_home_simple_error_dark.png
- **SS23** `design/cross-platform/screens/S-desktop-servers.jsx:123` — S Выбор сервера · Desktop · simple · Меньше анимации, главная, не подключено — маскот неподвижен; built test/golden/goldens/still_mascot_home_simple_disconnected_dark.png
- **SS24** `design/cross-platform/screens/S-desktop-servers.jsx:124` — S Выбор сервера · Desktop · simple · Меньше анимации, главная, подключение — маскот неподвижен; built test/golden/goldens/still_mascot_home_simple_connecting_dark.png
- **SS25** `design/cross-platform/screens/S-desktop-servers.jsx:125` — S Выбор сервера · Desktop · simple · Меньше анимации, главная, подключено — маскот неподвижен; built test/golden/goldens/still_mascot_home_simple_connected_dark.png
- **SS26** `design/cross-platform/screens/S-desktop-servers.jsx:126` — S Выбор сервера · Desktop · simple · Меньше анимации, главная, ошибка — маскот неподвижен; built test/golden/goldens/still_mascot_home_simple_error_dark.png
- **SS27** `design/cross-platform/screens/S-desktop-servers.jsx:135` — S Выбор сервера · Desktop · simple · Переподключение, главная — маскот: вид подключения, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_simple_mascot_dark.png
- **SS28** `design/cross-platform/screens/S-desktop-servers.jsx:136` — S Выбор сервера · Desktop · simple · Переподключение, главная — маскот неподвижен (Меньше анимации): вид подключения, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_simple_still_mascot_dark.png
- **SS29** `design/cross-platform/screens/S-desktop-servers.jsx:137` — S Выбор сервера · Desktop · simple · Переподключение, главная — Power Comet: вид подключения, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_simple_power_comet_dark.png
- **SS30** `design/cross-platform/screens/S-desktop-servers.jsx:138` — S Выбор сервера · Desktop · simple · Переподключение, главная — Power Comet и Меньше анимации: вид подключения, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_simple_still_power_comet_dark.png
- **SS31** `design/cross-platform/screens/S-desktop-servers.jsx:145` — S Выбор сервера · Desktop · simple · Подключение, курсор на Connect — маскот: hover F4 поверх лоадера, рамка переливается; нажатие останавливает попытку; approved 2026-12-03 B-0610
- **SS32** `design/cross-platform/screens/S-desktop-servers.jsx:146` — S Выбор сервера · Desktop · simple · Подключение, курсор на Connect — Power Comet: дорожка светлеет под бегущей кометой; нажатие останавливает попытку; approved 2026-12-03 B-0610
- **SS3** `design/cross-platform/screens/S-desktop-servers.jsx:71` — S Выбор сервера · Desktop · simple · Выбор провайдера; built test/golden/goldens/server_selection_providers_simple_dark.png
- **SS4** `design/cross-platform/screens/S-desktop-servers.jsx:72` — S Выбор сервера · Desktop · simple · Выбор сервера; built test/golden/goldens/server_selection_servers_simple_dark.png
- **SS5** `design/cross-platform/screens/S-desktop-servers.jsx:73` — S Выбор сервера · Desktop · simple · Share своего сервера; built test/golden/goldens/share_server_simple_dark.png
- **SS6** `design/cross-platform/screens/S-desktop-servers.jsx:75` — S Выбор сервера · Desktop · simple · Auto, исключённые серверы; built test/golden/goldens/left_out_simple_dark.png
- **SS7** `design/cross-platform/screens/S-desktop-servers.jsx:76` — S Выбор сервера · Desktop · simple · Главная, режим Proxy; unmarked
- **SS8** `design/cross-platform/screens/S-desktop-servers.jsx:78` — S Выбор сервера · Desktop · simple · Главная, режим Proxy, адрес открыт; unmarked
- **SS9** `design/cross-platform/screens/S-desktop-servers.jsx:79` — S Выбор сервера · Desktop · simple · Избранное; built test/golden/goldens/server_favourites_list_simple_dark.png
- **SS10** `design/cross-platform/screens/S-desktop-servers.jsx:80` — S Выбор сервера · Desktop · simple · Опции сервера; unmarked
- **SS11** `design/cross-platform/screens/S-desktop-servers.jsx:81` — S Выбор сервера · Desktop · simple · Пинг одного сервера; unmarked
- **SS12** `design/cross-platform/screens/S-desktop-servers.jsx:82` — S Выбор сервера · Desktop · simple · Снята последняя звезда; built test/golden/goldens/server_favourites_unstarred_simple_dark.png
- **SS13** `design/cross-platform/screens/S-desktop-servers.jsx:83` — S Выбор сервера · Desktop · simple · Избранного нет; built test/golden/goldens/server_favourites_empty_simple_dark.png
- **SS14** `design/cross-platform/screens/S-desktop-servers.jsx:84` — S Выбор сервера · Desktop · simple · Auto избранного; built test/golden/goldens/server_favourites_providers_auto_simple_dark.png
- **SS15** `design/cross-platform/screens/S-desktop-servers.jsx:85` — S Выбор сервера · Desktop · simple · Сервер из избранного; built test/golden/goldens/server_favourites_providers_picked_simple_dark.png
- **SS16** `design/cross-platform/screens/S-desktop-servers.jsx:86` — S Выбор сервера · Desktop · simple · Опции своего сервера: Send to TV после Share; built test/golden/goldens/server_favourites_options_simple_dark.png
- **SS17** `design/cross-platform/screens/S-desktop-send-to-tv.jsx:10` — S Выбор сервера · Desktop · simple · Send to TV из опций подписки: подписка выбрана, адрес и код; built test/golden/goldens/send_to_tv_from_options_ss17_simple_dark.png
- **SS18** `design/cross-platform/screens/S-desktop-send-to-tv.jsx:11` — S Выбор сервера · Desktop · simple · Send to TV из опций: To <TV>, Send активна; built test/golden/goldens/send_to_tv_from_options_ss18_simple_dark.png
- **SP1** `design/cross-platform/screens/S-desktop-servers.jsx:88` — S Выбор сервера · Desktop · advanced · Главная, не подключено; built test/golden/goldens/advanced_home_favourites_dark.png
- **SP2** `design/cross-platform/screens/S-desktop-servers.jsx:89` — S Выбор сервера · Desktop · advanced · Главная, подключено; built test/golden/goldens/advanced_home_connected_dark.png
- **SP14** `design/cross-platform/screens/S-desktop-servers.jsx:117` — S Выбор сервера · Desktop · advanced · Power Comet и Меньше анимации, главная, не подключено; built test/golden/goldens/reduce_motion_home_advanced_disconnected_dark.png
- **SP15** `design/cross-platform/screens/S-desktop-servers.jsx:118` — S Выбор сервера · Desktop · advanced · Power Comet и Меньше анимации, главная, подключение; built test/golden/goldens/reduce_motion_home_advanced_connecting_dark.png
- **SP16** `design/cross-platform/screens/S-desktop-servers.jsx:119` — S Выбор сервера · Desktop · advanced · Power Comet и Меньше анимации, главная, подключено; built test/golden/goldens/reduce_motion_home_advanced_connected_dark.png
- **SP17** `design/cross-platform/screens/S-desktop-servers.jsx:120` — S Выбор сервера · Desktop · advanced · Power Comet и Меньше анимации, главная, ошибка; built test/golden/goldens/reduce_motion_home_advanced_error_dark.png
- **SP18** `design/cross-platform/screens/S-desktop-servers.jsx:127` — S Выбор сервера · Desktop · advanced · Меньше анимации, главная, не подключено — маскот неподвижен; built test/golden/goldens/still_mascot_home_advanced_disconnected_dark.png
- **SP19** `design/cross-platform/screens/S-desktop-servers.jsx:128` — S Выбор сервера · Desktop · advanced · Меньше анимации, главная, подключение — маскот неподвижен; built test/golden/goldens/still_mascot_home_advanced_connecting_dark.png
- **SP20** `design/cross-platform/screens/S-desktop-servers.jsx:129` — S Выбор сервера · Desktop · advanced · Меньше анимации, главная, подключено — маскот неподвижен; built test/golden/goldens/still_mascot_home_advanced_connected_dark.png
- **SP21** `design/cross-platform/screens/S-desktop-servers.jsx:130` — S Выбор сервера · Desktop · advanced · Меньше анимации, главная, ошибка — маскот неподвижен; built test/golden/goldens/still_mascot_home_advanced_error_dark.png
- **SP22** `design/cross-platform/screens/S-desktop-servers.jsx:139` — S Выбор сервера · Desktop · advanced · Переподключение, главная — маскот: вид подключения, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_advanced_mascot_dark.png
- **SP23** `design/cross-platform/screens/S-desktop-servers.jsx:140` — S Выбор сервера · Desktop · advanced · Переподключение, главная — маскот неподвижен (Меньше анимации): вид подключения, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_advanced_still_mascot_dark.png
- **SP24** `design/cross-platform/screens/S-desktop-servers.jsx:141` — S Выбор сервера · Desktop · advanced · Переподключение, главная — Power Comet: вид подключения, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_advanced_power_comet_dark.png
- **SP25** `design/cross-platform/screens/S-desktop-servers.jsx:142` — S Выбор сервера · Desktop · advanced · Переподключение, главная — Power Comet и Меньше анимации: вид подключения, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_advanced_still_power_comet_dark.png
- **SP3** `design/cross-platform/screens/S-desktop-servers.jsx:90` — S Выбор сервера · Desktop · advanced · Share своего сервера; built test/golden/goldens/share_server_advanced_dark.png
- **SP4** `design/cross-platform/screens/S-desktop-servers.jsx:92` — S Выбор сервера · Desktop · advanced · Auto, исключённые серверы; built test/golden/goldens/left_out_advanced_dark.png
- **SP5** `design/cross-platform/screens/S-desktop-servers.jsx:93` — S Выбор сервера · Desktop · advanced · Чип режима; unmarked
- **SP6** `design/cross-platform/screens/S-desktop-servers.jsx:94` — S Выбор сервера · Desktop · advanced · Чип режима, меню; unmarked
- **SP7** `design/cross-platform/screens/S-desktop-servers.jsx:95` — S Выбор сервера · Desktop · advanced · Опции сервера; built test/golden/goldens/advanced_home_options_dark.png
- **SP8** `design/cross-platform/screens/S-desktop-servers.jsx:96` — S Выбор сервера · Desktop · advanced · Пинг одного сервера; built test/golden/goldens/advanced_home_pinging_dark.png
- **SP9** `design/cross-platform/screens/S-desktop-servers.jsx:97` — S Выбор сервера · Desktop · advanced · Снята последняя звезда; unmarked
- **SP10** `design/cross-platform/screens/S-desktop-servers.jsx:98` — S Выбор сервера · Desktop · advanced · Избранного нет; built test/golden/goldens/advanced_home_empty_dark.png
- **SP11** `design/cross-platform/screens/S-desktop-servers.jsx:99` — S Выбор сервера · Desktop · advanced · Auto избранного; unmarked
- **SP12** `design/cross-platform/screens/S-desktop-servers.jsx:100` — S Выбор сервера · Desktop · advanced · Сервер из избранного; built test/golden/goldens/advanced_home_favourites_picked_dark.png
- **SP13** `design/cross-platform/screens/S-desktop-servers.jsx:102` — S Выбор сервера · Desktop · advanced · Опции своего сервера: Send to TV после Share; built test/golden/goldens/advanced_home_options_own_dark.png
- **SM9** `design/cross-platform/screens/S-phone-servers.jsx:77` — S Выбор сервера · Mobile · Главная, запуск; unmarked
- **SM1** `design/cross-platform/screens/S-phone-servers.jsx:69` — S Выбор сервера · Mobile · Главная, не подключено; built test/golden/goldens/home_select_server_mobile_dark.png
- **SM2** `design/cross-platform/screens/S-phone-servers.jsx:70` — S Выбор сервера · Mobile · Главная, подключено; built test/golden/goldens/home_select_server_mobile_connected_subscription_dark.png
- **SM27** `design/cross-platform/screens/S-phone-servers.jsx:98` — S Выбор сервера · Mobile · Power Comet и Меньше анимации, главная, не подключено; built test/golden/goldens/reduce_motion_home_mobile_disconnected_dark.png
- **SM28** `design/cross-platform/screens/S-phone-servers.jsx:99` — S Выбор сервера · Mobile · Power Comet и Меньше анимации, главная, подключение; built test/golden/goldens/reduce_motion_home_mobile_connecting_dark.png
- **SM29** `design/cross-platform/screens/S-phone-servers.jsx:100` — S Выбор сервера · Mobile · Power Comet и Меньше анимации, главная, подключено; built test/golden/goldens/reduce_motion_home_mobile_connected_dark.png
- **SM30** `design/cross-platform/screens/S-phone-servers.jsx:101` — S Выбор сервера · Mobile · Power Comet и Меньше анимации, главная, ошибка; built test/golden/goldens/reduce_motion_home_mobile_error_dark.png
- **SM31** `design/cross-platform/screens/S-phone-servers.jsx:103` — S Выбор сервера · Mobile · Меньше анимации, главная, не подключено — маскот неподвижен; built test/golden/goldens/still_mascot_home_mobile_disconnected_dark.png
- **SM32** `design/cross-platform/screens/S-phone-servers.jsx:104` — S Выбор сервера · Mobile · Меньше анимации, главная, подключение — маскот неподвижен; built test/golden/goldens/still_mascot_home_mobile_connecting_dark.png
- **SM33** `design/cross-platform/screens/S-phone-servers.jsx:105` — S Выбор сервера · Mobile · Меньше анимации, главная, подключено — маскот неподвижен; built test/golden/goldens/still_mascot_home_mobile_connected_dark.png
- **SM34** `design/cross-platform/screens/S-phone-servers.jsx:106` — S Выбор сервера · Mobile · Меньше анимации, главная, ошибка — маскот неподвижен; built test/golden/goldens/still_mascot_home_mobile_error_dark.png
- **SM35** `design/cross-platform/screens/S-phone-servers.jsx:110` — S Выбор сервера · Mobile · Переподключение, главная — маскот: вид подключения, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_mobile_mascot_dark.png
- **SM36** `design/cross-platform/screens/S-phone-servers.jsx:115` — S Выбор сервера · Mobile · Переподключение, главная — маскот неподвижен (Меньше анимации): вид подключения, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_mobile_still_mascot_dark.png
- **SM37** `design/cross-platform/screens/S-phone-servers.jsx:116` — S Выбор сервера · Mobile · Переподключение, главная — Power Comet: вид подключения, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_mobile_power_comet_dark.png
- **SM38** `design/cross-platform/screens/S-phone-servers.jsx:117` — S Выбор сервера · Mobile · Переподключение, главная — Power Comet и Меньше анимации: вид подключения, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_mobile_still_power_comet_dark.png
- **SM45** `design/cross-platform/screens/S-phone-servers.jsx:113` — S Выбор сервера · Mobile · Подключение, палец на Connect — маскот: hover F4 поверх лоадера, рамка переливается; нажатие останавливает попытку; approved 2026-12-03 B-0610
- **SM46** `design/cross-platform/screens/S-phone-servers.jsx:114` — S Выбор сервера · Mobile · Подключение, палец на Connect — Power Comet: дорожка светлеет под бегущей кометой; нажатие останавливает попытку; approved 2026-12-03 B-0610
- **SM39** `design/cross-platform/screens/S-phone-servers.jsx:120` — S Выбор сервера · Mobile · Power Comet в движении, главная — подключение, 300 ms: круг начат с 12 часов, хвост вырастает; built test/golden/goldens/power_comet_look_motion_sm39_dark.png
- **SM40** `design/cross-platform/screens/S-phone-servers.jsx:121` — S Выбор сервера · Mobile · Power Comet в движении, главная — подключение, круг идёт: голова на 250°, хвост 120°; built test/golden/goldens/power_comet_look_motion_sm40_dark.png
- **SM41** `design/cross-platform/screens/S-phone-servers.jsx:122` — S Выбор сервера · Mobile · Power Comet в движении, главная — Connected пришёл на 250°: комета добегает до 12 и ускоряется, K9 уже Connected; built test/golden/goldens/power_comet_look_motion_sm41_dark.png
- **SM42** `design/cross-platform/screens/S-phone-servers.jsx:123` — S Выбор сервера · Mobile · Power Comet в движении, главная — Connected, Импульс: голова на 12, зелёный контур и знак вошли за 100 ms, кольцо 2 px уходит наружу; built test/golden/goldens/power_comet_look_motion_sm42_dark.png
- **SM43** `design/cross-platform/screens/S-phone-servers.jsx:124` — S Выбор сервера · Mobile · Power Comet в движении, главная — Error посреди круга: комета гаснет на месте, разорванный контур входит; built test/golden/goldens/power_comet_look_motion_sm43_dark.png
- **SM44** `design/cross-platform/screens/S-phone-servers.jsx:125` — S Выбор сервера · Mobile · Power Comet в движении, главная — Disconnect посреди круга: комета гаснет на месте, знак синеет; built test/golden/goldens/power_comet_look_motion_sm44_dark.png
- **SM6** `design/cross-platform/screens/S-phone-servers.jsx:74` — S Выбор сервера · Mobile · Главная, свой сервер, не подключено; built test/golden/goldens/home_select_server_mobile_idle_own_dark.png
- **SM7** `design/cross-platform/screens/S-phone-servers.jsx:75` — S Выбор сервера · Mobile · Главная, свой сервер, подключено; built test/golden/goldens/home_select_server_mobile_connected_own_dark.png
- **SM3** `design/cross-platform/screens/S-phone-servers.jsx:71` — S Выбор сервера · Mobile · Выбор провайдера; built test/golden/goldens/server_selection_providers_mobile_dark.png
- **SM4** `design/cross-platform/screens/S-phone-servers.jsx:72` — S Выбор сервера · Mobile · Выбор сервера; built test/golden/goldens/server_selection_servers_mobile_dark.png
- **SM10** `design/cross-platform/screens/S-phone-servers.jsx:78` — S Выбор сервера · Mobile · Свои серверы, замер пинга; unmarked
- **SM11** `design/cross-platform/screens/S-phone-servers.jsx:79` — S Выбор сервера · Mobile · Свой сервер, переименование; unmarked
- **SM5** `design/cross-platform/screens/S-phone-servers.jsx:73` — S Выбор сервера · Mobile · Share своего сервера; built test/golden/goldens/share_server_mobile_dark.png
- **SM8** `design/cross-platform/screens/S-phone-servers.jsx:76` — S Выбор сервера · Mobile · Auto, исключённые серверы; built test/golden/goldens/left_out_mobile_dark.png
- **SM12** `design/cross-platform/screens/S-phone-servers.jsx:80` — S Выбор сервера · Mobile · Главная, режим Proxy; unmarked
- **SM13** `design/cross-platform/screens/S-phone-servers.jsx:82` — S Выбор сервера · Mobile · Главная, режим Proxy, адрес открыт; unmarked
- **SM14** `design/cross-platform/screens/S-phone-servers.jsx:83` — S Выбор сервера · Mobile · Избранное; built test/golden/goldens/server_favourites_list_mobile_dark.png
- **SM15** `design/cross-platform/screens/S-phone-servers.jsx:84` — S Выбор сервера · Mobile · Опции сервера; unmarked
- **SM16** `design/cross-platform/screens/S-phone-servers.jsx:85` — S Выбор сервера · Mobile · Пинг одного сервера; unmarked
- **SM17** `design/cross-platform/screens/S-phone-servers.jsx:86` — S Выбор сервера · Mobile · Снята последняя звезда; built test/golden/goldens/server_favourites_unstarred_mobile_dark.png
- **SM18** `design/cross-platform/screens/S-phone-servers.jsx:87` — S Выбор сервера · Mobile · Избранного нет; built test/golden/goldens/server_favourites_empty_mobile_dark.png
- **SM19** `design/cross-platform/screens/S-phone-servers.jsx:88` — S Выбор сервера · Mobile · Главная, Auto избранного; unmarked
- **SM20** `design/cross-platform/screens/S-phone-servers.jsx:89` — S Выбор сервера · Mobile · Избранное, выбран Auto; built test/golden/goldens/server_favourites_list_auto_mobile_dark.png
- **SM21** `design/cross-platform/screens/S-phone-servers.jsx:90` — S Выбор сервера · Mobile · Сервер из избранного, выбор провайдера; built test/golden/goldens/server_favourites_providers_picked_mobile_dark.png
- **SM22** `design/cross-platform/screens/S-phone-servers.jsx:94` — S Выбор сервера · Mobile · Сервер из избранного, избранное открыто; built test/golden/goldens/server_favourites_list_picked_mobile_dark.png
- **SM23** `design/cross-platform/screens/S-phone-servers.jsx:93` — S Выбор сервера · Mobile · Опции своего сервера: Rename, Share, Send to TV, Delete; built test/golden/goldens/server_favourites_options_mobile_dark.png
- **SM24** `design/cross-platform/screens/S-phone-send-to-tv.jsx:11` — S Выбор сервера · Mobile · Send to TV из опций своего сервера: сервер выбран, адрес и код; built test/golden/goldens/send_to_tv_from_options_sm24_mobile_dark.png
- **SM25** `design/cross-platform/screens/S-phone-send-to-tv.jsx:12` — S Выбор сервера · Mobile · Send to TV из опций: To <TV>, Send активна; built test/golden/goldens/send_to_tv_from_options_sm25_mobile_dark.png
- **SM26** `design/cross-platform/screens/S-phone-send-to-tv.jsx:13` — S Выбор сервера · Mobile · Send to TV из опций подписки: подписка выбрана, адрес и код; built test/golden/goldens/send_to_tv_from_options_sm26_mobile_dark.png
- **NS1** `design/cross-platform/screens/N-desktop-settings.jsx:83` — N Настройки · Desktop · simple · General; unmarked
- **NS16** `design/cross-platform/screens/N-desktop-settings.jsx:32` — N Настройки · Desktop · simple · Интерфейс, Reduce motion включён (Меньше анимации, K40); built test/golden/goldens/settings_reduce_motion_simple_dark.png
- **NS17** `design/cross-platform/screens/N-desktop-settings.jsx:46` — N Настройки · Desktop · simple · Интерфейс по K43 — Advanced settings выключен отдельным блоком, миниатюры Home style на месте (Button выбран, курсор над Table) и Connect button (Glitch Dog), Interface scale — выпадающий список; built test/golden/goldens/settings_simple_dark.png
- **NS18** `design/cross-platform/screens/N-desktop-settings.jsx:60` — N Настройки · Desktop · simple · Интерфейс по K43 — Home style: List — строки Connect button нет; built test/golden/goldens/settings_list_simple_dark.png
- **NS21** `design/cross-platform/screens/N-desktop-settings.jsx:53` — N Настройки · Desktop · simple · Интерфейс по K43 — нажатие на выпадающий список Interface scale — четыре масштаба, 1 отмечен; выбор закрывает список, масштаб меняется после; built test/golden/goldens/settings_scale_select_simple_dark.png
- **NS22** `design/cross-platform/screens/N-desktop-settings.jsx:76` — N Настройки · Desktop · simple · Окно и трей (K49, поток W) — «Minimize to tray on close» включён и «Launch at sign-in» выключен отдельным блоком после вида приложения; страница прокручена к последним блокам, курсор над вторым; built test/golden/goldens/settings_windows_tray_simple_dark.png
- **NS8** `design/cross-platform/screens/N-desktop-settings.jsx:6` — N Настройки · Desktop · simple · Language; built test/golden/goldens/settings_language_simple_dark.png
- **NS9** `design/cross-platform/screens/N-desktop-settings.jsx:16` — N Настройки · Desktop · simple · Mode; unmarked
- **NS2** `design/cross-platform/screens/N-desktop-settings.jsx:90` — N Настройки · Desktop · simple · Routing, Standard; unmarked
- **NS3** `design/cross-platform/screens/N-desktop-settings.jsx:97` — N Настройки · Desktop · simple · Add rule, тип; built test/golden/goldens/standard_routing_add_type_simple_dark.png
- **NS4** `design/cross-platform/screens/N-desktop-settings.jsx:104` — N Настройки · Desktop · simple · Add rule, страна; built test/golden/goldens/standard_routing_add_country_simple_dark.png
- **NS5** `design/cross-platform/screens/N-desktop-settings.jsx:111` — N Настройки · Desktop · simple · Add rule, сайт; built test/golden/goldens/standard_routing_add_site_simple_dark.png
- **NS6** `design/cross-platform/screens/N-desktop-settings.jsx:118` — N Настройки · Desktop · simple · Routing, Standard, DNS server; unmarked
- **NS7** `design/cross-platform/screens/N-desktop-settings.jsx:125` — N Настройки · Desktop · simple · About; built test/golden/goldens/about_simple_dark.png
- **NS10** `design/cross-platform/screens/N-desktop-settings.jsx:306` — N Настройки · Desktop · simple · Open-source licences; built test/golden/goldens/licences_list_simple_dark.png
- **NS11** `design/cross-platform/screens/N-desktop-settings.jsx:311` — N Настройки · Desktop · simple · Open-source licences, Mihomo; built test/golden/goldens/licences_text_simple_dark.png
- **NS12** `design/cross-platform/screens/N-desktop-settings.jsx:320` — N Настройки · Desktop · simple · Режим подключения, Proxy; unmarked
- **NS13** `design/cross-platform/screens/N-desktop-settings.jsx:327` — N Настройки · Desktop · simple · Панель Proxy; unmarked
- **NS14** `design/cross-platform/screens/N-desktop-settings.jsx:344` — N Настройки · Desktop · simple · Wi-Fi hotspot; built test/golden/goldens/hotspot_switch_on_simple_dark.png
- **NS15** `design/cross-platform/screens/N-desktop-settings.jsx:351` — N Настройки · Desktop · simple · Wi-Fi hotspot недоступна; built test/golden/goldens/hotspot_switch_unavailable_noAdapter_simple_dark.png
- **NP37** `design/cross-platform/screens/N-desktop-settings.jsx:67` — N Настройки · Desktop · advanced · Интерфейс по K43 — Advanced settings включён, под ним Engine и стратегии, миниатюры Home style на месте (Table) и Connect button (Power Comet), Interface scale — выпадающий список; built test/golden/goldens/settings_advanced_dark.png
- **NP1** `design/cross-platform/screens/N-desktop-settings.jsx:130` — N Настройки · Desktop · advanced · General; unmarked
- **NP18** `design/cross-platform/screens/N-desktop-settings.jsx:11` — N Настройки · Desktop · advanced · Language; built test/golden/goldens/settings_language_advanced_dark.png
- **NP24** `design/cross-platform/screens/N-desktop-settings.jsx:21` — N Настройки · Desktop · advanced · Mode; unmarked
- **NP30** `design/cross-platform/screens/N-desktop-settings.jsx:26` — N Настройки · Desktop · advanced · Стратегия балансировщика; built test/golden/goldens/settings_balancer_advanced_dark.png
- **NP2** `design/cross-platform/screens/N-desktop-settings.jsx:137` — N Настройки · Desktop · advanced · Connection; built test/golden/goldens/settings_connection_advanced_dark.png
- **NP19** `design/cross-platform/screens/N-desktop-settings.jsx:165` — N Настройки · Desktop · advanced · TLS fingerprint; unmarked
- **NP27** `design/cross-platform/screens/N-desktop-settings.jsx:172` — N Настройки · Desktop · advanced · Ping address; built test/golden/goldens/ping_address_panel_default_advanced_dark.png
- **NP28** `design/cross-platform/screens/N-desktop-settings.jsx:179` — N Настройки · Desktop · advanced · Ping address, свой адрес; built test/golden/goldens/ping_address_panel_own_advanced_dark.png
- **NP29** `design/cross-platform/screens/N-desktop-settings.jsx:186` — N Настройки · Desktop · advanced · Ping address, адрес не читается; built test/golden/goldens/ping_address_panel_invalid_advanced_dark.png
- **NP15** `design/cross-platform/screens/N-desktop-settings.jsx:144` — N Настройки · Desktop · advanced · Connection, Download updates, свой прокси, заменён K50 (B-0460); built test/golden/goldens/settings_updates_advanced_dark.png
- **NP16** `design/cross-platform/screens/N-desktop-settings.jsx:151` — N Настройки · Desktop · advanced · Connection, Download updates, сервер, заменён K50 (B-0460); built test/golden/goldens/settings_updates_server_advanced_dark.png
- **NP17** `design/cross-platform/screens/N-desktop-settings.jsx:158` — N Настройки · Desktop · advanced · Connection, Download updates, выбор сервера, заменён K50 (B-0460); built test/golden/goldens/settings_updates_picker_advanced_dark.png
- **NP35** `design/cross-platform/screens/N-desktop-settings.jsx:334` — N Настройки · Desktop · advanced · Режим подключения, System proxy, панель; unmarked
- **NP36** `design/cross-platform/screens/N-desktop-settings.jsx:358` — N Настройки · Desktop · advanced · Wi-Fi hotspot недоступна; unmarked
- **NP3** `design/cross-platform/screens/N-desktop-settings.jsx:193` — N Настройки · Desktop · advanced · Routing, группа провайдера; built test/golden/goldens/routing_advanced_provider_advanced_dark.png
- **NP6** `design/cross-platform/screens/N-desktop-settings.jsx:233` — N Настройки · Desktop · advanced · Routing, My rules, DNS; built test/golden/goldens/routing_advanced_dns_advanced_dark.png
- **NP8** `design/cross-platform/screens/N-desktop-settings.jsx:198` — N Настройки · Desktop · advanced · Routing, Geo files; built test/golden/goldens/routing_advanced_geo_advanced_dark.png
- **NP33** `design/cross-platform/screens/N-desktop-settings.jsx:203` — N Настройки · Desktop · advanced · Routing, Applies to; built test/golden/goldens/routing_advanced_appliesto_advanced_dark.png
- **NP34** `design/cross-platform/screens/N-desktop-settings.jsx:208` — N Настройки · Desktop · advanced · Routing, DNS группы провайдера; built test/golden/goldens/routing_advanced_dnsprovider_advanced_dark.png
- **NP4** `design/cross-platform/screens/N-desktop-settings.jsx:213` — N Настройки · Desktop · advanced · Routing, текст; unmarked
- **NP5** `design/cross-platform/screens/N-desktop-settings.jsx:218` — N Настройки · Desktop · advanced · Routing, раздельное туннелирование; built test/golden/goldens/process_picker_installed_advanced_dark.png
- **NP25** `design/cross-platform/screens/N-desktop-settings.jsx:223` — N Настройки · Desktop · advanced · Routing, раздельное туннелирование, набранное имя; built test/golden/goldens/process_picker_typed_advanced_dark.png
- **NP26** `design/cross-platform/screens/N-desktop-settings.jsx:228` — N Настройки · Desktop · advanced · Routing, раздельное туннелирование, запущенные; built test/golden/goldens/process_picker_running_advanced_dark.png
- **NP9** `design/cross-platform/screens/N-desktop-settings.jsx:238` — N Настройки · Desktop · advanced · Routing, ⋮ своей группы; unmarked
- **NP10** `design/cross-platform/screens/N-desktop-settings.jsx:243` — N Настройки · Desktop · advanced · Routing, удаление группы; built test/golden/goldens/routing_advanced_delete_advanced_dark.png
- **NP11** `design/cross-platform/screens/N-desktop-settings.jsx:248` — N Настройки · Desktop · advanced · Routing, New group; unmarked
- **NP12** `design/cross-platform/screens/N-desktop-settings.jsx:253` — N Настройки · Desktop · advanced · Routing, What applies; built test/golden/goldens/routing_advanced_whatapplies_advanced_dark.png
- **NP13** `design/cross-platform/screens/N-desktop-settings.jsx:258` — N Настройки · Desktop · advanced · Routing, профиль по http ждёт Apply; unmarked
- **NP14** `design/cross-platform/screens/N-desktop-settings.jsx:263` — N Настройки · Desktop · advanced · Routing, записи за бортом; unmarked
- **NP20** `design/cross-platform/screens/N-desktop-settings.jsx:268` — N Настройки · Desktop · advanced · Routing, исход — сервер; built test/golden/goldens/route_rules_advanced_dark.png
- **NP21** `design/cross-platform/screens/N-desktop-settings.jsx:273` — N Настройки · Desktop · advanced · Routing, Route to; built test/golden/goldens/route_to_advanced_dark.png
- **NP22** `design/cross-platform/screens/N-desktop-settings.jsx:278` — N Настройки · Desktop · advanced · Routing, Route to, серверы провайдера; built test/golden/goldens/route_to_server_advanced_dark.png
- **NP23** `design/cross-platform/screens/N-desktop-settings.jsx:283` — N Настройки · Desktop · advanced · Routing, Route to, цепочка; built test/golden/goldens/route_to_chain_advanced_dark.png
- **NP31** `design/cross-platform/screens/N-desktop-settings.jsx:288` — N Настройки · Desktop · advanced · Routing, Add rule; unmarked
- **NP32** `design/cross-platform/screens/N-desktop-settings.jsx:293` — N Настройки · Desktop · advanced · Routing, Edit rule; unmarked
- **NP7** `design/cross-platform/screens/N-desktop-settings.jsx:298` — N Настройки · Desktop · advanced · About; built test/golden/goldens/about_advanced_dark.png
- **NM1** `design/cross-platform/screens/N-phone-settings.jsx:9` — N Настройки · Mobile · Интерфейс; unmarked
- **NM51** `design/cross-platform/screens/N-phone-settings.jsx:11` — N Настройки · Mobile · Интерфейс, Reduce motion включён (Меньше анимации, K40); built test/golden/goldens/settings_reduce_motion_mobile_dark.png
- **NM52** `design/cross-platform/screens/N-phone-settings.jsx:17` — N Настройки · Mobile · Интерфейс по K43 — General с переключателем Advanced settings, строки со значением Home style: Button, Connect button: Glitch Dog, App theme, Interface scale и Mimic to app; built test/golden/goldens/settings_mobile_dark.png
- **NM53** `design/cross-platform/screens/N-phone-settings.jsx:18` — N Настройки · Mobile · Интерфейс по K43 — Home style: List — строки Connect button нет; built test/golden/goldens/settings_list_mobile_dark.png
- **NM54** `design/cross-platform/screens/N-phone-settings.jsx:19` — N Настройки · Mobile · Интерфейс по K43 — нажатие на Home style — шторка F6 без × с миниатюрами Button и List, Button выбран; built test/golden/goldens/settings_home_style_mobile_dark.png
- **NM55** `design/cross-platform/screens/N-phone-settings.jsx:20` — N Настройки · Mobile · Интерфейс по K43 — нажатие на Connect button — шторка F6 без × с миниатюрами видов, Glitch Dog выбран; built test/golden/goldens/settings_connect_button_mobile_dark.png
- **NM56** `design/cross-platform/screens/N-phone-settings.jsx:26` — N Настройки · Mobile · Интерфейс по K43 — нажатие на App theme — шторка F6 без × с четырьмя темами, отмечена тема кадра; built test/golden/goldens/settings_theme_mobile_dark.png
- **NM57** `design/cross-platform/screens/N-phone-settings.jsx:27` — N Настройки · Mobile · Интерфейс по K43 — нажатие на Interface scale — шторка F6 без × с четырьмя масштабами, 1 в силе; built test/golden/goldens/settings_scale_mobile_dark.png
- **NM58** `design/cross-platform/screens/N-phone-settings.jsx:28` — N Настройки · Mobile · Интерфейс по K43 — выбран 1.25 — шторка закрылась, приложение под системной строкой состояния в масштабе 1.25; approved 2026-12-02 B-0628
- **NM59** `design/cross-platform/screens/N-phone-settings.jsx:33` — N Настройки · Mobile · Интерфейс по K43 — нажатие на Mimic to app — шторка F6 без × со строкой и тремя плитками, Glitch в силе; built test/golden/goldens/settings_mimic_sheet_mobile_dark.png
- **NM60** `design/cross-platform/screens/N-phone-settings.jsx:34` — N Настройки · Mobile · Интерфейс по K43 — нажатие на Fast Weather — диалог смены облика над шторкой, кольцо остаётся на Glitch; built test/golden/goldens/settings_mimic_confirm_mobile_dark.png
- **NM27** `design/cross-platform/screens/N-phone-settings.jsx:6` — N Настройки · Mobile · Language; built test/golden/goldens/settings_language_mobile_dark.png
- **NM34** `design/cross-platform/screens/N-phone-settings.jsx:7` — N Настройки · Mobile · Mode; unmarked
- **NM35** `design/cross-platform/screens/N-phone-settings.jsx:8` — N Настройки · Mobile · Mimic to app, смена облика; unmarked
- **NM2** `design/cross-platform/screens/N-phone-settings.jsx:12` — N Настройки · Mobile · Подключение; unmarked
- **NM33** `design/cross-platform/screens/N-phone-settings.jsx:41` — N Настройки · Mobile · Подключение, Advanced; unmarked
- **NM36** `design/cross-platform/screens/N-phone-settings.jsx:67` — N Настройки · Mobile · Engine; built test/golden/goldens/settings_engine_mobile_dark.png
- **NM40** `design/cross-platform/screens/N-phone-settings.jsx:68` — N Настройки · Mobile · Стратегия балансировщика; built test/golden/goldens/settings_balancer_mobile_dark.png
- **NM28** `design/cross-platform/screens/N-phone-settings.jsx:72` — N Настройки · Mobile · TLS fingerprint; unmarked
- **NM37** `design/cross-platform/screens/N-phone-settings.jsx:69` — N Настройки · Mobile · Ping address; built test/golden/goldens/ping_address_panel_default_mobile_dark.png
- **NM38** `design/cross-platform/screens/N-phone-settings.jsx:70` — N Настройки · Mobile · Ping address, свой адрес; built test/golden/goldens/ping_address_panel_own_mobile_dark.png
- **NM39** `design/cross-platform/screens/N-phone-settings.jsx:71` — N Настройки · Mobile · Ping address, адрес не читается; built test/golden/goldens/ping_address_panel_invalid_mobile_dark.png
- **NM3** `design/cross-platform/screens/N-phone-settings.jsx:42` — N Настройки · Mobile · Routing, Standard; built test/golden/goldens/settings_routing_screen_mobile_dark.png
- **NM4** `design/cross-platform/screens/N-phone-settings.jsx:43` — N Настройки · Mobile · Add rule, тип; built test/golden/goldens/standard_routing_add_type_mobile_dark.png
- **NM5** `design/cross-platform/screens/N-phone-settings.jsx:44` — N Настройки · Mobile · Add rule, приложение; built test/golden/goldens/standard_routing_add_app_mobile_dark.png
- **NM6** `design/cross-platform/screens/N-phone-settings.jsx:45` — N Настройки · Mobile · Routing, Standard, DNS server; unmarked
- **NM7** `design/cross-platform/screens/N-phone-settings.jsx:46` — N Настройки · Mobile · Routing, Advanced, текст; unmarked
- **NM23** `design/cross-platform/screens/N-phone-settings.jsx:59` — N Настройки · Mobile · Routing, правила; unmarked
- **NM8** `design/cross-platform/screens/N-phone-settings.jsx:47` — N Настройки · Mobile · Routing, Advanced, выбор; built test/golden/goldens/routing_advanced_selection_mobile_dark.png
- **NM24** `design/cross-platform/screens/N-phone-settings.jsx:60` — N Настройки · Mobile · Routing, Add rule; unmarked
- **NM25** `design/cross-platform/screens/N-phone-settings.jsx:61` — N Настройки · Mobile · Routing, Add rule, заполнено; unmarked
- **NM26** `design/cross-platform/screens/N-phone-settings.jsx:62` — N Настройки · Mobile · Routing, Edit rule; unmarked
- **NM29** `design/cross-platform/screens/N-phone-settings.jsx:63` — N Настройки · Mobile · Routing, исход — сервер; built test/golden/goldens/route_rules_mobile_dark.png
- **NM30** `design/cross-platform/screens/N-phone-settings.jsx:64` — N Настройки · Mobile · Routing, Add rule, server; unmarked
- **NM31** `design/cross-platform/screens/N-phone-settings.jsx:65` — N Настройки · Mobile · Routing, Route to; built test/golden/goldens/route_to_mobile_dark.png
- **NM32** `design/cross-platform/screens/N-phone-settings.jsx:66` — N Настройки · Mobile · Routing, Route to, цепочка; built test/golden/goldens/route_to_chain_mobile_dark.png
- **NM9** `design/cross-platform/screens/N-phone-settings.jsx:48` — N Настройки · Mobile · Routing, группа провайдера; built test/golden/goldens/routing_advanced_provider_mobile_dark.png
- **NM10** `design/cross-platform/screens/N-phone-settings.jsx:49` — N Настройки · Mobile · Routing, My rules, DNS; built test/golden/goldens/routing_advanced_dns_mobile_dark.png
- **NM41** `design/cross-platform/screens/N-phone-settings.jsx:50` — N Настройки · Mobile · Routing, Applies to; built test/golden/goldens/routing_advanced_appliesto_mobile_dark.png
- **NM42** `design/cross-platform/screens/N-phone-settings.jsx:51` — N Настройки · Mobile · Routing, DNS группы провайдера; built test/golden/goldens/routing_advanced_dnsprovider_mobile_dark.png
- **NM43** `design/cross-platform/screens/N-phone-settings.jsx:52` — N Настройки · Mobile · Routing, Geo files; built test/golden/goldens/routing_advanced_geo_mobile_dark.png
- **NM11** `design/cross-platform/screens/N-phone-settings.jsx:53` — N Настройки · Mobile · Routing, ⋮ своей группы; unmarked
- **NM12** `design/cross-platform/screens/N-phone-settings.jsx:54` — N Настройки · Mobile · Routing, удаление группы; built test/golden/goldens/routing_advanced_delete_mobile_dark.png
- **NM13** `design/cross-platform/screens/N-phone-settings.jsx:55` — N Настройки · Mobile · Routing, New group; built test/golden/goldens/routing_advanced_newgroup_mobile_dark.png
- **NM14** `design/cross-platform/screens/N-phone-settings.jsx:58` — N Настройки · Mobile · Routing, What applies; unmarked
- **NM15** `design/cross-platform/screens/N-phone-settings.jsx:56` — N Настройки · Mobile · Routing, профиль по http ждёт Apply; unmarked
- **NM16** `design/cross-platform/screens/N-phone-settings.jsx:57` — N Настройки · Mobile · Routing, записи за бортом; unmarked
- **NM17** `design/cross-platform/screens/N-phone-settings.jsx:73` — N Настройки · Mobile · Download updates, заменён K50 (B-0460); built test/golden/goldens/settings_updates_sheet_directly_mobile_dark.png
- **NM18** `design/cross-platform/screens/N-phone-settings.jsx:74` — N Настройки · Mobile · Download updates, свой прокси, заменён K50 (B-0460); built test/golden/goldens/settings_updates_sheet_proxy_mobile_dark.png
- **NM19** `design/cross-platform/screens/N-phone-settings.jsx:75` — N Настройки · Mobile · Download updates, сервер, заменён K50 (B-0460); built test/golden/goldens/settings_updates_sheet_server_mobile_dark.png
- **NM20** `design/cross-platform/screens/N-phone-settings.jsx:76` — N Настройки · Mobile · Download updates, выбор сервера, заменён K50 (B-0460); built test/golden/goldens/settings_updates_picker_mobile_dark.png
- **NM21** `design/cross-platform/screens/N-phone-settings.jsx:77` — N Настройки · Mobile · Download updates, сброс на Auto, заменён K50 (B-0460); built test/golden/goldens/settings_updates_toast_provider_mobile_dark.png
- **NM22** `design/cross-platform/screens/N-phone-settings.jsx:78` — N Настройки · Mobile · Download updates, сброс на Direct, заменён K50 (B-0460); built test/golden/goldens/settings_updates_toast_own_mobile_dark.png
- **NM44** `design/cross-platform/screens/N-phone-settings.jsx:38` — N Настройки · Mobile · Open-source licences; built test/golden/goldens/licences_list_mobile_dark.png
- **NM45** `design/cross-platform/screens/N-phone-settings.jsx:39` — N Настройки · Mobile · Open-source licences, пакеты Flutter; built test/golden/goldens/licences_packages_mobile_dark.png
- **NM46** `design/cross-platform/screens/N-phone-settings.jsx:40` — N Настройки · Mobile · Open-source licences, Mihomo; built test/golden/goldens/licences_text_mobile_dark.png
- **NM47** `design/cross-platform/screens/N-phone-settings.jsx:83` — N Настройки · Mobile · Режим подключения, Proxy; unmarked
- **NM49** `design/cross-platform/screens/N-phone-settings.jsx:84` — N Настройки · Mobile · Панель Proxy; unmarked
- **NM48** `design/cross-platform/screens/N-phone-settings.jsx:85` — N Настройки · Mobile · Выключение Auth; unmarked
- **NM50** `design/cross-platform/screens/N-phone-settings.jsx:86` — N Настройки · Mobile · Android: блокировка без VPN; unmarked
- **TV42** `design/cross-platform/screens/N-tv-settings.jsx:7` — N Настройки · Android TV · Settings › Connection, Proxy — простой список: Connection mode со значением и ›, Proxy, TLS fingerprint (общая настройка, в любом режиме, без выбора по провайдеру; решение человека 2026-11-23). D-pad: на строке Proxy, OK открывает экран Proxy (TV43); ↑ — Connection mode, OK — выбор на месте (TV108); ↓ — TLS fingerprint, OK — выбор на месте (TV66); ← — раздел Connection в lead; approved 2026-12-01 B-0593
- **TV43** `design/cross-platform/screens/N-tv-settings.jsx:14` — N Настройки · Android TV · Proxy, экран под Settings — D-pad: на Wi-Fi в LISTEN ON, OK выбирает; ↑↓ по строкам колонки, ← в левую колонку на Auth; порт, логин и пароль — для чтения, у пароля «New password»; Back и «Settings» — строка Proxy; unmarked
- **TV40** `design/cross-platform/screens/N-tv-settings.jsx:23` — N Настройки · Android TV · Open-source licences, экран под Settings — D-pad: ↑↓ строки (OK открывает текст, TV41); ↑ с первой строки — «Settings» в полосе; Back — About, строка лицензий; unmarked
- **TV41** `design/cross-platform/screens/N-tv-settings.jsx:32` — N Настройки · Android TV · Лицензия Mihomo, экран под списком — D-pad: на тексте, ↑↓ прокручивают; ↑ у начала текста — «Licences» в полосе; Back — список на Mihomo; built test/golden/goldens/tv_settings_tv41_dark.png
- **TB19** `design/cross-platform/screens/N-tablet-settings.jsx:7` — N Настройки · Планшет · Settings › Connection, Proxy — строка Proxy открыла панель прокси в drawer touch справа; копирование логина подтвердила сама кнопка; ×, тап по скриму или системный back закрывают; unmarked
- **TB18** `design/cross-platform/screens/N-tablet-settings.jsx:25` — N Настройки · Планшет · Settings › About, Open-source licences — список в drawer справа, строки 56; тап по строке открывает текст в том же drawer с ←; unmarked
- **US1** `design/cross-platform/screens/U-desktop-notifications.jsx:7` — U Уведомления · Desktop · simple · Объявление провайдера; built test/golden/goldens/notification_centre_announcements_simple_dark.png
- **US2** `design/cross-platform/screens/U-desktop-notifications.jsx:8` — U Уведомления · Desktop · simple · Самое длинное объявление; built test/golden/goldens/notification_centre_at_limit_simple_dark.png
- **US3** `design/cross-platform/screens/U-desktop-notifications.jsx:41` — U Уведомления · Desktop · simple · Тост на русском, самый длинный: ошибка без действия над главной; approved 2026-12-01 B-0608
- **US4** `design/cross-platform/screens/U-desktop-notifications.jsx:42` — U Уведомления · Desktop · simple · Тост на немецком, самый длинный: ошибка без действия над главной; approved 2026-12-01 B-0608
- **US8** `design/cross-platform/screens/U-desktop-history.jsx:18` — U Уведомления · Desktop · simple · История в дровере над главной — голова и заголовки дат; built test/golden/goldens/notification_centre_history_simple_dark.png
- **US12** `design/cross-platform/screens/U-desktop-history.jsx:29` — U Уведомления · Desktop · simple · Длинная история — This week закреплён под головой, ниже подходит November; built test/golden/goldens/notification_centre_scrolled_simple_dark.png
- **US13** `design/cross-platform/screens/U-desktop-history.jsx:30` — U Уведомления · Desktop · simple · Фильтр открыт — All providers и провайдеры по имени, список прокручивается после десяти; built test/golden/goldens/notification_centre_filter_open_simple_dark.png
- **US9** `design/cross-platform/screens/U-desktop-history.jsx:19` — U Уведомления · Desktop · simple · General — секция Notifications, Announcements ›; built test/golden/goldens/notifications_simple_dark.png
- **US10** `design/cross-platform/screens/U-desktop-history.jsx:20` — U Уведомления · Desktop · simple · Announcements — All providers выключен: строки 0.4, в Settings — Off; built test/golden/goldens/notifications_providers_simple_dark.png
- **US11** `design/cross-platform/screens/U-desktop-history.jsx:21` — U Уведомления · Desktop · simple · Пришло в приложении — push-тост под колокольчиком, срок с Renew; approved 2026-12-04 B-0651
- **US14** `design/cross-platform/screens/U-desktop-links.jsx:6` — U Уведомления · Desktop · simple · Указатель на ссылке в дровере — подчёркивание 2, пузырь с хостом и адресом под ней; built test/golden/goldens/notice_links_hover_simple_dark.png
- **US15** `design/cross-platform/screens/U-desktop-links.jsx:7` — U Уведомления · Desktop · simple · Предупреждение — адрес помещается в одну строку; approved 2026-12-04 B-0651
- **US16** `design/cross-platform/screens/U-desktop-links.jsx:8` — U Уведомления · Desktop · simple · Предупреждение — длинный адрес: 2.5 строки, прокрутка вниз и ползунок; approved 2026-12-04 B-0651
- **UP1** `design/cross-platform/screens/U-desktop-notifications.jsx:9` — U Уведомления · Desktop · advanced · Объявление провайдера; built test/golden/goldens/notification_centre_announcements_advanced_dark.png
- **UM1** `design/cross-platform/screens/U-phone-notifications.jsx:6` — U Уведомления · Mobile · Объявление провайдера; built test/golden/goldens/notification_centre_announcements_mobile_dark.png
- **UM2** `design/cross-platform/screens/U-phone-notifications.jsx:7` — U Уведомления · Mobile · Самое длинное объявление; built test/golden/goldens/notification_centre_at_limit_mobile_dark.png
- **UM4** `design/cross-platform/screens/U-phone-notifications.jsx:9` — U Уведомления · Mobile · Пусто; built test/golden/goldens/notification_centre_empty_mobile_dark.png
- **UM3** `design/cross-platform/screens/U-phone-notifications.jsx:8` — U Уведомления · Mobile · Настройки, переключатели провайдеров; unmarked
- **UM5** `design/cross-platform/screens/U-phone-history.jsx:33` — U Уведомления · Mobile · История под верхней панелью — голова с фильтром, Mark all as read и ⋮; Today и This week, новое сверху, срок за день с Renew, версия, срок за 3 дня; built test/golden/goldens/notification_centre_history_mobile_dark.png
- **UM6** `design/cross-platform/screens/U-phone-history.jsx:34` — U Уведомления · Mobile · Длинная история в середине — заголовок November закреплён под головой, пункты 20 провайдеров, ползунок на середине из 412; built test/golden/goldens/notification_centre_scrolled_mobile_dark.png
- **UM17** `design/cross-platform/screens/U-phone-history.jsx:44` — U Уведомления · Mobile · Меню ⋮ центра — Notification settings и Clear all последним; built test/golden/goldens/notification_centre_menu_mobile_dark.png
- **UM18** `design/cross-platform/screens/U-phone-history.jsx:45` — U Уведомления · Mobile · Фильтр — лист Provider: All providers и провайдеры по имени; built test/golden/goldens/notification_centre_filter_sheet_mobile_dark.png
- **UM19** `design/cross-platform/screens/U-phone-history.jsx:51` — U Уведомления · Mobile · Фильтр на SecureNet VPN — его объявления и уведомления о его подписке, по датам; built test/golden/goldens/notification_centre_filtered_mobile_dark.png
- **UM7** `design/cross-platform/screens/U-phone-history.jsx:35` — U Уведомления · Mobile · Крайние случаи — одно слово, длинное имя, исправление безопасности, срок без сайта, текст за 300 знаков; built test/golden/goldens/notification_centre_corners_mobile_dark.png
- **UM9** `design/cross-platform/screens/U-phone-history.jsx:36` — U Уведомления · Mobile · Настройки — Notifications: App updates, Subscription ending, Announcements ›; System notifications — каналы Android; built test/golden/goldens/notifications_mobile_dark.png
- **UM10** `design/cross-platform/screens/U-phone-history.jsx:37` — U Уведомления · Mobile · Шторка Android — статус туннеля и группа уведомлений приложения, свёрнута; approved 2026-12-04 B-0651
- **UM11** `design/cross-platform/screens/U-phone-history.jsx:38` — U Уведомления · Mobile · Настройки Android — четыре канала приложения; approved 2026-12-04 B-0651
- **UM12** `design/cross-platform/screens/U-phone-history.jsx:39` — U Уведомления · Mobile · Шторка Android — группа развёрнута, исправление безопасности сверху с Update; approved 2026-12-04 B-0651
- **UM13** `design/cross-platform/screens/U-phone-history.jsx:40` — U Уведомления · Mobile · Не удалось обновить — 403 с длинным ответом, 410 без ответа; 402 — подписка кончилась; built test/golden/goldens/notification_centre_refusals_mobile_dark.png
- **UM14** `design/cross-platform/screens/U-phone-history.jsx:41` — U Уведомления · Mobile · Announcements — лист со списком провайдеров; built test/golden/goldens/notifications_providers_mobile_dark.png
- **UM15** `design/cross-platform/screens/U-phone-history.jsx:42` — U Уведомления · Mobile · Пришло в приложении — push-тост объявления над главной; approved 2026-12-04 B-0651
- **UM16** `design/cross-platform/screens/U-phone-history.jsx:43` — U Уведомления · Mobile · Пришло в приложении — исправление безопасности, Update обычной кнопкой; approved 2026-12-04 B-0651
- **UM20** `design/cross-platform/screens/U-phone-links.jsx:34` — U Уведомления · Mobile · Разметка в центре — курсив, полужирный, ссылка «status page»; ссылка, выдающая себя за другой сайт, и tg: простым текстом; approved 2026-12-04 B-0651
- **UM21** `design/cross-platform/screens/U-phone-links.jsx:35` — U Уведомления · Mobile · Долгое нажатие на ссылку «glitch-vpn.github.io» — подложка на ней, пузырь над ней показывает настоящий хост и полный адрес; built test/golden/goldens/notice_links_pressed_mobile_dark.png
- **UM22** `design/cross-platform/screens/U-phone-links.jsx:36` — U Уведомления · Mobile · Предупреждение — Open this link?, хост своей строкой, адрес «status page» в две строки; Cancel и Open, обе обычные; built test/golden/goldens/link_warning_short_mobile_dark.png
- **UM23** `design/cross-platform/screens/U-phone-links.jsx:37` — U Уведомления · Mobile · Предупреждение — ссылка, выдающая себя за другой сайт: хост целиком, адрес 2.5 строки, прокрутка вниз и ползунок; built test/golden/goldens/link_warning_long_mobile_dark.png
- **UM24** `design/cross-platform/screens/U-phone-links.jsx:38` — U Уведомления · Mobile · Шторка Android — объявление с разметкой развёрнуто: полужирный и курсив остаются, ссылка своим текстом; approved 2026-12-04 B-0651
- **US5** `design/cross-platform/screens/U-desktop-notifications.jsx:43` — U Уведомления · Desktop · тосты по языкам · Тосты на английском; approved 2026-12-01 B-0608
- **US6** `design/cross-platform/screens/U-desktop-notifications.jsx:44` — U Уведомления · Desktop · тосты по языкам · Тосты на русском; built test/golden/goldens/toast_wrapped_ru_simple_dark.png
- **US7** `design/cross-platform/screens/U-desktop-notifications.jsx:45` — U Уведомления · Desktop · тосты по языкам · Тосты на немецком; approved 2026-12-01 B-0608
- **TV109** `design/cross-platform/screens/U-tv-notifications.jsx:7` — U Уведомления · Android TV · Тост на русском: запись маршрутизации не удалась, без действия; built test/golden/goldens/toast_wrapped_tv109_dark.png
- **TV110** `design/cross-platform/screens/U-tv-notifications.jsx:21` — U Уведомления · Android TV · Тост K16 на немецком, «Neu verbinden» в фокусе; approved 2026-12-01 B-0608
- **TV111** `design/cross-platform/screens/U-tv-notifications.jsx:49` — U Уведомления · Android TV · Тосты на английском; approved 2026-12-01 B-0608
- **TV112** `design/cross-platform/screens/U-tv-notifications.jsx:50` — U Уведомления · Android TV · Тосты на русском; built test/golden/goldens/toast_wrapped_ru_television_dark.png
- **TV113** `design/cross-platform/screens/U-tv-notifications.jsx:51` — U Уведомления · Android TV · Тосты на немецком; approved 2026-12-01 B-0608
- **TV130** `design/cross-platform/screens/U-tv-history.jsx:7` — U Уведомления · Android TV · Settings › Notifications — голова (Provider, Mark all as read, Notification settings) и история по датам, точка на Settings и у раздела, D-pad на новом объявлении; built test/golden/goldens/tv_notice_history_tv130_dark.png
- **TV134** `design/cross-platform/screens/U-tv-history.jsx:14` — U Уведомления · Android TV · Длинная история в середине — November закреплён вверху колонки, D-pad на карточке; Back — на Provider вверху, CH± — по датам; built test/golden/goldens/tv_notice_history_tv134_dark.png
- **TV135** `design/cross-platform/screens/U-tv-history.jsx:19` — U Уведомления · Android TV · Provider на месте — All providers и провайдеры по имени, D-pad на Example VPN; OK — выбрать и вернуться к истории вверху; built test/golden/goldens/tv_notice_history_tv135_dark.png
- **TV131** `design/cross-platform/screens/U-tv-history.jsx:12` — U Уведомления · Android TV · Notification settings на месте — переключатели, Announcements › и отдельно Clear all; built test/golden/goldens/tv_settings_tv131_dark.png
- **TV132** `design/cross-platform/screens/U-tv-history.jsx:13` — U Уведомления · Android TV · Announcements на месте — All providers, D-pad на нём, ниже переключатели провайдеров; built test/golden/goldens/tv_settings_tv132_dark.png
- **TV133** `design/cross-platform/screens/U-tv-history.jsx:20` — U Уведомления · Android TV · Пришло в приложении — push-тост у низа безопасной зоны, без действия, точка на Settings; built test/golden/goldens/tv_notice_history_tv133_dark.png
- **TV136** `design/cross-platform/screens/U-tv-links.jsx:6` — U Уведомления · Android TV · Settings › Notifications — фокус D-pad на ссылке внутри пункта, пузырь с адресом под ней; built test/golden/goldens/notice_links_focus_television_dark.png
- **TV137** `design/cross-platform/screens/U-tv-links.jsx:11` — U Уведомления · Android TV · Ссылка на TV — свой экран: QR адреса, строка предупреждения, адрес 2.5 строки, фокус на Close; built test/golden/goldens/link_warning_television_dark.png
- **TV138** `design/cross-platform/screens/U-tv-links.jsx:12` — U Уведомления · Android TV · Ссылка на TV — D-pad на адресе, ↓ прокрутил его, ползунок на середине; built test/golden/goldens/link_warning_television_scrolled_dark.png
- **IP1** `design/cross-platform/screens/I-desktop-info.jsx:35` — I Сведения о подключении · Desktop · advanced · Логи; built test/golden/goldens/info_logs_advanced_dark.png
- **IP2** `design/cross-platform/screens/I-desktop-info.jsx:45` — I Сведения о подключении · Desktop · advanced · Логи, запись открыта; built test/golden/goldens/info_log_open_advanced_dark.png
- **IP3** `design/cross-platform/screens/I-desktop-info.jsx:50` — I Сведения о подключении · Desktop · advanced · Routing Inspector, маршрут открыт; built test/golden/goldens/info_inspector_open_advanced_dark.png
- **IP6** `design/cross-platform/screens/I-desktop-info.jsx:55` — I Сведения о подключении · Desktop · advanced · Routing Inspector, фильтр по исходу; unmarked
- **IP4** `design/cross-platform/screens/I-desktop-info.jsx:60` — I Сведения о подключении · Desktop · advanced · Поделиться, имена приложений видны; built test/golden/goldens/share_logs_advanced_visible_dark.png
- **IP5** `design/cross-platform/screens/I-desktop-info.jsx:65` — I Сведения о подключении · Desktop · advanced · Поделиться, имена приложений скрыты; built test/golden/goldens/share_inspector_advanced_hidden_dark.png
- **IP7** `design/cross-platform/screens/I-desktop-info.jsx:40` — I Сведения о подключении · Desktop · advanced · Режим прокси, адрес и учётные данные; unmarked
- **IP8** `design/cross-platform/screens/I-desktop-inspector.jsx:10` — I Сведения о подключении · Desktop · advanced · Routing Inspector, до первой записи; built test/golden/goldens/inspector_idle_advanced_dark.png
- **IP9** `design/cross-platform/screens/I-desktop-inspector.jsx:15` — I Сведения о подключении · Desktop · advanced · Routing Inspector, запись идёт; built test/golden/goldens/inspector_recording_advanced_dark.png
- **IP10** `design/cross-platform/screens/I-desktop-inspector.jsx:20` — I Сведения о подключении · Desktop · advanced · Routing Inspector, запись остановлена; built test/golden/goldens/inspector_stopped_advanced_dark.png
- **IP11** `design/cross-platform/screens/I-desktop-inspector.jsx:25` — I Сведения о подключении · Desktop · advanced · Routing Inspector, вернулись во время записи; built test/golden/goldens/inspector_background_advanced_dark.png
- **IP12** `design/cross-platform/screens/I-desktop-inspector.jsx:30` — I Сведения о подключении · Desktop · advanced · Routing Inspector по-русски, запись открыта, запись идёт; built test/golden/goldens/inspector_toolbar_running_details_ru_advanced_dark.png
- **IP13** `design/cross-platform/screens/I-desktop-inspector.jsx:35` — I Сведения о подключении · Desktop · advanced · Routing Inspector по-русски, запись открыта, запись остановлена; built test/golden/goldens/inspector_toolbar_stopped_details_ru_advanced_dark.png
- **IS1** `design/cross-platform/screens/I-desktop-info.jsx:72` — I Сведения о подключении · Desktop · simple · Routing Inspector; built test/golden/goldens/info_inspector_simple_dark.png
- **IS2** `design/cross-platform/screens/I-desktop-info.jsx:77` — I Сведения о подключении · Desktop · simple · Routing Inspector, маршрут открыт; built test/golden/goldens/info_inspector_open_simple_dark.png
- **IM1** `design/cross-platform/screens/I-phone-info.jsx:75` — I Сведения о подключении · Mobile · Сведения о подключении; built test/golden/goldens/info_mobile_dark.png
- **IM9** `design/cross-platform/screens/I-phone-info.jsx:76` — I Сведения о подключении · Mobile · Режим прокси, адрес и учётные данные; unmarked
- **IM2** `design/cross-platform/screens/I-phone-info.jsx:77` — I Сведения о подключении · Mobile · Логи; built test/golden/goldens/logs_info_mobile_dark.png
- **IM3** `design/cross-platform/screens/I-phone-info.jsx:78` — I Сведения о подключении · Mobile · Логи, запись открыта; unmarked
- **IM4** `design/cross-platform/screens/I-phone-info.jsx:79` — I Сведения о подключении · Mobile · Routing Inspector; unmarked
- **IM5** `design/cross-platform/screens/I-phone-info.jsx:80` — I Сведения о подключении · Mobile · Routing Inspector, маршрут открыт; unmarked
- **IM8** `design/cross-platform/screens/I-phone-info.jsx:81` — I Сведения о подключении · Mobile · Routing Inspector, фильтр по исходу; unmarked
- **IM6** `design/cross-platform/screens/I-phone-info.jsx:82` — I Сведения о подключении · Mobile · Поделиться, имена приложений видны; built test/golden/goldens/share_logs_mobile_visible_dark.png
- **IM7** `design/cross-platform/screens/I-phone-info.jsx:83` — I Сведения о подключении · Mobile · Поделиться, имена приложений скрыты; built test/golden/goldens/share_logs_mobile_hidden_dark.png
- **IM10** `design/cross-platform/screens/I-phone-inspector.jsx:7` — I Сведения о подключении · Mobile · Routing Inspector, до первой записи; built test/golden/goldens/inspector_idle_mobile_dark.png
- **IM11** `design/cross-platform/screens/I-phone-inspector.jsx:8` — I Сведения о подключении · Mobile · Routing Inspector, запись идёт; built test/golden/goldens/inspector_recording_mobile_dark.png
- **IM12** `design/cross-platform/screens/I-phone-inspector.jsx:9` — I Сведения о подключении · Mobile · Routing Inspector, запись остановлена; built test/golden/goldens/inspector_stopped_mobile_dark.png
- **IM13** `design/cross-platform/screens/I-phone-inspector.jsx:10` — I Сведения о подключении · Mobile · Routing Inspector, вернулись во время записи; built test/golden/goldens/inspector_background_mobile_dark.png
- **IM14** `design/cross-platform/screens/I-phone-inspector.jsx:11` — I Сведения о подключении · Mobile · Запись в фоне: строка Routing Inspector на экране Info; built test/golden/goldens/info_recording_mobile_dark.png
- **DS1** `design/cross-platform/screens/D-desktop-diagnostics.jsx:23` — D Диагностика для поддержки · Desktop · simple · Провайдер; built test/golden/goldens/diagnostics_step_collapsed_simple_dark.png
- **DS2** `design/cross-platform/screens/D-desktop-diagnostics.jsx:24` — D Диагностика для поддержки · Desktop · simple · Адреса проверки; built test/golden/goldens/diagnostics_step_expanded_simple_dark.png
- **DS3** `design/cross-platform/screens/D-desktop-diagnostics.jsx:25` — D Диагностика для поддержки · Desktop · simple · Прогон; built test/golden/goldens/diagnostics_run_mixed_simple_dark.png
- **DS4** `design/cross-platform/screens/D-desktop-diagnostics.jsx:26` — D Диагностика для поддержки · Desktop · simple · Итог, ссылка поддержки; built test/golden/goldens/diagnostics_result_failed_simple_dark.png
- **DS5** `design/cross-platform/screens/D-desktop-diagnostics.jsx:27` — D Диагностика для поддержки · Desktop · simple · Итог, закрыть без сохранения; built test/golden/goldens/diagnostics_result_stopped_simple_dark.png
- **DS6** `design/cross-platform/screens/D-desktop-receive-from-tv.jsx:14` — D Диагностика для поддержки · Desktop · simple · Receive from TV, адрес и код; built test/golden/goldens/receive_from_tv_ds6_simple_dark.png
- **DS7** `design/cross-platform/screens/D-desktop-receive-from-tv.jsx:15` — D Диагностика для поддержки · Desktop · simple · Пришёл отчёт; built test/golden/goldens/receive_from_tv_ds7_simple_dark.png
- **DS8** `design/cross-platform/screens/D-desktop-receive-from-tv.jsx:16` — D Диагностика для поддержки · Desktop · simple · Пришли маршруты; built test/golden/goldens/receive_from_tv_ds8_simple_dark.png
- **DP1** `design/cross-platform/screens/D-desktop-diagnostics.jsx:29` — D Диагностика для поддержки · Desktop · advanced · Провайдер; built test/golden/goldens/diagnostics_step_collapsed_advanced_dark.png
- **DP2** `design/cross-platform/screens/D-desktop-diagnostics.jsx:30` — D Диагностика для поддержки · Desktop · advanced · Прогон; built test/golden/goldens/diagnostics_run_mixed_advanced_dark.png
- **DP3** `design/cross-platform/screens/D-desktop-diagnostics.jsx:31` — D Диагностика для поддержки · Desktop · advanced · Итог; built test/golden/goldens/diagnostics_result_answered_advanced_dark.png
- **DP4** `design/cross-platform/screens/D-desktop-receive-from-tv.jsx:18` — D Диагностика для поддержки · Desktop · advanced · Пришли логи; built test/golden/goldens/receive_from_tv_dp4_advanced_dark.png
- **DM1** `design/cross-platform/screens/D-phone-diagnostics.jsx:21` — D Диагностика для поддержки · Mobile · Провайдер; built test/golden/goldens/diagnostics_step_collapsed_mobile_dark.png
- **DM2** `design/cross-platform/screens/D-phone-diagnostics.jsx:22` — D Диагностика для поддержки · Mobile · Адреса проверки; built test/golden/goldens/diagnostics_step_expanded_mobile_dark.png
- **DM5** `design/cross-platform/screens/D-phone-diagnostics.jsx:23` — D Диагностика для поддержки · Mobile · Адреса проверки, правка: адрес удалён; built test/golden/goldens/diagnostics_step_edit_mobile_dark.png
- **DM3** `design/cross-platform/screens/D-phone-diagnostics.jsx:24` — D Диагностика для поддержки · Mobile · Прогон; built test/golden/goldens/diagnostics_run_mixed_mobile_dark.png
- **DM4** `design/cross-platform/screens/D-phone-diagnostics.jsx:25` — D Диагностика для поддержки · Mobile · Итог; built test/golden/goldens/diagnostics_result_answered_mobile_dark.png
- **DM6** `design/cross-platform/screens/D-phone-receive-from-tv.jsx:8` — D Диагностика для поддержки · Mobile · Receive from TV, адрес и код, ссылка «Scan QR code»; built test/golden/goldens/receive_from_tv_dm6_mobile_dark.png
- **DM7** `design/cross-platform/screens/D-phone-receive-from-tv.jsx:9` — D Диагностика для поддержки · Mobile · Receive from TV, приём; built test/golden/goldens/receive_from_tv_dm7_mobile_dark.png
- **DM11** `design/cross-platform/screens/D-phone-receive-from-tv.jsx:10` — D Диагностика для поддержки · Mobile · Receive from TV, приём с ТВ без имени; built test/golden/goldens/receive_from_tv_dm11_mobile_dark.png
- **DM8** `design/cross-platform/screens/D-phone-receive-from-tv.jsx:11` — D Диагностика для поддержки · Mobile · Пришёл отчёт; built test/golden/goldens/receive_from_tv_dm8_mobile_dark.png
- **DM9** `design/cross-platform/screens/D-phone-receive-from-tv.jsx:12` — D Диагностика для поддержки · Mobile · Пришли логи; built test/golden/goldens/receive_from_tv_dm9_mobile_dark.png
- **TV1** `design/cross-platform/screens/T-tv-home.jsx:16` — T Android TV · Android TV · оболочка и Home · Home, не подключено — D-pad: старт на маскоте (кольцо strong-muted по визору в поясе bg и hover F4: рамка переливается, подпись мигает glitch при приходе фокуса); → полка; ↑ навигация над маскотом; ↓ сервер в силе; OK подключает; Back — диалог выхода; built test/golden/goldens/tv_home_tv1_dark.png
- **TV2** `design/cross-platform/screens/T-tv-home.jsx:23` — T Android TV · Android TV · оболочка и Home · Навигация в lead — D-pad: ←→ Home / Info / Settings, подпись идёт за фокусом (активный Home — синий, без слова); OK — на страницу; ↓ маскот; → с последнего пункта — полка; Back — маскот; approved 2026-11-16 B-0469
- **TV3** `design/cross-platform/screens/T-tv-home.jsx:31` — T Android TV · Android TV · оболочка и Home · Home, подключение — D-pad: фокус на маскоте играет hover F4 поверх лоадера (рамка переливается); OK останавливает попытку; Back — на уровень вверх, с маскота диалог выхода (TV127); approved 2026-12-03 B-0610
- **TV4** `design/cross-platform/screens/T-tv-home.jsx:38` — T Android TV · Android TV · оболочка и Home · Home, подключено — D-pad: маскот (OK — отключить; кольцо strong-muted в поясе bg читается и на белом арте пса тёмной темы, F4); → полка; ↓ строка Auto в силе; Amsterdam 1 — «Connected»; built test/golden/goldens/tv_home_tv4_dark.png
- **TV5** `design/cross-platform/screens/T-tv-home.jsx:45` — T Android TV · Android TV · оболочка и Home · Home, ошибка — D-pad: маскот RETRY (OK — повтор); → полка; approved 2026-11-16 B-0469
- **TV6** `design/cross-platform/screens/T-tv-home.jsx:52` — T Android TV · Android TV · оболочка и Home · Home, серверов нет — D-pad: единственная кнопка «Add configuration» (маскот не фокусируется); ↑ или ← — навигация в lead; Back — диалог выхода; approved 2026-11-16 B-0469
- **TV7** `design/cross-platform/screens/T-tv-home.jsx:61` — T Android TV · Android TV · оболочка и Home · Back на Home — D-pad: ←→ Cancel / Exit, фокус на Cancel; Back = Cancel; approved 2026-11-16 B-0469
- **TV87** `design/cross-platform/screens/T-tv-home.jsx:75` — T Android TV · Android TV · Home, Power Comet и Меньше анимации · Power Comet и Меньше анимации, Home, не подключено — D-pad: старт на кнопке питания (кольцо F1 3 по кругу, 2 от орбиты, ничего не движется); → полка; ↑ навигация; ↓ сервер в силе; OK подключает; built test/golden/goldens/tv_home_tv87_dark.png
- **TV88** `design/cross-platform/screens/T-tv-home.jsx:85` — T Android TV · Android TV · Home, Power Comet и Меньше анимации · Power Comet и Меньше анимации, Home, подключение — D-pad: фокус на кнопке, контур и знак жёлтые, ничего не движется; OK останавливает попытку, Back — на уровень вверх (TV127); built test/golden/goldens/tv_home_tv88_dark.png
- **TV89** `design/cross-platform/screens/T-tv-home.jsx:95` — T Android TV · Android TV · Home, Power Comet и Меньше анимации · Power Comet и Меньше анимации, Home, подключено — D-pad: кнопка (OK — отключить); → полка; ↓ строка Auto в силе; Amsterdam 1 — «Connected»; built test/golden/goldens/tv_home_tv89_dark.png
- **TV90** `design/cross-platform/screens/T-tv-home.jsx:105` — T Android TV · Android TV · Home, Power Comet и Меньше анимации · Power Comet и Меньше анимации, Home, ошибка — D-pad: кнопка (OK — повтор); → полка; built test/golden/goldens/tv_home_tv90_dark.png
- **TV91** `design/cross-platform/screens/T-tv-home.jsx:115` — T Android TV · Android TV · Home, Power Comet и Меньше анимации · Power Comet и Меньше анимации, Home, фокус на плитке Example VPN — кнопка питания без кольца, в покое; built test/golden/goldens/tv_home_tv91_dark.png
- **TV92** `design/cross-platform/screens/T-tv-home.jsx:125` — T Android TV · Android TV · Home, Power Comet и Меньше анимации · Power Comet и Меньше анимации, Home, подключено, фокус в списке на Amsterdam 2 — полка свёрнута, кнопка без кольца; ← из списка — на кнопку; built test/golden/goldens/tv_home_tv92_dark.png
- **TV114** `design/cross-platform/screens/T-tv-home.jsx:140` — T Android TV · Android TV · Home, Меньше анимации · Меньше анимации, Home, не подключено — маскот неподвижен; D-pad: старт на маскоте, кольцо по визору в поясе bg, рамка не переливается, glitch-тень подписи стоит; → полка; ↑ навигация; OK подключить; built test/golden/goldens/tv_home_tv114_dark.png
- **TV115** `design/cross-platform/screens/T-tv-home.jsx:148` — T Android TV · Android TV · Home, Меньше анимации · Меньше анимации, Home, подключение — маскот неподвижен, четыре полосы лоадера во весь рост, рамка золотая, прицел — кольцо по визору; OK останавливает попытку, Back — на уровень вверх (TV127); built test/golden/goldens/tv_home_tv115_dark.png
- **TV116** `design/cross-platform/screens/T-tv-home.jsx:156` — T Android TV · Android TV · Home, Меньше анимации · Меньше анимации, Home, подключено — пёс на одном кадре своего глитча; D-pad: маскот (OK — отключить); → полка; ↓ строка Auto в силе; built test/golden/goldens/tv_home_tv116_dark.png
- **TV117** `design/cross-platform/screens/T-tv-home.jsx:164` — T Android TV · Android TV · Home, Меньше анимации · Меньше анимации, Home, ошибка — маскот RETRY неподвижен (OK — повтор); → полка; built test/golden/goldens/tv_home_tv117_dark.png
- **TV118** `design/cross-platform/screens/T-tv-home.jsx:172` — T Android TV · Android TV · Home, Меньше анимации · Меньше анимации, Home, подключено, фокус в списке на Amsterdam 2 — полка свёрнута, маскот без кольца и неподвижен; ← из списка — на маскот; built test/golden/goldens/tv_home_tv118_dark.png
- **TV121** `design/cross-platform/screens/T-tv-home.jsx:187` — T Android TV · Android TV · Home, связь потеряна · Переподключение, Home — маскот в виде подключения (жёлтый пёс, лоадер), под ним «Reconnecting», Amsterdam 1, таймер muted-fg, трафика нет; D-pad: фокус на маскоте, OK отключает и прекращает попытки; built test/golden/goldens/link_lost_home_tv121_dark.png
- **TV122** `design/cross-platform/screens/T-tv-home.jsx:193` — T Android TV · Android TV · Home, связь потеряна · Переподключение, Home, Меньше анимации — маскот неподвижен, четыре полосы лоадера во весь рост; «Reconnecting» под ним; OK отключает; built test/golden/goldens/link_lost_home_tv122_dark.png
- **TV123** `design/cross-platform/screens/T-tv-home.jsx:201` — T Android TV · Android TV · Home, связь потеряна · Переподключение, Home, Power Comet — закрытый жёлтый контур и знак, «Reconnecting» под ним; OK отключает; built test/golden/goldens/link_lost_home_tv123_dark.png
- **TV124** `design/cross-platform/screens/T-tv-home.jsx:209` — T Android TV · Android TV · Home, связь потеряна · Переподключение, Home, Power Comet и Меньше анимации — та же кнопка, логотип в lead неподвижен; OK отключает; built test/golden/goldens/link_lost_home_tv124_dark.png
- **TV126** `design/cross-platform/screens/T-tv-home.jsx:223` — T Android TV · Android TV · Home, Connect во время подключения · Power Comet, Home, подключение — D-pad на кнопке: комета бежит поверх светлой дорожки внутри кольца F1; OK останавливает попытку; approved 2026-12-03 B-0610
- **TV127** `design/cross-platform/screens/T-tv-home.jsx:231` — T Android TV · Android TV · Home, Connect во время подключения · Back во время подключения — как всегда, на уровень вверх: с маскота диалог «Exit Glitch?», фокус на Cancel; тело «The VPN stays on.» — попытка идёт дальше без приложения; Back = Cancel; approved 2026-12-03 B-0610
- **TV8** `design/cross-platform/screens/T-tv-servers.jsx:12` — T Android TV · Android TV · провайдер и сервер на Home · Плитка Example VPN — D-pad: ←→ по полке, серверы под ней меняются сразу; за ключевой линией ряд едет под фокусом (Auto срезан слева); ↓ или OK — на Auto, ещё ↓ — в список; ↑ навигация в lead; ← с первой плитки — маскот. Вход: с маскота по → или Back из любого места списка; выход: Back — маскот.; built test/golden/goldens/tv_home_tv8_dark.png
- **TV9** `design/cross-platform/screens/T-tv-servers.jsx:22` — T Android TV · Android TV · провайдер и сервер на Home · Список, строка Amsterdam 2 — D-pad: ↑↓ по серверам (головы стран пропускаются); → ★, затем пинг; ← столбец стран, он разворачивается с кольцом на стране в виде; OK выбирает и переподключает; ↑ с верха — Auto Example VPN, затем полка. Пока D-pad в серверах, столбец стран свёрнут до флагов (страна в виде — surface3, её голова у верха списка), строки взяли ширину; Auto по всему провайдеру закреплён под головой. Вход: с TV8 через Auto — фокус на строке списка, полка свернулась в полосу над головой; выход: ↑ с верхней строки — Auto и развёрнутая полка, ещё ↑ — плитка (TV8); Back — сразу полка, на открытой плитке.; built test/golden/goldens/tv_home_tv9_dark.png
- **TV73** `design/cross-platform/screens/T-tv-servers.jsx:33` — T Android TV · Android TV · провайдер и сервер на Home · Список без фокуса — D-pad ушёл со строки Frankfurt 2 по ← на столбец стран и ещё ← на маскот: полка развернулась, столбец стран развернулся с Germany в виде, список стоит там, где его оставили. Ни одна строка не держит D-pad — у строк нет слота кнопки пинга, остался слот ★ (залитая ★ у избранного), а пинг каждой строки стоит у правого края списка (B-0565). Выбрано: пинг в конце строки в любом состоянии, кнопки ★ и пинг перед ним. Отвергнуто: прежний порядок «пинг, ★, кнопка пинга» со слотом ★ одним (у не-избранных у края пусто 36 — та же дыра, меньше); кнопки только у строки в фокусе (пинг строки в фокусе прыгал бы при каждом шаге D-pad); не разворачивать столбец стран (дыру справа это не закрывает, а страны теряют имена). D-pad: OK — отключить; ↓ Auto в силе, ещё ↓ — первая строка страны в виде (TV74); → полка. Вход: со строки списка ← на столбец стран, ещё ← — маскот; выход: ↓ — Auto, затем список (TV74).; built test/golden/goldens/tv_home_tv73_dark.png
- **TV74** `design/cross-platform/screens/T-tv-servers.jsx:44` — T Android TV · Android TV · провайдер и сервер на Home · Снова в списке, строка Frankfurt 1 — полка свернулась в полосу, столбец — до флагов, и у всех строк сразу открылся слот кнопки пинга: ★ встали одной колонкой, у строки в фокусе обе кнопки, пинги остались у края и не сдвинулись. Перестройка одна, вместе со сворачиванием столбца и на его кривой (200ms; при reduced motion — скачком). D-pad: ↑↓ по серверам; → ★, ещё → — кнопка пинга; ← столбец стран; OK выбирает. Вход: с маскота (TV73) ↓ на Auto, ещё ↓ — первая строка страны в виде; выход: ← ← — маскот (TV73); Back — полка (TV8).; built test/golden/goldens/tv_home_tv74_dark.png
- **TV75** `design/cross-platform/screens/T-tv-servers.jsx:54` — T Android TV · Android TV · провайдер и сервер на Home · Последний сервер — D-pad на Ankara 2, последней строке Example VPN (B-0564): список прокрутился до конца, и нижнее затухание ушло — оно стоит, только пока ниже есть строки, гаснет (opacity 150ms), когда последняя строка входит в вид, и возвращается, когда список уходит от конца. Ankara 2 стоит на нижнем крае области, под ней запас под кольцо, кольцо целое. Выше конца список держит строку в фокусе на 36 над затуханием. Верхняя строка срезана под закреплённой головой страны — так список стоит в конце. Отвергнуто: пустое место высотой затухания после последней строки (затухание легло бы на пустоту и говорило бы «ниже ещё», где ничего нет; конец каждого списка терял бы строку); затухание короче у конца (строка в фокусе всё равно под пеленой). D-pad: ↑ Ankara 1; ↓ — дальше некуда; ← столбец стран. Вход: ↓ по Türkiye до последней строки (или CH+ до Türkiye и ↓); выход: Back — полка (TV8).; built test/golden/goldens/tv_home_tv75_dark.png
- **TV10** `design/cross-platform/screens/T-tv-servers.jsx:63` — T Android TV · Android TV · провайдер и сервер на Home · Кнопка ★ у Amsterdam 3 (контур: не в избранном) — D-pad: OK — в избранное (залитая ★) и обратно; → пинг; ← строка; ↑↓ та же кнопка соседних строк. Вход: с TV9 по → со строки; выход: ← — строка (TV9); Back — полка (TV8), как из любого места списка.; approved 2026-11-16 B-0469
- **TV11** `design/cross-platform/screens/T-tv-servers.jsx:72` — T Android TV · Android TV · провайдер и сервер на Home · Пинг одного сервера — D-pad: лоадер в кнопке, фокус остаётся; число встанет в слот пинга; ← ★. Вход: с TV10 по → и OK на пинге; выход: ← — ★ (TV10); Back — полка (TV8), замер доходит до конца.; approved 2026-11-16 B-0469
- **TV12** `design/cross-platform/screens/T-tv-servers.jsx:82` — T Android TV · Android TV · провайдер и сервер на Home · Столбец стран, Germany — D-pad: ↑↓ страна, список следует сразу; → первый сервер страны (столбец снова сворачивается до флагов); ← маскот; CH± — то же из списка. Столбец развёрнут: фокус в нём. Auto по всему Example VPN закреплён под головой и со страной не уезжает. Вход: со строки списка по ← (столбец разворачивается, кольцо на стране в виде), затем ↓ до Germany; выход: → — первый сервер страны; ↑ с первой страны — Auto, затем полка; Back — полка (TV8).; built test/golden/goldens/tv_home_tv12_dark.png
- **TV13** `design/cross-platform/screens/T-tv-servers.jsx:91` — T Android TV · Android TV · провайдер и сервер на Home · Плитка Auto — D-pad: ↓ строка Auto (OK — выбрать Auto по всем провайдерам); ↓ строка «left out», OK раскрывает; → с Auto: обновление и общий пинг. Вход: с полки (TV8) по ← до первой плитки; выход: → — Favourites; ↓ — строка Auto; ← — маскот; ↑ — навигация; Back — маскот.; approved 2026-11-16 B-0469
- **TV14** `design/cross-platform/screens/T-tv-servers.jsx:123` — T Android TV · Android TV · провайдер и сервер на Home · Favourites, строка Frankfurt 1 — под головой закреплён Auto избранного и справа иконка общего пинга; D-pad: ↑↓ избранное всех провайдеров; → ★ (снять) и пинг; OK выбирает; без столбца стран. Вход: на полке плитка Favourites, затем ↓ — полка свернулась в полосу; выход: ↑ с первой строки — Auto избранного (OK выбирает его), → — общий пинг, ↑ — плитка Favourites; Back — сразу туда же.; built test/golden/goldens/tv_home_tv14_dark.png
- **TV15** `design/cross-platform/screens/T-tv-servers.jsx:136` — T Android TV · Android TV · провайдер и сервер на Home · Ping all идёт — D-pad: фокус на кнопке, ↓ в список; порядок строк не меняется; Back не прерывает замер. Вход: ↑ из начала списка на Auto и дважды → к общему пингу, OK (или Play/Pause где угодно на Home); выход: ↓ — список; ↑ — полка; Back — полка (TV8), замер идёт дальше.; approved 2026-11-16 B-0469
- **TV16** `design/cross-platform/screens/T-tv-servers.jsx:145` — T Android TV · Android TV · провайдер и сервер на Home · Обновление не удалось — D-pad: фокус на Update, OK повторяет; предупреждение не фокусируется; ↓ в список. Вход: OK на иконке обновления справа от Auto или обновление по расписанию не прошло; выход: ↓ — список; → — Ping all; ↑ — полка; Back — полка (TV8).; approved 2026-11-16 B-0469
- **TV17** `design/cross-platform/screens/T-tv-servers.jsx:155` — T Android TV · Android TV · провайдер и сервер на Home · Пустой провайдер — D-pad: фокус на иконке обновления над пустым состоянием; ↑ полка, она стоит там, где её оставил фокус. Вход: с полки → до SecureNet VPN и ↓ — в пустом списке нечего взять, фокус встаёт на Update; выход: ↑ или Back — полка на SecureNet VPN; ← — маскот.; approved 2026-11-16 B-0469
- **TV34** `design/cross-platform/screens/T-tv-servers.jsx:170` — T Android TV · Android TV · провайдер и сервер на Home · Десять подписок, полка у начала — D-pad: фокус на маскоте; → полка с Auto; плитка за краем экрана и бегунок под полкой говорят, что есть ещё; Example VPN (выбор в силе) — третья. Вход: Home открывается с фокусом на маскоте; выход: → — полка на Auto; ↑ — навигация; Back — диалог выхода (TV7).; unmarked
- **TV35** `design/cross-platform/screens/T-tv-servers.jsx:196` — T Android TV · Android TV · провайдер и сервер на Home · Фокус на десятой плитке — D-pad: ряд доехал до конца и стоит, фокус дошёл до своей плитки; → «+»; ← ряд едет обратно под фокусом (удержание — автоповтор, список ждёт 300 мс покоя); длинное имя срезано на плитке и целиком в голове; ↓ в список Finland. Вход: с TV34 → на полку и → до десятой плитки (или удержание →); выход: ← — ряд едет обратно; ↓ — список Finland; ↑ — навигация; Back — маскот.; built test/golden/goldens/tv_home_tv35_dark.png
- **TV59** `design/cross-platform/screens/T-tv-servers.jsx:426` — T Android TV · Android TV · провайдер и сервер на Home · Длинное имя под D-pad — свой сервер с именем длиннее строки, середина бега: через 1 с после прихода фокуса имя едет влево до конца, стоит 1.5 с, за 300 мс возвращается к началу, ждёт 1 с и снова, пока фокус стоит; скрытые края гаснут в заливку. Пунктир со стрелкой под именем — пометка страницы, не TV. Строки не в фокусе — с многоточием; при выключенных анимациях бега нет (K32); built test/golden/goldens/tv_home_tv59_dark.png
- **TV50** `design/cross-platform/screens/T-tv-servers.jsx:271` — T Android TV · Android TV · опции и удаление · My own servers, D-pad на строке Office — свой сервер: долгий OK (или клавиша Menu пульта) открывает его меню у строки (TV51); видимой ⋮ нет, в строке только ★ и пинг, как у любой. OK — выбрать сервер; → ★, пинг. Вход: плитка My own servers, ↓ в список; Back — полка на My own servers; built test/golden/goldens/tv_options_tv50_dark.png
- **TV51** `design/cross-platform/screens/T-tv-servers.jsx:281` — T Android TV · Android TV · опции и удаление · Долгий OK на Office — меню F18 у строки, в 8 от её правого края, над ней: под ней перешло бы низ безопасной зоны. Строка поднята без кольца, кольцо в меню. D-pad: ↑↓ Rename, Share, Delete (пункт под D-pad — surface3 и кольцо); OK: Rename — оверлей набора K34 с именем, Share — экран TV58, Delete — диалог TV52; Back закрывает меню, кольцо на строке Office; built test/golden/goldens/tv_options_tv51_dark.png
- **TV52** `design/cross-platform/screens/T-tv-servers.jsx:290` — T Android TV · Android TV · опции и удаление · Delete server? — F13, имя в scope, Cancel в фокусе (как TV7). D-pad: → Delete; OK на Cancel или Back — закрыть, кольцо на строке Office; OK на Delete — сервер удалён (TV53); built test/golden/goldens/tv_options_tv52_dark.png
- **TV53** `design/cross-platform/screens/T-tv-servers.jsx:306` — T Android TV · Android TV · опции и удаление · Сервер удалён — без тоста: строки сомкнулись, кольцо сразу на Helsinki VPS, строке, вставшей на место Office (удалён последний в списке — на строку над ним; последний в стране — на первую строку следующей). D-pad: как в списке; built test/golden/goldens/tv_options_tv53_dark.png
- **TV54** `design/cross-platform/screens/T-tv-servers.jsx:316` — T Android TV · Android TV · опции и удаление · Удалена последняя конфигурация — без тоста: Home пуст (K3), кольцо сразу на Add configuration, тот же Home, что TV6. Последний провайдер уходит так же; built test/golden/goldens/tv_options_tv54_dark.png
- **TV55** `design/cross-platform/screens/T-tv-servers.jsx:340` — T Android TV · Android TV · опции и удаление · SpeedyVPN, трафик кончился, долгий OK на его плитке — меню F18 под плиткой, левым краем на ней, поверх головы; плитка поднята без кольца. D-pad: ↑↓ Details, Delete; OK: Details — детали подписки экраном под Home, Delete — TV56; Back — меню закрыто, кольцо на плитке SpeedyVPN; built test/golden/goldens/tv_home_tv55_dark.png
- **TV56** `design/cross-platform/screens/T-tv-servers.jsx:351` — T Android TV · Android TV · опции и удаление · Delete provider? — F13: «Its servers and routing group are deleted too.», имя в scope, Cancel в фокусе. D-pad: → Delete; OK на Cancel или Back — кольцо на плитке SpeedyVPN; OK на Delete — провайдер удалён (TV57); built test/golden/goldens/tv_home_tv56_dark.png
- **TV57** `design/cross-platform/screens/T-tv-servers.jsx:371` — T Android TV · Android TV · опции и удаление · SpeedyVPN удалён — его плитка ушла, кольцо на плитке, вставшей на её место (My own servers), её серверы уже под полкой; тоста нет. D-pad: как TV8 — ←→ по полке, ↓ в список. Удалена плитка последней перед «+» — кольцо на предыдущей, не на «+»; built test/golden/goldens/tv_home_tv57_dark.png
- **TV58** `design/cross-platform/screens/T-tv-servers.jsx:381` — T Android TV · Android TV · опции и удаление · Share своего сервера — экран под Home: код K29 для камеры телефона, ссылка целиком, без Copy и Share. Выбирать нечего: кольцо на «Home» в полосе; OK или Back — Home, кольцо на строке Office; built test/golden/goldens/tv_options_tv58_dark.png
- **TV63** `design/cross-platform/screens/T-tv-servers.jsx:400` — T Android TV · Android TV · детали подписки · Детали подписки SpeedyVPN, экран под Home — OK на Details в меню плитки (TV55). Заголовок — имя провайдера, как у текста лицензии (TV41). В lead то, что подписка есть: адрес под маской без показа и копирования, число серверов — не фокусируется. В main то, что действует, первым: Update (F1 secondary со словом) и Interval, затем ROUTING PROFILE и DNS. TLS fingerprint не переносится: на TV это общая настройка Settings › Connection, без выбора по провайдеру (решение человека 2026-11-23; TV42, TV66). D-pad: экран открывается на Update (OK — обновить, лоадер в кнопке); ↓ Interval (←→ выбирают сразу, как на телефоне); ↓ блок профиля, ↓ блок DNS — остановки для чтения; ↑ с Update — «Home» в полосе; Back и «Home» — плитка SpeedyVPN; built test/golden/goldens/tv_home_tv63_dark.png
- **TV64** `design/cross-platform/screens/T-tv-servers.jsx:408` — T Android TV · Android TV · детали подписки · Блок DNS — остановка для чтения: заливка hover и кольцо снаружи блока, колонка доехала до конца и держит блок целиком; OK ничего не делает. Адреса — code-s, переносятся по токенам и не режутся, поэтому длина блоков — провайдерская. D-pad: ↑ — блок профиля, ещё ↑ — Interval; Back — плитка SpeedyVPN; built test/golden/goldens/tv_home_tv64_dark.png
- **TV65** `design/cross-platform/screens/T-tv-servers.jsx:418` — T Android TV · Android TV · детали подписки · Обновление не прошло — предупреждение TV16 под блоком Updates, стоит до следующего обновления, фокусом не берётся; D-pad остаётся на Update, OK повторяет. ↓ Interval; Back — плитка SpeedyVPN; built test/golden/goldens/tv_home_tv65_dark.png
- **TV81** `design/cross-platform/screens/T-tv-servers.jsx:212` — T Android TV · Android TV · полка K33 на русском · Полка на русском, фокус на маскоте. У выбранного Auto избранного справа только общий пинг. D-pad: → на полку, ↑ в навигацию.; built test/golden/goldens/tv_home_tv81_dark.png
- **TV82** `design/cross-platform/screens/T-tv-servers.jsx:236` — T Android TV · Android TV · полка K33 на русском · Длинное имя подписки в фокусе. В плитке середина бега, в заголовке полное имя. Обновление и общий пинг справа от Auto. D-pad: ←→ между плитками, ↓ или OK в список.; built test/golden/goldens/tv_home_tv82_dark.png
- **TV83** `design/cross-platform/screens/T-tv-servers.jsx:237` — T Android TV · Android TV · полка K33 на русском · Общий пинг в фокусе. Auto подписки остаётся выбранным, кольцо охватывает только кнопку с импульсом. D-pad: ← к обновлению, ещё ← к Auto; ↑ на открытую плитку, ↓ в список. OK запускает замер и оставляет фокус на кнопке.; built test/golden/goldens/tv_home_tv83_dark.png
- **TV18** `design/cross-platform/screens/T-tv-link.jsx:6` — T Android TV · Android TV · связь с устройством и добавить конфиг · Добавить конфиг (плитка «+» или пустой Home) — D-pad: ↑↓ Receive from phone or computer / Import from file / Type a link; OK открывает; ↑ с первой строки — «Home» в полосе; Back — Home, фокус на «+»; built test/golden/goldens/tv_add_tv18_dark.png
- **TV20** `design/cross-platform/screens/T-tv-link.jsx:36` — T Android TV · Android TV · связь с устройством и добавить конфиг · Type a link — оверлей набора K34 над TV18, панель во всю безопасную зону: длинная ссылка переносится по токенам, панель доросла до верха безопасной зоны, поле прокручивается внутри и показывает конец с кареткой. D-pad: у клавиатуры; ← → двигают каретку, где D-pad у поля. Done со ссылкой, что читается, — шаг 2.2 K7 (TV21); с нечитаемой — оверлей стоит, «This link could not be read»; на пустой — как Cancel. Первый Back прячет клавиатуру (Cancel и Save, как TV48), второй — TV18 на строке «Type a link», набранное не хранится; built test/golden/goldens/tv_add_tv20_dark.png
- **TV49** `design/cross-platform/screens/T-tv-link.jsx:44` — T Android TV · Android TV · связь с устройством и добавить конфиг · Файл не прочёлся — снова TV18, фокус на Import from file, сообщение второй строкой строки в danger-fg: «This file could not be read». D-pad: OK — снова выбор файла; ↑↓ другие способы, сообщение уходит; Back — Home, фокус на «+»; built test/golden/goldens/tv_add_tv49_dark.png
- **TV19** `design/cross-platform/screens/T-tv-link.jsx:17` — T Android TV · Android TV · связь с устройством и добавить конфиг · Receive from phone or computer — D-pad: на экране выбирать нечего, фокус на «Add configuration» в полосе (OK = Back, связь закрывается); пришёл конфиг — сам к шагу 2.2 K7 — подтверждение без текста конфига (TV152–TV154, B-0648); built test/golden/goldens/tv_add_tv19_dark.png
- **TV71** `design/cross-platform/screens/T-tv-link.jsx:26` — T Android TV · Android TV · связь с устройством и добавить конфиг · Приём идёт (B-0553) — компьютер доказал код, конфиг идёт: на месте QR карточка с лоадером и «Receiving from DESKTOP-4F7K2QX», строка под QR, адрес и код — 0.4, срока нет (слушатель на паузе, и «Closes in» прыгал к 2:00). D-pad: фокус на «Add configuration» в полосе (OK = Back — связь закрыта, передача брошена); пришёл — сам к шагу 2.2 K7 — подтверждение без текста конфига (TV152–TV154, B-0648); built test/golden/goldens/tv_add_tv71_dark.png
- **TV21** `design/cross-platform/screens/T-tv-link.jsx:52` — T Android TV · Android TV · связь с устройством и добавить конфиг · Пришёл конфиг, шаг 2.2 K7 — D-pad: ↑↓ Supported formats, Add (в фокусе, OK добавляет); ↑ — «Home» в полосе; Back или «Home» — диалог «Stop adding?» (F13). B-0648 (одобрено 2026-12-06): конфиг, присланный по Send to TV, — не редактор с текстом, а подтверждение TV152–TV154; built test/golden/goldens/tv_add_tv21_dark.png
- **TV152** `design/cross-platform/screens/T-tv-link.jsx:69` — T Android TV · Android TV · связь с устройством и добавить конфиг · B-0648 (одобрено 2026-12-06) — по Send to TV пришёл конфиг AmneziaWG своего сервера: вместо редактора TV21 подтверждение, как у ссылки извне (TV86, B-0574): в main только блок Server — имя, протокол K8 и адрес (endpoint), без PrivateKey, PresharedKey и остального текста, без Connection; Add в правом краю полосы. Экран виден комнате. D-pad: фокус на Add (OK — добавить сервер и вернуться на Home); ↓ блок Server (остановка для чтения); ← «Home» в полосе; Back или «Home» — «Stop adding?» (F13), как TV21: связь закрыта, второй раз конфиг сам не придёт; built test/golden/goldens/tv_add_tv152_dark.png
- **TV153** `design/cross-platform/screens/T-tv-link.jsx:72` — T Android TV · Android TV · связь с устройством и добавить конфиг · B-0648 (одобрено 2026-12-06) — по Send to TV пришла ссылка сервера: блок Server, как на TV86 (B-0574) — имя, протокол, адрес, security, SNI; UUID, пароль и ключи не показаны, Connection и TLS fingerprint нет (TV66). D-pad: как TV152; built test/golden/goldens/tv_add_tv153_dark.png
- **TV154** `design/cross-platform/screens/T-tv-link.jsx:75` — T Android TV · Android TV · связь с устройством и добавить конфиг · B-0648 (одобрено 2026-12-06) — по Send to TV пришла подписка: замаскированная строка без показа и копирования, как на TV85 (B-0574); для http — жёлтая рамка и предупреждение, как там. D-pad: фокус на Add (OK — загрузка подписки, шаг 3, затем TV84); ← «Home» в полосе; Back или «Home» — «Stop adding?», как TV21; built test/golden/goldens/tv_add_tv154_dark.png
- **TV155** `design/cross-platform/screens/T-tv-link.jsx:119` — T Android TV · Android TV · связь с устройством и добавить конфиг · B-0670 (одобрено 2026-12-06) — в тексте присланного по Send to TV конфига несколько ссылок серверов: то же подтверждение, что TV152–TV154, блок Server стал списком. Над списком overline со счётом K10 «7 servers» (строка уже есть), он стоит на месте, пока список прокручивается; строка сервера — F19: имя над протоколом K8 (с меткой unencrypted у socks), справа адрес code-s, переносится по токенам и не режется. Ключей, UUID, паролей и текста ссылок нет: экран видит комната. Внизу затухание — дальше есть строки. D-pad: фокус на Add (OK — добавить все серверы и вернуться на Home); ↓ первая строка; ← «Home» в полосе; Back или «Home» — «Stop adding?», как TV21; built test/golden/goldens/tv_add_tv155_dark.png
- **TV156** `design/cross-platform/screens/T-tv-link.jsx:122` — T Android TV · Android TV · связь с устройством и добавить конфиг · B-0670 (одобрено 2026-12-06) — D-pad прошёл список до последнего сервера: каждая строка — остановка для чтения (заливка и кольцо, OK ничего не делает), список прокручивается, держа строку в фокусе над затуханием; у конца затухание уходит, счёт стоит наверху. D-pad: ↑↓ строки; ↑ с первой — Add; ← «Home» в полосе; Back или «Home» — «Stop adding?»; built test/golden/goldens/tv_add_tv156_dark.png
- **TV157** `design/cross-platform/screens/T-tv-link.jsx:129` — T Android TV · Android TV · связь с устройством и добавить конфиг · B-0675 (предложение, второй круг) — TV155 со словом защиты в строке протокола K8, на самых длинных случаях: «vless reality xhttp» у длинного имени, «trojan tls httpupgrade», «vless tls ws», «vmess tls grpc» — слово защиты в цвете протокола, транспорт в muted-fg; hysteria2 и ss без слова (защиту задаёт сам протокол); VLESS без TLS и без шифрования VLESS («Office») — без слова, с меткой unencrypted, как socks. Ни одна строка не режется: рядом с адресом (до половины ширины) строке протокола 250, самой длинной нужно 158. Правила — K8, «Защита ссылки». D-pad: как TV155; built test/golden/goldens/tv_add_tv157_dark.png
- **TV84** `design/cross-platform/screens/T-tv-link.jsx:134` — T Android TV · Android TV · связь с устройством и добавить конфиг · Подписка добавлена, шаг 4 K7 (B-0574) — две колонки как в TV63: в lead сводка K7 и замаскированный адрес подписки (без показа и копирования, всегда на виду, не фокусируются), в main блоки TV63 (Updates, Routing profile, DNS), в правом краю полосы кнопка Done (как Send на TV28). Отвергнуто: одна колонка в main с Done внизу — фокус на Done уводил сводку и адрес за верх экрана, и пульт не мог до них докрутить. D-pad: фокус на Done (OK — Home); ← «Home» в полосе; ↓ Update, ↓ Interval (←→ выбирают сразу), ↓ Routing profile (остановка для чтения), ↓ DNS; Back — Home; built test/golden/goldens/tv_add_tv84_dark.png
- **TV85** `design/cross-platform/screens/T-tv-link.jsx:142` — T Android TV · Android TV · связь с устройством и добавить конфиг · Ссылка подписки извне (B-0574) — подтверждение K7 для TV: в main замаскированная строка подписки без показа и копирования (как на TV63: копировать некуда, экран на всю комнату; для http — жёлтая рамка и предупреждение), в правом краю полосы кнопка Add. Пока экран не отрисован, ввод удерживается, чтобы случайный OK не добавил ссылку. D-pad: фокус на Add (OK — загрузка подписки); ← «Home» в полосе; Back или «Home» — закрыть без добавления; built test/golden/goldens/tv_add_tv85_dark.png
- **TV86** `design/cross-platform/screens/T-tv-link.jsx:151` — T Android TV · Android TV · связь с устройством и добавить конфиг · Ссылка сервера извне (B-0574) — подтверждение K7 для TV: в main только блок Server (без Connection и TLS fingerprint — на TV это общая настройка, TV66), как остановка для чтения при длинных полях; в правом краю полосы кнопка Add, поэтому Name и Address видны сразу с верха экрана. D-pad: фокус на Add (OK — добавить сервер и вернуться на Home); ↓ блок Server (остановка для чтения и прокрутки); ← «Home» в полосе; Back или «Home» — закрыть без добавления; built test/golden/goldens/tv_add_tv86_dark.png
- **TV22** `design/cross-platform/screens/T-tv-link.jsx:158` — T Android TV · Android TV · связь с устройством и добавить конфиг · Код закрыт (время вышло или три неверных кода) — D-pad: «New code» в фокусе (новые порт и ключ); ↑ — «Add configuration» в полосе; Back — способы; built test/golden/goldens/tv_add_tv22_dark.png
- **TV69** `design/cross-platform/screens/T-tv-link.jsx:167` — T Android TV · Android TV · связь с устройством и добавить конфиг · Нет сети (B-0551) — у TV нет адреса на Wi-Fi или Ethernet, код не открылся: на месте QR карточка TV22 с wifi_off, «No network connection» и «Connect the TV to Wi-Fi or Ethernet». Было: сразу «Connection closed». D-pad: «New code» в фокусе (OK — снова открыть, когда сеть есть; без сети — та же карточка); ↑ — «Add configuration» в полосе; Back — способы; built test/golden/goldens/tv_add_tv69_dark.png
- **TV29** `design/cross-platform/screens/T-tv-link.jsx:177` — T Android TV · Android TV · связь с устройством и добавить конфиг · Отправка отчёта — D-pad: выбирать нечего, фокус на «Diagnostics» в полосе (OK = Back, связь закрывается); телефон или компьютер принял — сам к TV30; built test/golden/goldens/tv_send_tv29_dark.png
- **TV72** `design/cross-platform/screens/T-tv-link.jsx:188` — T Android TV · Android TV · связь с устройством и добавить конфиг · Отправка идёт (B-0553) — телефон доказал код, отчёт уходит: на месте QR карточка с лоадером и «Sending to Pixel 8», строка под QR, адрес и код — 0.4, срока нет. D-pad: фокус на «Diagnostics» в полосе (OK = Back — связь закрыта, отправка брошена); принял — сам к TV30; built test/golden/goldens/tv_send_tv72_dark.png
- **TV30** `design/cross-platform/screens/T-tv-link.jsx:205` — T Android TV · Android TV · связь с устройством и добавить конфиг · Отправлено — D-pad: фокус на «Diagnostics» в полосе; OK и Back — к результату диагностики; built test/golden/goldens/tv_send_tv30_dark.png
- **TV70** `design/cross-platform/screens/T-tv-link.jsx:197` — T Android TV · Android TV · связь с устройством и добавить конфиг · Нет сети при Send (B-0551) — та же карточка, что TV69, на месте QR; что уходит, стоит слева. Так же на экранах отправки логов и маршрутов (TV33, TV36). D-pad: «New code» в фокусе; ↑ — «Diagnostics» в полосе; Back — результат диагностики; built test/golden/goldens/tv_send_tv70_dark.png
- **TV33** `design/cross-platform/screens/T-tv-link.jsx:216` — T Android TV · Android TV · связь с устройством и добавить конфиг · Отправка логов — D-pad: «Hide app names» в фокусе (OK переключает, код не меняется); ↑ — «Logs» в полосе; Back — Logs; built test/golden/goldens/tv_send_tv33_dark.png
- **TV23** `design/cross-platform/screens/T-tv-settings.jsx:9` — T Android TV · Android TV · Settings, диагностика и Info · Settings, Interface — простой список без блоков: Language и App theme со значением и ›, Reduce motion — переключатель. D-pad: ↑↓ строки; OK (или →) на Language — выбор на месте (TV24), на App theme — тоже (TV106); OK на Reduce motion переключает; ← разделы; ↑ с первой строки — навигация в lead; built test/golden/goldens/tv_settings_tv23_dark.png
- **TV93** `design/cross-platform/screens/T-tv-settings.jsx:17` — T Android TV · Android TV · Settings, диагностика и Info · Settings, Interface, Reduce motion включён — D-pad на строке Reduce motion (Меньше анимации, K40): OK переключает, Home сразу в новом виде; ↑ App theme; built test/golden/goldens/tv_settings_tv93_dark.png
- **TV119** `design/cross-platform/screens/T-tv-settings.jsx:28` — T Android TV · Android TV · Settings, диагностика и Info · Settings, Interface по K43 — без Home style (главная TV одна), строка Connect button со значением Power Comet (по умолчанию на TV); D-pad на ней, OK открывает выбор; built test/golden/goldens/tv_settings_tv119_dark.png
- **TV120** `design/cross-platform/screens/T-tv-settings.jsx:34` — T Android TV · Android TV · Settings, диагностика и Info · Connect button — виды на месте с миниатюрами, Power Comet в силе, D-pad на Glitch Dog: проход ничего не меняет, OK применяет; built test/golden/goldens/tv_settings_tv120_dark.png
- **TV24** `design/cross-platform/screens/T-tv-settings.jsx:38` — T Android TV · Android TV · Settings, диагностика и Info · OK на Language — выбор открылся на месте, в main: над ним «Interface» (куда ведут Back и ←) и заголовок; разделы в lead, Interface отмечен. D-pad: ↑↓ шесть языков (действующий отмечен радио и в фокусе при входе); OK применяет и возвращает на строку Language; Back и ← — на строку без изменений; ↑ с первого — никуда; built test/golden/goldens/tv_settings_tv24_dark.png
- **TV106** `design/cross-platform/screens/T-tv-settings.jsx:42` — T Android TV · Android TV · Settings, диагностика и Info · OK на App theme — четыре темы на месте, под «Interface» и заголовком, у каждой в начале образец её цвета (K14). D-pad: прошёл вниз на Light Rose — проход ничего не меняет, Dark в силе; OK применяет тему сразу и возвращает на строку App theme; Back и ← — без изменений; built test/golden/goldens/tv_settings_tv106_dark.png
- **TV108** `design/cross-platform/screens/T-tv-settings.jsx:69` — T Android TV · Android TV · Settings, диагностика и Info · OK на Connection mode в Connection — VPN и Proxy на месте, под «Connection» и заголовком; Proxy в силе и в фокусе. OK на VPN применяет и возвращает на строку, строка Proxy уходит из списка; Back и ← — без изменений; approved 2026-12-01 B-0593
- **TV66** `design/cross-platform/screens/T-tv-settings.jsx:62` — T Android TV · Android TV · Settings, диагностика и Info · OK на TLS fingerprint в Connection (TV42) — выбор на месте, как языка (TV24): под «Connection» и заголовком «From the server» и имена K15 при Engine Auto, строки выбора K16, действующее отмечено радио. Список длиннее колонки и уходит под её низ в затухание. Общая настройка, без выбора по провайдеру (решение человека 2026-11-23). D-pad: уровень открывается на действующем; ↑↓ по именам, список прокручивается за фокусом; OK применяет и возвращает на строку TLS fingerprint; Back и ← — на строку без изменений; built test/golden/goldens/tv_settings_tv66_dark.png
- **TV25** `design/cross-platform/screens/T-tv-settings.jsx:72` — T Android TV · Android TV · Settings, диагностика и Info · Settings, Routing — простой список без блоков и надчерт. D-pad: ↑↓ Routing mode › (выбор на месте, TV107), Ads and trackers (OK переключает), Split tunneling › (экран TV60), DNS server › (выбор на месте, TV39); ← разделы; built test/golden/goldens/tv_settings_tv25_dark.png
- **TV107** `design/cross-platform/screens/T-tv-settings.jsx:66` — T Android TV · Android TV · Settings, диагностика и Info · OK на Routing mode — два режима на месте, под «Routing» и заголовком; All through VPN в силе, D-pad на Selected only. OK применяет и возвращает на строку Routing mode — с поднятым туннелем тост K16, как TV44; Back и ← — без изменений; built test/golden/goldens/tv_settings_tv107_dark.png
- **TV39** `design/cross-platform/screens/T-tv-settings.jsx:46` — T Android TV · Android TV · Settings, диагностика и Info · OK на DNS server — выбор K19 на месте, под «Routing» и заголовком; Custom последним, свой адрес второй строкой. D-pad: ↑↓ серверы и Custom; OK на готовом применяет и возвращает на строку DNS server (с поднятым туннелем — тост, TV44); OK на Custom — оверлей набора (TV46); Back и ← — на строку без изменений; built test/golden/goldens/tv_settings_tv39_dark.png
- **TV46** `design/cross-platform/screens/T-tv-settings.jsx:50` — T Android TV · Android TV · Settings, диагностика и Info · DNS server на месте, OK на Custom, своего адреса ещё нет — оверлей набора поверх страницы: «DNS server», поле пустое с плейсхолдером, под ним строка форматов K19. D-pad: у клавиатуры. Done (или Save без клавиатуры) с адресом, что читается, выбирает Custom и возвращает на строку DNS server в Routing; на пустом — как Cancel: на строку Custom, выбор не меняется; первый Back прячет клавиатуру, второй — как Cancel; built test/golden/goldens/tv_settings_tv46_dark.png
- **TV47** `design/cross-platform/screens/T-tv-settings.jsx:56` — T Android TV · Android TV · Settings, диагностика и Info · DNS server, Done или Save с адресом, что не читается — оверлей стоит: кольцо danger и «Not a DNS server address» в строке сообщения, клавиатура на месте (после Save возвращается сама); набор снимает ошибку. Первый Back прячет клавиатуру, второй или Cancel закрывают: Custom не выбран, сохранённый адрес прежний; built test/golden/goldens/tv_settings_tv47_dark.png
- **TV60** `design/cross-platform/screens/T-tv-settings.jsx:90` — T Android TV · Android TV · Settings, диагностика и Info · Split tunneling, экран под Settings — со строки Split tunneling в Routing. В lead «Hide system apps» (чекбокс F3, включён по умолчанию, не запоминается) и под ним тип правила — строки выбора «Bypass VPN» и «Through VPN», как списки Standard; режим маршрутизации All through VPN, поэтому экран открылся на Bypass VPN. В main приложения по имени одним блоком F19 под надчертой «Choose apps», отмеченные не поднимаются; отмечены те, что в списке Bypass VPN. Twitch — в Through VPN: «Moves from Through VPN», отметить — перенести. D-pad: экран открывается на первой строке, здесь он на Spotify; ↑↓ по строкам (по одной за нажатие, удержание — автоповтор), OK ставит или снимает галочку, строка не уезжает; ← — строка lead, с которой D-pad ушёл (в первый раз — тип в силе); ↑ с первой строки — «Settings» в полосе; Back и «Settings» — на строку Split tunneling (с поднятым туннелем и правкой — TV62); built test/golden/goldens/tv_settings_tv60_dark.png
- **TV61** `design/cross-platform/screens/T-tv-settings.jsx:99` — T Android TV · Android TV · Settings, диагностика и Info · «Hide system apps» снят — D-pad на нём: список — все пакеты по имени, системные среди приложений (Chromecast built-in — то, через что идёт трансляция с телефона; запускаемых у него нет). Список начинается снова с верха. D-pad: OK — снова скрыть; ↓ — тип правила; → — первая строка списка; ↑ — «Settings» в полосе; Back — на строку Split tunneling; built test/golden/goldens/tv_settings_tv61_dark.png
- **TV67** `design/cross-platform/screens/T-tv-settings.jsx:108` — T Android TV · Android TV · Settings, диагностика и Info · ↓ с «Bypass VPN» на «Through VPN» — проход ничего не меняет: кольцо и заливка hover на «Through VPN», радио и список остаются у Bypass VPN. Отвергнуто: сегменты — стрелки по ним меняют выбор, и → к списку переключало бы тип по пути. D-pad: OK — выбрать (TV68); ↑ — «Bypass VPN», ещё ↑ — «Hide system apps»; → — первая строка списка; Back — на строку Split tunneling; built test/golden/goldens/tv_settings_tv67_dark.png
- **TV68** `design/cross-platform/screens/T-tv-settings.jsx:117` — T Android TV · Android TV · Settings, диагностика и Info · OK на «Through VPN» — радио перешло, список перечитан: те же строки в том же порядке, отмечен Twitch, а Kodi, Plex и VLC — в Bypass VPN: «Moves from Bypass VPN», отметить — перенести. Фокус остался на нажатой строке. D-pad: ↑ «Bypass VPN» (OK — вернуть); → — первая строка списка; Back — на строку Split tunneling (с поднятым туннелем и правкой — TV62); built test/golden/goldens/tv_settings_tv68_dark.png
- **TV62** `design/cross-platform/screens/T-tv-settings.jsx:126` — T Android TV · Android TV · Settings, диагностика и Info · Назад в Routing после правки списка, туннель поднят — тост K16 «Applies on next connection», фокус сразу на «Reconnect»; строка показывает новое число. Тост поднимается один раз, при выходе с экрана, а не на каждую галочку или смену типа: тост на TV забирает фокус, и каждая галочка стоила бы Back. D-pad: OK — переподключиться; Back — закрыть без переподключения; после — фокус на строке Split tunneling; built test/golden/goldens/tv_settings_tv62_dark.png
- **TV44** `design/cross-platform/screens/T-tv-settings.jsx:142` — T Android TV · Android TV · Settings, диагностика и Info · Тост K16 после Ads and trackers, туннель поднят — у низа безопасной зоны под строками простого списка. D-pad: фокус сразу на «Reconnect» в тосте, стрелки его не уводят; OK — переподключиться, тост уходит, фокус на строку Ads and trackers; Back — закрыть тост без переподключения, фокус на ту же строку. Так же после выбора на месте Routing mode и DNS server — когда он вернулся на строку; built test/golden/goldens/tv_settings_tv44_dark.png
- **TV26** `design/cross-platform/screens/T-tv-settings.jsx:157` — T Android TV · Android TV · Settings, диагностика и Info · Settings, Announcements — простой список переключателей. D-pad: ↑↓ провайдеры, OK переключает; ← разделы; approved 2026-12-01 B-0593
- **TV27** `design/cross-platform/screens/T-tv-settings.jsx:165` — T Android TV · Android TV · Settings, диагностика и Info · Settings, About — простой список: версии для чтения, без фокуса; Collect diagnostics и Open-source licences — строки с ›. D-pad: на Collect diagnostics, OK — диагностика (TV37); ↓ — Open-source licences, OK — их экран (TV40, флоу N); ← разделы; built test/golden/goldens/tv_settings_tv27_dark.png
- **TV37** `design/cross-platform/screens/T-tv-settings.jsx:194` — T Android TV · Android TV · Settings, диагностика и Info · Диагностика, шаг 1 — D-pad: ↑↓ провайдеры (OK ставит радио и переводит фокус на Run), Check addresses (OK раскрывает), Run; ↑ с первой строки — «Settings» в полосе; Back — About; built test/golden/goldens/tv_settings_tv37_dark.png
- **TV45** `design/cross-platform/screens/T-tv-settings.jsx:205` — T Android TV · Android TV · Settings, диагностика и Info · Диагностика, шаг 1, OK на адресе проверки — оверлей набора K34 над TV37: экран под scrim, панель «Check addresses» с полем в фокусе стоит на клавиатуре системы. D-pad: у клавиатуры; ← → двигают каретку, где D-pad у поля; ↑ ↓ никуда. Done записывает и закрывает, фокус — на строке этого адреса; первый Back прячет клавиатуру (TV48); built test/golden/goldens/tv_settings_tv45_dark.png
- **TV48** `design/cross-platform/screens/T-tv-settings.jsx:215` — T Android TV · Android TV · Settings, диагностика и Info · Первый Back над TV45 — клавиатуру убрала система, панель стоит с набранным и на прежнем месте, под полем Cancel и Save, фокус на Save. D-pad: ← → Cancel / Save; ↑ — поле, OK на нём возвращает клавиатуру (TV45); OK на Save записывает, как Done; Cancel и второй Back закрывают без записи — адрес остаётся прежним; фокус — на строке этого адреса; built test/golden/goldens/tv_settings_tv48_dark.png
- **TV38** `design/cross-platform/screens/T-tv-settings.jsx:227` — T Android TV · Android TV · Settings, диагностика и Info · Диагностика, шаг 2, прогон — D-pad: Stop в фокусе (OK — остановить и к результату); ← «Settings»: тоже останавливает и ведёт к результату; Back — то же; built test/golden/goldens/tv_settings_tv38_dark.png
- **TV28** `design/cross-platform/screens/T-tv-settings.jsx:241` — T Android TV · Android TV · Settings, диагностика и Info · Диагностика, шаг 3, результат — D-pad: «Send» в фокусе, OK — связь «Send to another device» (TV29); ← «Settings» в полосе; ↓ список (прокрутка); Back или «Settings» — «Discard the report?»; built test/golden/goldens/tv_settings_tv28_dark.png
- **TV31** `design/cross-platform/screens/T-tv-settings.jsx:254` — T Android TV · Android TV · Settings, диагностика и Info · Info — D-pad: строки Logs и Routing Inspector — в lead под навигацией, как разделы Settings; ↑↓ по ним, OK открывает; ↑ с Logs — навигация; карточка K22 в main не фокусируется; built test/golden/goldens/tv_info_tv31_dark.png
- **TV32** `design/cross-platform/screens/T-tv-settings.jsx:264` — T Android TV · Android TV · Settings, диагностика и Info · Logs, D-pad поднялся в полосу — D-pad: фокус на «Info» (OK = Back — на Info, фокус на строке Logs); → Send (связь, TV33); ↓ уровень (←→ Off / Errors / Info / Debug), затем строки, прокрутка. Экран открывается с фокусом на уровне; built test/golden/goldens/tv_info_tv32_dark.png
- **TV36** `design/cross-platform/screens/T-tv-settings.jsx:285` — T Android TV · Android TV · Settings, диагностика и Info · Routing Inspector — D-pad: экран открывается на вкладке исхода в силе (All); ←→ вкладки, список следует сразу; ↓ строки, прокрутка; ↑ — полоса: «Info», → Send (связь с «Hide app names», как TV33); Back — Info; built test/golden/goldens/tv_info_tv36_dark.png
- **TV76** `design/cross-platform/screens/T-tv-inspector.jsx:53` — T Android TV · Android TV · Routing Inspector, запись · Routing Inspector до первой записи (B-0577) — Start recording уже у конца строки вкладок, как в TV78, список — шапка и «Nothing recorded»; вкладки и Send выключены. D-pad: фокус на Start recording в строке вкладок (единственная остановка); ↑ — «Info» в полосе; Back — Info; built test/golden/goldens/tv_info_tv76_dark.png
- **TV77** `design/cross-platform/screens/T-tv-inspector.jsx:54` — T Android TV · Android TV · Routing Inspector, запись · Запись идёт — у конца строки вкладок точка, «4:48 left» и Stop, список наполняется. D-pad: фокус на Stop (встал на место Start); ← вкладки исходов; ↑ — Send в полосе; ↓ строки; Home на пульте — запись идёт дальше; built test/golden/goldens/tv_info_tv77_dark.png
- **TV78** `design/cross-platform/screens/T-tv-inspector.jsx:55` — T Android TV · Android TV · Routing Inspector, запись · Запись остановлена — «1,284 routes» и Start recording у конца строки вкладок; новая запись пишет в тот же буфер. D-pad: кончилась при открытом экране — фокус на Start recording (на месте Stop); ↑ — Send (связь с «Hide app names», как TV33); Back — Info; built test/golden/goldens/tv_info_tv78_dark.png
- **TV79** `design/cross-platform/screens/T-tv-inspector.jsx:56` — T Android TV · Android TV · Routing Inspector, запись · Вернулись из другого приложения во время записи — список полон трафиком видео и мессенджера, вид у конца, «2:31 left». D-pad: фокус там, где был, — на Stop; Back — Info; built test/golden/goldens/tv_info_tv79_dark.png
- **TV80** `design/cross-platform/screens/T-tv-inspector.jsx:57` — T Android TV · Android TV · Routing Inspector, запись · Info во время записи — у строки Routing Inspector вторая строка: точка и «2:31 left»; вне приложения на TV знака нет. D-pad: фокус на Routing Inspector, OK открывает экран записи (TV79); ↑ с Logs — навигация; built test/golden/goldens/tv_info_tv80_dark.png
- **TV104** `design/cross-platform/screens/T-tv-focus.jsx:7` — T Android TV · Android TV · фокус у краёв колонки · Фокус у левого края main — десять подписок, D-pad на Auto, первой плитке: кольцо 2 вплотную, плитка выросла до 1.04 и вышла в зазор к lead на 5.4 из 6 запаса ряда — кольцо целое. Под полкой пул Auto, как в TV13. D-pad: ← маскот; → Favourites; ↓ строка Auto; built test/golden/goldens/tv_home_tv104_dark.png
- **TV105** `design/cross-platform/screens/T-tv-focus.jsx:12` — T Android TV · Android TV · фокус у краёв колонки · Фокус у правого края main — та же полка у конца, D-pad на Add, последней плитке: ряд остановился, правый край Add — на краю main, клип ряда уходит дальше к краю экрана, кольцо целое. Под полкой — серверы плитки, открытой последней, как в TV35. D-pad: ← Northern Lights Secure Network; OK — способы добавить (TV18); ↑ навигация; built test/golden/goldens/tv_home_tv105_dark.png
- **TB1** `design/cross-platform/screens/B-tablet-layout.jsx:19` — B Планшет · Планшет · Home, альбомный · Home, не подключено — тап по маскоту подключает; тап по плитке открывает её серверы; тап по строке выбирает сервер; свайп по полке листает её; built test/golden/goldens/tablet_home_tb1_dark.png
- **TB2** `design/cross-platform/screens/B-tablet-layout.jsx:26` — B Планшет · Планшет · Home, альбомный · Home, подключено — Auto выбран (surface3), Amsterdam 1 — узел туннеля («Connected»); у колокольчика точка непрочитанного; built test/golden/goldens/tablet_home_tb2_dark.png
- **TB3** `design/cross-platform/screens/B-tablet-layout.jsx:33` — B Планшет · Планшет · Home, альбомный · Тап по Germany в столбце стран — список уехал к Germany, столбец стоит; страна в виде — surface3; approved 2026-12-01 B-0477
- **TB4** `design/cross-platform/screens/B-tablet-layout.jsx:41` — B Планшет · Планшет · Home, альбомный · Плитка Favourites — под головой закреплён Auto избранного, как у провайдера, без подписи стратегии (тап выбирает его); ниже избранное всех провайдеров, второй строкой провайдер и протокол; тап по ★ снимает; без столбца стран и ⋮; approved 2026-12-03 B-0646
- **TB5** `design/cross-platform/screens/B-tablet-layout.jsx:55` — B Планшет · Планшет · Home, альбомный · Плитка Auto — строка Auto по всем провайдерам, справа от неё кнопки Update all и Ping all, и раскрытая строка «left out»; approved 2026-12-01 B-0477
- **TB6** `design/cross-platform/screens/B-tablet-layout.jsx:73` — B Планшет · Планшет · Home, альбомный · Долгое нажатие на Amsterdam 2 — строка pressed, под ней меню F18: Remove from favourites, Check ping; у своего сервера ещё Rename, Share, Send to TV и Delete; built test/golden/goldens/tablet_home_tb6_dark.png
- **TB7** `design/cross-platform/screens/B-tablet-layout.jsx:80` — B Планшет · Планшет · Home, альбомный · Ping all идёт — лоадер в кнопке и в слоте пинга у ещё не измеренных; порядок строк не меняется; approved 2026-12-01 B-0477
- **TB8** `design/cross-platform/screens/B-tablet-layout.jsx:90` — B Планшет · Планшет · Home, альбомный · Десять подписок, полка под пальцем — ряд уехал на две с половиной плитки, срезанные плитки по обе стороны, бегунок виден, пока ряд едет; Example VPN (открыта) ушла влево наполовину; approved 2026-12-01 B-0477
- **TB9** `design/cross-platform/screens/B-tablet-layout.jsx:97` — B Планшет · Планшет · Home, альбомный · Серверов нет — маскот 60 % и не нажимается, пустое состояние K3 с «Add configuration» в main, полки нет; built test/golden/goldens/tablet_home_tb9_dark.png
- **TB10** `design/cross-platform/screens/B-tablet-layout.jsx:106` — B Планшет · Планшет · Home, альбомный · ⋮ провайдера в голове — меню F18 K10: Account, Support, Details, Send to TV, Delete; то же — долгим нажатием на плитку; approved 2026-12-01 B-0477
- **TB20** `design/cross-platform/screens/B-tablet-layout.jsx:197` — B Планшет · Планшет · Home, Power Comet и Меньше анимации · Power Comet и Меньше анимации, Home, не подключено — тап по кнопке питания подключает; логотип в полосе неподвижен; built test/golden/goldens/tablet_home_tb20_dark.png
- **TB21** `design/cross-platform/screens/B-tablet-layout.jsx:207` — B Планшет · Планшет · Home, Power Comet и Меньше анимации · Power Comet и Меньше анимации, Home, подключение — контур и знак жёлтые, ничего не движется; тап заблокирован; built test/golden/goldens/tablet_home_tb21_dark.png
- **TB22** `design/cross-platform/screens/B-tablet-layout.jsx:217` — B Планшет · Планшет · Home, Power Comet и Меньше анимации · Power Comet и Меньше анимации, Home, подключено — тап по кнопке отключает; built test/golden/goldens/tablet_home_tb22_dark.png
- **TB23** `design/cross-platform/screens/B-tablet-layout.jsx:227` — B Планшет · Планшет · Home, Power Comet и Меньше анимации · Power Comet и Меньше анимации, Home, ошибка — тап по кнопке повторяет; built test/golden/goldens/tablet_home_tb23_dark.png
- **TB26** `design/cross-platform/screens/B-tablet-layout.jsx:239` — B Планшет · Планшет · Home, Меньше анимации · Меньше анимации, Home, не подключено — маскот неподвижен; тап по маскоту подключает; логотип в полосе неподвижен; built test/golden/goldens/tablet_home_tb26_dark.png
- **TB27** `design/cross-platform/screens/B-tablet-layout.jsx:247` — B Планшет · Планшет · Home, Меньше анимации · Меньше анимации, Home, подключение — четыре полосы лоадера во весь рост, ничего не движется; тап заблокирован; built test/golden/goldens/tablet_home_tb27_dark.png
- **TB28** `design/cross-platform/screens/B-tablet-layout.jsx:255` — B Планшет · Планшет · Home, Меньше анимации · Меньше анимации, Home, подключено — пёс на одном кадре своего глитча; тап отключает; built test/golden/goldens/tablet_home_tb28_dark.png
- **TB29** `design/cross-platform/screens/B-tablet-layout.jsx:263` — B Планшет · Планшет · Home, Меньше анимации · Меньше анимации, Home, ошибка — маскот RETRY неподвижен; тап повторяет; built test/golden/goldens/tablet_home_tb29_dark.png
- **TB30** `design/cross-platform/screens/B-tablet-layout.jsx:274` — B Планшет · Планшет · Home, связь потеряна · Переподключение, Home — маскот в виде подключения (жёлтый пёс, лоадер), под ним «Reconnecting», Amsterdam 1, таймер muted-fg, трафика нет; тап отключает и прекращает попытки; built test/golden/goldens/link_lost_home_tb30_dark.png
- **TB31** `design/cross-platform/screens/B-tablet-layout.jsx:280` — B Планшет · Планшет · Home, связь потеряна · Переподключение, Home, Меньше анимации — маскот неподвижен, четыре полосы лоадера во весь рост; тап отключает; built test/golden/goldens/link_lost_home_tb31_dark.png
- **TB32** `design/cross-platform/screens/B-tablet-layout.jsx:288` — B Планшет · Планшет · Home, связь потеряна · Переподключение, Home, Power Comet — закрытый жёлтый контур и знак; тап отключает; built test/golden/goldens/link_lost_home_tb32_dark.png
- **TB33** `design/cross-platform/screens/B-tablet-layout.jsx:296` — B Планшет · Планшет · Home, связь потеряна · Переподключение, Home, Power Comet и Меньше анимации — та же кнопка, логотип в полосе неподвижен; тап отключает; built test/golden/goldens/link_lost_home_tb33_dark.png
- **TB11** `design/cross-platform/screens/B-tablet-layout.jsx:113` — B Планшет · Планшет · Settings, Info и контейнеры · Settings › Interface — разделы в lead (тап выбирает), блок INTERFACE телефона в колонке 640; built test/golden/goldens/tablet_settings_tb11_dark.png
- **TB12** `design/cross-platform/screens/B-tablet-layout.jsx:119` — B Планшет · Планшет · Settings, Info и контейнеры · Settings › Routing, Standard — экран Routing телефона разделом; колонка прокручивается сама; approved 2026-12-01 B-0477
- **TB13** `design/cross-platform/screens/B-tablet-layout.jsx:126` — B Планшет · Планшет · Settings, Info и контейнеры · Language — выбор в drawer справа, пункты F18 по 48, текущий с check; × , скрим или back закрывают; built test/golden/goldens/tablet_settings_tb13_dark.png
- **TB14** `design/cross-platform/screens/B-tablet-layout.jsx:141` — B Планшет · Планшет · Settings, Info и контейнеры · Info › Logs — карточка K22 в lead; вкладки и справа пауза, Clear, Share; уровень и поиск одной строкой; строки телефона во всю ширину, тап открывает детали в drawer; built test/golden/goldens/tablet_info_tb14_dark.png
- **TB15** `design/cross-platform/screens/B-tablet-layout.jsx:169` — B Планшет · Планшет · Settings, Info и контейнеры · Add configuration с клавиатурой — ссылка вставлена и прочитана (K7, шаг 2.2), drawer кончается над клавиатурой: заголовок, поле и Paste видны; built test/golden/goldens/tablet_add_tb15_dark.png
- **TB24** `design/cross-platform/screens/B-tablet-layout.jsx:153` — B Планшет · Планшет · Settings, Info и контейнеры · Info › Routing Inspector, запись идёт — на конце строки вкладок, где у Logs пауза, Clear и Share: «4:12 left» и Stop, затем Clear и Share; под ними вкладки исхода и поиск одной строкой; строки телефона во всю ширину, тап открывает детали в drawer; built test/golden/goldens/tablet_info_tb24_dark.png
- **TB16** `design/cross-platform/screens/B-tablet-layout.jsx:184` — B Планшет · Планшет · портрет · Портрет 800 × 1280 — оболочка телефона: шапка, маскот и K9, колонка 500 с кнопкой сервера и статусом подписки, F5 внизу; built test/golden/goldens/tablet_portrait_tb16_dark.png
- **TB17** `design/cross-platform/screens/B-tablet-layout.jsx:188` — B Планшет · Планшет · малый альбомный · Альбомный 960 × 600 — lead 240, маскот D 168, страны 160; в списке Auto и около четырёх серверов; built test/golden/goldens/tablet_home_tb17_dark.png
- **TB25** `design/cross-platform/screens/B-tablet-layout.jsx:161` — B Планшет · Планшет · малый альбомный · Routing Inspector, 960 × 600, по-русски — самая длинная строка: запись остановлена, «1 284 маршрута» и «Начать запись», Clear и Share; строка вкладок влезает с запасом около 16 (по-немецки — около 30); по-русски только строка вкладок и тулбар, как в IP12; built test/golden/goldens/tablet_info_tb25_dark.png
- **HS1** `design/cross-platform/screens/H-desktop-hotspot.jsx:25` — H Точка доступа Wi-Fi · Desktop · simple · Работает, устройства в сети; built test/golden/goldens/hotspot_running_simple_dark.png
- **HS2** `design/cross-platform/screens/H-desktop-hotspot.jsx:30` — H Точка доступа Wi-Fi · Desktop · simple · Работает, никого; built test/golden/goldens/hotspot_nobody_simple_dark.png
- **HS3** `design/cross-platform/screens/H-desktop-hotspot.jsx:35` — H Точка доступа Wi-Fi · Desktop · simple · Работает, VPN отключён; built test/golden/goldens/hotspot_vpn_off_blocked_simple_dark.png
- **HS4** `design/cross-platform/screens/H-desktop-hotspot.jsx:40` — H Точка доступа Wi-Fi · Desktop · simple · Запускается; built test/golden/goldens/hotspot_starting_simple_dark.png
- **HS5** `design/cross-platform/screens/H-desktop-hotspot.jsx:45` — H Точка доступа Wi-Fi · Desktop · simple · Не запустилась; built test/golden/goldens/hotspot_failed_reason_simple_dark.png
- **HS6** `design/cross-platform/screens/H-desktop-hotspot.jsx:50` — H Точка доступа Wi-Fi · Desktop · simple · Сеть: панель; built test/golden/goldens/hotspot_network_panel_simple_dark.png
- **HS7** `design/cross-platform/screens/H-desktop-hotspot.jsx:55` — H Точка доступа Wi-Fi · Desktop · simple · Поделиться Wi-Fi; unmarked
- **HP1** `design/cross-platform/screens/H-desktop-hotspot.jsx:60` — H Точка доступа Wi-Fi · Desktop · advanced · Работает, устройства в сети; built test/golden/goldens/hotspot_running_advanced_dark.png
- **HP2** `design/cross-platform/screens/H-desktop-hotspot.jsx:65` — H Точка доступа Wi-Fi · Desktop · advanced · Сеть: панель; built test/golden/goldens/hotspot_network_panel_short_password_advanced_dark.png
- **LM1** `design/cross-platform/screens/L-play-home.jsx:6` — L Главная с Play · Главная с Play · телефон · Не подключено — тап по Play подключает к Amsterdam 1 (выбран, surface3); тап по имени провайдера в голове открывает шторку провайдеров; тап по строке выбирает сервер; тап по стране в полосе прокручивает список; built test/golden/goldens/play_home_lm1_dark.png
- **LM2** `design/cross-platform/screens/L-play-home.jsx:7` — L Главная с Play · Главная с Play · телефон · Подключение — контур и знак stop жёлтые; тап отменяет попытку (q53, B-0610); ничего не движется; built test/golden/goldens/play_home_lm2_dark.png
- **LM3** `design/cross-platform/screens/L-play-home.jsx:8` — L Главная с Play · Главная с Play · телефон · Подключено — статус «Connected», время и трафик вверху; контур и stop зелёные — тап отключает; у Amsterdam 1 «Connected» вместо протокола; built test/golden/goldens/play_home_lm3_dark.png
- **LM4** `design/cross-platform/screens/L-play-home.jsx:9` — L Главная с Play · Главная с Play · телефон · Ошибка — статус «Error» в danger, контур красный с разрывом справа сверху, знак play — тап повторяет; built test/golden/goldens/play_home_lm4_dark.png
- **LM23** `design/cross-platform/screens/L-play-home.jsx:39` — L Главная с Play · Главная с Play · телефон · Отключение — контур жёлтый, знак play: он уже говорит, что будет дальше; тап не принимается; статус «Disconnecting»; built test/golden/goldens/play_home_lm23_dark.png
- **LM24** `design/cross-platform/screens/L-play-home.jsx:40` — L Главная с Play · Главная с Play · телефон · Переподключение после обрыва — жёлтый контур и stop, тап прекращает попытки; статус «Reconnecting», время сессии в muted-fg; built test/golden/goldens/play_home_lm24_dark.png
- **LM5** `design/cross-platform/screens/L-play-home.jsx:10` — L Главная с Play · Главная с Play · телефон · Старт до первого статуса ядра — «Collecting information», сохранённый выбор назван; Play 0.4 и не нажимается; built test/golden/goldens/play_home_lm5_dark.png
- **LM6** `design/cross-platform/screens/L-play-home.jsx:11` — L Главная с Play · Главная с Play · телефон · Серверов нет — блока статуса нет, пустое состояние K3 с «Add configuration» по центру; Play 0.4; built test/golden/goldens/play_home_lm6_dark.png
- **LM7** `design/cross-platform/screens/L-play-home.jsx:12` — L Главная с Play · Главная с Play · телефон · Список прокручен в Germany — голова, поиск и Auto ушли вверх; полоса стран стоит под статусом и отмечает Germany; built test/golden/goldens/play_home_lm7_dark.png
- **LM8** `design/cross-platform/screens/L-play-home.jsx:13` — L Главная с Play · Главная с Play · телефон · Долгое нажатие на Amsterdam 2 — строка pressed, под ней меню F18: Remove from favourites, Check ping; built test/golden/goldens/play_home_lm8_dark.png
- **LM10** `design/cross-platform/screens/L-play-home.jsx:17` — L Главная с Play · Главная с Play · телефон · Settings › Interface — строка «Server list on Home» включена (слова — заглушки); на вкладке Settings Play стоит в панели так же; approved 2026-12-01 B-0605
- **LM11** `design/cross-platform/screens/L-play-home.jsx:21` — L Главная с Play · Главная с Play · телефон · Меньше анимации, подключение — логотип в шапке неподвижен; Play такой же, как без режима: в нём ничего не движется; built test/golden/goldens/play_home_lm11_dark.png
- **LM26** `design/cross-platform/screens/L-play-home.jsx:66` — L Главная с Play · Главная с Play · телефон · Подключение — палец на Play: контур шире на 2, кольцо divider 3; отпустил — попытка остановлена, знак морфится в play (B-0610, B-0619); approved 2026-12-03 B-0610
- **LM14** `design/cross-platform/screens/L-play-home.jsx:28` — L Главная с Play · Главная с Play · телефон 360 — провайдер и поиск · 360 — имя провайдера в голове со стрелкой открывает шторку; под головой поиск внутри этого провайдера; built test/golden/goldens/play_home_lm14_dark.png
- **LM15** `design/cross-platform/screens/L-play-home.jsx:29` — L Главная с Play · Главная с Play · телефон 360 — провайдер и поиск · 360 — шторка «Choose a provider»: вверху поиск K10 по всем серверам, под ним строки выбора K10 с радио, мета под именем; тап показывает провайдера и закрывает шторку; built test/golden/goldens/play_home_lm15_dark.png
- **LM20** `design/cross-platform/screens/L-play-home.jsx:33` — L Главная с Play · Главная с Play · телефон 360 — провайдер и поиск · Поиск внутри провайдера — «Amst»: Auto и полоса стран уступили место результатам, строки K11 по пингу; Amsterdam 1 выбран (surface3); клавиатура опущена (Done); built test/golden/goldens/play_home_lm20_dark.png
- **LM21** `design/cross-platform/screens/L-play-home.jsx:34` — L Главная с Play · Главная с Play · телефон 360 — провайдер и поиск · Поиск внутри провайдера, ничего не найдено — «Tokyo»: заголовок K3 «No servers found» посередине места результатов; built test/golden/goldens/play_home_lm21_dark.png
- **LM22** `design/cross-platform/screens/L-play-home.jsx:35` — L Главная с Play · Главная с Play · телефон 360 — провайдер и поиск · Шторка провайдеров, поиск K10 по всем серверам — «United»: провайдеры уступили место результатам под заголовками стран, во второй строке провайдер и протокол; тап выбирает сервер, показывает его провайдера и закрывает шторку; built test/golden/goldens/play_home_lm22_dark.png
- **LM9** `design/cross-platform/screens/L-play-home.jsx:14` — L Главная с Play · Главная с Play · узкий телефон · Узкий экран, 300 (телефон 360 при самом крупном размере экрана) — Play над панелью у правого края; строки держат ★; built test/golden/goldens/play_home_lm9_dark.png
- **LM25** `design/cross-platform/screens/L-play-home.jsx:41` — L Главная с Play · Главная с Play · узкий телефон · Узкий экран 300, подключено — Stop парит над панелью у правого края: зелёный контур, зелёный квадрат; built test/golden/goldens/play_home_lm25_dark.png
- **LS1** `design/cross-platform/screens/L-play-home.jsx:43` — L Главная с Play · Главная с Play · desktop Standard · Desktop Standard, не подключено — Play в начале блока статуса; слева поиск и дерево провайдеров, страны Example VPN под ним; клик по Play подключает к Amsterdam 1; built test/golden/goldens/play_home_ls1_dark.png
- **LS10** `design/cross-platform/screens/L-play-home.jsx:60` — L Главная с Play · Главная с Play · desktop Standard · Desktop Standard, подключение — Play в голове: жёлтый контур и stop; клик отменяет попытку; built test/golden/goldens/play_home_ls10_dark.png
- **LS2** `design/cross-platform/screens/L-play-home.jsx:44` — L Главная с Play · Главная с Play · desktop Standard · Desktop Standard, подключено — курсор над Amsterdam 3: строка surface2, ★ и пинг этого сервера видны; полоса K4 со временем сессии внизу; built test/golden/goldens/play_home_ls2_dark.png
- **LS11** `design/cross-platform/screens/L-play-home.jsx:61` — L Главная с Play · Главная с Play · desktop Standard · Desktop Standard, ошибка — фокус клавиатуры на Play: кольцо F1 снаружи, разрыв контура справа сверху; Enter повторяет; built test/golden/goldens/play_home_ls11_dark.png
- **LS4** `design/cross-platform/screens/L-play-home.jsx:57` — L Главная с Play · Главная с Play · desktop Standard · Desktop Standard, подключено — курсор над SecureNet VPN в дереве (surface2); клик открывает его серверы справа и его страны под ним; built test/golden/goldens/play_home_ls4_dark.png
- **LS8** `design/cross-platform/screens/L-play-home.jsx:58` — L Главная с Play · Главная с Play · desktop Standard · Поиск по всем серверам — Ctrl+F поставил каретку, «United»: результаты на месте серверов, под заголовками стран, во второй строке провайдер и протокол; ветка Example VPN свёрнута; курсор над London 4: ★ и пинг; built test/golden/goldens/play_home_ls8_dark.png
- **LS9** `design/cross-platform/screens/L-play-home.jsx:59` — L Главная с Play · Главная с Play · desktop Standard · Ничего не найдено — «Tokyo»: заголовок K3 «No servers found» посередине места серверов; Esc очищает поиск; built test/golden/goldens/play_home_ls9_dark.png
- **LS3** `design/cross-platform/screens/L-play-home.jsx:47` — L Главная с Play · Главная с Play · desktop Standard · Desktop Standard, Settings › General — строка «Server list on Home» включена, после Reduce motion; approved 2026-12-01 B-0605
- **LS12** `design/cross-platform/screens/L-play-home.jsx:65` — L Главная с Play · Главная с Play · desktop Standard · Desktop Standard, подключение — курсор на Play: контур шире на 1, кольцо divider 2; клик останавливает попытку, подсказка «Cancel connection» (B-0610); approved 2026-12-03 B-0610
- **LB1** `design/cross-platform/screens/L-play-home.jsx:69` — L Главная с Play · Главная с Play · планшет, портрет · Планшет, портрет 800 × 1280, подключено — во всю ширину в полях 24: провайдер в голове, Update и Ping all словами, поиск, Auto; страны столбцом 200 рядом с серверами, столбец и список прокручиваются каждый сам; панель с Play по центру. Одобрено (q60): строке хватает ширины на имя, пинг, ★ и pulse без пустоты посередине; built test/golden/goldens/play_home_lb1_dark.png
- **OM1** `design/cross-platform/screens/O-phone-first-run.jsx:7` — O Первый запуск и разрешения · Первый запуск · телефон · Add servers, ничего не добавлено — маскот в покое, как на пустой Home; тап по строке открывает K7 (Paste) или сканер F20; действие Skip; built test/golden/goldens/first_run_om1_dark.png
- **OM2** `design/cross-platform/screens/O-phone-first-run.jsx:8` — O Первый запуск и разрешения · Первый запуск · телефон · Add servers, Example VPN добавлен через K7 — блок с 19 серверами и галочкой над строками; действие Next; built test/golden/goldens/first_run_om2_dark.png
- **OM3** `design/cross-platform/screens/O-phone-first-run.jsx:9` — O Первый запуск и разрешения · Первый запуск · телефон · Home style — Button выбран (кольцо picked), List рядом; ← назад к Add servers; Next; built test/golden/goldens/first_run_om3_dark.png
- **OM4** `design/cross-platform/screens/O-phone-first-run.jsx:10` — O Первый запуск и разрешения · Первый запуск · телефон · Settings mode — Standard выбран; Done закрывает шаги и открывает Home; built test/golden/goldens/first_run_om4_dark.png
- **OM5** `design/cross-platform/screens/O-phone-first-run.jsx:11` — O Первый запуск и разрешения · Первый запуск · телефон · Запуск по ссылке импорта провайдера — после Done в K7 шаги начинаются с Home style, один из двух; built test/golden/goldens/first_run_om5_dark.png
- **OM6** `design/cross-platform/screens/O-phone-first-run.jsx:14` — O Первый запуск и разрешения · Раскрытие VPN · телефон · Раскрытие VPN при первом Connect — свой экран, два факта строками: трафик через выбранный сервер, никакой телеметрии; Continue — системный диалог, Not now — назад на Home; built test/golden/goldens/permission_vpn_disclosure_mobile_dark.png
- **OM9** `design/cross-platform/screens/O-phone-first-run.jsx:15` — O Первый запуск и разрешения · Раскрытие VPN · телефон · Системный диалог Android после Continue — «Connection request», Cancel и OK; это экран системы, не приложения; approved 2026-12-03 B-0611
- **OM10** `design/cross-platform/screens/O-phone-first-run.jsx:27` — O Первый запуск и разрешения · Уведомления · телефон · Первое Connected — экран «Notifications» того же вида, что раскрытие: статус подключения, объявления, окончание подписки и обновления; миниатюра — статус и группа уведомлений приложения; Continue — запрос Android, Not now закрывает; built test/golden/goldens/permission_notifications_mobile_dark.png
- **OM11** `design/cross-platform/screens/O-phone-first-run.jsx:28` — O Первый запуск и разрешения · Уведомления · телефон · Системный запрос Android 13+ после Continue — Allow и Don't allow; approved 2026-12-03 B-0611
- **OM12** `design/cross-platform/screens/O-phone-first-run.jsx:36` — O Первый запуск и разрешения · Уведомления · телефон · После отказа, первое Connected следующей сессии — тот же экран «Notifications», выход Don't ask again; больше приложение само не спросит; built test/golden/goldens/permission_notifications_again_mobile_dark.png
- **OM13** `design/cross-platform/screens/O-phone-first-run.jsx:37` — O Первый запуск и разрешения · Уведомления · телефон · Settings › Connection — первой строкой Status notification: Off, ↗ открывает настройки уведомлений приложения в Android; approved 2026-12-03 B-0611
- **OS1** `design/cross-platform/screens/O-desktop-first-run.jsx:4` — O Первый запуск и разрешения · Первый запуск · desktop · Desktop, Add servers — в окне без rail, колонка 560; без камеры одна строка Paste link or config; действие Skip справа; built test/golden/goldens/first_run_os1_dark.png
- **OS2** `design/cross-platform/screens/O-desktop-first-run.jsx:5` — O Первый запуск и разрешения · Первый запуск · desktop · Desktop, Home style — Button, List и Table, курсор над List (surface2); Back слева, Next справа; built test/golden/goldens/first_run_os2_dark.png
- **OS3** `design/cross-platform/screens/O-desktop-first-run.jsx:6` — O Первый запуск и разрешения · Первый запуск · desktop · Desktop, Settings mode — Standard выбран; Done; built test/golden/goldens/first_run_os3_dark.png
- **OB1** `design/cross-platform/screens/O-tablet-first-run.jsx:5` — O Первый запуск и разрешения · Первый запуск и разрешения · планшет · Планшет, Add servers — колонка 480 по центру экрана, плотность касания; built test/golden/goldens/first_run_ob1_dark.png
- **OB2** `design/cross-platform/screens/O-tablet-first-run.jsx:6` — O Первый запуск и разрешения · Первый запуск и разрешения · планшет · Планшет, Home style — List выбран; миниатюры телефона, как в Settings планшета (K43); built test/golden/goldens/first_run_ob2_dark.png
- **OB3** `design/cross-platform/screens/O-tablet-first-run.jsx:7` — O Первый запуск и разрешения · Первый запуск и разрешения · планшет · Планшет, раскрытие VPN — экран телефона в колонке 480; built test/golden/goldens/permission_vpn_disclosure_tablet_dark.png
- **OB4** `design/cross-platform/screens/O-tablet-first-run.jsx:8` — O Первый запуск и разрешения · Первый запуск и разрешения · планшет · Планшет, первое Connected — экран «Notifications», экран телефона в колонке 480; approved 2026-12-04 B-0651
- **TV128** `design/cross-platform/screens/O-tv-first-run.jsx:5` — O Первый запуск и разрешения · Первый запуск и раскрытие VPN · Android TV · TV, первый запуск — один шаг Add servers: экран связи K34 уже слушает; фокус на Other ways (TV18); ↑ — Skip на пустой Home; built test/golden/goldens/first_run_tv128_dark.png
- **TV129** `design/cross-platform/screens/O-tv-first-run.jsx:6` — O Первый запуск и разрешения · Первый запуск и раскрытие VPN · Android TV · TV, раскрытие VPN при первом Connect — фокус на Continue; Back и Not now — назад на Home без согласия; built test/golden/goldens/permission_vpn_disclosure_tv_dark.png
- **VM1** `design/cross-platform/screens/V-phone-update.jsx:21` — V Обновления приложения · Окно · телефон · Окно над Home — сборка GitHub: Update скачивает 31 MB, затем установщик Android; built test/golden/goldens/app_update_self_offer_mobile_dark.png
- **VM2** `design/cross-platform/screens/V-phone-update.jsx:22` — V Обновления приложения · Окно · телефон · Окно над Home — установка из Play: Update открывает Play; built test/golden/goldens/app_update_window_mobile_dark.png
- **VM3** `design/cross-platform/screens/V-phone-update.jsx:23` — V Обновления приложения · Окно · телефон · Исправление безопасности — тон warning и предупреждение F5; built test/golden/goldens/app_update_window_security_dark.png
- **VM13** `design/cross-platform/screens/V-phone-update.jsx:33` — V Обновления приложения · Самообновление · телефон · Первое обновление — шаг окна: разрешить установку из Glitch, Open settings; built test/golden/goldens/app_update_self_allow_mobile_dark.png
- **VM14** `design/cross-platform/screens/V-phone-update.jsx:38` — V Обновления приложения · Самообновление · телефон · Android — Install unknown apps для Glitch, Allow from this source включён; approved 2026-12-04 B-0149
- **VM15** `design/cross-platform/screens/V-phone-update.jsx:39` — V Обновления приложения · Самообновление · телефон · Загрузка — полоса K17 12 / 31 MB, Cancel, Update disabled; built test/golden/goldens/app_update_self_downloading_mobile_dark.png
- **VM16** `design/cross-platform/screens/V-phone-update.jsx:40` — V Обновления приложения · Самообновление · телефон · Скачано и сверено — установщик Android поверх окна; у окна Install, VPN прервётся и подключится сам; built test/golden/goldens/app_update_self_install_mobile_dark.png
- **VM17** `design/cross-platform/screens/V-phone-update.jsx:46` — V Обновления приложения · Самообновление · телефон · Сбой — нет соединения, Try again; built test/golden/goldens/app_update_self_network_mobile_dark.png
- **VM18** `design/cross-platform/screens/V-phone-update.jsx:47` — V Обновления приложения · Самообновление · телефон · Сбой — файл повреждён, удалён, Try again; built test/golden/goldens/app_update_self_damaged_mobile_dark.png
- **VM19** `design/cross-platform/screens/V-phone-update.jsx:48` — V Обновления приложения · Самообновление · телефон · Сбой — Android не установил, Open release; built test/golden/goldens/app_update_self_refused_mobile_dark.png
- **VM4** `design/cross-platform/screens/V-phone-update.jsx:24` — V Обновления приложения · About · телефон · About — App updates первой строкой: Up to date; built test/golden/goldens/app_update_row_up_to_date_mobile_dark.png
- **VM5** `design/cross-platform/screens/V-phone-update.jsx:25` — V Обновления приложения · About · телефон · About — Checking…, Check now disabled; built test/golden/goldens/app_update_row_checking_mobile_dark.png
- **VM6** `design/cross-platform/screens/V-phone-update.jsx:26` — V Обновления приложения · About · телефон · About — Check now нашёл 1.4.0: окно сразу поверх; built test/golden/goldens/app_update_row_available_mobile_dark.png
- **VM7** `design/cross-platform/screens/V-phone-update.jsx:27` — V Обновления приложения · About · телефон · About — после Later: 1.4.0 is available, What's new; built test/golden/goldens/app_update_row_available_mobile_dark.png
- **VM8** `design/cross-platform/screens/V-phone-update.jsx:28` — V Обновления приложения · About · телефон · About — Couldn't reach GitHub, Check now повторяет; built test/golden/goldens/app_update_row_failed_mobile_dark.png
- **VM9** `design/cross-platform/screens/V-phone-update.jsx:29` — V Обновления приложения · About · телефон · About — проверка выключена в Notifications: Automatic checks off; built test/golden/goldens/app_update_row_off_mobile_dark.png
- **VM10** `design/cross-platform/screens/V-phone-update.jsx:30` — V Обновления приложения · Заметки · телефон · Заметок нет — окно без абзацев; built test/golden/goldens/app_update_window_no_notes_dark.png
- **VM11** `design/cross-platform/screens/V-phone-update.jsx:31` — V Обновления приложения · Заметки · телефон · Заметки у бюджета 400 — немецкий, пять абзацев; approved 2026-12-04 B-0149
- **VM12** `design/cross-platform/screens/V-phone-update.jsx:32` — V Обновления приложения · Заметки · телефон · Нет заметок на языке приложения — русское окно, английские заметки; built test/golden/goldens/app_update_window_english_notes_dark.png
- **VS1** `design/cross-platform/screens/V-desktop-update.jsx:5` — V Обновления приложения · Desktop · simple · Desktop — окно над главной, установщик Windows; built test/golden/goldens/app_update_window_simple_dark.png
- **VS2** `design/cross-platform/screens/V-desktop-update.jsx:6` — V Обновления приложения · Desktop · simple · Desktop — исправление безопасности; approved 2026-12-04 B-0149
- **VS3** `design/cross-platform/screens/V-desktop-update.jsx:7` — V Обновления приложения · Desktop · simple · Desktop — About, App updates первой строкой: Up to date; approved 2026-12-04 B-0149
- **VS4** `design/cross-platform/screens/V-desktop-update.jsx:12` — V Обновления приложения · Desktop · simple · Desktop — About, 1.4.1 fixes a security issue; approved 2026-12-04 B-0149
- **VB1** `design/cross-platform/screens/V-tablet-update.jsx:5` — V Обновления приложения · Планшет · Планшет — окно 358 по центру над Home, из Play; built test/golden/goldens/app_update_window_tablet_dark.png
- **VB2** `design/cross-platform/screens/V-tablet-update.jsx:6` — V Обновления приложения · Планшет · Планшет — Settings › About, 1.4.0 is available; approved 2026-12-04 B-0149
- **TV140** `design/cross-platform/screens/V-tv-update.jsx:7` — V Обновления приложения · Android TV · TV — экран окна, из Play, D-pad на Update; built test/golden/goldens/app_update_tv_tv140_dark.png
- **TV141** `design/cross-platform/screens/V-tv-update.jsx:8` — V Обновления приложения · Android TV · TV — сборка GitHub: Update скачивает, затем установщик Android; built test/golden/goldens/app_update_tv_tv141_dark.png
- **TV142** `design/cross-platform/screens/V-tv-update.jsx:13` — V Обновления приложения · Android TV · TV — исправление безопасности; built test/golden/goldens/app_update_tv_tv142_dark.png
- **TV143** `design/cross-platform/screens/V-tv-update.jsx:14` — V Обновления приложения · Android TV · TV — About, Check for updates первой строкой, нашлась 1.4.0; built test/golden/goldens/app_update_tv_tv143_dark.png
- **TV144** `design/cross-platform/screens/V-tv-update.jsx:9` — V Обновления приложения · Самообновление · Android TV · TV — разрешить установку: шаги и путь в настройках, D-pad на Open settings; built test/golden/goldens/app_update_tv_tv144_dark.png
- **TV145** `design/cross-platform/screens/V-tv-update.jsx:10` — V Обновления приложения · Самообновление · Android TV · TV — панель Android TV Unknown sources, Glitch включён; approved 2026-12-04 B-0149
- **TV146** `design/cross-platform/screens/V-tv-update.jsx:11` — V Обновления приложения · Самообновление · Android TV · TV — загрузка, D-pad на Cancel; built test/golden/goldens/app_update_tv_tv146_dark.png
- **TV147** `design/cross-platform/screens/V-tv-update.jsx:12` — V Обновления приложения · Самообновление · Android TV · TV — Android не установил: QR выпуска для телефона, Close; built test/golden/goldens/app_update_tv_tv147_dark.png
- **WS1** `design/cross-platform/screens/W-desktop-tray.jsx:7` — W Окно и трей · Windows · панель задач · Меню, подключено — курсор на Disconnect; approved 2026-12-05 B-0147
- **WS2** `design/cross-platform/screens/W-desktop-tray.jsx:9` — W Окно и трей · Windows · панель задач · Меню, не подключено — курсор на Connect; approved 2026-12-05 B-0147
- **WS3** `design/cross-platform/screens/W-desktop-tray.jsx:11` — W Окно и трей · Windows · панель задач · Подключается — подсказка под курсором; approved 2026-12-05 B-0147
- **WS4** `design/cross-platform/screens/W-desktop-tray.jsx:13` — W Окно и трей · Windows · панель задач · Первое закрытие окна — уведомление Windows; approved 2026-12-05 B-0147
- **RM1** `design/cross-platform/screens/R-own-traffic.jsx:10` — R Собственный трафик приложения · Телефон · Settings, Advanced — App's own traffic последней в CONNECTION; approved 2026-12-05 B-0460
- **RM2** `design/cross-platform/screens/R-own-traffic.jsx:11` — R Собственный трафик приложения · Телефон · Шторка, Standard — Through a server, исключение под сервером; approved 2026-12-05 B-0460
- **RM3** `design/cross-platform/screens/R-own-traffic.jsx:12` — R Собственный трафик приложения · Телефон · Шторка, Advanced — три варианта, Through a server; approved 2026-12-05 B-0460
- **RM4** `design/cross-platform/screens/R-own-traffic.jsx:13` — R Собственный трафик приложения · Телефон · Тост над Home — сервер собственного трафика не отвечает, Settings; approved 2026-12-05 B-0460
- **RM5** `design/cross-platform/screens/R-own-traffic.jsx:19` — R Собственный трафик приложения · Телефон · После Settings в тосте — Settings на CONNECTION, строка найдена (F19 found); approved 2026-12-05 B-0460
- **RS1** `design/cross-platform/screens/R-own-traffic.jsx:36` — R Собственный трафик приложения · Desktop · simple · Settings › Connection, simple — строка своим блоком под режимом; approved 2026-12-05 B-0460
- **RS2** `design/cross-platform/screens/R-own-traffic.jsx:37` — R Собственный трафик приложения · Desktop · simple · Дровер, Standard — Through a server, исключение под сервером; approved 2026-12-05 B-0460
- **RS3** `design/cross-platform/screens/R-own-traffic.jsx:38` — R Собственный трафик приложения · Desktop · simple · Тост над главной — не отвечает, Settings; approved 2026-12-05 B-0460
- **RS4** `design/cross-platform/screens/R-own-traffic.jsx:46` — R Собственный трафик приложения · Desktop · simple · После Settings в тосте — Settings › Connection, строка найдена; approved 2026-12-05 B-0460
- **RP1** `design/cross-platform/screens/R-own-traffic.jsx:47` — R Собственный трафик приложения · Desktop · advanced · Settings › Connection, advanced — строка последней и её дровер, три варианта; approved 2026-12-05 B-0460
- **TV148** `design/cross-platform/screens/R-own-traffic.jsx:59` — R Собственный трафик приложения · Android TV · TV — Settings › Connection, строка последней, D-pad на ней; сюда же приводит Settings в тосте; approved 2026-12-05 B-0460
- **TV149** `design/cross-platform/screens/R-own-traffic.jsx:65` — R Собственный трафик приложения · Android TV · TV — выбор на месте: Direct и Through a server с пулом, исключение под вариантами; approved 2026-12-05 B-0460
- **TV150** `design/cross-platform/screens/R-own-traffic.jsx:67` — R Собственный трафик приложения · Android TV · TV — OK на Through a server: пулы на месте, Example VPN Auto в силе; approved 2026-12-05 B-0460
- **TV151** `design/cross-platform/screens/R-own-traffic.jsx:69` — R Собственный трафик приложения · Android TV · TV — тост над Home, D-pad сразу на Settings; approved 2026-12-05 B-0460
- **GM1** `design/cross-platform/screens/G-autostart.jsx:22` — G Автозапуск · Телефон · Settings, Standard — свой блок под режимом: Connect on launch и Start automatically, оба выключены; built test/golden/goldens/autostart_gm1_dark.png
- **GM2** `design/cross-platform/screens/G-autostart.jsx:23` — G Автозапуск · Телефон · Оба включены — под Start automatically три разрешения, все даны; built test/golden/goldens/autostart_gm2_dark.png
- **GM3** `design/cross-platform/screens/G-autostart.jsx:24` — G Автозапуск · Телефон · Включён, Xiaomi — батарея Optimized и Autostart MIUI не прочитать: warning-fg и ↗; built test/golden/goldens/autostart_gm3_dark.png
- **GM4** `design/cross-platform/screens/G-autostart.jsx:25` — G Автозапуск · Телефон · Окно обновления, Install, туннель поднят — включён и всё дано: подключится сам (строка K47); built test/golden/goldens/autostart_gm4_dark.png
- **GM5** `design/cross-platform/screens/G-autostart.jsx:26` — G Автозапуск · Телефон · Окно обновления, Install — выключен или чего-то нет: Open the app to reconnect и ссылка Start automatically; built test/golden/goldens/autostart_gm5_dark.png
- **GM6** `design/cross-platform/screens/G-autostart.jsx:27` — G Автозапуск · Телефон · После ссылки — Settings на CONNECTION, строка переключателя найдена (F19 found); built test/golden/goldens/autostart_gm6_dark.png
- **GM7** `design/cross-platform/screens/G-autostart.jsx:28` — G Автозапуск · Телефон · Окно обновления, Install, туннель не поднят — оба включены и всё дано: подключится после установки; built test/golden/goldens/autostart_gm7_dark.png
- **GB1** `design/cross-platform/screens/G-autostart.jsx:33` — G Автозапуск · Планшет · Планшет — Settings › Connection: блок режима, Start automatically включён на Xiaomi, блок подключения; built test/golden/goldens/autostart_gb1_dark.png
- **TV158** `design/cross-platform/screens/G-autostart.jsx:51` — G Автозапуск · Android TV · TV — Settings › Connection, после режима Connect on launch и Start automatically, оба выключены, D-pad на Start automatically; built test/golden/goldens/autostart_tv158_dark.png
- **TV159** `design/cross-platform/screens/G-autostart.jsx:52` — G Автозапуск · Android TV · TV — оба включены, согласие VPN забрало другое приложение: строка с отступом, D-pad на ней, OK — диалог Android; built test/golden/goldens/autostart_tv159_dark.png
- **TV160** `design/cross-platform/screens/G-autostart.jsx:53` — G Автозапуск · Android TV · TV — экран обновления, Install, туннель поднят, не готов: строка и путь к настройке; built test/golden/goldens/autostart_tv160_dark.png
- **TV161** `design/cross-platform/screens/G-autostart.jsx:54` — G Автозапуск · Android TV · TV — экран обновления, Install, туннель поднят, включён и всё дано: подключится сам; built test/golden/goldens/autostart_tv161_dark.png

## Components

### `design/cross-platform/base.jsx`

- `Icon` :14 — The app's own icon font, GlitchIcons (glitch-icons.js): `size` is the artwork's longest side, and the element's box is size × size. — used by K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12 and 711 more (51 cards, 672 frames)
- `type` :24 — used by K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14 and 700 more (49 cards, 663 frames)
- `Spec` :56 — used by K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12 and 39 more (51 cards, 0 frames)
- `SpecGrid` :61 — columns: header labels; rows: [{ label, cells: [node…] }]. — used by K2, K3, K4, K8, K9, K10, K11, K12, K15, K17, K27, K32 and 8 more (20 cards, 0 frames)
- `Specimen` :82 — A labelled specimen: the element, and a mono caption under it. — used by K1, K4, K5, K6, K7, K8, K10, K11, K12, K13, K14, K15 and 32 more (44 cards, 0 frames)
- `SpecRules` :94 — rules: [{ t: 'Заголовок', items: ['…'] }] The rules take the width the specimens give the card (at least 640) instead of widening it: unwrapped paragraphs wo… — used by K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12 and 39 more (51 cards, 0 frames)
- `rulesFrom` :114 — used by K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12 and 39 more (51 cards, 0 frames)
- `Missing` :136 — used by no card or frame
- `XpSpec` :145 — Keyed by theme: <glitch-art> reads its colour token once, so a theme switch remounts the subtree. — used by no card or frame
- `platformOf` :153 — A frame's platform from its id — the second letter: S simple and P advanced are the desktop, M the phone. — used by no card or frame
- `XpScreen` :157 — A frame is drawn with `{ theme }`, the theme it stands in, for a frame whose content names the theme in force (the App theme row and its sheet: NM52–NM60, NS… — used by no card or frame

### `design/cross-platform/cards/K1-window-header.jsx`

- `ArtLayer` :5 — Single-colour art drawn as a mask, so the colour is a token and follows the theme. — used by K1, K21, K23, K24, K49, K52, AM0, AM1, AM2, AM3, AM4, AM5 and 284 more (6 cards, 290 frames)
- `ArtGlyph` :26 — used by K1, K21, K23, K24, K49, K52, AM0, AM1, AM2, AM3, AM4, AM5 and 284 more (6 cards, 290 frames)
- `LogoText` :38 — In Reduce motion (K40) the wordmark holds one frame of its glitch and never moves. — used by K1, K33, K52, AS0, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6 and 544 more (3 cards, 553 frames)
- `WindowControl` :50 — ── Desktop win-header: top-bar + window controls ── — used by K1, K52, AS0, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7 and 218 more (2 cards, 228 frames)
- `HeaderBell` :65 — `plate` is the colour under the bell, which the dot's ring takes: the headers' surface, the tablet's band bg (K36). — used by K1, K52, AS0, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7 and 455 more (2 cards, 465 frames)
- `WinHeader` :95 — The bar is 40 (--win-header), on the desktop's 32 grid: the app's add and notifications are ghost icon-btns 28, 8 apart; the window controls are 48 × 40 cells. — used by K1, K52, AS0, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7 and 218 more (2 cards, 228 frames)
- `IosStatusBar` :129 — ── Mobile header: iOS status bar 44 + top-bar 56 ── The iOS status bar is the device's own chrome, drawn at Apple's geometry, not the app's scale. — used by K1, K21, K23, K24, K52, AM0, AM1, AM2, AM3, AM4, AM5, AM15 and 238 more (5 cards, 245 frames)
- `MobileHeader` :164 — used by K1, K52, AM0, AM1, AM2, AM3, AM4, AM5, AM15, AM18, AM6, AM7 and 190 more (2 cards, 200 frames)
- `ScreenHeader` :194 — A pushed screen's header (Routing, DNS): the iOS status bar over the 56 top-bar, where the F1 ghost icon-btn arrow_back_ios returns to the screen under it an… — used by K21, K23, K24, NM3, NM4, NM5, NM6, NM7, NM23, NM8, NM24, NM25 and 27 more (3 cards, 36 frames)

### `design/cross-platform/cards/K10-provider-choice.jsx`

- `providerFact` :17 — K10 — the provider's meta is one fact, the most urgent, in its K4 colour: traffic ended; an expiry under 4 days (danger) or under a week (warning-fg); the tr… — used by K10, K15, K16, K21, K26, K32, K33, K36, K52, AS11, AM13, SS3 and 133 more (9 cards, 136 frames)
- `MetaLine` :26 — used by K10, K15, K16, K21, K26, K32, K33, K36, K52, AS11, AM13, SS3 and 133 more (9 cards, 136 frames)
- `ProviderRow` :37 — K10 — a provider: ⋮ at the left (my-config options for My own servers), the name over the meta line, the provider's best ping, and the chevron 12 in 32 that… — used by K10, K15, K16, K21, K26, AS11, AM13, SS3, SS6, SS13, SS14, SS15 and 51 more (5 cards, 58 frames)
- `FavouritesRow` :72 — used by K10, K15, K16, K21, AS11, AM13, SS3, SS6, SS13, SS14, SS15, SM3 and 15 more (4 cards, 23 frames)
- `ListHeadActions` :93 — The provider choice's two F1 ghost icon-btns (K10), the `actions` of its sheet or drawer: in the header row beside the title, before the close, 16 apart on t… — used by AS11, AM13, SS3, SS6, SS13, SS14, SS15, SM3, SM8, SM18, SM21
- `ProviderList` :108 — K10 — choose-provider: the search, 12, the Auto row and the providers. — used by K10, K15, K16, K21, AS11, AM13, SS3, SS6, SS13, SS14, SS15, SM3 and 15 more (4 cards, 23 frames)

### `design/cross-platform/cards/K11-server-choice.jsx`

- `rowActionsWidth` :16 — The width a list's rows give their actions, so that Auto's empty slot holds the pings at the servers' edge: the desktop's star 28 and ⋮ 32 (the F18 anchor);… — used by K11, K16, K21, SS4, SS9, SS10, SS11, SS12, SS16, SM4, SM10, SM11 and 12 more (3 cards, 21 frames)
- `RowActions` :18 — used by K8, K11, K16, K21, SS4, SS9, SS10, SS11, SS12, SS16, SM4, SM10 and 13 more (4 cards, 21 frames)
- `ProviderProtocolLine` :35 — K11 — the second line of a server in a list that gathers several providers' servers (Favourites; the search across every server, K42): the provider in body-s… — used by K8, K11, K16, K21, K32, K33, K36, K52, SS4, SS9, SS10, SS11 and 116 more (8 cards, 120 frames)
- `ServerRow` :54 — K11 — a server: flag 16, the name over its protocol line, the ping. — used by K8, K11, K16, K21, SS4, SS9, SS10, SS11, SS12, SS16, SM4, SM10 and 13 more (4 cards, 21 frames)
- `SUMMARY_TEXT` :86 — used by K11, K16, K21, SS4, SS9, SS10, SS11, SS12, SS16, SM4, SM10, SM11 and 12 more (3 cards, 21 frames)
- `SubscriptionSummary` :107 — K11 — the subscription summary at the top of choose-server, gap 8: [insecure warning] · traffic bar and value · status and refill · F1 ghost icon-btns (Accou… — used by K11, K16, K21, SS4, SS9, SS10, SS11, SS12, SS16, SM4, SM10, SM11 and 12 more (3 cards, 21 frames)
- `ServerCountHead` :146 — K11 — the head of My own servers and of Favourites, in the summary's place: they have no subscription, so only its last facts stay — the server count in body… — used by K11, K16, K21, SS4, SS9, SS10, SS11, SS12, SS16, SM4, SM10, SM11 and 12 more (3 cards, 21 frames)
- `serverCount` :156 — used by K11, K12, K16, K21, AP9, AP10, AP13, AP14, AP15, AP16, SS4, SS9 and 45 more (4 cards, 53 frames)
- `ServerList` :167 — K11 — choose-server, sorted by ping: the summary (My own servers and Favourites have their count head in its place; none where a server is picked for somethi… — used by K11, K16, K21, SS4, SS9, SS10, SS11, SS12, SS16, SM4, SM10, SM11 and 12 more (3 cards, 21 frames)

### `design/cross-platform/cards/K12-servers-table.jsx`

- `TableActions` :15 — The actions cell of a server line (B-0471, B-0472), TABLE_ACTIONS wide on every line so the columns never move: the favourite, a dense F1 icon-btn · toggle 2… — used by K8, K12, AP9, AP10, AP13, AP14, AP15, AP16, SP1, SP2, SP14, SP15 and 22 more (2 cards, 32 frames)
- `TableLine` :32 — One line of the servers table: padding 0 16 0 8, gap 24, radius 12, no ring at rest. — used by K8, K12, K39, AP9, AP10, AP13, AP14, AP15, AP16, SP1, SP2, SP14 and 23 more (3 cards, 32 frames)
- `TableRow` :78 — K12 — a server line, 32: flag 16, gap 8, the name in row-title, and at the end its actions (TableActions). — used by K8, K12, AP9, AP10, AP13, AP14, AP15, AP16, SP1, SP2, SP14, SP15 and 22 more (2 cards, 32 frames)
- `TableAutoRow` :100 — Single-line Auto row (K39). — used by K12, K39, AP9, AP10, AP13, AP14, AP15, AP16, SP1, SP2, SP14, SP15 and 22 more (2 cards, 32 frames)
- `AutoChip` :119 — K12 — the «Automatic» chip: 24, radius 8, padding 0 8, label-s. — used by K12, AP9, AP10, AP13, AP14, AP15, AP16, SP1, SP2, SP14, SP15, SP16 and 21 more (1 cards, 32 frames)
- `GroupHeader` :131 — K12 — a group header, 40: the chevron 12 in 32, the name (label, strong-muted) and its count (body-s), a 1px border rule over the rest, reset (refresh the su… — used by K12, AP9, AP10, AP13, AP14, AP15, AP16, SP1, SP2, SP14, SP15, SP16 and 21 more (1 cards, 32 frames)
- `FavouritesGroup` :155 — K12 — Favourites (B-0471), the group after Auto: the servers a user starred, each with its provider after the name, since they come from several. — used by K12, AP9, AP10, AP13, AP14, AP15, AP16, SP1, SP2, SP14, SP15, SP16 and 21 more (1 cards, 32 frames)
- `TableGroup` :176 — K12 — a provider group: the header and, expanded, its 32 lines. — used by K12, AP9, AP10, AP13, AP14, AP15, AP16, SP1, SP2, SP14, SP15, SP16 and 21 more (1 cards, 32 frames)
- `ServersTableBody` :192 — K12 — the table under ServersTableHead: the Auto line, Favourites, then the groups, gap 8. — used by K12, AP9, AP10, AP13, AP14, AP15, AP16, SP1, SP2, SP14, SP15, SP16 and 21 more (1 cards, 32 frames)

### `design/cross-platform/cards/K13-settings-page.jsx`

- `SettingsTabStrip` :21 — The strip at the top of the body: K14's segmented control as tabs (`tabs`) — one row in a 1 px surface3 ring, radius 8, each tab 32 (--tab) with its icon 16… — used by K13, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS2, NS3, NS4 and 82 more (1 cards, 93 frames)
- `FieldRow` :35 — The row whose control is a field or a list of them (a routing group's DNS servers, the records): the label in the 240 column, centred on the field's first 32… — used by no card or frame
- `SettingCard` :48 — A stand-alone card: CARD's fill, padding 12, gap 8. — used by K22, IM1, IM9, IM14, TV31, TV80, TB14, TB24, TB25
- `SectionOverline` :66 — A section head of the phone page and of the groups list: overline in muted-fg. — used by K13, K14, K15, K16, K19, K20, K21, K26, K30, K35, K37, K38 and 237 more (14 cards, 235 frames)

### `design/cross-platform/cards/K14-interface-appearance.jsx`

- `ThemePicker` :19 — theme-setting: four swatches at the control height — 40 on the phone, 32 on the desktop (--control) — radius 8, the glyph 16. — used by K13, K14, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NP37, NP1 and 72 more (2 cards, 82 frames)
- `ScaleSlider` :63 — used by K14, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NP37, NP1, NP18 and 71 more (1 cards, 82 frames)
- `PickerTile` :115 — used by K14, K43, K44, NS17, NS18, NS21, NS22, NP37, NM1, NM51, NM52, NM53 and 72 more (3 cards, 81 frames)
- `PickerTiles` :146 — used by K14, K43, NS17, NS18, NS21, NS22, NP37, NM1, NM51, NM52, NM53, NM54 and 61 more (2 cards, 71 frames)
- `MimicChoices` :164 — used by K14, NM1, NM51, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59, NM60 and 55 more (1 cards, 66 frames)
- `MimicRow` :177 — The inline row: the label line with its description, the tiles 12 under it. — used by K14, NM1, NM51, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59, NM60 and 55 more (1 cards, 66 frames)
- `ThemeRow` :185 — used by K14, NM1, NM51, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59, NM60 and 55 more (1 cards, 66 frames)
- `ThemeDesktopRow` :194 — The desktop's App theme: the swatches are the row's control, 12 from the block's edge. — used by K13, K14, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NP37, NP1 and 6 more (2 cards, 16 frames)
- `MimicDialog` :200 — A tap on a tile other than the active one asks first, since Android closes the app's window when the launcher identity changes; the tunnel's service lives on… — used by K14, NM60, NM35
- `ScaleRow` :208 — used by K14, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NP37, NP1, NP18 and 71 more (1 cards, 82 frames)
- `ReduceMotionRow` :222 — `description`: a draft in place of lib/i18n's line, where a proposal's frame needs one (K43). — used by K14, K35, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NP37, NP1 and 75 more (2 cards, 85 frames)
- `PlayHomeRow` :231 — used by K14, K42, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NP37, NP1 and 72 more (2 cards, 82 frames)
- `InterfaceGroup` :239 — `column`: the block's width where it is wider than the phone's column — a tablet's 640 (K36). — used by K14, NM1, NM51, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59, NM60 and 55 more (1 cards, 66 frames)
- `themeName` :258 — ── The phone: App theme, Interface scale and Mimic to app as value rows, each opening its control in an F6 sheet ── (B-0628, the person, 2026-12-02). — used by K14, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59, NM60, OM13
- `mimicName` :259 — used by K14, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59, NM60, OM13
- `ThemeValueRow` :261 — used by K14, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59, NM60, OM13
- `ScaleValueRow` :265 — used by K14, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59, NM60, OM13
- `MimicValueRow` :269 — used by K14, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59, NM60, OM13
- `ThemeSwatchMark` :274 — The theme's swatch at a choice row's 24 lead: its own colour, radius 4, its glyph 12 in the opposite swatch colour. — used by K14, NM56
- `ThemeChoices` :284 — App theme's sheet: the four themes as K16 choice rows — the radio, the swatch, the name — the one in force marked by the radio. — used by K14, NM56
- `ThemeSheet` :288 — used by K14, NM56
- `ScaleSampleMark` :299 — used by K14, NM57
- `ScaleChoices` :303 — used by K14, NM57
- `ScaleSheet` :307 — used by K14, NM57
- `ScaleSelectRow` :315 — used by K14, NS17, NS18, NS21, NS22, NP37
- `MimicSheet` :321 — Mimic to app's sheet: its one line, then the tiles. — used by K14, NM59, NM60
- `AtInterfaceScale` :336 — used by NM58

### `design/cross-platform/cards/K14-interface.jsx`

- `Segmented` :20 — The segmented control: one row of segments in a 1 px surface3 ring, radius 8, 32 tall on the phone and 28 on the desktop (--segment) — or, on a filled contai… — used by K13, K14, K15, K16, K18, K19, K21, K23, K24, K37, K43, AS10 and 215 more (11 cards, 216 frames)
- `modeLabel` :84 — used by K14, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NP37, NP1, NP18 and 71 more (1 cards, 82 frames)
- `engineName` :94 — used by K14, K15, K21, NM1, NM51, NM52, NM53, NM54, NM55, NM56, NM57, NM58 and 57 more (3 cards, 66 frames)
- `EngineSegmented` :97 — `unavailable`: engine ids the loaded binary does not link (settings.engine.unavailable on hover). — used by K14, K43, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NP37, NP1 and 6 more (2 cards, 16 frames)
- `EngineRow` :105 — The phone's Engine, as Mode: a row of the CONNECTION group in Advanced, the engine as its second line and ›; a tap opens the F6 sheet without × of the three… — used by K14, K15, K21, NM1, NM51, NM52, NM53, NM54, NM55, NM56, NM57, NM58 and 57 more (3 cards, 66 frames)
- `EngineDesktopRow` :110 — The desktop's Engine: the K14 segments are the row's control, 12 from the block's edge. — used by K14, K43, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NP37, NP1 and 6 more (2 cards, 16 frames)
- `EngineChoices` :114 — used by K14, NM36
- `EngineSheet` :126 — used by K14, NM36
- `SettingsSelect` :139 — The dropdown, which the UI-kit lacks: the F2 field's box (bg, 1 px strong-muted ring, fg on hover and while open; radius 8, padding 0 12) with the value in b… — used by K14, K15, K16, K46, AS8, AS14, AS17, AS10, AS12, AP7, AP12, AP10 and 52 more (4 cards, 60 frames)
- `LanguageRow` :202 — used by K13, K14, K35, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NP37 and 76 more (3 cards, 85 frames)
- `LanguageChoices` :206 — used by K14, NS8, NP18, NM27, TB13
- `LanguageSheet` :214 — used by NM27
- `LanguageDrawer` :218 — used by NS8, NP18
- `ModeRow` :225 — Mode, as Language: a row with the active mode and ›, opening the F6 sheet without × on the phone and the F12 drawer on the desktop. — used by K14, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NP37, NP1, NP18 and 71 more (1 cards, 82 frames)
- `ModeChoices` :229 — used by K14, NS9, NP24, NM34
- `ModeSheet` :233 — used by NM34
- `ModeDrawer` :237 — used by NS9, NP24
- `balancerEngine` :247 — used by K14, K15, K21, K43, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9 and 74 more (4 cards, 82 frames)
- `strategiesFor` :248 — used by K14, NP30, NM40
- `balancerEngines` :252 — The strategy rows the engine setting shows: both under Auto, the pinned engine's alone otherwise. — used by K14, K15, K21, K43, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9 and 74 more (4 cards, 82 frames)
- `BalancerStrategyRow` :259 — A balancer's strategy, as Mode and Engine: a row with the strategy in force and ›, titled with the engine's balancer, opening the F6 sheet without × on the p… — used by K14, K15, K21, K43, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9 and 74 more (4 cards, 82 frames)
- `BalancerStrategyChoices` :263 — used by K14, NP30, NM40
- `BalancerStrategySheet` :267 — used by K14, NM40
- `BalancerStrategyDrawer` :275 — used by NP30
- `GeneralRows` :287 — The General tab's rows, desktop: one F19 block, Mode first in both modes; on advanced Engine, and under it the balancer strategy rows: Xray's and Mihomo's un… — used by K14, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NP37, NP1, NP18 and 5 more (1 cards, 16 frames)

### `design/cross-platform/cards/K15-connection-mode.jsx`

- `connectionModes` :15 — used by K4, K15, K35, K37, AP0, AP1, AP2, AP3, AP5, AP11, AP6, AP7 and 119 more (4 cards, 127 frames)
- `connectionModeWord` :16 — used by K4, K9, K22, K35, K40, K52, AP0, AP1, AP2, AP3, AP5, AP11 and 204 more (6 cards, 210 frames)
- `listenOptions` :31 — used by K15, K35, NS13, NP35, NM49, NM48, TV43, TB19
- `proxyAddress` :32 — used by K15, K22, K35, K37, SS8, SM13, NS12, NS13, NS14, NS15, NP2, NP19 and 105 more (4 cards, 113 frames)
- `SettingWarning` :47 — A warning by a setting: warning 12 in warning-mark, 4 to the words in body-s warning-fg. — used by K15, K37, NS12, NS13, NS14, NS15, NP2, NP19, NP27, NP28, NP29, NP15 and 74 more (2 cards, 84 frames)
- `ConnectionModeRow` :62 — The mode row. — used by K15, K37, NS12, NS13, NS14, NS15, NP2, NP19, NP27, NP28, NP29, NP15 and 74 more (2 cards, 84 frames)
- `ProxyInForce` :80 — What the Proxy row holds in force, as its second line: the address apps reach in code-s, and 8 after it whether they sign in — two slots told apart by face,… — used by K15, K35, K37, NS12, NS13, NS14, NS15, NP2, NP19, NP27, NP28, NP29 and 79 more (3 cards, 88 frames)
- `ProxyRow` :92 — The Proxy row, under the mode row in a proxy mode: the label, what is in force as its second line, › 12; the whole row opens the panel (an F12 drawer on the… — used by K15, K35, K37, NS12, NS13, NS14, NS15, NP2, NP19, NP27, NP28, NP29 and 79 more (3 cards, 88 frames)
- `HotspotSwitchRow` :112 — used by K15, K37, NS12, NS13, NS14, NS15, NP2, NP19, NP27, NP28, NP29, NP15 and 74 more (2 cards, 84 frames)
- `ConnectionModeGroup` :128 — The mode's block: the mode row and, in a proxy mode, the Proxy row. — used by K15, K37, NS12, NS13, NS14, NS15, NP2, NP19, NP27, NP28, NP29, NP15 and 74 more (2 cards, 84 frames)
- `ProxyValueRow` :140 — A value the user types and an app is given: an F19 value row, the label on its line with the row's actions at the right end, 8 under it the F2 one-line field… — used by K15, NS13, NP35, NM49, NM48, TB19
- `ProxySettings` :158 — The panel's body, one content in every container. — used by K15, NS13, NP35, NM49, NM48, TB19
- `ProxySheet` :194 — The panel on the phone: the F6 sheet without ×, titled Proxy with its row's icon, by content up to 80 %. — used by NM49, NM48
- `ProxyDrawer` :203 — The panel on the desktop: the F12 drawer; `touch` is a tablet's, in the phone's scope of the tokens (K36). — used by NS13, NP35
- `AuthOffDialog` :214 — used by K15, NM48

### `design/cross-platform/cards/K15-connection-tls-ping.jsx`

- `tlsFingerprintsFor` :14 — used by K15, AS8, AS14, AS17, AS10, AS12, AP7, AP12, AP10, AM10, AM16, AM20 and 27 more (1 cards, 38 frames)
- `fingerprintOptions` :22 — used by K15, NS12, NS13, NS14, NS15, NP2, NP19, NP27, NP28, NP29, NP15, NP16 and 8 more (1 cards, 19 frames)
- `FingerprintDesktopRow` :30 — used by K15, NS12, NS13, NS14, NS15, NP2, NP19, NP27, NP28, NP29, NP15, NP16 and 7 more (1 cards, 18 frames)
- `FingerprintRow` :46 — The phone: a row of the CONNECTION group, the current value at its right and ›; it opens the F6 sheet of the names, as Language does — the list is too long t… — used by K15, K21, K35, NM1, NM51, NM52, NM53, NM54, NM55, NM56, NM57, NM58 and 61 more (3 cards, 70 frames)
- `FingerprintChoices` :50 — used by K15, NM28
- `FingerprintSheet` :58 — used by K15, NM28
- `probeInForce` :89 — The address in force: the stored one, or the default when none is stored (''). — used by K15, K21, NS12, NS13, NS14, NS15, NP2, NP19, NP27, NP28, NP29, NP15 and 74 more (2 cards, 84 frames)
- `ProbeAddressValue` :92 — An address as a row's value: code-s muted-fg, wrapping at its tokens and never cut (F2, «Width and wrap»). — used by K15, K21, NS12, NS13, NS14, NS15, NP2, NP19, NP27, NP28, NP29, NP15 and 74 more (2 cards, 84 frames)
- `ProbeAddressDesktopRow` :96 — The desktop: the phone's row in the Connection tab's group — the address in force as its second line, the description under it, › 12; the whole row opens the… — used by K15, NS12, NS13, NS14, NS15, NP2, NP19, NP27, NP28, NP29, NP15, NP16 and 7 more (1 cards, 18 frames)
- `ProbeAddressRow` :102 — The phone: a row of the CONNECTION group, the address in force as its second line and the description under it, › 12; a tap raises the sheet. — used by K15, K21, NM1, NM51, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59 and 56 more (2 cards, 66 frames)
- `ProbeAddressChoices` :109 — The panel's body: Default with the default address as its second line, Custom with the address field under it when chosen. — used by K15, NP27, NP28, NP29, NM37, NM38, NM39
- `ProbeAddressFooter` :128 — used by K15, NP27, NP28, NP29, NM37, NM38, NM39
- `ProbeAddressSheet` :131 — The setting's F6 sheet, without × on the phone. — used by K15, NM37, NM38, NM39
- `ProbeAddressDrawer` :140 — The setting's F12 drawer on the desktop. — used by K15, NP27, NP28, NP29

### `design/cross-platform/cards/K15-connection-updates.jsx`

- `UpdatesRouteRow` :24 — The row of the CONNECTION group: the label, the current route at its right and ›; a tap opens the setting's sheet. — used by K15, K21, NM1, NM51, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59 and 56 more (2 cards, 66 frames)
- `UpdatesDesktopRow` :30 — Desktop: a row of the Connection tab's group — the label, the current route as its second line, «Subscriptions and geo files» under it, › 12; the whole row o… — used by K15, NS12, NS13, NS14, NS15, NP2, NP19, NP27, NP28, NP29, NP15, NP16 and 7 more (1 cards, 18 frames)
- `UpdatesProxyField` :41 — used by K15, K50, NP15, NP16, NP17, NM17, NM18, NM19, NM20, RM2, RM3, RS2 and 1 more (2 cards, 11 frames)
- `UpdatesServerButton` :51 — The desktop's button ends in «Change» (32), the phone's in ›. — used by K15, K50, NP15, NP16, NP17, NM17, NM18, NM19, NM20, RM2, RM3, RS2 and 1 more (2 cards, 11 frames)
- `UpdatesChoices` :57 — The container's body: on the phone the line saying what downloads, then the three routes as K16 choice rows, the chosen one carrying its proxy or its server. — used by K15, NP15, NP16, NP17, NM17, NM18, NM19, NM20
- `UpdatesSheet` :76 — The setting's F6 sheet, without × on the phone. — used by K15, NM17, NM18, NM19, NM20
- `UpdatesDrawer` :92 — The setting's F12 drawer on the desktop; `picker` as the sheet's. — used by NP15, NP16, NP17

### `design/cross-platform/cards/K15-connection.jsx`

- `ConnectionRows` :19 — The Connection tab (advanced only): one F19 block of rows, three ending in their toggle, then the TLS fingerprint (`fingerprint`: its value, the select's sta… — used by K15, NS12, NS13, NS14, NS15, NP2, NP19, NP27, NP28, NP29, NP15, NP16 and 7 more (1 cards, 18 frames)
- `ConnectionRow` :34 — The same setting as a row of the phone's CONNECTION group: icon, label and toggle, its one line under the label — the description in muted-fg, or the danger… — used by K15, K21, NM1, NM51, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59 and 56 more (2 cards, 66 frames)
- `KillSwitchRow` :48 — used by K15, K21, NM1, NM51, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59 and 56 more (2 cards, 66 frames)
- `WifiOnlyRow` :53 — The background-download switch as a row of the phone's CONNECTION group: icon, label, toggle, 48. — used by K15, K21, NM1, NM51, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59 and 56 more (2 cards, 66 frames)
- `ConnectionGroup` :65 — The phone's CONNECTION section: one F19 group, its rows depending on the mode. — used by K15, K21, NM1, NM51, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59 and 56 more (2 cards, 66 frames)
- `ConnectionTab` :88 — The desktop's Connection tab: the mode's block, and in advanced 24 under it the connection's rows (ConnectionRows). — used by NS12, NS13, NS14, NS15, NP2, NP19, NP27, NP28, NP29, NP15, NP16, NP17 and 6 more (0 cards, 18 frames)

### `design/cross-platform/cards/K16-routing-add-rule.jsx`

- `StepSegments` :15 — The step indicator: one 4 segment per step, gap 8, sharing the width; the steps reached in accent-green, the rest surface3. — used by K16, K26, NS3, NS4, NS5, NM4, NM5, DS1, DS2, DS3, DS4, DS5 and 23 more (2 cards, 33 frames)
- `WizardTypeStep` :26 — Step 1: the four kinds as choice rows with their marks; a tap goes to step 2. — used by K16, NS3, NS4, NS5, NM4, NM5
- `WizardTextStep` :36 — used by K16, NS3, NS4, NS5, NM4, NM5
- `WizardCountryStep` :47 — Country: the F2 search over the countries as choice rows, each with its mark; one is picked. — used by K16, NS3, NS4, NS5, NM4, NM5
- `WizardFooter` :61 — The action and the button, pinned under step 2. — used by K16, NS3, NS4, NS5, NM4, NM5
- `AddRuleWizard` :82 — The wizard in its container. — used by NS3, NS4, NS5, NM4, NM5
- `ReconnectToast` :113 — While connected, every change raises the warning; disconnected, nothing is shown. — used by K16, K35, TV62, TV44
- `UndoToast` :114 — used by K16, K19, K26, DM5

### `design/cross-platform/cards/K16-routing-groups.jsx`

- `groupById` :27 — used by K16, K19, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 33 more (3 cards, 42 frames)
- `groupName` :28 — used by K16, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9 and 32 more (2 cards, 42 frames)
- `appliesEverywhere` :29 — used by K16, NP12, NM14
- `groupApplies` :30 — used by K16, NP12, NM14
- `providerServers` :41 — used by K16, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9 and 32 more (2 cards, 42 frames)
- `serverGroupLabel` :42 — used by K16, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9 and 32 more (2 cards, 42 frames)
- `groupScope` :45 — A group's second line: where it applies. — used by K16, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9 and 32 more (2 cards, 42 frames)
- `UngroupedSettings` :62 — The settings that belong to no group, at the top of the groups column over a divider. — used by K16, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9 and 32 more (2 cards, 42 frames)
- `OrderedGroupRow` :91 — A group row: 48 (a list row with its second line), padding 0 12 0 4, radius 12 — the drag handle (drag_indicator 16 muted in 24), the order number in code-s… — used by K16, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9 and 32 more (2 cards, 42 frames)
- `PreviewAction` :116 — The way into the preview of one server's routing: not a setting, so it does not look like a row or a button of the list — the whole column's width, the contr… — used by K16, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9 and 32 more (2 cards, 42 frames)
- `OrderedGroupsList` :130 — The groups column: the settings that belong to no group, a 1 px border divider 12 above and under it, then every group in one ordered list — the user's and t… — used by K16, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9 and 32 more (2 cards, 42 frames)
- `groupMenu` :164 — used by K16, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9 and 32 more (2 cards, 42 frames)
- `leftOut` :176 — used by K10, K12, K15, K16, K21, AS11, AP9, AP10, AP13, AP14, AP15, AP16 and 85 more (5 cards, 92 frames)
- `ProviderProfileState` :178 — used by K16, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9 and 32 more (2 cards, 42 frames)
- `RoutingGroupHeader` :197 — The selected group's header: its name in the title role and its ⋮ (F18) at the column's edge, the menu right-aligned under it; a provider's group carries the… — used by K16, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9 and 32 more (2 cards, 42 frames)
- `LockedField` :222 — A value the group cannot change, drawn as a locked field: the F2 field's box (bg, radius 8, 32 on both platforms, padding 0 12), its ring a step quieter than… — used by K16, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9 and 32 more (2 cards, 42 frames)
- `AppliesToChoice` :239 — Where a group of the user's own applies, open under its row: «All servers» (the default), or «Selected servers» and, under its label, the server groups as ch… — used by K16, NP33, NM41
- `AppliesToRow` :261 — Every group says where it applies, as the first row of its head. — used by K16, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9 and 32 more (2 cards, 42 frames)
- `AppliesToSheet` :275 — «Applies to» of a group of the user's own: the choice as the body of the F6 sheet without × on the phone and of the F12 drawer on the desktop, titled with th… — used by NM41
- `AppliesToDrawer` :283 — used by NP33
- `DeleteGroupDialog` :293 — The confirmation Delete opens (F13): the title names the group, the body says its rules go with it (draft strings). — used by K16, NP10, NM12
- `NewGroupForm` :313 — The New group form, the F12 drawer's body on the desktop and the F6 sheet's on the phone: «Name» over the F2 app-input, then the source as choice rows. — used by K16, NP11, NM13
- `NewGroupFooter` :338 — used by K16, NP11, NM13
- `NewGroup` :342 — used by NP11, NM13

### `design/cross-platform/cards/K16-routing-outcomes.jsx`

- `outcomesFor` :22 — used by K16, K21, NP31, NP32, NM24, NM25, NM26, NM30
- `OutboundSegment` :27 — `focus`: the keyboard is on this segment — the F1 ring outside it, 2px accent-blue at offset 2, drawn over its neighbours with its 2px gap painted bg, so the… — used by K16, K18, K21, NS3, NS4, NS5, NP3, NP6, NP8, NP33, NP34, NP4 and 38 more (3 cards, 47 frames)
- `OutboundSelector` :59 — rule-out-selector: the outbounds side by side, 24 tall, padding 0 8, label 14/20, the row rounded 8. — used by K16, K18, K21, NS3, NS4, NS5, NP3, NP6, NP8, NP33, NP34, NP4 and 38 more (3 cards, 47 frames)
- `OutboundChip` :70 — A rule's outbound on its own: one unselected segment, rounded 8 (the phone's rule card). — used by K16
- `groupLabel` :91 — used by K16, K21, K24, K25, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25 and 59 more (4 cards, 67 frames)
- `TargetName` :95 — One hop or server as a rule writes it: the flag 16 × 12 and the name in code-s fg, one line with an ellipsis (F7); a server that is gone takes warning 12 in… — used by K16, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9 and 32 more (2 cards, 42 frames)
- `RuleOutcome` :114 — A rule's outcome, as the table and the phone's row write it: an outbound's word in its accent; a named outcome in fg with its glyph, as everywhere a target i… — used by K16, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9 and 32 more (2 cards, 42 frames)
- `TargetLine` :150 — The named outcome inside a control, on one line: a server by its flag and name, a group as its provider's Auto, a chain's hops with arrow_forward 12 muted be… — used by K16, K21, K24, K25, NP31, NP32, NM24, NM25, NM26, NM30, IP3, IP6 and 23 more (4 cards, 31 frames)
- `RouteTarget` :191 — The rule's target, once its outcome is «server»: the K14 select's box (bg, the strong-muted ring, fg under the pointer), the control's height — 32 on the des… — used by K16, K21, NP31, NP32, NM24, NM25, NM26, NM30
- `ChainHop` :222 — One hop of a chain: its number in code-s muted in a 12 column, the server as the home's select-server-btn on a surface2 plate (Change on the desktop, › on th… — used by K16, K21, NP21, NP22, NP23, NM31, NM32
- `ChainEditor` :249 — The chain: its hops 8 apart, in the order traffic takes them; under them, while it holds fewer than three, the F1 link «Add server»; then one body-s muted li… — used by K16, K21, NP21, NP22, NP23, NM31, NM32
- `RouteTargetBody` :273 — The picker's body. — used by K16, K21, NP21, NP22, NP23, NM31, NM32
- `chainFooter` :287 — A chain is confirmed by Done (F1 secondary across the footer, disabled until two hops are set); a server or a group is taken on the tap that picks it, and th… — used by K21, NP21, NP22, NP23, NM31, NM32
- `RouteTargetDrawer` :291 — The rule drawer's Route to step on the desktop, opened from the form's target: ← back to the form; a provider's servers replace the providers under ← and the… — used by NP21, NP22, NP23
- `RouteTargetSheet` :301 — The phone: the picker replaces the rule's sheet content under ←, which goes back to the rule (F6, a step deeper); a provider's servers replace the providers… — used by K21, NM31, NM32
- `CatchAllRow` :313 — Catch All over Advanced Routing's columns: 40, the label, the selector at the column's edge. — used by no card or frame
- `DisclosureRow` :331 — A desktop row that opens elsewhere or expands in place (Split tunneling, Geo files): 40 (LIST_ROW), padding 0 12, radius 8, no fill or ring at rest — hover s… — used by K16, K17, K19, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25 and 34 more (4 cards, 42 frames)
- `SplitTunnelingLink` :349 — Split tunneling opens its drawer (desktop) or sheet (phone): a row of the group's section. — used by K16, K17, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 33 more (3 cards, 42 frames)

### `design/cross-platform/cards/K16-routing-preview.jsx`

- `dnsSource` :8 — The group whose DNS a connection to `server` uses: the first in order that is on, applies to it and sets DNS. — used by K16, NP12, NM14
- `OutcomeWord` :39 — An outcome's word in its outbound's accent, as a rule's outcome is written. — used by K16, NP12, NM14
- `AppliedRuleRow` :47 — One applied rule, read-only: the parsed type as the input row's chip in a 96 column, the value in code-s (wrapping at its tokens, never cut), and at the end… — used by K16, NP12, NM14
- `SectionCount` :66 — A section's count after its overline, in code-s muted. — used by K16, NP12, NM14
- `ServerPreview` :75 — The preview's body, the F12 drawer's on the desktop and the F6 sheet's on the phone. — used by K16, NP12, NM14
- `ServerPreviewContainer` :124 — used by NP12, NM14

### `design/cross-platform/cards/K16-routing-rules.jsx`

- `RulesTableHead` :10 — used by K16, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9, NP10 and 10 more (1 cards, 21 frames)
- `RuleActions` :20 — used by K16, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9, NP10 and 10 more (1 cards, 21 frames)
- `RuleRow` :49 — A rule: 32 tall, padding 8, radius 8, a list row of the Rules section — no fill or ring at rest, surface2 under the pointer; rows 4 apart, so two checked row… — used by K16, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9, NP10 and 10 more (1 cards, 21 frames)
- `RulesTable` :94 — used by K16, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9, NP10 and 10 more (1 cards, 21 frames)
- `KindChip` :107 — The parsed type as the field reads it: 24, padding 0 8, radius 8, code-s; one cue, the surface3 fill, no ring. — used by K16, K21, AS9, AP8, AM11, NP12, NM7, NM23, NM8, NM24, NM25, NM26 and 15 more (2 cards, 25 frames)
- `RuleTypeChoices` :117 — K16 and K21: single-select wrapping F1 secondaries, 8 apart; the chosen one in the picked green (PICKED_TYPE). — used by K16, K21, NP31, NP32, NM24, NM25, NM26, NM30
- `RuleDrawer` :132 — used by NP31, NP32
- `ViewToggle` :155 — `height`: var(--control) on the desktop's Rules toolbar, where every control is 32. — used by K16, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9 and 32 more (2 cards, 42 frames)
- `ToolbarSearch` :163 — The search of the rules toolbar: the F2 search, compact, so every control on the line shares one height; a fixed 240 that never gives way. — used by K16, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9, NP10 and 10 more (1 cards, 21 frames)
- `RulesToolbar` :171 — The Rules section's head: one 32 line — the overline «Rules», the search, «Table | Text», every control 32 (--control) on the line's centre; a primary sectio… — used by K16, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9, NP10 and 10 more (1 cards, 21 frames)
- `namedInTable` :204 — The text view: an F2-boxed editor in code 14/20 with a 32 gutter of line numbers in muted-fg; a line wraps at its tokens' edges. — used by K16, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9 and 32 more (2 cards, 42 frames)
- `RulesTextEditor` :206 — used by K16, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9 and 32 more (2 cards, 42 frames)
- `RulesCard` :235 — The «Rules» section of Advanced, not a card: the rows lie on the page, as every list of the tab does. — used by K16, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9, NP10 and 10 more (1 cards, 21 frames)
- `AdvancedGroupHead` :253 — The selected group's head over its rules: its header with ⋮, then Applies to, Split tunneling, Geo files and DNS as rows of one list with no gap between them. — used by K16, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9, NP10 and 10 more (1 cards, 21 frames)

### `design/cross-platform/cards/K16-routing-standard.jsx`

- `EntryMark` :22 — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6, TB12
- `EntryStatus` :31 — An entry's status line. — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6, TB12
- `ListRow` :60 — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6, TB12
- `ValueLine` :72 — The value and its tag on one line: the value in code-s (or the label role for a name), the tag in body-s muted after it. — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6, TB12
- `RemoveSlot` :83 — × 12 in the 32 trailing slot: removes, with an undo toast and no dialog. — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6, TB12
- `EntryRow` :91 — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6, TB12
- `EntryRows` :104 — A list's entries are the rows of one F19 block, on the desktop and the phone alike. — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6, TB12
- `MoreRulesLine` :110 — The rules a mode cannot show stay untouched; one F1 link to the Mode setting counts them. — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6, TB12
- `PresetRow` :116 — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6, TB12
- `ProviderRuleLine` :126 — A provider's rule, read-only: 32 tall on the provider row's columns — the mark, the value and its tag, the outcome in its outbound's accent at the end. — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6, TB12
- `ProviderRuleGroup` :147 — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6, TB12
- `PriorityRow` :172 — «Priority»: the position of My rules in the group order, first or last. — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6, TB12
- `RoutingToolbar` :185 — The toolbar over Standard's lists. — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6, TB12
- `BlockRows` :203 — Block's rows: the preset first, then the entries, in one F19 block. — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6, TB12
- `StandardRouting` :219 — Routing in Standard, desktop tab and phone screen alike: the toolbar, the mode's list, Block (the preset first), Provider rules (a row per provider, then Pri… — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6, TB12

### `design/cross-platform/cards/K17-geo-files.jsx`

- `GeodatStatus` :15 — The line under the URL: what the file is doing on the left in body-s, its size on the right in code-s. — used by K17, K47, K51, NP8, NM43, VM1, VM2, VM3, VM13, VM15, VM16, VM17 and 19 more (3 cards, 28 frames)
- `Geodat` :47 — geodat-settings, with no card of its own: a header line — the file's name in row-title and the refresh, an F1 ghost icon-btn (reset; 28 on the desktop, 32 on… — used by K17, NP8, NM43
- `GeoFilesRow` :76 — Geo files (advanced and the phone): a row of the selected group's section that opens its panel. — used by K16, K17, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 33 more (3 cards, 42 frames)
- `GeoFilesBody` :82 — The panel's body: geoip over geosite 24 apart, each a header, the field and the status. — used by K17, NP8, NM43
- `GeoFilesSheet` :93 — The F6 sheet without × on the phone and the F12 drawer on the desktop, titled with the row's label. — used by NM43
- `GeoFilesDrawer` :101 — used by NP8

### `design/cross-platform/cards/K18-split-tunneling.jsx`

- `RuleTypeRow` :5 — «Rule type»: which list the picked apps join, direct or proxy (never reject — VpnService cannot). — used by K18, NS3, NS4, NS5, NP5, NP25, NP26, NM4, NM5
- `AppRow` :22 — routing-select-app's row, a list row: 56 on the phone and 48 on the desktop (LIST_ROW_TALL), padding 0 12, radius 8, no fill or ring at rest — hover surface2… — used by K18, NS3, NS4, NS5, NP5, NP25, NP26, NM4, NM5, TV60, TV61, TV67 and 1 more (1 cards, 12 frames)
- `TypedProcessRow` :67 — The search's offer of what was typed as a process (Windows), the last row of the list: a list row of one line (LIST_ROW), padding 0 12, radius 8, no fill at… — used by K18, NS3, NS4, NS5, NP5, NP25, NP26, NM4, NM5
- `ProcessSearchLine` :99 — The search's line on Windows: the F2 search across the rest, at least 200, and the K14 segmented «Installed | Running» raised to the line's 32, as the rules… — used by K18, NS3, NS4, NS5, NP5, NP25, NP26, NM4, NM5
- `HideSystemAppsLine` :112 — The phone's search block: the F2 search across the full width, and under it, left-aligned with the field's edge, the F3 checkbox «Hide system apps» at the co… — used by K18, NS3, NS4, NS5, NP5, NP25, NP26, NM4, NM5
- `SplitTunnelingBody` :130 — The picker's body, shared by the F12 drawer (Windows: «Choose processes») and the F6 sheet (Android: «Choose apps»): the rule type, the list's label, the sea… — used by K18, NS3, NS4, NS5, NP5, NP25, NP26, NM4, NM5
- `SplitTunnelingFooter` :154 — The drawer's footer on Windows: «Browse…» opens the system's open-file dialog for programs (.exe), and the file's exe name joins the list as a typed one does. — used by K18, NP5, NP25, NP26

### `design/cross-platform/cards/K19-dns.jsx`

- `EngineTags` :18 — The engines' limits on a server field, as tags: 24, padding 0 8, radius 8, surface3, body-s strong-muted. — used by K16, K19, NS2, NS3, NS4, NS5, NS6, NP6, NP34, NM3, NM4, NM5 and 4 more (2 cards, 14 frames)
- `DnsServerFields` :33 — dns-server's body: an F2 field in code holding the servers, one per line, each wrapping at its tokens' edges and never cut; 4 under it the formats in body-s… — used by K16, K19, NS2, NS3, NS4, NS5, NS6, NP6, NP34, NM3, NM4, NM5 and 4 more (2 cards, 14 frames)
- `DnsRecordRow` :56 — One record: the domain in an F2 field in code, the icon-btn that removes the record on its first line (RemovableField); 4 under it the addresses in a second… — used by K19, NP6, NP34, NM10, NM42
- `DnsRecords` :70 — The records 8 apart, a 1 px border line between two, and the F1 link «Add record» with its icon. — used by K19, NP6, NP34, NM10, NM42
- `DnsRecordsField` :86 — The records as a labelled setting of the panel: on the phone the label line carries the list's Edit (ListEditButton), `editing` its Edit mode. — used by K19, NP6, NP34, NM10, NM42
- `dnsOf` :101 — What a group's DNS section holds: every group's DNS is edited — a provider's, like its rules, until the subscription next updates (K16, the line under the gr… — used by K16, K19, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 33 more (3 cards, 42 frames)
- `dnsValue` :104 — What the DNS row holds: the servers through the VPN as the group sets them, one line. — used by K16, K19, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 33 more (3 cards, 42 frames)
- `DnsSectionRow` :110 — The group's DNS: a row of the group's list beside Split tunneling and Geo files, the servers in force as its value before › 12 on the desktop and as its seco… — used by K16, K19, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 33 more (3 cards, 42 frames)
- `DnsPanelField` :119 — One labelled setting of the panel: the label in row-title, 8 under it the control, across the body. — used by K19, NP6, NP34, NM10, NM42
- `DnsBody` :135 — The panel's body, 24 between the settings: the two servers (fields with their formats line and tags), Domain Strategy — the K14 segmented row, across the pan… — used by K19, NP6, NP34, NM10, NM42
- `DnsSheet` :163 — The F6 sheet without × on the phone and the F12 drawer on the desktop, titled with the row's label. — used by NM10, NM42
- `DnsDrawer` :171 — used by NP6, NP34
- `DnsStandard` :203 — Standard's DNS: the last section of Standard's Routing, desktop tab and phone screen alike — «DNS server», one F19 block of choice rows: Automatic, Provider,… — used by K16, K19, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6, TB12

### `design/cross-platform/cards/K2-rail.jsx`

- `QuickThemeToggler` :5 — ── quick-theme-toggler (161:8732): previews the theme it switches to, so its swatch never follows the active theme ── — used by K2, K52, AS0, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7 and 215 more (2 cards, 225 frames)
- `withHotspot` :40 — used by K2, K52, AS0, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7 and 215 more (2 cards, 225 frames)
- `Rail` :47 — ── Rail: app-bar sidebar, 56 (--rail) ── Items are 40 squares (--rail-item), radius 8, 8 apart and 8 from the rail's edges; the active one is a surface2 fill… — used by K2, K52, AS0, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7 and 215 more (2 cards, 225 frames)
- `MobileNav` :102 — `floating` lays the bar over the bottom of a scrolling page, which then ends in MOBILE_NAV_AREA of padding so its last row can clear the pill. — used by K52, AM0, AM1, AM2, AM3, AM4, AM5, AM15, AM18, AM6, AM7, AM24 and 207 more (1 cards, 218 frames)

### `design/cross-platform/cards/K20-about.jsx`

- `VersionRow` :11 — One version, a row of the versions' list: an F19 value row (SettingsGroupValueRow) — the name in label-s muted-fg on the label line, with copy at its right e… — used by K20, K35, NS7, NS10, NS11, NP7, NM1, NM51, NM52, NM53, NM54, NM55 and 76 more (2 cards, 86 frames)
- `VersionsList` :22 — The versions as one list: one F19 block (surface, no ring, radius 8 on the desktop, 12 on the phone) of the rows, divided by its lines, across the page's col… — used by K20, NS7, NS10, NS11, NP7, NM1, NM51, NM52, NM53, NM54, NM55, NM56 and 73 more (1 cards, 84 frames)
- `SupportRow` :35 — The entry to the diagnostics for a provider's support (K26–K28): «Support» and the F1 secondary «Collect diagnostics» at the end of one F19 row — 40 on the d… — used by K20, NS7, NS10, NS11, NP7, NM1, NM51, NM52, NM53, NM54, NM55, NM56 and 73 more (1 cards, 84 frames)
- `LicencesRow` :47 — The entry to the open-source licences: one F19 link row, description and «Open-source licences» with › 12 — 40 on the desktop, 48 on the phone — in a block o… — used by K20, NS7, NS10, NS11, NP7, NM1, NM51, NM52, NM53, NM54, NM55, NM56 and 73 more (1 cards, 84 frames)
- `ReceiveFromTvRow` :58 — The entry to what a TV sends (K38, B-0473): one F19 link row, devices, «Receive from TV» and › 12 — 40 on the desktop, 48 on the phone — in a block of its ow… — used by K20, NS7, NS10, NS11, NP7, NM1, NM51, NM52, NM53, NM54, NM55, NM56 and 73 more (1 cards, 84 frames)
- `AboutTab` :68 — The desktop About tab: the versions, 24, the support row, 24, Receive from TV, 24, the licences' row, in the page's column. — used by K20, NS7, NS10, NS11, NP7, DS1, DS2, DS3, DS4, DS5, DS6, DS7 and 7 more (1 cards, 18 frames)
- `AboutPhone` :82 — The phone's ABOUT section: the versions, then Support, Receive from TV and the licences' row, 24 apart, one F19 block each. — used by K20, NM1, NM51, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59, NM60 and 55 more (1 cards, 66 frames)
- `licenceGroupsFor` :161 — used by K20, NS10, NS11, NM44, NM45, NM46, TV40, TB18
- `LicencesNote` :182 — The line at the top of the list: the shipped app links GPL-3.0 engines, so as distributed it is a GPL-3.0 combined work, while its own sources stay MPL-2.0 (… — used by K20, NS10, NS11, NM44, NM45, NM46, TV40, TB18
- `LicenceRow` :202 — One component: its name over its licence, › 12 — an F19 link row; a tap opens the licence's text as the next step of the same container. — used by K20, NS10, NS11, NM44, NM45, NM46, TV40, TB18
- `LicencesList` :208 — The list: the note, then one section per group — an overline over one F19 block — 24 apart, from the top of the container's body. — used by K20, NS10, NS11, NM44, NM45, NM46, TV40, TB18
- `LicenceText` :222 — One licence's text: the paragraphs in body strong-muted, wrapping in full, 12 apart; never a field, never cut. — used by K20, NS10, NS11, NM44, NM45, NM46, TV41, TB18
- `ScrolledToLicence` :233 — Starts the nearest scroller at the row of `name`, so the cut falls between rows. — used by NM44, NM45, NM46
- `LicencesDrawer` :252 — The container. — used by NS10, NS11, TB18
- `LicencesSheet` :267 — The phone: the F6 sheet without × (swipe, back, scrim), description in the header, up to 80 % (675); the body scrolls under the 36 fade. — used by NM44, NM45, NM46

### `design/cross-platform/cards/K21-phone-routing.jsx`

- `NavRow` :12 — used by K21, K24, NM1, NM51, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59 and 57 more (2 cards, 67 frames)
- `NavGroup` :19 — ids: the rows of one block — routing under CONNECTION, logs and inspector on the Info screen. — used by K21, K24, NM1, NM51, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59 and 57 more (2 cards, 67 frames)
- `PhoneConnection` :34 — The phone's CONNECTION: the connection mode's block (K15; `mode` and `proxy`, ConnectionModeGroup's), 24 under it its settings' group, then 24 under that the… — used by NM1, NM51, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59, NM60, NM27 and 52 more (0 cards, 64 frames)
- `PhoneRuleRow` :62 — used by K21, NM7, NM23, NM8, NM24, NM25, NM26, NM29, NM30, NM31, NM32, NM9 and 10 more (1 cards, 21 frames)
- `PhoneRulesBar` :108 — Above the phone's rows: at rest the F1 secondary «Add rule» across the column and under it the filter chips; with a selection, the count and «Cancel» (F1 sec… — used by K21, NM7, NM23, NM8, NM24, NM25, NM26, NM29, NM30, NM31, NM32, NM9 and 10 more (1 cards, 21 frames)
- `RuleFormField` :140 — One labelled field of the rule's form: the label in row-title, 8 under it the control. — used by K16, K21, NP31, NP32, NM24, NM25, NM26, NM30
- `RuleForm` :154 — The rule's form, the F6 sheet's body: Type (RuleTypeChoices: wrapping F1 secondaries 40, the chosen one green), Value (the F2 field in code with its message… — used by K16, K21, NP31, NP32, NM24, NM25, NM26, NM30
- `RuleSheet` :176 — «Add rule» and a tap on a rule open this F6 sheet, without ×. — used by K21, NM24, NM25, NM26, NM30
- `PhoneGroupSection` :198 — The selected group's section on the phone: its header with ⋮ (`menu` opens it) — for a provider's group the reset line and its profile's state (`profile`), f… — used by K21, NM7, NM23, NM8, NM24, NM25, NM26, NM29, NM30, NM31, NM32, NM9 and 10 more (1 cards, 21 frames)
- `PhoneRoutingAdvanced` :218 — Advanced Routing on the phone's Routing screen, the desktop's columns stacked: the settings that belong to no group (Catch All, FakeIp) as one F19 block; the… — used by K21, NM7, NM23, NM8, NM24, NM25, NM26, NM29, NM30, NM31, NM32, NM9 and 10 more (1 cards, 21 frames)
- `phoneStage` :241 — used by K21

### `design/cross-platform/cards/K22-connection-info.jsx`

- `AddressValue` :25 — An address in code-s fg, or the family's phrase in body-s muted-fg. — used by K22, IP1, IP2, IP3, IP6, IP4, IP5, IP7, IP8, IP9, IP10, IP11 and 12 more (1 cards, 23 frames)
- `StatusWord` :30 — used by K22, IP1, IP2, IP3, IP6, IP4, IP5, IP7, IP8, IP9, IP10, IP11 and 12 more (1 cards, 23 frames)
- `StripSlot` :37 — A slot of the strip: its parts 8 apart (an icon 12 and its value 4 apart), on the strip's centre line. — used by K22, IP1, IP2, IP3, IP6, IP4, IP5, IP7, IP8, IP9, IP10, IP11 and 4 more (1 cards, 15 frames)
- `ConnectionStrip` :53 — advanced, under the window header across the body: 40 (the desktop's 32 grid), padding 0 24, slots 24 apart, a 1 px border line under it. — used by K22, IP1, IP2, IP3, IP6, IP4, IP5, IP7, IP8, IP9, IP10, IP11 and 4 more (1 cards, 15 frames)
- `proxyAccessValues` :140 — used by K22, SS8, SM13
- `proxyUrl` :145 — What «Copy as URL» copies: socks5://login:password@host:port, or socks5://host:port without Auth. — used by no card or frame
- `ProxyAddressLink` :149 — The address where a status names it — under the mascot (K9), at the strip's end, in the phone's card, beside the advanced home's mode chip (K4): an F1 link ·… — used by K22, IP1, IP2, IP3, IP6, IP4, IP5, IP7, IP8, IP9, IP10, IP11 and 12 more (1 cards, 23 frames)
- `ProxyAccessBody` :157 — The panel's body, one content in the drawer and the sheet: one F19 block of value rows — Address, Login, Password — each its value in code-s fg, wrapping at… — used by K22, SS8, SM13
- `ProxyAccessFooter` :171 — The footer: «Copy as URL», an F1 secondary across the width with copy — the one string an app that takes a proxy URL needs (proxyUrl); it confirms itself, th… — used by K22, SS8, SM13
- `ProxyAccessDrawer` :174 — The desktop: the F12 drawer titled with the mode's word; ×, Esc and the scrim close it. — used by SS8
- `ProxyAccessSheet` :183 — The phone: the F6 sheet without ×, with the mode row's lan; swipe, Back and the scrim close it. — used by SM13
- `ConnectionSummaryCard` :199 — The phone's Info screen: K13's setting card with mobiledata_arrows and the status word in its colour; under the header the rows, no fill. — used by K22, IM1, IM9, IM14, TV31, TV80, TB14, TB24, TB25

### `design/cross-platform/cards/K23-logs.jsx`

- `LogLevelSegmented` :22 — K14's segmented control, one colour: the selected level is the picked green. — used by K23, IP1, IP2, IP4, IP7, IM2, IM3, IM6, IM7, TV32, TB14
- `LogsToolbar` :29 — The Logs toolbar: «Log level» in label muted-fg and the level, the search, the stream actions. — used by K23, IP1, IP2, IP4, IP7, IM2, IM3, IM6, IM7
- `logTemplate` :57 — Time 88, Level 56, Component 136, Message the rest. — used by K23, IP1, IP2, IP4, IP7, TV32
- `LogsTableHead` :60 — used by K23, IP1, IP2, IP4, IP7, TV32
- `LogRow` :67 — A log line: 32, padding 0 16, radius 12, code-s on one line each, cut with an ellipsis: the time in muted-fg, the level as the core writes it in its colour,… — used by K23, IP1, IP2, IP4, IP7, TV32
- `LogsTable` :78 — used by K23, IP1, IP2, IP4, IP7
- `PhoneLogRow` :89 — The phone's log line: the time in muted-fg and the level in its colour over the message in fg. — used by K23, IM2, IM3, IM6, IM7, TB14

### `design/cross-platform/cards/K24-inspector-recording.jsx`

- `ruPlural` :10 — The recording's words, and the toolbar's around them, in the locales its width is checked in: English, which every frame draws; Russian, the longest line; Ge… — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 17 more (1 cards, 28 frames)
- `RecordingDot` :37 — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 16 more (1 cards, 27 frames)
- `RecordingClock` :49 — The time left: the dot, 8, then «4:12 left» — the minutes and seconds in code-s fg, so the digits do not shift as they count, the word in body-s strong-muted. — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 16 more (1 cards, 27 frames)
- `recordingCount` :64 — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 14 more (1 cards, 25 frames)
- `RecordingCount` :67 — What the buffer holds once the recording has stopped: body-s muted-fg. — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 14 more (1 cards, 25 frames)
- `RecordingStatus` :73 — state: recording — the time left; stopped — the count; idle, before the first recording — nothing: Start recording stands alone in its place, and the list un… — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 14 more (1 cards, 25 frames)
- `RecordingButton` :81 — Stop while it runs, Start recording before the first and once it has stopped: one F1 secondary in one place. — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 14 more (1 cards, 25 frames)
- `RecordingControl` :87 — The desktop toolbar's recording, in the place pause holds in Logs: the status, 12, the button. — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 7 more (1 cards, 18 frames)
- `PhoneRecordingLine` :98 — The phone's recording line, the toolbar's first: 32, the status at the left, the F1 secondary compact (32) at the right edge, on one centre line. — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 7 more (1 cards, 18 frames)
- `PhoneInspectorActions` :108 — The phone Inspector's header: Clear and Share, in the places they hold in Logs' header; pause has no place here. — used by K24, IM4, IM5, IM8, IM10, IM11, IM12, IM13, TB24, TB25
- `InspectorRecordingSpecimens` :120 — used by K24

### `design/cross-platform/cards/K24-inspector.jsx`

- `outcomeOf` :10 — Which outcome a connection had: block and a rejected connection are reject, direct is direct, and whatever leaves through a server is proxy — the tags proxy… — used by K24, K25, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1 and 15 more (2 cards, 25 frames)
- `outcomeColor` :21 — The core's outbound tag in its K16 colour: proxy and proxy-N accent-green, direct accent-blue, block and a rejected connection accent-pink, the core's own pl… — used by K24, K25, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1 and 15 more (2 cards, 25 frames)
- `byOutcome` :32 — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 14 more (1 cards, 25 frames)
- `OutcomeFilter` :38 — K14's segmented control, one colour, as the log level is: the selected tab is the picked green, the others strong-muted, and the outcomes keep their colours… — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 14 more (1 cards, 25 frames)
- `InspectorToolbar` :58 — The Routing Inspector's toolbar: no level — the level drives logs, not the inspector — and the outcome filter in the level's place, before the search. — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 7 more (1 cards, 18 frames)
- `NoConnections` :113 — A list with nothing to show: one line in body muted-fg on the rows' text inset, no illustration, as an empty list reads elsewhere (K16 «No rules», K30 «No no… — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 14 more (1 cards, 25 frames)
- `inspectorTemplate` :137 — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 5 more (1 cards, 16 frames)
- `InspectorTableHead` :148 — `handle` draws one edge in a state, to show it: { column: 'Outbound', state: 'hover' } — the edge before that column. — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 5 more (1 cards, 16 frames)
- `NamedOutbound` :170 — The outbound of a connection that took a named server, group or chain (a rule's «server» outcome, K16): the target's name in fg with the glyph the Route to p… — used by K24, K25, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1 and 15 more (2 cards, 25 frames)
- `InspectorRow` :192 — A connection: 32, padding 0 16, gap 8, radius 12, code-s: the time and network in muted-fg, host:port in strong-muted, source and inbound in fg, the outbound… — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 5 more (1 cards, 16 frames)
- `InspectorTable` :208 — `filter`: the outcome tab; `selected` and `hover` count the rows it leaves. — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 5 more (1 cards, 16 frames)
- `PhoneInspectorList` :218 — The phone's list of connections under the outcome tab. — used by K24, IM4, IM5, IM8, IM10, IM11, IM12, IM13, TB24, TB25
- `PhoneInspectorRow` :229 — The phone's connection: host:port in fg over the time, the network and the outbound in their colours, or the named target, which gives way first. — used by K24, IM4, IM5, IM8, IM10, IM11, IM12, IM13, TB24, TB25
- `tableHeight` :247 — used by K24

### `design/cross-platform/cards/K25-record-details.jsx`

- `DetailField` :12 — A field: the label in label-s muted-fg in a 96 column, 8, the value in code 14/20 on one line. — used by K25, IP2, IP3, IP12, IP13, IS2, IM3, IM5
- `detailValue` :29 — used by K25, IP2, IP3, IP12, IP13, IS2, IM3, IM5
- `columnTitle` :33 — The record's name: a log by its time, a connection by its host. — used by K25, IP2, IP3, IP12, IP13, IS2, IM3, IM5
- `sheetTitle` :34 — used by K25, IP2, IP3, IP12, IP13, IS2, IM3, IM5
- `copyAction` :36 — used by K25, IP2, IP3, IP12, IP13, IS2, IM3, IM5
- `RecordDetails` :45 — The containers of the same fields. — used by K25, IP2, IP3, IP12, IP13, IS2, IM3, IM5
- `LogDetails` :74 — A log: named by its time; the level in its colour, the component, the whole message. — used by K25, IP2, IM3
- `splitAddress` :87 — host:port, IPv6 in brackets, as the core writes it → the host and the port. — used by K25, IP3, IP12, IP13, IS2, IM5
- `ConnectionDetails` :97 — A connection: named by its host; the port, network, source, inbound, the outbound in its colour or its named target, the engine, the time and the rule. — used by K25, IP3, IP12, IP13, IS2, IM5

### `design/cross-platform/cards/K26-diagnostics-provider.jsx`

- `DiagnosticsProviderList` :10 — One provider is picked: K10's choice rows, LIST_GAP apart — 8 on the phone, none in the drawer. — used by K26, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5 and 2 more (1 cards, 13 frames)
- `CheckAddressRow` :25 — One address: the F2 config field, wrapping at the URL's tokens and growing by 20 lines, with its message line, and the icon-btn that removes it on the field'… — used by K26, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5 and 5 more (1 cards, 16 frames)
- `CheckAddressesSection` :40 — «Check addresses», a section with no card: a 32 line with the overline and, at its right, the disclosure glyph in its 32 slot — ⌄ collapsed (the default), ⌃… — used by K26, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5 and 5 more (1 cards, 16 frames)
- `DiagnosticsProviderStep` :73 — Step 1: the providers and, 24 under them, the addresses' section; «Run» is the footer. — used by K26, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5 and 2 more (1 cards, 13 frames)

### `design/cross-platform/cards/K27-diagnostics-run.jsx`

- `Millis` :21 — A number in code-s with «ms» in muted-fg, as K8 writes the ping. — used by K27, DS1, DS2, DS3, DS4, DS5, DS6, DS7, DS8, DP1, DP2, DP3 and 13 more (1 cards, 24 frames)
- `ChecksPassed` :31 — «6/6»: every check passed in accent-green, some in accent-yellow. — used by K27, DS1, DS2, DS3, DS4, DS5, DS6, DS7, DS8, DP1, DP2, DP3 and 13 more (1 cards, 24 frames)
- `DiagnosticServerRow` :39 — One server of the run, 32, padding 0 12, radius 12, no ring: flag 16, the name in body, then its state. — used by K27, DS1, DS2, DS3, DS4, DS5, DS6, DS7, DS8, DP1, DP2, DP3 and 13 more (1 cards, 24 frames)
- `DiagnosticsListHead` :69 — The head over the rows: 24, overline muted-fg, a border line under it, the rows' padding and columns. — used by K27, DS1, DS2, DS3, DS4, DS5, DS6, DS7, DS8, DP1, DP2, DP3 and 13 more (1 cards, 24 frames)
- `DiagnosticsProgress` :82 — «12 of 30 servers», one body-s muted-fg line: the step indicator above is the only bar. — used by K27, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5 and 3 more (1 cards, 14 frames)
- `DiagnosticsList` :89 — The rows under their head; `height` fixes the list's own scroller (the phone's sheet), else it takes what its column leaves (the drawer). — used by DS1, DS2, DS3, DS4, DS5, DS6, DS7, DS8, DP1, DP2, DP3, DP4 and 12 more (0 cards, 24 frames)

### `design/cross-platform/cards/K28-diagnostics-result.jsx`

- `DiagnosticsSummary` :9 — «28 of 30 servers answering» in the title role; a stopped run says so under it in body-s muted-fg, with the servers checked out of the provider's total (`tot… — used by K28, DS1, DS2, DS3, DS4, DS5, DS6, DS7, DS8, DP1, DP2, DP3 and 12 more (1 cards, 23 frames)
- `failureCounts` :30 — The failures of a finished run, counted by kind. — used by K28, DS1, DS2, DS3, DS4, DS5, DS6, DS7, DS8, DP1, DP2, DP3 and 12 more (1 cards, 23 frames)
- `DiagnosticsActions` :41 — The footer of step 3: «Open provider support», the F1 link in its external form, only when the provider set a support-url; then two F1 buttons of equal width… — used by K28, DS1, DS2, DS3, DS4, DS5, DS6, DS7, DS8, DP1, DP2, DP3 and 11 more (1 cards, 22 frames)

### `design/cross-platform/cards/K29-share-server.jsx`

- `ServerNameRow` :5 — A server as one F19 value row: its name in body-s fg and its K8 protocol, 8 apart. — used by K8, K29, AS8, AS14, AS17, AP7, AP12, AM10, AM16, AM20, SS5, SP3 and 7 more (2 cards, 17 frames)
- `qrModules` :23 — A version-2 code's fixed patterns — three finders, their separators, the timing lines, the alignment square — over modules drawn from `seed`: a stand-in for… — used by K29, K34, K37, SS5, SP3, SM5, TV137, TV138, TV58, TV19, TV71, TV29 and 11 more (3 cards, 20 frames)
- `QrCode` :56 — The link's QR code, 240: the ink on its paper — dark on light in every theme (--qr-ink, --qr-paper) — with a 20 quiet zone, radius 12 and a border ring. — used by K29, K34, K37, SS5, SP3, SM5, TV137, TV138, TV58, TV19, TV71, TV29 and 11 more (3 cards, 20 frames)
- `ShareServer` :74 — Share — a server of the user's own: its QR code centred, 24 under it one F19 block — the server by name and protocol, and the text it was added from in full… — used by K29, SS5, SP3, SM5

### `design/cross-platform/cards/K3-empty-state.jsx`

- `EmptyState` :8 — ── Empty state "No servers" ── layout: desktop (simple body) · advanced (servers-table, text-to-button gap 16) · mobile (full-width button). — used by K3, K52, AS0, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7 and 63 more (2 cards, 73 frames)

### `design/cross-platform/cards/K30-notifications.jsx`

- `AnnouncementCard` :11 — One provider's announcement: the F8 inbox card titled with the provider's name, its text as the body, the time it arrived in the footer; no action, since an… — used by K30, US1, US2, US8, US12, US13, US14, US15, US16, UP1, UM1, UM2 and 12 more (1 cards, 23 frames)
- `NotificationCentre` :17 — The centre's body: the announcements newest first, 12 apart; with none, one line in body muted-fg. — used by K30, US1, US2, US8, US12, US13, US14, US15, US16, UP1, UM1, UM2 and 12 more (1 cards, 23 frames)
- `NotificationsDrawer` :30 — used by US1, US2, UP1, UM1, UM2, UM4
- `AnnouncementSwitches` :41 — Settings, desktop: the section «Announcements» under General's block, one F19 block with a 40 row per provider with a subscription — the provider's name as t… — used by K30, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NP37, NP1, NP18 and 3 more (1 cards, 14 frames)
- `PhoneAnnouncementSwitches` :54 — Settings, phone: the same section as one F19 block after INTERFACE, a 48 row per provider. — used by K30, NM1, NM51, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59, NM60 and 53 more (1 cards, 64 frames)

### `design/cross-platform/cards/K31-record-share.jsx`

- `asShown` :10 — used by IP4, IP5, IM6, IM7
- `asShared` :11 — used by K31, IP4, IP5, IM6, IM7, DS6, DS7, DS8, DP4, DM6, DM7, DM11 and 2 more (1 cards, 13 frames)
- `sharedTime` :14 — What leaves carries the time in UTC; the samples' device is three hours ahead of it. — used by K31, IP4, IP5, IM6, IM7, DS6, DS7, DS8, DP4, DM6, DM7, DM11 and 2 more (1 cards, 13 frames)
- `shareConnection` :42 — A Mihomo session's connections; a process rule names the app. — used by K31, IP5, DS6, DS7, DS8, DP4, DM6, DM7, DM11, DM8, DM9
- `logsOnScreen` :67 — The rows as the Logs table and the Routing Inspector show them. — used by IP4, IM6, IM7
- `connectionsOnScreen` :68 — used by IP5
- `logsShareText` :74 — What leaves, as the app writes it, for either position of the switch: logs one line a record — the time in UTC, the level, the component and the message (the… — used by K31, IP4, IM6, IM7, DS6, DS7, DS8, DP4, DM6, DM7, DM11, DM8 and 1 more (1 cards, 12 frames)
- `connectionsShareText` :75 — used by K31, IP5, DS6, DS7, DS8, DP4, DM6, DM7, DM11, DM8, DM9
- `HideAppNamesRow` :84 — «Hide app names»: one F19 row — visibility_off, the label, the F3 toggler — that toggles from anywhere on it. — used by K31, IP4, IP5, IM6, IM7, DS6, DS7, DS8, DP4, DM6, DM7, DM11 and 2 more (1 cards, 13 frames)
- `SharePreview` :94 — The preview: K7's config editor holding exactly the text that leaves, read-only — the filled look, no caret and no message line. — used by K31, IP4, IP5, IM6, IM7, DS6, DS7, DS8, DP4, DM6, DM7, DM11 and 2 more (1 cards, 13 frames)
- `ShareActions` :102 — used by K31, IP4, IP5, IM6, IM7, DS6, DS7, DS8, DP4, DM6, DM7, DM11 and 2 more (1 cards, 13 frames)
- `RecordShare` :119 — What Share opens in Logs (K23) and the Routing Inspector (K24): the F12 drawer on the desktop, the F6 sheet without × on the phone, titled «Share». — used by K31, IP4, IP5, IM6, IM7, DS6, DS7, DS8, DP4, DM6, DM7, DM11 and 2 more (1 cards, 13 frames)

### `design/cross-platform/cards/K32-tv-focus.jsx`

- `TvFocusScaled` :20 — used by K32
- `focusRow` :25 — used by K32
- `TvFocusCells` :27 — used by K32
- `TvFocusEdge` :81 — A strip of the shelf at the main column's left edge: the lead's last 40 at the left, the gutter, the main column's clip (FOCUS_ROOM outside its edge, as the… — used by K32
- `TvFocusRowEdge` :110 — A list row across the main column at C's 1.04: the row grows past the column's clip at both ends. — used by K32
- `TvFocusEdgeEnd` :137 — The shelf's end at the main column's right edge: the row stopped, Add (the last tile) focused on the column's edge, and the row's clip running on past it by… — used by K32
- `TvFocusRecord` :161 — The record under K32's grid: the four looks side by side, then the edges. — used by K32

### `design/cross-platform/cards/K32-tv-shell.jsx`

- `TvLeadHead` :13 — The navigation is the F5 pill under the logo, in the lead column, on the mascot's axis: Home, Info, Settings. — used by K33, K52, TV42, TV109, TV110, TV130, TV134, TV135, TV131, TV132, TV133, TV136 and 102 more (2 cards, 112 frames)
- `TvPage` :24 — A page with the navigation: the lead (its head, then the page's `lead`) and the main column beside it from the top. — used by TV42, TV109, TV110, TV130, TV134, TV135, TV131, TV132, TV136, TV23, TV93, TV119 and 22 more (0 cards, 34 frames)
- `TvBack` :43 — The way up from a screen: an F1 secondary with arrow_back and the name of the page Back returns to, standing in the band where a page has its logo. — used by K32, TV43, TV40, TV41, TV137, TV138, TV58, TV63, TV64, TV65, TV18, TV20 and 45 more (1 cards, 56 frames)
- `TvScreen` :53 — A screen opened from a page (adding a config, the link, the logs, a setting's choice, the diagnostics): no navigation; its band keeps the page's places — the… — used by TV43, TV40, TV41, TV137, TV138, TV58, TV63, TV64, TV65, TV18, TV20, TV49 and 44 more (0 cards, 56 frames)
- `TvScreenBand` :74 — A screen's band: the way up in the lead column, the title in the main column's place, the actions at its end. — used by K32, TV43, TV40, TV41, TV137, TV138, TV58, TV63, TV64, TV65, TV18, TV20 and 45 more (1 cards, 56 frames)
- `TvBandSpecimen` :88 — The band at the safe area's true width with the main column's edge marked, for the card's specimens: the dashed line is an annotation, not product. — used by K32
- `MarqueeMark` :105 — used by K8, K9, K32, K33, K36, K40, K52, TV133, TV1, TV2, TV3, TV4 and 101 more (7 cards, 106 frames)
- `TvMarquee` :113 — used by K8, K9, K32, K33, K36, K40, K52, TV133, TV1, TV2, TV3, TV4 and 101 more (7 cards, 106 frames)
- `tvCell` :140 — used by K32
- `TvCanvasDiagram` :142 — used by K32

### `design/cross-platform/cards/K33-tv-home-provider.jsx`

- `TvPaneHead` :8 — The name occupies up to two lines above a single line of subscription facts. — used by K33, K36, K42, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV7, TV87 and 94 more (4 cards, 102 frames)
- `SubscriptionFacts` :32 — used by K33, K36, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV7, TV87, TV88 and 61 more (3 cards, 70 frames)
- `TvSubscriptionBlocks` :83 — Updates, Routing profile and DNS blocks shared by Details (TV63–TV65) and step 4 of the add flow (TV84). — used by TV63, TV64, TV65, TV84
- `TvSubscriptionDetails` :114 — `focus` is what the D-pad holds: 'update', 'interval', 'routing' or 'dns'; `update` the button's state (calm, loading) or 'failed', which puts TV16's warning… — used by TV63, TV64, TV65
- `TvAddedSubscriptionDetails` :139 — Step 4 of the TV add flow (B-0574, TV84): two columns like TV63. — used by TV84
- `TvOptionsMenu` :164 — The F18 panel a long OK opens on the TV, at its row or tile, 4 from it: a row's under the row, 8 from its right edge (`up` above it where the screen ends fir… — used by K33, TV51, TV55

### `design/cross-platform/cards/K33-tv-home-servers.jsx`

- `TvServerRow` :40 — On the TV a long OK on a server of the user's own (or the remote's Menu key) opens its options (Rename, Share, Delete): `focus` 'menu' keeps the row lit, sur… — used by K8, K32, K33, K36, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV7 and 92 more (5 cards, 99 frames)
- `TvAutoRow` :103 — TvListArea pins the pool's Auto across the country and server columns. — used by K33, K39, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV7, TV87, TV88 and 93 more (3 cards, 102 frames)
- `TvAutoBar` :118 — used by K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV7, TV87, TV88, TV89 and 73 more (2 cards, 83 frames)
- `TvCountryHead` :137 — A country's head inside the list: the name in the overline role and the count, a quiet divider. — used by K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV7, TV87, TV88, TV89 and 78 more (2 cards, 88 frames)
- `TvCountryColumn` :165 — used by K33, K36, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV7, TV87, TV88 and 74 more (3 cards, 83 frames)
- `TvServerList` :205 — The open provider's servers, each country under its head; the provider's Auto is not among them but pinned over the area (TvListArea). — used by K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV7, TV87, TV88, TV89 and 78 more (2 cards, 88 frames)
- `MoreBelow` :243 — The list's end: a fade into the page where the list goes on. — used by K33, K52, TV40, TB19, TB18, TV135, TV131, TV132, TV133, TV1, TV2, TV3 and 111 more (2 cards, 121 frames)
- `TvListArea` :262 — The area under the head: the provider's Auto pinned across its whole width, then the countries column beside the servers; or the servers alone (`columns` fal… — used by K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV7, TV87, TV88, TV89 and 73 more (2 cards, 83 frames)
- `TvPoolPane` :280 — used by K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV7, TV87, TV88, TV89 and 41 more (2 cards, 51 frames)

### `design/cross-platform/cards/K33-tv-home-shelf.jsx`

- `TvTile` :28 — `look` 'menu' is the tile whose options a long OK has opened: lit, with no ring, the ring gone into the menu. — used by K32, K33, K36, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV6, TV7 and 70 more (4 cards, 78 frames)
- `TvAddTile` :63 — Add: the last tile, square, the add glyph alone — the one action every launcher draws as a plus. — used by K32, K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV6, TV7, TV87 and 69 more (3 cards, 78 frames)
- `shelfLength` :82 — `add` is the Add tile at the end: the TV's only way to add; a tablet adds from the band (K36) and has none. — used by K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV6, TV7, TV87, TV88 and 68 more (2 cards, 78 frames)
- `shelfOffset` :86 — used by K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV6, TV7, TV87, TV88 and 68 more (2 cards, 78 frames)
- `TvShelf` :103 — The shelf: `focus` the tile the D-pad is on ('add' for Add), `open` the tile whose servers are below, `selected` the provider of the choice in force; `start`… — used by K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV6, TV7, TV87, TV88 and 68 more (2 cards, 78 frames)
- `ShelfThumb` :139 — The track is surface2 across the main column, so the thumb reads as a place along the shelf and not as an underline of the tiles over it. — used by K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV6, TV7, TV87, TV88 and 68 more (2 cards, 78 frames)
- `TvShelfStrip` :159 — `start` is where the shelf stood when it folded: the strip shows the open tile where the shelf had it, the tile before it cut into a fade at the left, as the… — used by K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV6, TV7, TV87, TV88 and 43 more (2 cards, 53 frames)

### `design/cross-platform/cards/K33-tv-home.jsx`

- `TvHeroStatus` :20 — used by K9, K32, K33, K40, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV6 and 71 more (5 cards, 78 frames)
- `TvHero` :60 — On a tablet the logo and the navigation are the band's and the hero is the mascot and its status alone (`head` false); the mascot is the phone's D 217, its s… — used by K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV6, TV7, TV87, TV88 and 68 more (2 cards, 78 frames)
- `TvHome` :82 — Home is one page: the hero at the left under the logo and the navigation, at the right the shelf of tiles from the top of the safe area, and the open tile's… — used by K52, TV133, TV1, TV2, TV3, TV4, TV5, TV6, TV7, TV87, TV88, TV89 and 42 more (1 cards, 53 frames)
- `tvMainCell` :100 — The main column's specimens stand on the page's bg, as on the TV, so the shelf's fades meet their own colour. — used by K33

### `design/cross-platform/cards/K34-tv-link.jsx`

- `TvLinkPeer` :33 — used by K34, TV19, TV71, TV29, TV72, TV33, TV128
- `TvLinkCode` :43 — used by K34, TV19, TV71, TV29, TV72, TV33, TV128
- `TvLinkClosed` :79 — The code once it has closed, or when it could not open: no QR, the glyph and the reason in its place, `hint` in body muted-fg 4 under the reason, and one but… — used by K34, TV22, TV69, TV70
- `TvLinkText` :96 — The left of a link screen: what goes where, in a few lines, then what the user can still change (the Hide app names row for logs). — used by TV19, TV71, TV22, TV69, TV29, TV72, TV70, TV33, TV128
- `TvPayload` :111 — What leaves the TV, as a card: an icon, the name in label and its size and facts in body-s muted-fg. — used by K34, TV29, TV72, TV70, TV33
- `TvAddWays` :138 — used by K34, TV18, TV20, TV49
- `TvSystemKeyboard` :155 — used by TV20, TV46, TV47, TV45, TV48
- `TvTypingPanel` :185 — The panel alone. — used by K34, TV20, TV46, TV47, TV45, TV48
- `TvTypingOverlay` :216 — used by TV20, TV46, TV47, TV45, TV48
- `tvLinkCell` :241 — used by K34

### `design/cross-platform/cards/K35-tv-settings.jsx`

- `TvSectionList` :24 — The sections: rows of 40 with a 16 icon and the label, 4 apart, no block — the shown one surface3, the one under the D-pad surface2 and the ring. — used by K35, K36, TV42, TB19, TB18, TV109, TV110, TV130, TV134, TV135, TV131, TV132 and 29 more (2 cards, 39 frames)
- `TvSettingsPage` :56 — used by TV42, TV23, TV93, TV119, TV25, TV26, TV27, TV143, TV148, TV158, TV159
- `TvGroup` :67 — An F19 block whose rows a D-pad walks: the block lets the ring out (`TvGroup`), and the row with the D-pad on it takes the hover fill, rounded to the block's… — used by K34, K35, TV43, TV40, TV63, TV64, TV65, TV18, TV20, TV49, TV155, TV156 and 9 more (2 cards, 19 frames)
- `TvFocusRow` :71 — used by K34, K35, TV43, TV40, TV63, TV64, TV65, TV18, TV20, TV49, TV155, TV156 and 9 more (2 cards, 19 frames)
- `TvChoiceGroup` :77 — A single choice a D-pad walks (a setting's own screen: the DNS server): K16's choice rows in one F19 block, the radio alone marking the one in force; the row… — used by K35, TV43, TV60, TV61, TV67, TV68
- `TvSegmentFocus` :91 — The ring on one tab of a segmented control (K14), which clips its own segments: drawn over the control, on the tab's box, `index` tabs of `width` from its st… — used by TV36, TV76, TV77, TV78, TV79
- `TvList` :105 — used by K35, K51, TV42, TV109, TV110, TV130, TV134, TV135, TV131, TV132, TV136, TV23 and 22 more (2 cards, 32 frames)
- `TvListRow` :109 — used by K35, K51, TV42, TV109, TV110, TV130, TV134, TV131, TV132, TV136, TV23, TV93 and 10 more (2 cards, 20 frames)
- `tvRow` :117 — used by K35, TV42, TV109, TV110, TV130, TV134, TV131, TV132, TV136, TV23, TV93, TV119 and 9 more (1 cards, 20 frames)
- `TvSettingsChoice` :123 — A choice opened in place: the main column shows, over the choices, the section's name in body-s muted-fg — where Back and ← return, to the row — and the sett… — used by TV120, TV24, TV106, TV108, TV66, TV107, TV39, TV46, TV47
- `TvChoices` :139 — used by K35, TV135, TV120, TV24, TV106, TV108, TV66, TV107, TV39, TV46, TV47, TV149 and 1 more (1 cards, 12 frames)
- `MoreBelowIfTall` :152 — The fade under a level taller than the column, measured: a short level shows none. — used by TV135, TV131, TV132, TV120, TV24, TV106, TV108, TV66, TV107, TV39, TV46, TV47 and 2 more (0 cards, 14 frames)
- `tvDnsChoices` :174 — used by TV39, TV46, TV47
- `TvInterfaceBody` :183 — `reduceMotion`: the Reduce motion row's toggle (K40) after App theme, off unless the frame shows it on. — used by K35, TV23, TV93, TV119
- `TvRoutingBody` :198 — used by K35, TV109, TV110, TV25, TV62, TV44
- `tvRuleTypeFor` :221 — used by TV60, TV61
- `TvSplitTunnelingLead` :227 — `ruleType` is the list in force; `focus` what the D-pad holds in the lead: 'hide' or a rule type. — used by K35, TV60, TV61, TV67, TV68
- `TvSplitTunnelingList` :243 — `ruleType` is the list the ticked apps are in; `focus` the app the D-pad holds. — used by TV60, TV61, TV67, TV68
- `TvToastLayer` :271 — used by TV109, TV110, TV133, TV62, TV44, TV151
- `TvConnectionBody` :283 — `ownTraffic`: K50's row, last (B-0460, a proposal); its focus is `focus` ownTraffic. — used by K35, TV42, TV148, TV158, TV159
- `TvProxyBody` :309 — used by K35, TV43
- `TvNotificationsBody` :336 — used by K35, TV26
- `TvAboutBody` :352 — About: the versions to read, with no copy buttons (nothing to paste them into) and no focus, then Collect diagnostics, which opens the wizard's screens, and… — used by K35, TV27, TV143
- `TvLicencesList` :367 — The licences on a screen of their own (K20): the note with the source's address written out, the groups as F19 blocks the D-pad walks; the row under the D-pa… — used by TV40
- `TvLicenceText` :380 — One licence's text on a screen under the licences: the text in a surface block the D-pad holds — the hover fill and the ring outside it — ↑↓ scrolling it; th… — used by TV41
- `TvInfoLinks` :394 — Info: the two record screens as F19 link rows in the lead, under the navigation, where Settings keeps its sections; the K22 card stands in the main column. — used by K35, TV31, TV80
- `tvSettingsCell` :406 — used by K35

### `design/cross-platform/cards/K36-tablet-pages.jsx`

- `TabletHome` :11 — Home is the TV's one page at touch density: the hero (TvHero, no logo — the band holds it) in the lead, the shelf and the open tile's head and servers in the… — used by TB1, TB2, TB3, TB4, TB5, TB6, TB7, TB8, TB9, TB10, TB20, TB21 and 13 more (0 cards, 25 frames)
- `TabletHead` :29 — The open tile's head on a tablet: the TV's, with the provider's ⋮ after Update and Ping all. — used by K36, TB1, TB2, TB3, TB6, TB7, TB8, TB10, TB20, TB21, TB22, TB23 and 10 more (1 cards, 21 frames)
- `TabletProviderMenu` :34 — The F18 menu of the open provider, under the head's ⋮ and right-aligned on it (the column's right edge). — used by TB10
- `TabletPage` :48 — A page with the band: the lead and the main column under it. — used by TB19, TB18, TB11, TB12, TB13, TB14, TB24, TB25, VB2, GB1
- `TabletLead` :64 — used by TB19, TB18, TB11, TB12, TB13, TB14, TB24, TB25, VB2, GB1
- `TabletScroll` :70 — A column that scrolls on its own, ending in a fade where it goes on. — used by TB19, TB18, TB11, TB12, TB13, VB2, GB1
- `TabletSettings` :90 — used by TB19, TB18, TB11, TB12, TB13, VB2, GB1
- `TabletInfo` :103 — Info: the K22 card in the lead, beside the hero's place on Home; in the main the K13 tabs Logs and Routing Inspector with the stream's actions at the line's… — used by TB14, TB24, TB25
- `TabletLogsToolbar` :122 — The Logs toolbar on one line: «Log level» and the level, then the search across the rest — every control 32. — used by TB14
- `TabletInspectorActions` :136 — The Inspector's end of the tabs' line, in the places Logs' actions hold: the recording where pause stands — its status, 12, the F1 secondary compact (32, the… — used by TB24, TB25
- `TabletInspectorToolbar` :150 — The Inspector's toolbar on one line: the outcome tabs (4 × 72) in the level's place, then the search across the rest — every control 32. — used by TB24, TB25
- `TabletPortraitBand` :168 — The phone's top-bar across the portrait screen: the logo, then Add, QR and the bell at the right. — used by TB16, LB1
- `TabletPortraitHome` :180 — used by TB16
- `TabletPortraitStage` :199 — used by TB16, LB1

### `design/cross-platform/cards/K36-tablet-stage.jsx`

- `tabletGeometry` :25 — The lead column holds the hero, the settings' sections or the connection card; the main column the rest. — used by K36, K39, TB19, TB18, TB1, TB2, TB3, TB4, TB5, TB6, TB7, TB8 and 29 more (2 cards, 39 frames)
- `TabletStatusBar` :38 — The device's chrome, not the app's: the clock at the left, signal, Wi-Fi and battery at the right. — used by TB19, TB18, TB1, TB2, TB3, TB4, TB5, TB6, TB7, TB8, TB9, TB10 and 29 more (0 cards, 41 frames)
- `TabletGestureBar` :55 — used by TB19, TB18, TB1, TB2, TB3, TB4, TB5, TB6, TB7, TB8, TB9, TB10 and 29 more (0 cards, 41 frames)
- `TabletKeyboard` :67 — used by TB19, TB18, TB1, TB2, TB3, TB4, TB5, TB6, TB7, TB8, TB9, TB10 and 27 more (0 cards, 39 frames)
- `TabletStage` :77 — A frame: the system's bars, the app inside its insets, and `overlay` (a scrim with a drawer, a dialog) from the status bar down to the screen's bottom, or to… — used by TB19, TB18, TB1, TB2, TB3, TB4, TB5, TB6, TB7, TB8, TB9, TB10 and 27 more (0 cards, 39 frames)
- `TabletBand` :98 — The band over both columns, 56: the logo centred over the lead, on the mascot's axis as on the TV; over the main the F5 pill at its start and at its end the… — used by TB19, TB18, TB1, TB2, TB3, TB4, TB5, TB6, TB7, TB8, TB9, TB10 and 23 more (0 cards, 35 frames)
- `useTabletGeometry` :116 — used by TB19, TB18, TB1, TB2, TB3, TB4, TB5, TB6, TB7, TB8, TB9, TB10 and 23 more (0 cards, 35 frames)

### `design/cross-platform/cards/K36-tablet.jsx`

- `TabletDiagram` :5 — used by K36
- `TabletCell` :35 — A specimen stands on the page's bg in the phone scope, inside the tablet's geometry. — used by K36
- `tabletCell` :43 — used by K36

### `design/cross-platform/cards/K37-hotspot-page.jsx`

- `hotspotState` :41 — Running is told by the tunnel and the block switch. — used by K37, HS1, HS2, HS3, HS4, HS5, HS6, HS7, HP1, HP2
- `bandLabel` :57 — used by K37, HS1, HS2, HS3, HS4, HS5, HS6, HS7, HP1, HP2
- `wifiQrText` :61 — The text the Share Wi-Fi code carries: the standard a phone's camera reads (WPA, the name, the password), with \ ; , : " in the name or the password escaped… — used by K37
- `HotspotStateAction` :69 — The state's one action, at the state row's end: an F1 secondary, 32 (the desktop's --control), in every state — on the air, with the tunnel up or down, «Shar… — used by K37, HS1, HS2, HS3, HS4, HS5, HS6, HS7, HP1, HP2
- `HotspotStateRow` :78 — The state row: «Wi-Fi hotspot», the state as its second line in the state's colour, the state's action at the row's end; a failed start reads «Couldn't start… — used by K37, HS1, HS2, HS3, HS4, HS5, HS6, HS7, HP1, HP2
- `HotspotNetworkRow` :95 — The network on the screen: one F19 facts row — Network name, Password masked in code (read whole in Share Wi-Fi or in the panel), Band — and one › on its cen… — used by K37, HS1, HS2, HS3, HS4, HS5, HS6, HS7, HP1, HP2
- `BlockWithoutVpnRow` :112 — What the devices get while the tunnel is down: an F19 row of 40, the label and the F3 toggler, a press anywhere on the row toggles it. — used by K37, HS1, HS2, HS3, HS4, HS5, HS6, HS7, HP1, HP2
- `HotspotBlock` :118 — The hotspot's block: the state, the network, the block switch. — used by K37, HS1, HS2, HS3, HS4, HS5, HS6, HS7, HP1, HP2
- `HotspotNetworkSettings` :133 — The network's panel body, the proxy's panel's build (ProxySettings, K15): one F19 block. — used by K37, HS6, HP2
- `hotspotSave` :161 — Save, the panel's footer: the F1 secondary across the width, disabled until a value is changed and while a value has an error. — used by K37, HS6, HP2
- `HotspotNetworkDrawer` :164 — The network's panel on the desktop: the F12 drawer «Wi-Fi network» over the hotspot's screen. — used by HS6, HP2
- `HotspotShare` :176 — Share Wi-Fi's body: the code that joins the network (K29's QR code, 240, centred), 24 under it one F19 block — Network name in body fg and Password in code f… — used by K37, HS7
- `HotspotShareDrawer` :193 — Share Wi-Fi on the desktop: the F12 drawer over the hotspot's screen, no footer: ×, Esc and the scrim close it. — used by HS7
- `DeviceFacts` :203 — A device's second line: the address and the MAC in code-s, two slots 8 apart with no separator; a blocked device shows «Blocked» in place of the address — it… — used by K37, HS1, HS2, HS3, HS4, HS5, HS6, HS7, HP1, HP2
- `DeviceRow` :215 — A device: an F19 row of 48 — `devices` 16 (a blocked one `block`), the host name in row-title («Unnamed device» when the lease gives none), the facts as its… — used by K37, HS1, HS2, HS3, HS4, HS5, HS6, HS7, HP1, HP2
- `HotspotDevices` :231 — DEVICES: the overline and, at its line's end, how many are on the network of 8 (Windows' count: a blocked device on the network holds a place); the rows in o… — used by K37, HS1, HS2, HS3, HS4, HS5, HS6, HS7, HP1, HP2
- `HotspotPage` :253 — The screen's content, in the page's 640 column: the hotspot's block, 24, the devices. — used by HS1, HS2, HS3, HS4, HS5, HS6, HS7, HP1, HP2

### `design/cross-platform/cards/K38-device-link.jsx`

- `tvName` :12 — used by K38, AS21, AS22, AS26, AS25, AS23, AS24, AP16, AM24, AM25, AM31, AM26 and 15 more (1 cards, 26 frames)
- `LinkField` :24 — One labelled field of the form: the label in label, 8, the F2 config field on one line (code 14/20: an address and a code are values typed from the TV's scre… — used by K38, AS21, AS22, AS26, AS25, AS23, AS24, AP16, AM24, AM25, AM31, AM26 and 15 more (1 cards, 26 frames)
- `LinkCodeForm` :43 — The two fields Send to TV and Receive from TV open on, on the phone and the desktop alike: Address and Code, as the TV labels them under its QR (K34), 16 apart. — used by K38, AS21, AS22, AS26, AS25, AS23, AS24, AP16, AM24, AM25, AM31, AM26 and 15 more (1 cards, 26 frames)
- `LinkFailure` :83 — used by K38, AM27, AM28
- `LinkConnecting` :104 — The link opening after a scan, in the camera's place: the code read is a TV's, and the sheet connects to it at once — the scan is the person's action, there… — used by K38, AM33
- `LinkPeerAddress` :122 — used by K38, AS21, AS22, AS26, AS25, AS23, AS24, AP16, AM24, AM25, AM31, AM26 and 16 more (1 cards, 27 frames)
- `LinkPeer` :130 — The TV at the other end, once the link is open, at the top of what follows: «To <TV>» while a config is chosen to go, «From <TV>» over what came — body muted… — used by K38, AS21, AS22, AS26, AS25, AS23, AS24, AP16, AM24, AM25, AM31, AM26 and 15 more (1 cards, 26 frames)
- `LinkConfigChoice` :152 — used by K38, AS21, AS22, AS26, AS25, AS23, AS24, AP16, AM24, AM25, AM31, AM26 and 6 more (1 cards, 17 frames)
- `LinkChosenConfig` :175 — used by K38, AS21, AS22, AS26, AS25, AS23, AS24, AP16, AM24, AM25, AM31, AM26 and 6 more (1 cards, 17 frames)
- `LinkSent` :191 — Sent: check_circle 32 in accent-green-fg, «Sent to <TV>» in title, what went and what the TV asks next in body muted-fg — the config waits at the TV's K7 ste… — used by K38, AS21, AS22, AS26, AS25, AS23, AS24, AP16, AM24, AM25, AM31, AM26 and 6 more (1 cards, 17 frames)
- `LinkReceiving` :206 — Receiving: the link is open and the TV is sending — the F1 loader and the TV's name, centred, and 4 under the name its address, as in LinkPeer. — used by K38, DS6, DS7, DS8, DP4, DM6, DM7, DM11, DM8, DM9
- `LinkContainer` :222 — The phone's sheet (F6, no ×) and the desktop's drawer (F12). — used by AS21, AS22, AS26, AS25, AS23, AS24, AP16, AM24, AM25, AM31, AM26, AM29 and 14 more (0 cards, 26 frames)
- `linkAction` :238 — used by AS21, AS22, AS26, AS25, AS23, AS24, AP16, AM24, AM25, AM31, AM26, AM29 and 14 more (0 cards, 26 frames)
- `SendToTv` :247 — Send to TV, step by step. — used by AS21, AS22, AS26, AS25, AS23, AS24, AP16, AM24, AM25, AM31, AM26, AM29 and 5 more (0 cards, 17 frames)
- `ReceiveFromTv` :271 — used by DS6, DS7, DS8, DP4, DM6, DM7, DM11, DM8, DM9
- `linkSheetStage` :319 — The specimens stand on the containers' surface, as in the sheet and the drawer. — used by K38
- `linkDrawerStage` :320 — used by K38

### `design/cross-platform/cards/K4-status-bar.jsx`

- `TrafficBar` :5 — ── bottom-status-bar (11:6747) ── — used by K4, K11, K16, K21, K33, K36, K52, AS11, AS12, AS18, AS19, AS20 and 376 more (7 cards, 381 frames)
- `DesktopStatusRow` :27 — used by K4, K52, AS11, AS12, AS18, AS19, AS20, AP9, AP10, AP13, AP14, AP15 and 288 more (2 cards, 298 frames)
- `DetailCell` :47 — used by K4, K52, AS11, AS12, AS18, AS19, AS20, AP9, AP10, AP13, AP14, AP15 and 288 more (2 cards, 298 frames)
- `StatusDetails` :60 — status-details/desktop (18:8266): floats above the bar when Details is open. — used by K4, K52, AS11, AS12, AS18, AS19, AS20, AP9, AP10, AP13, AP14, AP15 and 288 more (2 cards, 298 frames)
- `SubscriptionsHeader` :95 — used by K4, K52, AP0, AP1, AP2, AP3, AP5, AP11, AP6, AS11, AS12, AS18 and 298 more (2 cards, 308 frames)
- `StatusBar` :108 — variant: desktop-collapsed · desktop-opened · mobile-refill · type4 · advanced-mode connected: the desktop bar leads with the session's duration only while a… — used by K4, K52, AS11, AS12, AS18, AS19, AS20, AP9, AP10, AP13, AP14, AP15 and 288 more (2 cards, 298 frames)
- `SubscriptionsFooter` :166 — The advanced footer under the details column, as drawn with no subscriptions (73:16021). — used by K4, AP0, AP1, AP2, AP3, AP5, AP11, AP6, AP7, AP12, AP8
- `ModeChip` :188 — used by K4, AP0, AP1, AP2, AP3, AP5, AP11, AP6, AP7, AP12, AP8, AP9 and 31 more (1 cards, 42 frames)
- `ModeLine` :206 — used by K4, AP0, AP1, AP2, AP3, AP5, AP11, AP6, AP7, AP12, AP8, AP9 and 31 more (1 cards, 42 frames)

### `design/cross-platform/cards/K40-power-comet-motion.jsx`

- `cometTimeline` :11 — The comet's moments as one timeline: `ms` from the start of connecting, the outcome arriving at `outcomeAt` ms. — used by K40, SM41, SM42, SM43, SM44
- `posedBtn` :26 — used by K40
- `CometStrip` :33 — A row of moments: each a button with its time under it, in a cell that holds Arrival's ring at its widest (12 px out). — used by K40
- `msText` :55 — used by K40
- `cometStripMoments` :57 — used by K40
- `useSpecimenClock` :85 — A clock for a live specimen: `cycle` ms on a loop while the page's pause pill is live (or `always`), else held at `start`; `replay()` plays one cycle from `f… — used by K40
- `CometLive` :111 — The live specimen: a scene plays on a loop — idle, connecting, the outcome, a pause — at the large and the medium size, K9 under the large. — used by K40
- `CometMotionSpecimens` :141 — K40's section on the comet: the live specimen, a lap's moments, each outcome's moments, and Reduce motion beside them. — used by K40
- `IdleLive` :176 — used by K40
- `idleMoment` :200 — used by K40
- `ConnectedIdle` :202 — used by K40

### `design/cross-platform/cards/K40-reduce-motion.jsx`

- `useReduceMotion` :9 — used by K1, K9, K32, K33, K40, K42, K52, AS0, AS1, AS2, AS3, AS4 and 548 more (7 cards, 553 frames)
- `ReduceMotionOn` :11 — used by K9, K40, K42, K52, SS19, SS20, SS21, SS22, SS23, SS24, SS25, SS26 and 49 more (4 cards, 57 frames)
- `LogoStill` :34 — used by K1, K33, K40, K52, AS0, AS1, AS2, AS3, AS4, AS5, AS13, AS16 and 545 more (4 cards, 553 frames)
- `useConnectLook` :43 — used by K9, K33, K52, AS11, AS12, AS18, AS19, AS20, AP9, AP10, AP13, AP14 and 256 more (3 cards, 265 frames)
- `ConnectLookOn` :45 — used by K9, K52, SS19, SS20, SS21, SS22, SS29, SS30, SS32, SP14, SP15, SP16 and 31 more (2 cards, 41 frames)
- `OrbitRing` :77 — A ring `width` thick standing `inset` inside the button's edge, its fill `background`. — used by K9, K32, K33, K40, K42, K43, K52, AS11, AS12, AS18, AS19, AS20 and 296 more (7 cards, 301 frames)
- `cubicAt` :97 — A cubic-bezier's progress at time `x` (0–1), as CSS and Flutter's Cubic read it. — used by K9, K40, K42, K52, SM41, SM42, SM43, SM44, LM1, LM2, LM3, LM4 and 25 more (4 cards, 33 frames)
- `clamp01` :111 — used by K40, SM41, SM42, SM43, SM44
- `cometLap` :114 — Where the comet stands `ms` into connecting: the head's angle from twelve and the tail's length. — used by K40, SM39, SM41, SM42, SM43, SM44
- `closingMs` :116 — The closing run after Connected came with the comet at `from` (cometLap's): the arc left to twelve in closeMs × arc / 360. — used by K40, SM41, SM42, SM43, SM44
- `cometClosing` :117 — used by K40, SM41, SM42, SM43, SM44
- `CometArc` :188 — The comet with its head at `head` degrees from twelve and `tail` degrees behind it, at `alpha`. — used by K9, K32, K33, K40, K52, AS11, AS12, AS18, AS19, AS20, AP9, AP10 and 258 more (5 cards, 265 frames)
- `RunningComet` :202 — A lap running on the page (keyframes xp-comet-lap), caught at COMET.at when it is paused or shot. — used by K9, K32, K33, K40, K52, AS11, AS12, AS18, AS19, AS20, AP9, AP10 and 258 more (5 cards, 265 frames)
- `CometPoseOn` :215 — used by K40, SM39, SM41, SM42, SM43, SM44
- `PowerBtn` :225 — `focus` is the keyboard's and the D-pad's: F1's ring, the focus token at --focus-width (2 on every shell), 2 clear of the contour (--focus-offset-round, whic… — used by K9, K32, K33, K40, K52, AS11, AS12, AS18, AS19, AS20, AP9, AP10 and 258 more (5 cards, 265 frames)
- `HomeConnect` :288 — Connect on Home, on every shell: the mascot at D `width`, standing still in Reduce motion; or, where Power Comet is the look, the power button of the same sh… — used by K9, K33, K52, AS11, AS12, AS18, AS19, AS20, AP9, AP10, AP13, AP14 and 256 more (3 cards, 265 frames)
- `LogoStillSpecimen` :300 — The still wordmark at 1:1 on the top bar's surface, and four times larger to read its slices. — used by K40
- `powerCell` :315 — used by K40
- `withStatus` :317 — used by K40
- `mascotState` :328 — used by K40
- `stillMascot` :330 — used by K40
- `stillStatus` :331 — used by K40
- `tvStillCell` :334 — used by K40
- `tvCell` :342 — used by K40

### `design/cross-platform/cards/K42-play-button.jsx`

- `mixColour` :41 — used by K9, K42, K52, LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7 and 20 more (3 cards, 29 frames)
- `PlayMorphGlyph` :43 — used by K9, K42, K52, LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7 and 20 more (3 cards, 29 frames)
- `PlayBtn` :82 — The look is «Lens» (the person, q52): the contour and the glyph on the state's accent-bg, the mascot visor's lens tint. — used by K9, K42, K52, LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7 and 20 more (3 cards, 29 frames)
- `PlayMorphBtn` :126 — The button part-way through a change of state: the glyph morphs, the colours follow, a contour that appears, goes or breaks crossfades. — used by K9, K42, K52, LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7 and 20 more (3 cards, 29 frames)
- `ThemeCell` :185 — A cell in one theme: the theme scope is the page's own [data-theme] block, so every token below it takes that theme. — used by K42
- `PlayStateGrid` :195 — used by K42
- `PlayInteractionGrid` :226 — used by K42
- `PlayStopGrid` :256 — used by K42
- `PlayMorphGrid` :288 — used by K42
- `PlaySpeechTable` :308 — What a screen reader says, state by state: the button's label and whether it is available, and the status line's live announcement. — used by K42
- `PlayPlacementGrid` :344 — used by K42
- `PlayButtonSpecimens` :378 — used by K42

### `design/cross-platform/cards/K42-play-home-pages.jsx`

- `PhoneFacts` :8 — The open provider's facts in a phone's column: the traffic and the expiry. — used by LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7, LM8, LM11, LM26 and 7 more (0 cards, 19 frames)
- `PlayList` :23 — The phone's list: the open provider's head, its name with the arrow that opens the providers' sheet (`sheetOpen` while it is up), the search inside this prov… — used by LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7, LM8, LM11, LM26 and 7 more (0 cards, 19 frames)
- `PlayHomePhone` :44 — The phone's page. — used by LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7, LM8, LM11, LM26 and 7 more (0 cards, 19 frames)
- `PlayHomeDesktop` :95 — used by K52, LS1, LS10, LS2, LS11, LS4, LS8, LS9, LS12
- `PlayHomePortrait` :142 — used by LB1

### `design/cross-platform/cards/K42-play-home.jsx`

- `PlayBar` :18 — used by K42, LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7, LM8, LM10 and 10 more (1 cards, 21 frames)
- `PlayStatusHead` :58 — used by K42, K52, LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7, LM8 and 18 more (2 cards, 28 frames)
- `CountryStrip` :114 — used by K42, LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7, LM8, LM11 and 8 more (1 cards, 19 frames)
- `ProviderPickName` :154 — The open provider's name in its head with keyboard_arrow_down 12 after it, the two one button: a tap opens the providers' sheet; the arrow turns up while it… — used by K42, LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7, LM8, LM11 and 9 more (1 cards, 20 frames)
- `ProviderChoiceSheet` :172 — K10's search across every server stands over the providers, 12 above them, as K10 has it. — used by LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7, LM8, LM11, LM26 and 7 more (0 cards, 19 frames)
- `ProviderSearch` :240 — The search inside the open provider, the phone's field under the head (F2 search, 40). — used by K42, LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7, LM8, LM11 and 9 more (1 cards, 20 frames)
- `SearchResults` :245 — The results: `rows` a flat list by ping (inside one provider), or `countries` under their heads (across every server). — used by K52, LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7, LM8, LM11 and 16 more (1 cards, 27 frames)
- `NoServersFound` :259 — No match: K3's empty state, its title alone, in the middle of the place the results would take. — used by K52, LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7, LM8, LM11 and 16 more (1 cards, 27 frames)
- `ProviderTree` :279 — used by K42, K52, LS1, LS10, LS2, LS11, LS4, LS8, LS9, LS12
- `playCell` :314 — used by K42
- `PlayBarSpecimen` :320 — used by K42
- `PointerCell` :333 — A desktop page's column at the remote's density in a mouse's hands, for the tree's specimen. — used by K42
- `PhoneCell` :341 — used by K42

### `design/cross-platform/cards/K43-home-style.jsx`

- `homeStylesFor` :16 — used by K43, NS17, NS18, NS21, NS22, NP37, NM54
- `block` :32 — used by K2, K3, K4, K7, K8, K9, K10, K11, K12, K13, K14, K15 and 674 more (47 cards, 639 frames)
- `connectDot` :35 — used by K43, K44, NS17, NS18, NS21, NS22, NP37, NM54, OM1, OM2, OM3, OM4 and 6 more (2 cards, 16 frames)
- `playDot` :38 — used by K43, K44, NS17, NS18, NS21, NS22, NP37, NM54, OM1, OM2, OM3, OM4 and 6 more (2 cards, 16 frames)
- `rows` :39 — used by K2, K3, K4, K8, K9, K10, K11, K12, K13, K14, K15, K16 and 388 more (43 cards, 357 frames)
- `HomeStyleThumb` :57 — `scale` draws the same scheme larger, for the first run's Home style (K44, 2): the blocks grow with it, the screen's ring stays 1. — used by K43, K44, NS17, NS18, NS21, NS22, NP37, NM54, OM1, OM2, OM3, OM4 and 6 more (2 cards, 16 frames)
- `ConnectLookThumb` :76 — used by K43, NS17, NS18, NS21, NS22, NP37, NM55, TV120
- `homeStyleLabel` :109 — On the phone Home style and Connect button are value rows, as Language is (K14): the choice in force under the label and › at the row's end; a tap opens the… — used by K43, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59, NM60, OM13
- `connectLookLabel` :110 — used by K43, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59, NM60, OM13
- `HomeStyleRow` :112 — used by K43, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59, NM60, OM13
- `ConnectButtonRow` :116 — used by K43, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59, NM60, OM13
- `HomeStyleChoices` :122 — The tiles: three on the desktop, two on the phone and the tablet, where Table does not exist. — used by K43, NS17, NS18, NS21, NS22, NP37, NM54
- `ConnectButtonChoices` :135 — One tile per look; as the list grows the tiles wrap onto further lines, and the sheet scrolls past its height. — used by K43, NS17, NS18, NS21, NS22, NP37, NM55
- `HomeStyleSheet` :147 — used by K43, NM54
- `ConnectButtonSheet` :151 — used by K43, NM55
- `HomeStyleDesktopRow` :156 — The desktop's rows: the label line, and 12 under it the tiles. — used by K43, NS17, NS18, NS21, NS22, NP37
- `ConnectButtonDesktopRow` :164 — used by K43, NS17, NS18, NS21, NS22, NP37
- `AdvancedSettingsRow` :177 — used by K43, NS17, NS18, NS21, NS22, NP37, NM52, NM53, NM54, NM55, NM56, NM57 and 4 more (1 cards, 15 frames)
- `showsConnectButton` :187 — Connect button stands under Button and Table, whose Homes carry the large Connect; under List, Play in the bottom bar is the Connect, so the row is not shown. — used by NS17, NS18, NS21, NS22, NP37, NM52, NM53, NM54, NM55, NM56, NM57, NM58 and 3 more (0 cards, 15 frames)
- `PhoneGeneralGroup` :193 — The phone's Settings with these rows (the tablet takes the phone's blocks): General first, Advanced settings alone; then Interface: Home style, Connect butto… — used by K43, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59, NM60, OM13
- `PhoneInterfaceStyled` :201 — used by NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59, NM60, OM13
- `DesktopGeneralStyled` :220 — The desktop's General with these rows: Advanced settings first, alone in its block with the advanced rows it reveals (Engine and the balancer strategies); th… — used by NS17, NS18, NS21, NS22, NP37
- `themed` :255 — A specimen in a theme of its own: the theme's tokens are scoped to the wrapper. — used by K43
- `SheetBody` :264 — The tiles of both pickers as the sheet holds them, on the sheet's surface, for the four themes' row. — used by K43

### `design/cross-platform/cards/K44-first-run.jsx`

- `firstRunSteps` :10 — used by OM1, OM2, OM3, OM4, OM5, OS1, OS2, OS3, OB1, OB2
- `FirstRunHead` :30 — A step's head, centred over the column: the title in display, under it one line in body muted-fg. — used by K44, OM1, OM2, OM3, OM4, OM5, OS1, OS2, OS3, OB1, OB2
- `AddServersBody` :46 — used by K44, OM1, OM2, OM3, OM4, OM5, OS1, OS2, OS3, OB1, OB2
- `HomeLookBody` :64 — Home style: K43's thumbnails drawn larger in the picker's large tiles, which share the column; Button is chosen until another is picked. — used by K44, OM1, OM2, OM3, OM4, OM5, OS1, OS2, OS3, OB1, OB2
- `SettingsModeBody` :77 — Settings mode: the two choices in one F19 block with their radios, Standard chosen. — used by K44, OM1, OM2, OM3, OM4, OM5, OS1, OS2, OS3, OB1, OB2
- `FirstRunMascot` :82 — The visual over the first step: the mascot at rest and not pressable, as on the empty Home (K3) it leads to. — used by K44, OM1, OM2, OM3, OM4, OM5, OS1, OS2, OS3, OB1, OB2
- `FirstRunMark` :92 — The mark over a step that has no picture of its own: the step's glyph at 32 on a 56 plate of accent-bg-blue, the idle blue of Connect. — used by K44, K45, OM1, OM2, OM3, OM4, OM5, OM6, OM10, OM12, OS1, OS2 and 5 more (2 cards, 15 frames)
- `FirstRunStep` :103 — One step's content: the visual (the mascot on Add servers, the mark on Settings mode), the head, the body. — used by K44, OM1, OM2, OM3, OM4, OM5, OS1, OS2, OS3, OB1, OB2
- `firstRunAction` :121 — The step's action. — used by OM1, OM2, OM3, OM4, OM5, OS1, OS2, OS3, OB1, OB2
- `FirstRunActionBtn` :127 — used by OM1, OM2, OM3, OM4, OM5, OS1, OS2, OS3, OB1, OB2
- `PhoneFirstRun` :137 — A page of its own, no top bar: the status bar on the page's bg; a 56 row with ← (from the second step) and the K16 step indicator between two 32 slots; the s… — used by OM1, OM2, OM3, OM4, OM5
- `DesktopFirstRun` :165 — used by OS1, OS2, OS3
- `TabletFirstRun` :192 — used by OB1, OB2
- `TvFirstRun` :220 — used by TV128
- `firstRunStage` :244 — used by K44

### `design/cross-platform/cards/K45-permissions.jsx`

- `PermissionBody` :12 — One shape for both, a screen of its own over Home with no top bar, as the first run's pages stand (K44): the mark, the title and the line centred, what the s… — used by K45, OM6, OM10, OM12, OB3, OB4
- `ConsentActions` :30 — The two ways: Continue, the one consent, leads to Android's dialog; the way out returns to Home with nothing asked. — used by K45, OM6, OM10, OM12, OB3, OB4
- `PhonePermissionScreen` :39 — used by OM6, OM10, OM12
- `TabletPermissionScreen` :54 — The tablet's: the phone's screen in the first run's 480 column, centred on the screen. — used by OB3, OB4
- `VpnFacts` :85 — The two facts as F19 rows with their glyphs: a reader takes in a row each, where a paragraph is skipped. — used by K45, OM6, OB3, TV129
- `VpnDisclosureBody` :97 — used by K45
- `PhoneVpnDisclosure` :105 — used by OM6
- `TabletVpnDisclosure` :113 — used by OB3
- `TvVpnDisclosure` :123 — The TV's: a screen opened from Home (K32's band, Back to Home, which is Not now); the line, the facts and what comes next in the main column, Continue and No… — used by TV129
- `AndroidDialog` :143 — used by K45, OM9, OM11, VM16
- `AndroidVpnConsent` :170 — VpnService.prepare's dialog, as Android 10–15 words it. — used by K45, OM9
- `AndroidNotificationPrompt` :187 — POST_NOTIFICATIONS's prompt, Android 13 and later. — used by K45, OM11
- `PreviewHead` :204 — The app's mark and name, the head of every notification in the miniature; `count` is a group's number of notices. — used by K45, OM10, OM12, OB4
- `StatusNotificationPreview` :218 — The notification as Android draws it, in miniature on the screen: the app's mark and name, Connected, the traffic down and up in their own slots, the Disconn… — used by K45, OM10, OM12, OB4
- `NoticeGroupPreview` :246 — used by K45, OM10, OM12, OB4
- `NotificationsPreview` :263 — The miniature of the shade: the status first, then the app's group, 8 apart. — used by K45, OM10, OM12, OB4
- `notifyWayOut` :276 — used by K45, OM10, OM12, OB4
- `NotifyRationaleBody` :278 — used by K45
- `PhoneNotifyRationale` :286 — used by OM10, OM12
- `TabletNotifyRationale` :294 — used by OB4
- `StatusNotificationGroup` :304 — The row that stays, first in Settings › Connection: Status notification, the state Android holds as its value, and ↗ — the permission is Android's, so the ro… — used by K45, OM13
- `permissionStage` :314 — used by K45
- `permissionSpecimen` :320 — used by K45

### `design/cross-platform/cards/K46-notification-history.jsx`

- `RefusalDetail` :12 — A refusal's detail under its text: the status code in code-s, then the answer's text as plain text, if it gave one. — used by K46, K48, US8, US12, US13, US14, US15, US16, UM5, UM6, UM17, UM18 and 10 more (2 cards, 20 frames)
- `NoticeCard` :26 — One item of the history on the F8 inbox card. — used by K46, K48, US8, US12, US13, US14, US15, US16, UM5, UM6, UM17, UM18 and 10 more (2 cards, 20 frames)
- `CentreHead` :65 — used by K46, US8, US12, US13, US14, US15, US16, UM5, UM6, UM17, UM18, UM19 and 6 more (1 cards, 17 frames)
- `DateHead` :79 — A date head: the overline of the day's group — Today, This week, then each month — pinned under the centre's head while its items scroll under it, until the… — used by US8, US12, US13, US14, US15, US16, UM5, UM6, UM17, UM18, UM19, UM7 and 8 more (0 cards, 20 frames)
- `byDay` :88 — Items into their date groups, in order: an item's `day` names its group. — used by US8, US12, US13, US14, US15, US16, UM5, UM6, UM17, UM18, UM19, UM7 and 8 more (0 cards, 20 frames)
- `DatedList` :100 — The list under its date heads, groups 24 apart and items 12 apart; `headTop` is where a head pins — under the centre's head on the phone and the desktop, at… — used by US8, US12, US13, US14, US15, US16, UM5, UM6, UM17, UM18, UM19, UM7 and 8 more (0 cards, 20 frames)
- `ScrolledTo` :124 — used by US8, US12, US13, US14, US15, US16, UM5, UM6, UM17, UM18, UM19, UM7 and 8 more (0 cards, 20 frames)
- `HistoryCentre` :164 — The centre's body: the head, then every item newest first under its date head — the providers' announcements, the old ones among them, and the app's notices… — used by US8, US12, US13, US14, US15, US16, UM5, UM6, UM17, UM18, UM19, UM7 and 5 more (0 cards, 17 frames)
- `HistoryDrawer` :175 — used by US8, US12, US13, US14, US15, US16, UM5, UM6, UM17, UM18, UM19, UM7 and 5 more (0 cards, 17 frames)
- `ProviderFilterSheet` :185 — The filter's choices on the phone: a sheet over the centre, All providers first and then the providers by name, the radio alone marking the one in force; a p… — used by UM18
- `PhoneCentre` :196 — used by UM5, UM6, UM17, UM18, UM19, UM7, UM13, UM20, UM21, UM22, UM23
- `NotificationsSection` :217 — The section «Notifications»: one F19 block of the app's notices, each a switch, then the providers' announcements as one row with how many are on, which open… — used by K46, K47, US9, US10, UM9, UM14
- `SystemNotificationsSection` :237 — Android's side, on the phone only: a row per channel, the system's verdict as its value — Sound, Silent or Off, re-read when the app comes back — and ↗ to th… — used by K46, UM9, UM14
- `AnnouncementList` :253 — The providers' announcements in a list of their own: at its head All providers, a switch over the whole list, then a row per provider with a subscription, it… — used by US10, UM14
- `AnnouncementSheet` :269 — used by UM14
- `AnnouncementDrawer` :275 — used by US10
- `AndroidAppIcon` :284 — The app's small icon in Android's chrome: the glyph on its plate. — used by K46, K48, UM10, UM12, UM24
- `AndroidAction` :295 — used by K46, K48, UM10, UM12, UM24
- `AndroidNotification` :302 — Android's own chrome, drawn on the theme's tokens like K45's dialogs: a notification in the shade. — used by K48, UM10, UM12, UM24
- `AndroidGroup` :350 — The app's notices grouped under one summary (setGroup with a group summary), whatever their channel: collapsed, the summary's header carries the count and a… — used by K46, UM10, UM12, UM24
- `AndroidShade` :396 — Android's shade pulled over the phone: the clock and the date, the quick settings as a row of tiles (VPN lit), then the tunnel's notification and the app's g… — used by UM10, UM12, UM24
- `AndroidChannelSettings` :423 — Android's page for the app's notifications (Settings › Apps › Glitch › Notifications): the app-wide switch, the permission K45 asks for, then the four channels. — used by UM11
- `TvCentreHead` :455 — The section's main column: the head as rows a D-pad walks — Provider, the filter, whose value opens its choices in place (TV135); Mark all as read; Notificat… — used by TV130, TV134, TV136
- `TvHistoryBody` :465 — used by TV130, TV134, TV136
- `TvNoticeLevel` :479 — A level opened in place on the TV: the name of the level above it over the title, then its rows; a level taller than the column runs under its foot into a fa… — used by TV135, TV131, TV132
- `TvNoticeSwitches` :498 — Notification settings opened in place: the app's notices as switches, then Announcements with how many are on, which opens the providers' list as a level of… — used by TV131
- `TvNoticeSettings` :514 — used by TV131
- `TvAnnouncementSwitches` :522 — The providers' switches as a level: All providers first, apart, then a row per provider; with All providers off the rows stand at 0.4 and the D-pad passes ov… — used by TV132
- `TvProviderFilter` :539 — The filter's choices opened in place: All providers, then the providers by name, the radio alone marking the one in force; OK picks and returns to the histor… — used by TV135
- `noticeStage` :547 — used by K46

### `design/cross-platform/cards/K47-app-update.jsx`

- `InstalledLine` :116 — The installed version on one line: the label in label-s muted-fg, 8, the version in code-s strong-muted. — used by K47, K51, VM1, VM2, VM3, VM13, VM15, VM16, VM17, VM18, VM19, VM6 and 16 more (2 cards, 26 frames)
- `UpdateNotes` :126 — The release's notes, a paragraph each in body strong-muted, 8 apart, wrapping in full: never a field, never cut. — used by K47, K51, VM1, VM2, VM3, VM13, VM15, VM16, VM17, VM18, VM19, VM6 and 16 more (2 cards, 26 frames)
- `UpdateStatusLine` :142 — The line over the buttons: where Update leads in body-s muted-fg; while the GitHub build updates itself, the download's state there — K17's bar with the mega… — used by K47, K51, VM1, VM2, VM3, VM13, VM15, VM16, VM17, VM18, VM19, VM6 and 16 more (2 cards, 26 frames)
- `UpdateContent` :156 — What the window carries under its title: the security fix's F5 warning, the installed version, the notes, and last, over the buttons, the status line — or `s… — used by K47, K51, VM1, VM2, VM3, VM13, VM15, VM16, VM17, VM18, VM19, VM6 and 16 more (2 cards, 26 frames)
- `UpdateWindow` :171 — The «new version» window: F13's news kind (the title says what came, the verb F1 secondary), download on surface2; the security fix takes the warning tone —… — used by K47, K51, VM1, VM2, VM3, VM13, VM15, VM16, VM17, VM18, VM19, VM6 and 9 more (2 cards, 19 frames)
- `UpdateAllowWindow` :196 — The first update the GitHub build installs: Android installs an APK only from an app the user allowed, so the window turns to this step before the download,… — used by K47, VM13
- `AndroidAppMark` :211 — The app's mark as Android lists it: the launcher icon, the glitch mark on the dark plate. — used by VM14, VM16, TV145
- `AndroidSwitch` :220 — Material's switch, Android's own: a 52 × 32 track, the thumb 24 when on, 16 when off. — used by VM14
- `AndroidInstallUnknownApps` :243 — Settings › Apps › Glitch › Install unknown apps, where Open settings lands: the switch turned on. — used by VM14
- `AndroidUpdatePrompt` :273 — Android's installer, over the window at its Install step: the app's mark and name, the question, Cancel and Update. — used by VM16
- `TvReleaseQr` :297 — The release page for a phone: K29's QR at the TV's size, under it the line K34 uses and the address in code-s, wrapping at its tokens, for a browser or an in… — used by TV140, TV141, TV142, TV146, TV147, TV160, TV161
- `TvUpdateMark` :311 — The window's mark on the TV, at the head of the lead column where a phone's QR would stand: the dialog's icon at the mark's size of K44 and K45 — a plate 56,… — used by TV140, TV141, TV142, TV146, TV147, TV160, TV161
- `TvUpdateScreen` :326 — The window on the TV: a screen of its own over Home, as K45's disclosure stands (K32's band, Back to Home, which is Later); the lead column holds the window'… — used by TV140, TV141, TV142, TV146, TV147, TV160, TV161
- `TvAllowInstalls` :354 — The TV's first update from the GitHub build: the leave to install, a screen of its own in the window's place, the settings mark in the lead column. — used by TV144, TV145
- `TvUnknownSourcesPanel` :387 — used by TV145
- `UpdateRow` :454 — About's first block: one F19 row — download, «App updates», the state as its second line, and the control at the right: F1 secondary 32 on the desktop (the r… — used by K47, VM4, VM5, VM6, VM7, VM8, VM9, VS3, VS4, VB2
- `TvUpdateRow` :473 — The TV's row, first in About's plain list: a remote has no button in a row, so the row is the action — «Check for updates», OK checks, and with a newer versi… — used by TV143
- `updateStage` :485 — used by K47

### `design/cross-platform/cards/K48-notice-links.jsx`

- `linkProps` :10 — A sample address as the bubble and the scope take it: an http address carries K8's unencrypted mark after its host. — used by K48, US15, US16, UM22, UM23, TV137, TV138
- `LinkWarning` :18 — used by K48, US15, US16, UM22, UM23
- `TvLinkWarning` :39 — used by TV137, TV138
- `ShadeSpans` :64 — A provider's text as Android's shade draws it: bold and italic kept as spans, a link as its text alone — no colour, no underline, no address —, since the sha… — used by K48, UM24
- `MarkdownShade` :77 — The shade with one provider's announcement that had markdown, expanded (BigTextStyle) under the tunnel's notification. — used by UM24
- `linkStage` :85 — used by K48
- `dialogStage` :86 — used by K48

### `design/cross-platform/cards/K49-tray.jsx`

- `TrayCloseRow` :16 — used by K49, NS22
- `LaunchAtStartRow` :20 — used by K49, NS22
- `WindowSwitches` :25 — `hover`: the row under the pointer, `close` or `start`. — used by K49, NS22
- `TrayBadge` :47 — used by K49, WS1, WS2, WS3, WS4
- `TrayIcon` :68 — `cut`: the colour the icon stands on, which the badge cuts out of the head; `zoom` enlarges a specimen. — used by K49, WS1, WS2, WS3, WS4
- `trayStatus` :94 — used by K49, WS1, WS2, WS3
- `trayAction` :98 — What the menu holds in each state: the status, greyed; Connect or Disconnect — Disconnect also cancels a connecting attempt; Show window; Quit, after a separ… — used by K49, WS1, WS2
- `TrayMenuItem` :100 — used by K49, WS1, WS2
- `TrayMenuSeparator` :120 — used by K49, WS1, WS2
- `TrayMenu` :124 — Windows' popup menu (TrackPopupMenu) as Windows 11 draws it: radius 8, padding 4, items 28 with the check column's 32 before the label, Segoe UI 12. — used by K49, WS1, WS2
- `TrayTooltip` :139 — The icon's tooltip: the app's name over the status line. — used by K49, WS3
- `TrayFirstCloseNotice` :152 — used by K49, WS4
- `OtherTrayIcon` :168 — Another app's icon in the tray: a neutral plate, so the eye goes to ours. — used by WS1, WS2, WS3, WS4
- `TraySlot` :172 — A slot of the tray: 24 × 40, a `surface2` plate under the pointer or while its menu is open. — used by WS1, WS2, WS3, WS4
- `Taskbar` :183 — The right end of Windows 11's taskbar: the overflow's chevron, two other apps, Glitch's icon, the clock. — used by WS1, WS2, WS3, WS4
- `TrayCorner` :200 — A frame of the desktop's corner: the wallpaper (`bg`), the taskbar, and what stands over it. — used by WS1, WS2, WS3, WS4
- `TrayIconRow` :219 — One taskbar theme's four icons, at 16 as the tray shows them and at 64 to read the form. — used by K49
- `onTheme` :237 — used by K49

### `design/cross-platform/cards/K5-advanced-table.jsx`

- `ServersToolbar` :29 — K5 — the table's toolbar: the F2 search and, 8 after it, two F1 ghost icon-btns 28 — reset refreshes every subscription, pulse pings every server; tooltips «… — used by K5, K12, AP9, AP10, AP13, AP14, AP15, AP16, SP1, SP2, SP14, SP15 and 22 more (2 cards, 32 frames)
- `ColumnHandle` :51 — Stands in a head cell, at its left edge: the 24 hit zone centred on the gap before the cell, which `gap` names — the whole gap here; the Routing Inspector's… — used by K5, K12, K24, K39, AP0, AP1, AP2, AP3, AP5, AP11, AP6, AP7 and 50 more (4 cards, 58 frames)
- `ServersTableHead` :72 — `handle` draws one handle in a state, to show it: { column: 'Protocol', state: 'hover' }. — used by K5, K12, K39, AP0, AP1, AP2, AP3, AP5, AP11, AP6, AP7, AP12 and 33 more (3 cards, 42 frames)
- `AdvancedDetails` :128 — `reconnecting` (the link lost under a running session, K9) keeps the session's values in muted-fg: they are the last the session knew, and nothing passes unt… — used by K5, AP0, AP1, AP2, AP3, AP5, AP11, AP6, AP7, AP12, AP8, AP9 and 31 more (1 cards, 42 frames)

### `design/cross-platform/cards/K50-own-traffic.jsx`

- `ownTrafficRoutes` :19 — Standard offers the two that need no typing; Advanced adds the proxy of the user's own, as Download updates had it. — used by K50, RM2, RM3, RS2, RP1
- `OwnTrafficRow` :26 — The phone's row of the CONNECTION group: the label, the route as its second line, ›; a tap raises the sheet. — used by K50, RM1, RM2, RM3, RM5
- `OwnTrafficDesktopRow` :32 — The desktop's and the TV's row: the route as the second line, the description under it, › 12; the whole row opens the drawer or the level, which do not repea… — used by K50, RS1, RS2, RS4, RP1, TV148, TV158, TV159
- `OwnTrafficServer` :38 — What Through a server holds, inset to its label as K15's: the server's button and, 8 under it, the one exception in body-s muted-fg — a note in the content,… — used by K50, RM2, RM3, RS2, RP1
- `OwnTrafficChoices` :49 — The container's body: on the phone the line saying what goes this way, then the routes as K16 choice rows, the chosen one carrying its proxy or its server. — used by K50, RM2, RM3, RS2, RP1
- `OwnTrafficSheet` :68 — The phone's F6 sheet without ×; the desktop's F12 drawer. — used by K50, RM2, RM3
- `OwnTrafficDrawer` :74 — used by RS2, RP1
- `OwnTrafficSimpleGroup` :82 — The desktop's simple Connection tab holds the connection mode alone; the row stands in a block of its own 24 under it, since it is not part of the mode. — used by RS1, RS2, RS4
- `TvOwnTrafficLevel` :95 — used by TV149, TV150
- `TvOwnTrafficChoice` :111 — used by TV149
- `TvOwnTrafficServers` :132 — used by TV150

### `design/cross-platform/cards/K51-autostart.jsx`

- `autostartReady` :62 — The tunnel comes back by itself only when the switch is on and every need of the platform reads granted: an unread state counts as not granted. — used by GM4, GM5
- `AutostartNeedRow` :69 — One need as a row under the switch: its glyph and label, the state read from the system as the second line. — used by K51, GM1, GM2, GM3, GM6, GB1, TV158, TV159
- `AutostartSwitchRow` :88 — The switch's row: the glyph K49's «Launch at sign-in» has on Windows, the label, the one line saying when, the F3 toggler; the whole row toggles. — used by K51, GM1, GM2, GM3, GM6, GB1, TV158, TV159
- `ConnectOnLaunchRow` :93 — Connect on launch's row: the glyph, the label, its one line, the F3 toggler; the whole row toggles. — used by K51, GM1, GM2, GM3, GM6, GB1, TV158, TV159
- `AutostartGroup` :100 — The phone's and the tablet's block, a block of its own in CONNECTION between the mode's and the connection's: how the tunnel starts without a tap on Connect. — used by K51, GM1, GM2, GM3, GM6, GB1
- `TvAutostartRows` :115 — used by K51, TV158, TV159
- `AutostartUpdateLine` :150 — used by K51, GM4, GM5, GM7, TV160
- `AutostartUpdateWindow` :164 — The window at its Install step, Android's installer dismissed, as Install opens it again. — used by K51, GM4, GM5, GM7
- `autostartColumn` :171 — used by K51

### `design/cross-platform/cards/K52-repository-banner-motion.js`

- `RepoBannerMotion` :246 — used by K52

### `design/cross-platform/cards/K52-repository-banner.jsx`

- `RepoBanner` :9 — ── The banner ── One canvas in the kit's units, drawn by RepoBannerMotion in the theme of the element around it, at `zoom`. — used by K52
- `readmeFacts` :44 — used by K52
- `ScaledScreen` :80 — used by K52
- `DeviceFrame` :91 — used by K52
- `ReadmeScreens` :108 — The README's screenshots in one image: no ground of its own, so GitHub's page shows through in either of its themes. — used by K52
- `OnPage` :118 — A specimen's ring and ground: the theme's bg stands in for GitHub's page, which the images carry no edge against. — used by K52

### `design/cross-platform/cards/K6-supported-formats.jsx`

- `DocsLink` :16 — UI-kit F1 link: body-s, accent-blue, underlined, in a 24 row with an outward arrow 12. — used by K6, K7, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP1 and 20 more (2 cards, 30 frames)
- `FormatsToggle` :28 — The whole row is the button. — used by K6, K7, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP1 and 20 more (2 cards, 30 frames)
- `FormatsLine` :38 — The toggle's line, and at its right end what the stepper puts there (`trailing`: K38's «Send to TV»). — used by K6, K7, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP1 and 20 more (2 cards, 30 frames)
- `SupportedFormats` :49 — One layout for every width: the drawer's 504 body and the sheet's 358 column wrap the chips alike. — used by K6, K7, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP1 and 20 more (2 cards, 30 frames)

### `design/cross-platform/cards/K7-add-stepper.jsx`

- `PasteRow` :28 — Paste stretches beside the phone's QR button and hugs its label on desktop, which has no QR. — used by K7, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP1, AP2 and 19 more (1 cards, 30 frames)
- `SubscriptionSummary` :38 — used by K7, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP1, AP2 and 19 more (1 cards, 30 frames)
- `FetchFailure` :58 — Step 3.1: the first fetch still failed once the loader's retries ran out. — used by K7, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP1, AP2 and 19 more (1 cards, 30 frames)
- `AddConfigStepper` :92 — step: '1' empty · '2.1' raw config, valid · '2.2' subscription link, valid · '2.3' http link, a warning · '3' fetching · '3.1' the fetch failed · '4' added. — used by K7, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP1, AP2 and 19 more (1 cards, 30 frames)
- `ExitDialog` :161 — used by AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AM1, AM2, AM3 and 6 more (0 cards, 18 frames)

### `design/cross-platform/cards/K8-ping-protocol.jsx`

- `UnencryptedMark` :28 — used by K8, K10, K11, K12, K15, K16, K21, K22, K29, K32, K33, K36 and 240 more (16 cards, 236 frames)
- `ProtocolLine` :46 — K8 — `protocol security transport` in code-s: the protocol and its security in the protocol's colour, one space between the words, the transport in muted-fg;… — used by K8, K10, K11, K12, K15, K16, K21, K22, K29, K32, K33, K36 and 233 more (15 cards, 230 frames)
- `securityTvList` :70 — used by K8
- `RejectedSecurityLook` :90 — The looks the proposal set aside, drawn beside the chosen one so the person compares them on one line. — used by K8
- `securityRows` :101 — `pingAbove` false draws the row with the ping in a column of its own beside both lines: the rejected first proposal's row, where the line gives way. — used by K8
- `securityTvRows` :112 — The D-pad in the list (the column folded) holds every row's button slots; in the countries (the column open) it does not, and a row keeps only its star's slot. — used by K8
- `SecuritySpecimens` :126 — used by K8

### `design/cross-platform/cards/K9-mascot-status.jsx`

- `StatusDots` :15 — used by K9, K40, K42, K52, AS11, AS12, AS18, AS19, AS20, AS21, AS22, AS26 and 176 more (4 cards, 184 frames)
- `ConnectionStatus` :42 — used by K9, K40, K52, AS11, AS12, AS18, AS19, AS20, AS21, AS22, AS26, AS25 and 147 more (3 cards, 156 frames)
- `StopLook` :101 — used by K9
- `StopCell` :106 — used by K9
- `PlayStopRow` :137 — Play (K42) on the same columns: it has no TV. — used by K9
- `StopSpeechTable` :160 — used by K9
- `ConnectStopsSpecimens` :183 — used by K9

### `design/cross-platform/data/diagnostics-samples.js`

- `sampleRun` :25 — A provider's servers in a run: the first `done` have a result, the next is being checked, the rest wait. — used by K28, DS1, DS2, DS3, DS4, DS5, DS6, DS7, DS8, DP1, DP2, DP3 and 13 more (1 cards, 24 frames)

### `design/cross-platform/data/inspector-samples.js`

- `recordedConnection` :4 — used by IP9, IP10, IP11, IM11, IM12, IM13, TV77, TV78, TV79, TB25

### `design/cross-platform/data/notify-link-samples.js`

- `withLinkState` :47 — A part list with one link put in a state: `state` pressed, hover or focus, and the bubble over it (`peek`). — used by K48, US14, UM21, TV136
- `linkItem` :51 — The history items the frames stand on: the markdown announcement on top, unread; the text whose link pretends to be another site under it; then the history a… — used by K48, US14, US15, US16, UM20, UM21, UM22, UM23, TV136
- `LINK_HISTORY` :52 — used by K48, US14, US15, US16, UM20, UM21, UM22, UM23, TV136

### `design/cross-platform/screens/A-desktop-add.jsx`

- `DesktopDrawer` :6 — used by AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP1, AP2, AP3 and 3 more (0 cards, 15 frames)
- `SimpleStep` :14 — used by AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7
- `AdvancedStep` :18 — used by AP1, AP2, AP3, AP5, AP11, AP6

### `design/cross-platform/screens/A-desktop-links-details.jsx`

- `StepFourDrawer` :6 — used by AS10
- `LinkedStepThreeDrawer` :12 — used by AS15
- `ImportDrawer` :18 — used by AS9, AP8
- `ConfirmDrawer` :24 — used by AS8, AS14, AS17, AP7, AP12
- `MoveDrawer` :30 — used by AS18, AS19, AS20, AP13, AP14, AP15
- `ProviderMenuDrawer` :36 — used by AS11
- `DetailsDrawer` :44 — From the menu: in simple and on the phone the details replace the provider list, with ←; in advanced the table's ⋮ opens them in a drawer of their own. — used by AS12, AP10
- `advancedGroups` :50 — used by AP9, AP10, AP13, AP14, AP15

### `design/cross-platform/screens/A-desktop-send-to-tv.jsx`

- `sendSimple` :6 — The home under the container has servers: what goes to the TV is a config this device already holds. — used by AS21, AS22, AS26, AS25, AS23, AS24

### `design/cross-platform/screens/A-phone-add.jsx`

- `MobileStep` :6 — used by AM1, AM2, AM3, AM4, AM5, AM15, AM18, AM6, AM7

### `design/cross-platform/screens/A-phone-links-details.jsx`

- `sheetOn` :6 — used by AM10, AM16, AM20, AM17, AM11, AM12, AM13, AM14, AM21, AM22, AM23
- `AddSheet` :12 — used by AM10, AM16, AM20
- `StepFourSheet` :14 — used by AM12
- `LinkedStepThreeSheet` :17 — used by AM17
- `ImportSheet` :19 — used by AM11
- `MoveSheet` :21 — used by AM21, AM22, AM23
- `ProviderMenuSheet` :26 — On the phone the menu opens on Example VPN: its five items (Send to TV among them, B-0559) fit under that row before the sheet's end, as they would not under… — used by AM13
- `DetailsSheet` :30 — The details scrolled to their end (ScrolledToEnd), so the open select at their bottom is in view. — used by AM14

### `design/cross-platform/screens/A-phone-scanner.jsx`

- `scanHome` :8 — used by AM8, AM32, AM9, AM19

### `design/cross-platform/screens/A-phone-send-to-tv.jsx`

- `sendPhone` :6 — used by AM24, AM25, AM31, AM26, AM29
- `scanPhone` :8 — The «Scan QR code» sheet after it read a TV's code, over the home it was opened from by the top bar's QR. — used by AM33, AM27, AM28

### `design/cross-platform/screens/B-tablet-layout.jsx`

- `TabletHomeList` :7 — Home's main column: the open tile's head with the provider's ⋮, and its servers beside the countries column. — used by TB1, TB2, TB3, TB6, TB7, TB8, TB10, TB20, TB21, TB22, TB23, TB26 and 9 more (0 cards, 21 frames)
- `PressedList` :68 — TB6 a long press on Amsterdam 2: the row stays pressed under the finger and its F18 menu opens under it. — used by TB6

### `design/cross-platform/screens/D-desktop-diagnostics.jsx`

- `DesktopDiagnostics` :5 — used by DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3

### `design/cross-platform/screens/D-desktop-receive-from-tv.jsx`

- `DesktopReceive` :5 — used by DS6, DS7, DS8, DP4

### `design/cross-platform/screens/D-phone-diagnostics.jsx`

- `PhoneDiagnostics` :6 — `toast`: an F8 toast over the sheet, where the phone's toast layer puts it (MOBILE_TOAST_BOX). — used by DM1, DM2, DM5, DM3, DM4

### `design/cross-platform/screens/D-phone-receive-from-tv.jsx`

- `PhoneReceive` :5 — used by DM6, DM7, DM11, DM8, DM9

### `design/cross-platform/screens/G-autostart.jsx`

- `autostartPhone` :10 — The phone: GM1 Standard's CONNECTION, both switches off (the default); GM2 both on, a stock Android with everything granted; GM3 on, a Xiaomi with the batter… — used by GM1, GM2, GM3, GM6
- `AutostartWindowOverHome` :12 — used by GM4, GM5, GM7
- `TvAutostartConnection` :44 — The TV: TV158 Settings › Connection, both switches off after the mode, the D-pad on Start automatically; TV159 both on, the VPN consent taken by another VPN… — used by TV158, TV159

### `design/cross-platform/screens/H-desktop-hotspot.jsx`

- `HotspotWindow` :8 — The window: header, the rail with the hotspot's screen active, the page; simple keeps its status bar, which reads the VPN's connection. — used by HS1, HS2, HS3, HS4, HS5, HS6, HS7, HP1, HP2

### `design/cross-platform/screens/I-desktop-info.jsx`

- `InfoWindow` :12 — drawer: an F12 drawer at DRAWER_BOX, its scrim over the strip, the tabs and the table; the rail stays outside it. — used by IP1, IP2, IP3, IP6, IP4, IP5, IP7, IP8, IP9, IP10, IP11, IP12 and 3 more (0 cards, 15 frames)

### `design/cross-platform/screens/I-phone-info.jsx`

- `InfoMain` :10 — proxy: { mode } in a proxy mode, the card's first row (K22). — used by IM1, IM9, IM14
- `InfoScreen` :29 — A pushed screen: the back header with the stream actions, the toolbar fixed under it, the list scrolling to the nav's room. — used by IM2, IM3, IM4, IM5, IM8, IM6, IM7, IM10, IM11, IM12, IM13
- `PhoneLogs` :47 — used by IM2, IM3, IM6, IM7
- `PhoneInspector` :59 — recording: idle (before the first recording: Start recording in the recording line over the plain empty list, K24) | recording | stopped. — used by IM4, IM5, IM8, IM10, IM11, IM12, IM13

### `design/cross-platform/screens/R-own-traffic.jsx`

- `SimpleConnection` :27 — used by RS1, RS2, RS4

### `design/cross-platform/screens/S-desktop-send-to-tv.jsx`

- `fromOptionsSimple` :7 — used by SS17, SS18

### `design/cross-platform/screens/S-desktop-servers.jsx`

- `ProviderDrawer` :12 — favourites: 'empty' when the last favourite has been unstarred (SS13); selected 'Favourites' is its Auto chosen (SS14) or a server picked from them (SS15). — used by SS3, SS13, SS14, SS15
- `LeftOutDrawer` :20 — SS6, SM8: Auto across all providers is the selection and its engine leaves out links it cannot carry; the Auto row's line under it lists them (opened here). — used by SS6
- `ServerDrawer` :28 — A provider's servers in Home's choice: each row's star and ⋮ show under the pointer (`hover`); `menu` opens a row's ⋮ (SS10), `pinging` runs one row's ping (… — used by SS4, SS10, SS11
- `FavouritesDrawer` :37 — used by SS9, SS12
- `hovering` :45 — The table's groups stand in the order they were added (TABLE_GROUPS) in every frame: a pick or a connection moves none. — used by SP1, SP7, SP13
- `pinging` :46 — used by K5, K8, K11, K12, K16, K21, K32, K33, K36, K39, K52, AS11 and 162 more (11 cards, 163 frames)
- `OwnServersDrawer` :56 — SS16: My own servers in the simple drawer, a server's ⋮ open: Send to TV after Share (B-0559). — used by SS16
- `ShareDrawer` :62 — used by SS5, SP3
- `cometStill` :110 — used by SS19, SS20, SS21, SS22, SS30, SP14, SP15, SP16, SP17, SP25, SM27, SM28 and 3 more (0 cards, 15 frames)

### `design/cross-platform/screens/S-phone-send-to-tv.jsx`

- `fromOptionsPhone` :7 — used by SM24, SM25, SM26

### `design/cross-platform/screens/S-phone-servers.jsx`

- `ProviderSheet` :7 — used by SM3, SM18, SM21
- `LeftOutSheet` :13 — used by SM8
- `ServerSheet` :20 — longPress: the row held, its options under it (SM15); pinging: its ping runs (SM16). — used by SM4, SM15, SM16
- `FavouritesSheet` :27 — selected 'Auto': Favourites' own Auto is the choice (SM20); a server's name: that server was picked here (SM22). — used by SM14, SM17, SM20, SM22
- `OwnServersSheet` :35 — SM10: My own servers: the head in the summary's place, with pulse. — used by SM10, SM23
- `RenameSheet` :42 — SM11: a server of the user's own renamed on the phone: the field and its two 48 targets take the row. — used by SM11
- `ShareSheet` :48 — used by SM5
- `cometMoment` :59 — used by SM39, SM41, SM42, SM43, SM44

### `design/cross-platform/screens/T-tv-home.jsx`

- `TvHomeList` :5 — Home's main column at rest: the open tile's head and its servers, with the countries beside them. — used by TV133, TV1, TV2, TV3, TV4, TV5, TV7, TV87, TV88, TV89, TV90, TV91 and 11 more (0 cards, 23 frames)

### `design/cross-platform/screens/T-tv-inspector.jsx`

- `TvInspectorSend` :11 — The band's action: Send, as on TV36; disabled before the first recording, with nothing to send. — used by TV36, TV76, TV77, TV78, TV79
- `TvRecordingControl` :19 — The recording on the tabs' line, at its end: the status, 12, Stop or Start recording — together, as on the desktop's toolbar and the phone's line, and on one… — used by TV36, TV76, TV77, TV78, TV79
- `TvInspectorBody` :30 — The tabs' line and the list. — used by TV36, TV76, TV77, TV78, TV79
- `tvInspector` :46 — used by TV76, TV77, TV78, TV79

### `design/cross-platform/screens/T-tv-link.jsx`

- `ReceivedConfirm` :62 — TV152–TV154 the config Send to TV delivered, without its text (approved 2026-12-06, B-0648): the TV's confirmation of a link opened from outside (TV85, TV86)… — used by TV152, TV153, TV154
- `ReceivedServers` :86 — TV155, TV156 (approved 2026-12-06, B-0670) a sent config's text holds several server links: the same confirmation, its Server block become a list. — used by TV155, TV156, TV157
- `ReceivedServersConfirm` :112 — used by TV155, TV156, TV157

### `design/cross-platform/screens/T-tv-servers.jsx`

- `GlitchPoolPane` :7 — used by TV8, TV9, TV73, TV74, TV75, TV10, TV11, TV12, TV15, TV16
- `TvNorthernShelf` :224 — used by TV82, TV83
- `OwnPoolPane` :244 — used by TV59, TV50, TV51, TV52, TV53, TV57
- `TvOwnList` :252 — `part` is where the D-pad is in the focused row (row, star, ping, or menu while its options are open); `run` and `mark` are its long name's marquee (K32). — used by TV59, TV50, TV51, TV52, TV53, TV57

### `design/cross-platform/screens/T-tv-settings.jsx`

- `TvSplitTunneling` :81 — TV60 split tunneling, a screen under Settings from Routing's row (K35): «Hide system apps» and the rule type in the lead, the apps by name in the main column. — used by TV60, TV61, TV67, TV68
- `TvDiagnosticsStep` :173 — The diagnostics' step 1 on the TV: the providers as K10 choice rows and the check addresses, Run under them where the D-pad ends. — used by TV37, TV45, TV48

### `design/cross-platform/screens/U-desktop-history.jsx`

- `GeneralWithNotices` :6 — used by US9, US10

### `design/cross-platform/screens/U-desktop-notifications.jsx`

- `ToastOverHome` :16 — used by US3, US4
- `DesktopToastBoard` :28 — A locale's toasts one under another on the window's background, the short first, the longest last. — used by US5, US6, US7

### `design/cross-platform/screens/U-phone-history.jsx`

- `CentreOverHome` :8 — The home with the centre open under its top bar. — used by UM5, UM6, UM17, UM18, UM19, UM7, UM13
- `ToastOverPhoneHome` :16 — The home with a push toast over it, at the app toasts' place. — used by UM15, UM16

### `design/cross-platform/screens/U-phone-links.jsx`

- `LinksCentre` :7 — The home with the centre open under its top bar, as UM5 stands. — used by UM20, UM21, UM22, UM23
- `WarningOverCentre` :17 — The centre with the link warning over the whole screen under the status bar. — used by UM22, UM23
- `pressedLookalike` :27 — The history with the second item's link — the one that names another site — held down, its address over it. — used by UM21

### `design/cross-platform/screens/U-tv-notifications.jsx`

- `TvToastBoard` :37 — A locale's toasts one under another in the main column, each as it stands alone: one with an action holds the D-pad on it, one without runs its timer. — used by TV111, TV112, TV113

### `design/cross-platform/screens/V-phone-update.jsx`

- `WindowOverHome` :10 — used by VM1, VM2, VM3, VM13, VM15, VM16, VM17, VM18, VM19, VM10, VM11, VM12
- `AboutWithUpdate` :18 — Settings at ABOUT with K47's row first in it, in `state`; `dialog` the window over it. — used by VM4, VM5, VM6, VM7, VM8, VM9

### `design/cross-platform/system/F1-buttons.jsx`

- `ring` :4 — used by K4, K5, K7, K8, K9, K10, K11, K12, K13, K14, K15, K16 and 700 more (45 cards, 667 frames)
- `Loader` :16 — bars: 4, or 3 in the square buttons, where four run into the edges; 3 drops the yellow bar and the rest keep their heights and delays. — used by K1, K3, K5, K7, K8, K10, K11, K12, K14, K15, K16, K17 and 672 more (44 cards, 640 frames)
- `aberration` :37 — UI-kit F1 — buttons. — used by K3, K14, K15, K16, K21, K26, K28, K32, K34, K45, K47, K48 and 192 more (14 cards, 190 frames)
- `ButtonBox` :79 — Radius 8, gap 8, icon 16. — used by K3, K7, K14, K15, K16, K19, K20, K21, K22, K23, K24, K25 and 597 more (32 cards, 577 frames)
- `BtnPrimary` :113 — UI-kit F1 — btn-primary. — used by K3, K14, K15, K16, K21, K26, K28, K32, K34, K45, K47, K48 and 192 more (14 cards, 190 frames)
- `BtnSecondary` :120 — UI-kit F1 — btn-secondary. — used by K7, K14, K15, K16, K19, K20, K21, K22, K23, K24, K25, K26 and 590 more (31 cards, 571 frames)
- `BtnSecondaryIcon` :127 — UI-kit F1 — secondary-icon: the square secondary at the control height (40 on the phone, 32 on the desktop), icon only. — used by K7, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP1, AP2 and 19 more (1 cards, 30 frames)
- `BtnDanger` :143 — UI-kit F1 — btn-danger: the irreversible verb, only inside a confirmation dialog (F13). — used by K14, K15, K16, K21, K47, K48, K51, AS1, AS2, AS3, AS4, AS5 and 52 more (7 cards, 57 frames)
- `IconBtn` :177 — UI-kit F1 — icon-btn, radius 8, icon 16: ghost by default — every header action (window, phone and screen headers, the sheet's and the drawer's ← and ×), a r… — used by K1, K5, K7, K8, K10, K11, K12, K14, K15, K16, K17, K18 and 614 more (36 cards, 590 frames)
- `IconBtnToggle` :209 — used by K8, K11, K12, K16, K21, K32, K33, K36, K52, AP9, AP10, AP13 and 149 more (9 cards, 152 frames)
- `BtnLink` :226 — used by K4, K7, K9, K16, K18, K19, K20, K21, K22, K26, K28, K38 and 303 more (15 cards, 300 frames)

### `design/cross-platform/system/F18-menu.jsx`

- `MenuItem` :22 — UI-kit F18 — a menu item, 48 tall on the phone and 32 on the desktop, padding 0 12, radius 8: a 16 icon, gap 12, the label in label 14/20. — used by K4, K8, K10, K11, K12, K14, K15, K16, K21, K26, K33, K46 and 214 more (12 cards, 214 frames)
- `MenuPanel` :49 — The F18 panel on its own: surface2, 1px border ring, radius 12, padding 4, no shadow, 160–280 wide and hugging its items. — used by K4, K8, K10, K11, K12, K15, K16, K21, K26, K33, K46, AP0 and 173 more (11 cards, 174 frames)
- `Menu` :77 — UI-kit F18 — menu ⋮. — used by K8, K10, K11, K12, K15, K16, K21, K26, K46, AS11, AP9, AP10 and 157 more (9 cards, 160 frames)

### `design/cross-platform/system/F19-settings-group.jsx`

- `SettingsGroup` :29 — UI-kit F19 — the settings group: the items of one section in one block. — used by K8, K13, K14, K15, K16, K17, K19, K20, K21, K22, K24, K29 and 288 more (27 cards, 273 frames)
- `SettingsGroupRow` :57 — used by K13, K14, K15, K16, K17, K19, K20, K21, K24, K30, K31, K34 and 243 more (23 cards, 232 frames)
- `SettingsGroupValueRow` :100 — UI-kit F19 — the value row: a fact read off a thing (an address, a resolver) or a setting whose control takes the row's width. — used by K8, K15, K20, K22, K29, K35, K37, AS8, AS14, AS17, AS10, AS12 and 125 more (7 cards, 130 frames)
- `SettingsGroupFactsRow` :118 — UI-kit F19 — the facts row: one entry over several facts of one thing that change together in one panel (the hotspot's network, K37). — used by K37, HS1, HS2, HS3, HS4, HS5, HS6, HS7, HP1, HP2

### `design/cross-platform/system/F2-config-editor.jsx`

- `configFormat` :36 — The format the editor colours: a WireGuard or AmneziaWG INI opens with a [section], an xray JSON with a brace or a bracket, a mihomo YAML is mostly «key: val… — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 271 more (22 cards, 261 frames)
- `withinHighlightLimit` :45 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 271 more (22 cards, 261 frames)
- `flowSegments` :49 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 271 more (22 cards, 261 frames)
- `splitComment` :61 — A comment starts at a # that opens the line or follows a space, as YAML and wg-quick read it. — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 271 more (22 cards, 261 frames)
- `iniSegments` :68 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 271 more (22 cards, 261 frames)
- `yamlSegments` :77 — A top-level key with nothing after it (proxies:, rules:) heads a section, as [Peer] does in an INI. — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 271 more (22 cards, 261 frames)
- `lineSegments` :86 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 271 more (22 cards, 261 frames)
- `jsonFoldEnd` :98 — A JSON line folds when its last token opens an object or an array whose closing bracket stands further down, with at least one line between them to hide. — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 271 more (22 cards, 261 frames)
- `yamlFoldEnd` :120 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 271 more (22 cards, 261 frames)
- `foldRanges` :138 — Each line that folds, by index, with the index of the last line its fold hides. — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 271 more (22 cards, 261 frames)
- `highlightedLine` :144 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 271 more (22 cards, 261 frames)
- `ConfigLines` :162 — The value as numbered lines: the gutter is code-s muted-fg, right-aligned, as wide as the largest number; a line wrapped by width keeps its one number, and i… — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 271 more (22 cards, 261 frames)
- `useScrollThumb` :210 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 271 more (22 cards, 261 frames)
- `ConfigEditor` :241 — F2 config as the config editor (K7): the box grows with its value, and once its container — the sheet, the drawer — reaches its maximum height, it gives way… — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 271 more (22 cards, 261 frames)

### `design/cross-platform/system/F2-fields.jsx`

- `RenameActions` :75 — The rename field's two actions, 24 boxes with a 12 icon, gap 4: × cancels, ✓ saves. — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 271 more (22 cards, 261 frames)
- `RenameTouchActions` :93 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 271 more (22 cards, 261 frames)
- `Caret` :102 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 282 more (22 cards, 272 frames)
- `addressSpans` :125 — used by K5, K7, K8, K10, K11, K12, K14, K15, K16, K17, K18, K19 and 418 more (31 cards, 399 frames)
- `breakAtTokens` :131 — Wrap opportunities at a token's edge — after / . — used by K5, K7, K8, K10, K11, K12, K14, K15, K16, K17, K18, K19 and 418 more (31 cards, 399 frames)
- `Field` :175 — UI-kit F2 — app input, types `app-input`, `config`, `search` and `rename`. — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 271 more (22 cards, 261 frames)

### `design/cross-platform/system/F20-camera.jsx`

- `CameraView` :15 — used by K38, AM34, AM8, AM32, AM33, AM27, AM28, AM9, AM19
- `QrScanner` :64 — used by K38, AM34, AM8, AM32, AM33, AM27, AM28, AM9, AM19
- `QrScanSheet` :73 — used by AM34, AM8, AM32, AM33, AM27, AM28, AM9, AM19

### `design/cross-platform/system/F3-toggles.jsx`

- `Toggle` :8 — UI-kit F3 — toggler 36 × 20, fully round, no hue: the knob 16, inset 2. — used by K13, K14, K15, K16, K21, K30, K31, K35, K37, K42, K43, K46 and 189 more (15 cards, 186 frames)
- `Checkbox` :38 — UI-kit F3 — checkbox 16, radius 4, no fill: off is a 1px fg ring, on the ring and the check 12 in accent-green. — used by K14, K15, K16, K18, K19, K21, K35, K38, K44, K50, AS21, AS22 and 125 more (10 cards, 127 frames)
- `Radio` :66 — UI-kit F3 — radio 16, the checkbox's sibling for one choice of a set: a circle with no fill; off is a 1px fg ring, on the ring and a dot 8 in accent-green. — used by K10, K14, K15, K16, K19, K21, K26, K35, K38, K44, K50, AS11 and 139 more (11 cards, 140 frames)

### `design/cross-platform/system/F4-connect-button.jsx`

- `maskOf` :9 — used by K9, K32, K33, K40, K43, K44, K52, AS0, AS1, AS2, AS3, AS4 and 320 more (7 cards, 325 frames)
- `VisorFocusRing` :70 — The keyboard and D-pad focus of the mascot (F4): the F1 ring in the visor's own shape, not a box round the dog. — used by K9, K32, K33, K40, K44, K52, AS0, AS1, AS2, AS3, AS4, AS5 and 312 more (6 cards, 318 frames)
- `Visor` :113 — The visor at the extension's own 168 × 84, scaled onto the dog by ConnectBtn. — used by K9, K32, K33, K40, K44, K52, AS0, AS1, AS2, AS3, AS4, AS5 and 312 more (6 cards, 318 frames)
- `ConnectBtn` :160 — UI-kit F4 — connect-btn, the extension's mascot. — used by K9, K32, K33, K40, K44, K52, AS0, AS1, AS2, AS3, AS4, AS5 and 312 more (6 cards, 318 frames)

### `design/cross-platform/system/F5-cards.jsx`

- `BottomNav` :29 — `dot` is the item that carries the unread dot (approved 2026-12-04, B-0651: Settings on the TV, where the notification centre is a section of Settings, K46):… — used by K32, K33, K42, K46, K52, AM0, AM1, AM2, AM3, AM4, AM5, AM15 and 353 more (5 cards, 360 frames)
- `pingColor` :88 — used by K8, K10, K11, K12, K15, K16, K21, K26, K27, K32, K33, K36 and 342 more (15 cards, 339 frames)
- `Ping` :92 — K8 — ping in code-s: the number in its level's colour, then «ms» in muted-fg; `unit` false is the advanced table's bare number. — used by K8, K10, K11, K12, K15, K16, K21, K26, K27, K32, K33, K36 and 342 more (15 cards, 339 frames)
- `SelectServerBtn` :109 — UI-kit F5 — select-server-btn, 56 tall: a card, so a fill and no ring — surface, radius 12 on the phone and 8 on the desktop (--round-card) — padding 8 12, g… — used by K15, K16, K21, K50, K52, AS11, AS12, AS18, AS19, AS20, AS21, AS22 and 167 more (5 cards, 174 frames)
- `ContentWarning` :155 — UI-kit F5 — a warning in the content: accent-bg-yellow, the ring and the icon in warning-mark, the words in warning-fg; padding 12, radius 12, gap 8, warning… — used by K33, K47, K51, K52, AS9, AP8, AM11, TV133, TV1, TV2, TV3, TV4 and 76 more (4 cards, 84 frames)
- `SummaryRow` :181 — A label/value row of the phone card: 24, the label in label-s muted-fg, the value at the right edge. — used by K8, K22, AS9, AP8, AM11, IM1, IM9, IM14, TV31, TV80, TB14, TB24 and 1 more (2 cards, 11 frames)

### `design/cross-platform/system/F6-F12-F13-containers.jsx`

- `useMoreBelow` :13 — Tracks whether a scrolling body still hides content below its fold. — used by K14, K15, K16, K21, K25, K31, K43, K46, K50, AM1, AM2, AM3 and 208 more (9 cards, 211 frames)
- `Sheet` :47 — used by K14, K15, K21, K25, K31, K43, K50, AM1, AM2, AM3, AM4, AM5 and 154 more (7 cards, 159 frames)
- `DrawerBody` :113 — The body's scrollbar is thin and shows only under the pointer. — used by K15, K25, K31, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7 and 157 more (3 cards, 166 frames)
- `RightDrawer` :144 — UI-kit F12 — drawer for both desktop modes and K30 notifications on the phone. — used by K15, K25, K31, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7 and 157 more (3 cards, 166 frames)
- `DialogScope` :184 — The affected object as a two-line card: the name in one line, the detail under it in at most two; the icon sits on the first line. — used by K14, K15, K16, K47, K48, K51, AS1, AS2, AS3, AS4, AS5, AS13 and 45 more (6 cards, 51 frames)
- `useScrollRange` :222 — used by K14, K15, K16, K47, K48, K51, AS1, AS2, AS3, AS4, AS5, AS13 and 47 more (6 cards, 53 frames)
- `AddressWrap` :237 — used by K14, K15, K16, K47, K48, K51, AS1, AS2, AS3, AS4, AS5, AS13 and 47 more (6 cards, 53 frames)
- `AddressScope` :254 — used by K14, K15, K16, K47, K48, K51, AS1, AS2, AS3, AS4, AS5, AS13 and 47 more (6 cards, 53 frames)
- `Dialog` :304 — `focus` names the button a D-pad holds: 'cancel' or 'verb' (the TV's Back from Home, K32). — used by K14, K15, K16, K47, K48, K51, AS1, AS2, AS3, AS4, AS5, AS13 and 45 more (6 cards, 51 frames)

### `design/cross-platform/system/F8-notifications.jsx`

- `ToastTimer` :34 — used by K15, K16, K19, K26, K35, K46, K50, NM21, NM22, US3, US4, US11 and 17 more (7 cards, 22 frames)
- `Toast` :42 — used by K15, K16, K19, K26, K35, K50, NM21, NM22, US3, US4, US5, US6 and 12 more (6 cards, 18 frames)
- `ToastStack` :75 — used by no card or frame
- `InboxPart` :135 — used by K30, K46, K48, US1, US2, US8, US12, US13, US14, US15, US16, UP1 and 17 more (3 cards, 26 frames)
- `InboxText` :149 — used by K30, K46, K48, US1, US2, US8, US12, US13, US14, US15, US16, UP1 and 17 more (3 cards, 26 frames)
- `LinkPeek` :170 — used by K30, K46, K48, US1, US2, US8, US12, US13, US14, US15, US16, UP1 and 17 more (3 cards, 26 frames)
- `PeekLayer` :197 — The bubble placed over the card's link marked `peek`: measured once the text is laid out, the TV's zoom divided out. — used by K30, K46, K48, US1, US2, US8, US12, US13, US14, US15, US16, UP1 and 17 more (3 cards, 26 frames)
- `InboxCard` :237 — F8's inbox card. — used by K30, K46, K48, US1, US2, US8, US12, US13, US14, US15, US16, UP1 and 17 more (3 cards, 26 frames)
- `PushToast` :292 — used by K46, US11, UM15, UM16, TV133

### `design/cross-platform/system/add-shared.jsx`

- `titleFor` :12 — used by AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP1, AP2, AP3 and 12 more (0 cards, 24 frames)
- `exitWorkFor` :13 — used by AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AM1, AM2, AM3 and 6 more (0 cards, 18 frames)
- `masked` :19 — used by AS8, AS14, AS17, AS15, AS10, AS12, AS18, AS19, AS20, AP7, AP12, AP10 and 21 more (0 cards, 33 frames)
- `AddressText` :22 — An address or a resolver as a value of an F19 value row: code-s fg, wrapping where it must, never cut. — used by AS8, AS14, AS17, AS10, AS12, AP7, AP12, AP10, AM10, AM16, AM20, AM12 and 10 more (0 cards, 22 frames)
- `SubscriptionAddressRow` :28 — The subscription's address as an F19 value row: masked on one line until revealed, then in full, wrapping. — used by AS8, AS14, AS17, AS10, AS12, AS18, AS19, AS20, AP7, AP12, AP10, AP13 and 19 more (0 cards, 31 frames)
- `DetailsSection` :43 — A section of the details: its overline, 12, one F19 block. — used by AS8, AS14, AS17, AS10, AS12, AS18, AS19, AS20, AP7, AP12, AP10, AP13 and 19 more (0 cards, 31 frames)
- `ServerConfirm` :58 — A single server's confirmation: SERVER — its name and K8 protocol, then what the link sets, each a value row in code-s (address and port, security, SNI, path… — used by AS8, AS14, AS17, AP7, AP12, AM10, AM16, AM20, TV152, TV153, TV154, TV85 and 1 more (0 cards, 13 frames)
- `ToneAddress` :97 — used by AS8, AS14, AS17, AS18, AS19, AS20, AP7, AP12, AP13, AP14, AP15, AM10 and 10 more (0 cards, 22 frames)
- `LinkConfirm` :110 — used by AS8, AS14, AS17, AP7, AP12, AM10, AM16, AM20, TV152, TV153, TV154, TV85 and 1 more (0 cards, 13 frames)
- `MoveConfirm` :153 — used by AS18, AS19, AS20, AP13, AP14, AP15, AM21, AM22, AM23
- `bypassesVpn` :197 — used by AS9, AP8, AM11
- `ImportRuleRow` :203 — One rule of the profile, read-only: K16's rule row at the width of a sheet — 32, padding 0 12, radius 12, surface2; the K16 kind chip, the value in code-s fg… — used by AS9, AP8, AM11
- `outsideCount` :234 — used by AS9, AP8, AM11
- `RoutingImport` :236 — used by AS9, AP8, AM11
- `ImportAction` :271 — used by AS9, AP8, AM11
- `SubscriptionDetails` :295 — Five sections, each an overline over one F19 block of value rows, so a label never runs into the value under the one before: the subscription's own address a… — used by AS10, AS12, AP10, AM12, AM14

### `design/cross-platform/system/diagnostics-wizard.jsx`

- `DiagnosticsWizard` :30 — step: provider | run | done. — used by DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5, DM3 and 1 more (0 cards, 13 frames)
- `DiscardReportDialog` :77 — Closing step 3 before the report was saved or shared: the F13 dialog. — used by DS5
- `supportStage` :81 — used by K26, K27, K28
- `desktopSupportStage` :88 — The drawer's specimens, in the desktop scope of the tokens. — used by K26, K27, K28

### `design/cross-platform/system/info-shared.jsx`

- `ToolbarStrip` :38 — advanced: one 48 strip, padding 0 24, a 1 px border line under it, every control 32 on its centre line, 12 apart: the level, the search, the icon-btns in a 3… — used by K23, K24, IP1, IP2, IP3, IP6, IP4, IP5, IP7, IP8, IP9, IP10 and 16 more (2 cards, 26 frames)
- `ToolbarLine` :60 — used by K23, K24, IP1, IP2, IP3, IP6, IP4, IP5, IP7, IP8, IP9, IP10 and 16 more (2 cards, 26 frames)
- `StreamActions` :69 — Pause holds the stream (play_arrow resumes it), Clear empties the list — no dialog, Share opens K31 over the list: a preview of what leaves, then Copy or the… — used by K23, IP1, IP2, IP4, IP7, IM2, IM3, IM6, IM7
- `PhoneStreamActions` :81 — The phone's stream actions, in the screen header (ScreenHeader `actions`): three F1 icon-btns 32, 8 apart — pause, clear (delete_forever) and share; they do… — used by K23, IM2, IM3, IM4, IM5, IM8, IM6, IM7, IM10, IM11, IM12, IM13 and 3 more (1 cards, 14 frames)
- `ToolbarSearch` :92 — `disabled`: the Routing Inspector before its first recording (K24), at F1's 0.4. — used by K23, K24, IP1, IP2, IP3, IP6, IP4, IP5, IP7, IP8, IP9, IP10 and 18 more (2 cards, 28 frames)
- `TableHeadLine` :97 — A table's head: 24, padding 0 16 (the rows' own), overline muted-fg, a 1 px border line under it. — used by K23, IP1, IP2, IP4, IP7, TV32
- `RecordTable` :117 — A table's body: the head, 8, then the rows with no gap, the whole inset 8, so a row's 16 padding puts its text on the toolbar's 24 inset and a row's fill sto… — used by K23, K24, IP1, IP2, IP3, IP6, IP4, IP5, IP7, IP8, IP9, IP10 and 10 more (2 cards, 20 frames)
- `PhoneRecordList` :127 — The phone's list: rows with no gap, scrolling, ending in the floating navigation's room. — used by K23, K24, IM2, IM3, IM4, IM5, IM8, IM6, IM7, IM10, IM11, IM12 and 4 more (2 cards, 14 frames)
- `PhoneRecord` :132 — A phone row: 48, padding 8 12, radius 12, two code-s lines. — used by K23, K24, IM2, IM3, IM4, IM5, IM8, IM6, IM7, IM10, IM11, IM12 and 4 more (2 cards, 14 frames)
- `rowState` :141 — used by K15, K23, K24, K37, NS12, NS13, NS14, NS15, NP2, NP19, NP27, NP28 and 105 more (4 cards, 113 frames)
- `infoPhoneStage` :154 — used by K22, K23, K24
- `tableStage` :159 — used by K23, K24

### `design/cross-platform/system/servers-homes.jsx`

- `SimpleServerHome` :20 — drawer: the F12 drawer at DRAWER_BOX, above the status bar. — used by AS11, AS12, AS18, AS19, AS20, AS21, AS22, AS26, AS25, AS23, AS24, SS1 and 45 more (0 cards, 57 frames)
- `AdvancedServerHome` :59 — The table runs to the window's bottom edge and scrolls under it. — used by AP9, AP10, AP13, AP14, AP15, AP16, SP1, SP2, SP14, SP15, SP16, SP17 and 20 more (0 cards, 32 frames)
- `MobileServerHome` :106 — subscription: false is a server of the user's own, which has no subscription and no status bar. — used by K52, AM24, AM34, AM25, AM31, AM26, AM29, AM8, AM32, AM33, AM27, AM28 and 87 more (1 cards, 98 frames)

### `design/cross-platform/system/servers-shared.jsx`

- `Flag` :23 — The flags are the app's rectangular 3:2 artwork (assets/images/sq-flags) with radius 4: 24 × 16 in the select-server-btn, 16 × 12 in rows. — used by K8, K9, K10, K11, K12, K15, K16, K21, K22, K24, K25, K27 and 290 more (19 cards, 283 frames)
- `serverMenu` :63 — used by K8, K11, K12, K16, K21, AP9, AP10, AP13, AP14, AP15, AP16, SS4 and 48 more (5 cards, 55 frames)
- `ServerMenu` :74 — The same options opened from the row itself — a long press on the phone and the tablet, a right click on the desktop — rather than from a ⋮: the F18 panel 4… — used by K8, K11, K16, K21, SS4, SS9, SS10, SS11, SS12, SS16, SM4, SM10 and 15 more (4 cards, 23 frames)
- `rowLook` :95 — A row has no ring in any state: a hover fill, and the selected row's SELECTED_ROW, which the pointer leaves as it is. — used by K8, K10, K11, K12, K15, K16, K21, K26, K39, AS11, AP9, AP10 and 103 more (9 cards, 106 frames)
- `ChoiceListRow` :104 — Simple and mobile lists use the row fill to show hover and selection. — used by K8, K10, K11, K15, K16, K21, K26, K39, AS11, AM13, SS3, SS4 and 70 more (8 cards, 74 frames)
- `TwoLines` :127 — used by K8, K10, K11, K15, K16, K21, K26, AS11, AM13, SS3, SS4, SS6 and 69 more (7 cards, 74 frames)
- `TwoLinesPingAbove` :139 — Proposal B-0675: a server's two lines with the ping on the name's line, at its right end, 12 after the name, so the protocol line under them runs the block's… — used by K8, K11, K16, K21, SS4, SS9, SS10, SS11, SS12, SS16, SM4, SM10 and 13 more (4 cards, 21 frames)
- `RowRename` :154 — The F2 rename field in place of a row's text, focused; the row keeps its height, so the field drops its message line. — used by K8, K10, K11, K12, K15, K16, K21, K26, AS11, AP9, AP10, AP13 and 102 more (8 cards, 106 frames)
- `TrailingSlot` :161 — A list row whose list holds a ⋮ or a chevron ends in a 32 slot after the ping — ⋮, the chevron 12 or nothing — so the pings of Auto, the providers and the se… — used by K10, K11, K15, K16, K21, K26, K39, AS11, AM13, SS3, SS4, SS6 and 69 more (7 cards, 74 frames)
- `AutoRow` :166 — The glyph and empty trailing slot align with the surrounding provider or server list (K39). — used by K10, K11, K15, K16, K21, K39, AS11, AM13, SS3, SS4, SS6, SS9 and 33 more (6 cards, 39 frames)
- `leftOutCount` :187 — used by K10, K12, K15, K16, K21, K39, AS11, AP9, AP10, AP13, AP14, AP15 and 51 more (6 cards, 57 frames)
- `LeftOutLines` :195 — used by K10, K12, K15, K16, K21, K39, AS11, AP9, AP10, AP13, AP14, AP15 and 51 more (6 cards, 57 frames)
- `LeftOut` :215 — used by K10, K12, K15, K16, K21, K39, AS11, AP9, AP10, AP13, AP14, AP15 and 51 more (6 cards, 57 frames)
- `specRow` :242 — used by K8, K10, K11, K12
- `drawerStage` :246 — used by K10, K11, K39
- `sheetStage` :247 — used by K10, K11, K39
- `serverTableStage` :249 — used by K8, K12, K39

### `design/cross-platform/system/settings-pages.jsx`

- `SettingsWindow` :15 — dialog: an F13 dialog over everything under the top bar, the drawer included. — used by NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS2, NS3, NS4, NS5 and 66 more (0 cards, 78 frames)
- `useScrollToEnd` :34 — Scrolls a body to `short` px before its end. — used by NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS2, NS3, NS4, NS5 and 100 more (0 cards, 112 frames)
- `useScrollToSection` :52 — Scrolls a body so the section titled `title` starts at its top, or `past` px below it (above it when negative): the cut is measured from a section, so it sta… — used by NM1, NM51, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59, NM60, NM27 and 77 more (0 cards, 89 frames)
- `SettingsPage` :71 — A tab whose content is one column, scrolling inside the body with the page's 24 padding: 640 from the left, in the simple and the advanced window alike. — used by NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS2, NS3, NS4, NS5 and 54 more (0 cards, 66 frames)
- `GroupsTab` :85 — Advanced Routing: the groups column (256 between 24 paddings, a border line at its right) and the content column with the same 24, each scrolling on its own… — used by NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 9 more (0 cards, 21 frames)
- `AdvancedRoutingTab` :102 — Routing in Advanced: the groups column (Catch All and FakeIp over the ordered groups, `selected` chosen), the selected group's head and rows, and 24 under th… — used by NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 9 more (0 cards, 21 frames)
- `SplitTunnelingDrawer` :159 — used by NP5, NP25, NP26
- `AboutPage` :165 — used by NS7, NS10, NS11, NP7, DS1, DS2, DS3, DS4, DS5, DS6, DS7, DS8 and 6 more (0 cards, 18 frames)
- `MobileSettings` :189 — Settings main. — used by NM1, NM51, NM52, NM53, NM54, NM55, NM56, NM57, NM58, NM59, NM60, NM27 and 52 more (0 cards, 64 frames)
- `MobileScreen` :223 — A pushed screen: the iOS status bar and the back header, its body scrolling, the bottom nav with settings active. — used by NM3, NM4, NM5, NM6, NM7, NM23, NM8, NM24, NM25, NM26, NM29, NM30 and 13 more (0 cards, 25 frames)
- `PhoneRouting` :244 — used by NM3, NM4, NM5, NM6
- `PhoneAdvanced` :251 — The phone's Advanced Routing screen, started at the selected group's section unless `scrolled`. — used by NM7, NM23, NM8, NM24, NM25, NM26, NM29, NM30, NM31, NM32, NM9, NM10 and 9 more (0 cards, 21 frames)
- `GeneralTab` :260 — The General tab: its rows (K14; `reduceMotion`, the Reduce motion row's toggle, K40), then 24 under them the providers' notification switches (K30). — used by NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NP37, NP1, NP18, NP24 and 2 more (0 cards, 14 frames)

### `design/cross-platform/system/settings-shared.jsx`

- `SettingNotes` :20 — A setting's explanatory lines: the description in muted-fg, then a warning in warning-fg or a danger note in danger, each its own line. — used by K22, IM1, IM9, IM14, TV31, TV80, TB14, TB24, TB25
- `SettingsLeadIcon` :32 — An icon 16 centred in a 32 box: the lead of a setting row, a card header and a section card. — used by K22, IM1, IM9, IM14, TV31, TV80, TB14, TB24, TB25
- `SettingsChevron` :44 — used by K26, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5 and 5 more (1 cards, 16 frames)
- `RemovableField` :63 — A row whose value is a field (a check address, a DNS record): the field, and on its first line the F1 ghost icon-btn that removes the row, 8 from it, centred… — used by K19, K26, NP6, NP34, NM10, NM42, DS1, DS2, DS3, DS4, DS5, DP1 and 10 more (2 cards, 20 frames)
- `ListEditButton` :80 — The phone list's Edit mode, opened from its group's header: «Edit», and «Done» while the mode lasts — it switches a mode and goes nowhere, so it is the F1 se… — used by K19, K26, NP6, NP34, NM10, NM42, DS1, DS2, DS3, DS4, DS5, DP1 and 10 more (2 cards, 20 frames)
- `stageFor` :105 — used by K14, K16, K17, K18, K19, K20, K30, K46, K48
- `desktopStageFor` :112 — The same stage in the desktop scope of the tokens, for a specimen of a desktop tab. — used by K14, K16, K17, K19, K20, K30, K46, K48
- `movesHere` :124 — A site or an app lives in one routing list at a time: adding one the opposite list holds moves it, and the picker and the field say so as a warning. — used by K16, K18, NS3, NS4, NS5, NP5, NP25, NP26, NM4, NM5, TV60, TV61 and 2 more (2 cards, 12 frames)
- `parsedKind` :129 — used by no card or frame
- `AppIcon` :156 — used by K16, K18, K21, NS2, NS3, NS4, NS5, NS6, NP3, NP6, NP8, NP33 and 48 more (3 cards, 57 frames)
- `RuleValue` :180 — An app rule's value in Advanced: the 16 icon on the value's first line, 8 before it. — used by K16, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9 and 32 more (2 cards, 42 frames)
- `Section` :214 — A section of a settings page: the overline title (and an optional control on its line), 12, then the rows `gap` apart (8; a desktop list passes LIST_GAP, 0). — used by K13, K14, K15, K16, K19, K20, K21, K30, K35, K37, K38, K46 and 183 more (13 cards, 182 frames)
- `Sections` :227 — A page of sections, 24 apart. — used by K15, K16, K20, K21, K38, K46, AS8, AS14, AS17, AS10, AS12, AS18 and 182 more (6 cards, 188 frames)
- `Chip` :235 — A chip: the compact control's height — 32 on the phone, 24 on the desktop (--control-compact) — padding 0 12 (desktop 0 8), radius 8, the border ring, the la… — used by K16, K21, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9 and 32 more (2 cards, 42 frames)
- `ChoiceRow` :272 — One choice of a set, as a row: 48 on the phone and 40 on the desktop (LIST_ROW), padding 0 12, radius 12, no ring — a list row has a hover fill only; the F3… — used by K14, K15, K16, K19, K35, K38, K44, K50, AS21, AS22, AS26, AS25 and 85 more (8 cards, 89 frames)
- `ChoiceList` :308 — options: [{ id, label, description, lead, disabled, hint }]. — used by K14, K15, K16, K19, K38, K44, AS21, AS22, AS26, AS25, AS23, AS24 and 45 more (6 cards, 51 frames)
- `CountryMark` :329 — A country's mark, 24 × 16: its flag, or with no flag in assets/images/flags its ISO code in micro on a surface3 plate of the same size. — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6, TB12

### `design/cross-platform/system/shell-layout.jsx`

- `ScrolledToEnd` :36 — A frame of a scrolled state: the nearest scrolling box around it shows its end, or `short` px before it so the top cut falls between rows; again once the fon… — used by AM14, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5 and 2 more (0 cards, 14 frames)
- `SimpleHome` :58 — No subscription yet, so no bottom-status-bar: the body takes the window under the top bar and centres the mascot and the empty state in it. — used by AS0, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AS8, AS14 and 4 more (0 cards, 16 frames)
- `AdvancedHome` :90 — drawer: the same F12 drawer as simple, at DRAWER_BOX; its scrim lies over the servers table, and the details column stays drawn under the panel. — used by AP0, AP1, AP2, AP3, AP5, AP11, AP6, AP7, AP12, AP8
- `MobileHome` :120 — sheet: the F6 sheet at MOBILE_OVERLAY_BOX. — used by AM0, AM1, AM2, AM3, AM4, AM5, AM15, AM18, AM6, AM7, AM10, AM16 and 4 more (0 cards, 16 frames)
- `Stage` :139 — The card is surface; components are shown on the app background they sit on. — used by K1, K2, K3, K4, K5, K8, K9, K10, K11, K12, K13, K14 and 31 more (43 cards, 0 frames)

### `design/cross-platform/system/tv-stage.jsx`

- `useTvFocusVars` :29 — used by K8, K9, K32, K33, K34, K35, K40, K46, K48, K52, TV42, TV43 and 145 more (10 cards, 147 frames)
- `TvZoom` :55 — used by K8, K9, K32, K33, K34, K35, K40, K46, K48
- `TvStage` :65 — A frame: `children` stand in the title-safe area, `overlay` (a scrim and a dialog) fills the whole canvas. — used by K52, TV42, TV43, TV40, TV41, TV109, TV110, TV111, TV112, TV113, TV130, TV134 and 136 more (1 cards, 147 frames)
- `useDensity` :121 — used by K8, K32, K33, K35, K36, K39, K42, K52, TV42, TB19, TB18, TV109 and 141 more (8 cards, 145 frames)

## Flow texts

### `design/cross-platform/flows/flow-A-steps-add.js` — A Добавление конфига

- :6 — 0 · Нет серверов
- :7 — 1 · Пустое поле
- :8 — 2.1 · Вставлен конфиг
- :9 — 2.2 · Вставлена подписка
- :10 — 2.3 · Подписка с предупреждением
- :11 — 3 · Загрузка подписки
- :12 — 3.1 · Загрузка не удалась
- :13 — 4 · Подписка добавлена
- :14 — 2.2 → закрыть · Закрыть без добавления
- :15 — QR · Шторка «Scan QR code» (только телефон)
- :16 — QR · куда ведёт · Что прочитано — туда и передаётся
- :17 — QR · без камеры · Нет доступа к камере
- :18 — QR · камера недоступна · Камера недоступна

### `design/cross-platform/flows/flow-A-steps-links.js` — A Добавление конфига

- :6 — Ссылка · Ссылка извне
- :7 — Маршрутизация · Ссылка на профиль маршрутизации
- :8 — 4 · детали · Детали подписки при добавлении
- :9 — Перенос · Провайдер переносит подписку на другой адрес
- :10 — Details · Детали подписки из меню провайдера

### `design/cross-platform/flows/flow-A-steps-tv.js` — A Добавление конфига

- :5 — ТВ · Send to TV
- :6 — ТВ · сбой · Send to TV: сбои

### `design/cross-platform/flows/flow-S-steps-choice.js` — S Выбор сервера

- :6 — 1 · Главная, не подключено
- :7 — 2 · Главная, подключено
- :8 — 3 · Выбор провайдера
- :9 — 4 · Выбор сервера
- :10 — 5 · Share своего сервера
- :11 — 6 · Главная, свой сервер, не подключено
- :12 — 7 · Главная, свой сервер, подключено
- :13 — 8 · Auto, исключённые серверы
- :14 — 9 · Главная, запуск
- :15 — 10 · Свои серверы, замер пинга
- :16 — 11 · Свой сервер, переименование
- :17 — 12 · Главная, режим прокси
- :18 — 13 · Advanced: чип режима
- :19 — 15 · Главная, адрес прокси открыт

### `design/cross-platform/flows/flow-S-steps-favourites.js` — S Выбор сервера

- :6 — 16 · Избранное
- :7 — 17 · Опции сервера
- :8 — 18 · Пинг одного сервера
- :9 — 19 · Снята последняя звезда
- :10 — 20 · Избранного нет
- :11 — 21 · Auto избранного
- :12 — 22 · Сервер из избранного
- :13 — 23 · Send to TV из опций

### `design/cross-platform/flows/flow-S-steps-reduce-motion.js` — S Выбор сервера

- :6 — 24 · Главная, Меньше анимации

### `design/cross-platform/flows/flow-S-steps-reconnecting.js` — S Выбор сервера

- :6 — 25 · Главная, связь потеряна

### `design/cross-platform/flows/flow-S-steps-comet-motion.js` — S Выбор сервера

- :6 — 26 · Главная, Power Comet в движении

### `design/cross-platform/flows/flow-S-steps-connect-stops.js` — S Выбор сервера

- :6 — 27 · Connect во время подключения

### `design/cross-platform/flows/flow-N-steps-1-12.js` — N Настройки

- :6 — 1 · General
- :7 — 2 · Connection
- :8 — 3 · Routing, Standard
- :9 — 4 · Add rule, тип
- :10 — 5 · Add rule, страна
- :11 — 6 · Add rule, сайт
- :12 — 7 · Routing, Standard: DNS server
- :13 — 8 · About
- :14 — 9 · Routing, группа провайдера
- :15 — 10 · Routing, текст
- :16 — 11 · Раздельное туннелирование
- :17 — 12 · Routing, DNS группы

### `design/cross-platform/flows/flow-N-steps-13-43.js` — N Настройки

- :6 — 13 · Телефон: интерфейс
- :7 — 14 · Телефон: подключение
- :8 — 15 · Телефон: Routing, Standard
- :9 — 16 · Телефон: Add rule, тип
- :10 — 17 · Телефон: Add rule, приложение
- :11 — 18 · Телефон: Routing, Standard: DNS server
- :12 — 19 · Телефон: Routing, Advanced
- :13 — 20 · Routing, Geo files
- :14 — 21 · Телефон: Routing, Advanced, выбор
- :15 — 22 · ⋮ своей группы
- :16 — 23 · Удаление группы
- :17 — 24 · New group
- :18 — 25 · What applies, desktop
- :19 — 26 · Телефон: группа провайдера
- :20 — 27 · Телефон: DNS группы
- :21 — 28 · Телефон: What applies
- :22 — 29 · Профиль по http ждёт
- :23 — 30 · Записи за бортом
- :24 — 31 · Телефон: Download updates
- :25 — 32 · Телефон: через свой прокси
- :26 — 33 · Телефон: через сервер
- :27 — 34 · Телефон: выбор сервера
- :28 — 35 · Телефон: сервер провайдера пропал
- :29 — 36 · Телефон: свой сервер удалён
- :30 — 37 · Download updates: свой прокси
- :31 — 38 · Download updates: сервер
- :32 — 39 · Download updates: выбор сервера
- :33 — 40 · Телефон: правила в покое
- :34 — 41 · Телефон: Add rule, пусто
- :35 — 42 · Телефон: Add rule, заполнено
- :36 — 43 · Телефон: Edit rule

### `design/cross-platform/flows/flow-N-steps-44-74.js` — N Настройки

- :7 — 44 · Language
- :8 — 45 · TLS fingerprint
- :9 — 46 · Routing, исход — сервер
- :10 — 47 · Route to
- :11 — 48 · Route to, серверы провайдера
- :12 — 49 · Route to, цепочка
- :13 — 50 · Телефон: Add rule, server
- :14 — 51 · Телефон: подключение, Advanced
- :15 — 52 · Mode
- :16 — 53 · Телефон: смена облика
- :17 — 54 · Раздельное туннелирование, набранное имя
- :18 — 55 · Раздельное туннелирование, запущенные
- :19 — 56 · Телефон: Engine
- :20 — 57 · Ping address
- :21 — 58 · Ping address, свой адрес
- :22 — 59 · Ping address, адрес не читается
- :23 — 61 · Desktop: Add rule
- :24 — 62 · Desktop: Edit rule
- :25 — 63 · Routing, Applies to
- :26 — 64 · Routing, DNS группы провайдера
- :27 — 65 · Open-source licences
- :28 — 66 · Лицензия открыта
- :29 — 67 · Open-source licences, прокрутка
- :30 — 60 · Стратегия балансировщика
- :31 — 68 · Режим подключения, Proxy
- :32 — 69 · Режим подключения, System proxy
- :33 — 70 · Выключение Auth
- :34 — 71 · Панель Proxy
- :35 — 72 · Android: блокировка без VPN
- :36 — 73 · Wi-Fi hotspot
- :37 — 74 · Wi-Fi hotspot недоступна

### `design/cross-platform/flows/flow-U.js` — U Уведомления

- :6 — 1 · Объявление провайдера
- :7 — 2 · Самое длинное объявление
- :8 — 3 · Пусто
- :9 — 4 · Настройки
- :10 — 5 · Тост целиком на desktop и TV
- :11 — 6 · История (B-0651)
- :12 — 7 · Крайние случаи
- :13 — 8 · Не удалось обновить подписку
- :14 — 9 · Пришло, пока приложение на экране
- :15 — 10 · Настройки уведомлений
- :16 — 11 · Системное уведомление Android
- :17 — 12 · Центр на TV
- :18 — 13 · Длинная история (B-0651)
- :19 — 14 · Простая разметка (B-0651)
- :20 — 15 · Полный адрес до открытия (B-0651)
- :21 — 16 · Предупреждение перед открытием (B-0651)
- :22 — 17 · Шторка Android с разметкой (B-0651)

### `design/cross-platform/flows/flow-I.js` — I Сведения о подключении

- :6 — 1 · Сведения о подключении
- :7 — 2 · Логи
- :8 — 3 · Логи · запись открыта
- :9 — 4 · Routing Inspector
- :10 — 5 · Routing Inspector · маршрут открыт
- :11 — 6 · Поделиться
- :12 — 7 · Поделиться · имена скрыты
- :13 — 8 · Routing Inspector · фильтр по исходу
- :14 — 9 · Режим прокси
- :15 — 10 · Routing Inspector · до первой записи
- :16 — 11 · Routing Inspector · запись идёт
- :17 — 12 · Routing Inspector · запись остановлена
- :18 — 13 · Routing Inspector · запись в фоне
- :19 — 14 · Routing Inspector · тулбар по-русски, запись открыта

### `design/cross-platform/flows/flow-D.js` — D Диагностика для поддержки

- :6 — 0 · Вход
- :7 — 1 · Провайдер
- :8 — 2 · Адреса проверки
- :9 — 3 · Прогон
- :10 — 4 · Итог
- :11 — 5 · Receive from TV
- :12 — 6 · Пришло с ТВ

### `design/cross-platform/flows/flow-T.js` — T Android TV

- :7 — 1 · Оболочка и фокус
- :8 — 2 · Home
- :9 — 3 · Провайдер и сервер на Home
- :10 — 4 · Связь с устройством
- :11 — 5 · Settings, диагностика и Info

### `design/cross-platform/flows/flow-B.js` — B Планшет

- :6 — 1 · Когда и сетка
- :7 — 2 · Home касанием
- :8 — 3 · Settings, Info и контейнеры
- :9 — 4 · Портрет и малый экран

### `design/cross-platform/flows/flow-H.js` — H Точка доступа Wi-Fi

- :6 — 1 · Работает, устройства в сети
- :7 — 2 · Работает, никого
- :8 — 3 · Работает, VPN отключён
- :9 — 4 · Запускается
- :10 — 5 · Не запустилась
- :11 — 6 · Недоступна
- :12 — 7 · Сеть: панель
- :13 — 8 · Поделиться Wi-Fi

### `design/cross-platform/flows/flow-L.js` — L Главная с Play

- :6 — 1 · Play в нижней панели
- :7 — 2 · Узкий экран
- :8 — 3 · Состояние вверху страницы
- :9 — 4 · Серверы на странице — телефон
- :10 — 5 · Desktop Standard и планшет в портрете
- :11 — 6 · Включение в Settings
- :12 — 7 · Поиск (q49)
- :13 — 8 · Тап во время подключения и морф знака

### `design/cross-platform/flows/flow-O.js` — O Первый запуск и разрешения

- :6 — 1 · Когда и сколько раз
- :7 — 2 · Add servers
- :8 — 3 · Ссылка импорта провайдера
- :9 — 4 · Home style
- :10 — 5 · Settings mode
- :11 — 6 · Раскрытие VPN
- :12 — 7 · Объяснение уведомлений

### `design/cross-platform/flows/flow-V.js` — V Обновления приложения

- :6 — 1 · Окно «новая версия»
- :7 — 2 · Исправление безопасности
- :8 — 3 · Строка About
- :9 — 4 · Переключатель
- :10 — 5 · Заметки: крайние случаи
- :11 — 6 · TV
- :12 — 7 · Сборка GitHub обновляется сама

### `design/cross-platform/flows/flow-W.js` — W Окно и трей

- :6 — 1 · Переключатели в Settings
- :7 — 2 · Закрытие окна
- :8 — 3 · Значок
- :9 — 4 · Меню
- :10 — 5 · Выход

### `design/cross-platform/flows/flow-R.js` — R Собственный трафик приложения

- :6 — 1 · Строка
- :7 — 2 · Выбор пути
- :8 — 3 · Путь не отвечает
- :9 — 4 · Строка найдена

### `design/cross-platform/flows/flow-G.js` — G Автозапуск

- :6 — 1 · Переключатель
- :7 — 2 · Что ему нужно
- :8 — 3 · Окно обновления
- :9 — 4 · Настройка найдена
