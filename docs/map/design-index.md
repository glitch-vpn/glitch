<!-- ABOUT: Where each UI-kit card is drawn, and each card, frame, component and flow step of the
Cross-platform design, with the cards and frames that use each component. Written by
tool/design/design_index.py; never edited by hand. -->

# Design index

Generated from `design/ui-kit/`, `design/cross-platform/` and their pages, «UI-kit - Design System.dc.html»
and «Cross-platform app.dc.html», by `python -I tool/design/design_index.py`; run it again after any change
to a design file. Line numbers are 1-based. A component's users are the cards and frames that reach it,
directly or through other components.

## UI-kit cards

In the page's order. A card a generator writes names it: change that generator in `tool/design/cards/`
and run `apply.py`, never the card's file.

- **F1** `design/ui-kit/buttons.jsx:54` — Кнопки — 7 типов × 6 состояний, «скопировано», compact, размеры десктопа; icon-btn ghost и tonal
- **F2** `design/ui-kit/fields.jsx:84` — Поля ввода — 5 типов × 7 состояний, search десктопа и compact; config переносится по токенам и растёт с содержимым, редактор конфига нумерует строки и подсвечивает INI, YAML и JSON, в одну строку — только короткое значение, которое влезает целиком
- **F3** `design/ui-kit/toggles.jsx:23` — Тоглер, чекбокс и радио
- **F16** `design/ui-kit/toggler-motion.jsx:4` — Тоглер — анимация; written by `tool/design/cards/f16.py`
- **F4** `design/ui-kit/connect-button.jsx:16` — connect-btn — маскот из кода расширения
- **F5** `design/ui-kit/cards.jsx:26` — Карточки, строки списка, навигация, сообщения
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
- **F19** `design/ui-kit/settings-group.jsx:4` — Группа настроек — блок секции, строки, высокая строка, строка-значение, состояния; written by `tool/design/cards/f19.py`
- **F20** `design/ui-kit/camera.jsx:4` — Камера — сканер QR: изображение, рамка наведения, нет доступа; written by `tool/design/cards/f20.py`

## Cards

- **K1** `design/cross-platform/kit-shell.jsx:721` — Окно и шапка — win-header simple / advanced / под диалогом, шапка мобильного
- **K2** `design/cross-platform/kit-shell.jsx:787` — Rail — 56 в advanced и simple, quick-theme-toggler
- **K3** `design/cross-platform/kit-shell.jsx:843` — Пустое состояние — No servers
- **K4** `design/cross-platform/kit-shell.jsx:889` — bottom-status-bar — статус подписки и футер advanced
- **K5** `design/cross-platform/kit-shell.jsx:955` — Advanced — шапка таблицы серверов и детали подключения
- **K6** `design/cross-platform/kit-controls.jsx:320` — Supported formats — список форматов
- **K7** `design/cross-platform/kit-controls.jsx:386` — add-config-stepper — 7 шагов добавления
- **K8** `design/cross-platform/kit-servers.jsx:736` — Пинг и протокол — пороги пинга, цвета протоколов, метка незашифрованного сервера
- **K9** `design/cross-platform/kit-servers.jsx:831` — Статус под маскотом — desktop simple и mobile, четыре состояния
- **K10** `design/cross-platform/kit-servers.jsx:900` — Выбор провайдера — choose-provider: Auto, провайдеры, мета-строка
- **K11** `design/cross-platform/kit-servers.jsx:987` — Выбор сервера — choose-server: сводка подписки, серверы
- **K12** `design/cross-platform/kit-servers.jsx:1076` — Таблица серверов advanced — строки, группы, чип Automatic
- **K13** `design/cross-platform/kit-settings-page.jsx:144` — Страница настроек — вкладки, строки настроек desktop, группа настроек телефона (F19)
- **K14** `design/cross-platform/kit-settings-interface.jsx:488` — Интерфейс — режим, движок и стратегии балансировщика, язык, тема, масштаб, Mimic to app
- **K15** `design/cross-platform/kit-settings-connection.jsx:327` — Подключение — HWID, IPv6, UDP, TLS fingerprint и Ping address (строка и дровер или шторка) на desktop и телефоне, Download updates (напрямую, свой прокси, сервер) в шторке и дровере; на телефоне Kill switch, движок и его стратегии балансировщика, фоновые загрузки только по Wi-Fi
- **K16** `design/cross-platform/kit-settings-routing.jsx:1684` — Маршрутизация — Standard: тулбар, секции списка, Block и Provider rules, DNS server, мастер Add rule, тост; Advanced: Catch All и FakeIp над группами, группы одним списком с тем, где применяются, шапка группы с ⋮, Applies to, New group, Delete, просмотр What applies, Rules, строка ввода, текст; исход — сервер, группа, цепочка, выбор Route to
- **K17** `design/cross-platform/kit-settings-geo.jsx:104` — Geo files — geodat: не скачан, загружен, скачивается, не скачался, встроенный адрес; раскрытая строка Geo files
- **K18** `design/cross-platform/kit-settings-split-tunneling.jsx:175` — Раздельное туннелирование — тип правила, строка приложения, на Windows запущенные процессы, набранное имя и файл, дровер и шторка
- **K19** `design/cross-platform/kit-settings-dns.jsx:238` — DNS — секция группы маршрутизации: серверы, Domain Strategy, свои записи группы по умолчанию; Standard: секция DNS server в Routing
- **K20** `design/cross-platform/kit-settings-about.jsx:91` — О приложении — версии, копирование и вход в диагностику Support
- **K21** `design/cross-platform/kit-settings-phone.jsx:248` — Экран Routing на телефоне — шапка экрана, строка-переход, Advanced, правило, исход — сервер
- **K22** `design/cross-platform/kit-info.jsx:847` — Сведения о подключении — полоса advanced и карточка телефона: сервер, время, адреса, протокол, трафик, статус
- **K23** `design/cross-platform/kit-info.jsx:910` — Логи — уровень, тулбар, таблица, строка; на телефоне строка в две линии
- **K24** `design/cross-platform/kit-info.jsx:977` — Routing Inspector — тулбар с вкладками исхода All | direct | proxy | reject, таблица соединений, строка, исход в цвете выхода; на телефоне строка в две линии
- **K25** `design/cross-platform/kit-info.jsx:1067` — Детали записи — колонка справа в advanced и шторка телефона: поля, сообщение, пометка движка, копирование
- **K26** `design/cross-platform/kit-support.jsx:399` — Диагностика, шаг 1 — провайдер строками K10 choice, адреса проверки, Run
- **K27** `design/cross-platform/kit-support.jsx:462` — Диагностика, шаг 2 — прогресс, шапка и строка сервера: ждёт, проверяется, готов, отказ
- **K28** `design/cross-platform/kit-support.jsx:513` — Диагностика, шаг 3 — сводка, Save и Share, ссылка поддержки провайдера
- **K29** `design/cross-platform/kit-servers.jsx:1298` — Поделиться своим сервером — QR-код, ссылка с копированием, системное «Поделиться»
- **K30** `design/cross-platform/kit-notifications.jsx:115` — Центр уведомлений — объявление провайдера в карточке F8, бюджет 300 символов, пустой центр, переключатели провайдеров в Настройках
- **K31** `design/cross-platform/kit-info.jsx:1128` — Поделиться логами и соединениями — превью того, что уйдёт, Hide app names, Copy и Share; дровер и шторка

## Frames

- **AS0** `design/cross-platform/kit-shell.jsx:1002` — A Добавление конфига · Desktop · simple · Нет серверов
- **AS1** `design/cross-platform/screens-add-config.jsx:45` — A Добавление конфига · Desktop · simple · Шаг 1 · пустое поле
- **AS2** `design/cross-platform/screens-add-config.jsx:46` — A Добавление конфига · Desktop · simple · Шаг 2.1 · вставлен конфиг
- **AS3** `design/cross-platform/screens-add-config.jsx:47` — A Добавление конфига · Desktop · simple · Шаг 2.2 · вставлена подписка
- **AS4** `design/cross-platform/screens-add-config.jsx:48` — A Добавление конфига · Desktop · simple · Шаг 2.3 · предупреждение
- **AS5** `design/cross-platform/screens-add-config.jsx:49` — A Добавление конфига · Desktop · simple · Шаг 3 · загрузка
- **AS13** `design/cross-platform/screens-add-config.jsx:52` — A Добавление конфига · Desktop · simple · Шаг 3.1 · загрузка не удалась
- **AS16** `design/cross-platform/screens-add-config.jsx:53` — A Добавление конфига · Desktop · simple · Шаг 3.1 → закрыть · диалог
- **AS6** `design/cross-platform/screens-add-config.jsx:50` — A Добавление конфига · Desktop · simple · Шаг 4 · подписка добавлена
- **AS7** `design/cross-platform/screens-add-config.jsx:51` — A Добавление конфига · Desktop · simple · Шаг 2.2 → закрыть · диалог
- **AP0** `design/cross-platform/kit-shell.jsx:1003` — A Добавление конфига · Desktop · advanced · Нет серверов
- **AP1** `design/cross-platform/screens-add-config.jsx:55` — A Добавление конфига · Desktop · advanced · Шаг 1 · пустое поле
- **AP2** `design/cross-platform/screens-add-config.jsx:56` — A Добавление конфига · Desktop · advanced · Шаг 2.1 · вставлен конфиг
- **AP3** `design/cross-platform/screens-add-config.jsx:57` — A Добавление конфига · Desktop · advanced · Шаг 2.2 · вставлена подписка
- **AP5** `design/cross-platform/screens-add-config.jsx:58` — A Добавление конфига · Desktop · advanced · Шаг 3 · загрузка
- **AP11** `design/cross-platform/screens-add-config.jsx:60` — A Добавление конфига · Desktop · advanced · Шаг 3.1 · загрузка не удалась
- **AP6** `design/cross-platform/screens-add-config.jsx:59` — A Добавление конфига · Desktop · advanced · Шаг 4 · подписка добавлена
- **AM0** `design/cross-platform/kit-shell.jsx:1004` — A Добавление конфига · Mobile · Нет серверов
- **AM1** `design/cross-platform/screens-add-config.jsx:62` — A Добавление конфига · Mobile · Шаг 1 · пустое поле
- **AM2** `design/cross-platform/screens-add-config.jsx:63` — A Добавление конфига · Mobile · Шаг 2.1 · вставлен конфиг
- **AM3** `design/cross-platform/screens-add-config.jsx:64` — A Добавление конфига · Mobile · Шаг 2.2 · вставлена подписка
- **AM4** `design/cross-platform/screens-add-config.jsx:65` — A Добавление конфига · Mobile · Шаг 2.3 · предупреждение
- **AM5** `design/cross-platform/screens-add-config.jsx:66` — A Добавление конфига · Mobile · Шаг 3 · загрузка
- **AM15** `design/cross-platform/screens-add-config.jsx:69` — A Добавление конфига · Mobile · Шаг 3.1 · загрузка не удалась
- **AM18** `design/cross-platform/screens-add-config.jsx:70` — A Добавление конфига · Mobile · Шаг 3.1 → закрыть · диалог
- **AM6** `design/cross-platform/screens-add-config.jsx:67` — A Добавление конфига · Mobile · Шаг 4 · подписка добавлена
- **AM7** `design/cross-platform/screens-add-config.jsx:68` — A Добавление конфига · Mobile · Шаг 2.2 → закрыть · диалог
- **AS8** `design/cross-platform/screens-add-config-more.jsx:502` — A Добавление конфига · Desktop · simple — ссылки и детали · Ссылка извне · подписка
- **AS14** `design/cross-platform/screens-add-config-more.jsx:507` — A Добавление конфига · Desktop · simple — ссылки и детали · Ссылка извне · один сервер
- **AS17** `design/cross-platform/screens-add-config-more.jsx:508` — A Добавление конфига · Desktop · simple — ссылки и детали · Ссылка извне · подписка по http
- **AS15** `design/cross-platform/screens-add-config-more.jsx:512` — A Добавление конфига · Desktop · simple — ссылки и детали · Ссылка извне · шаг 3, адрес скрыт
- **AS9** `design/cross-platform/screens-add-config-more.jsx:503` — A Добавление конфига · Desktop · simple — ссылки и детали · Ссылка на маршрутизацию · имя группы
- **AS10** `design/cross-platform/screens-add-config-more.jsx:504` — A Добавление конфига · Desktop · simple — ссылки и детали · Шаг 4 · детали подписки
- **AS11** `design/cross-platform/screens-add-config-more.jsx:505` — A Добавление конфига · Desktop · simple — ссылки и детали · Меню провайдера · Details
- **AS12** `design/cross-platform/screens-add-config-more.jsx:506` — A Добавление конфига · Desktop · simple — ссылки и детали · Детали из меню · адрес раскрыт, скопирован
- **AS18** `design/cross-platform/screens-add-config-more.jsx:509` — A Добавление конфига · Desktop · simple — ссылки и детали · Перенос подписки · подтверждение
- **AS19** `design/cross-platform/screens-add-config-more.jsx:510` — A Добавление конфига · Desktop · simple — ссылки и детали · Перенос подписки · локальный адрес, отказ
- **AS20** `design/cross-platform/screens-add-config-more.jsx:511` — A Добавление конфига · Desktop · simple — ссылки и детали · Перенос подписки · пришёл по http
- **AP7** `design/cross-platform/screens-add-config-more.jsx:514` — A Добавление конфига · Desktop · advanced — ссылки и детали · Ссылка извне · подписка
- **AP12** `design/cross-platform/screens-add-config-more.jsx:515` — A Добавление конфига · Desktop · advanced — ссылки и детали · Ссылка извне · подписка по http
- **AP8** `design/cross-platform/screens-add-config-more.jsx:519` — A Добавление конфига · Desktop · advanced — ссылки и детали · Ссылка на маршрутизацию · имя группы
- **AP9** `design/cross-platform/screens-add-config-more.jsx:520` — A Добавление конфига · Desktop · advanced — ссылки и детали · Меню группы · Details
- **AP10** `design/cross-platform/screens-add-config-more.jsx:521` — A Добавление конфига · Desktop · advanced — ссылки и детали · Детали из меню
- **AP13** `design/cross-platform/screens-add-config-more.jsx:516` — A Добавление конфига · Desktop · advanced — ссылки и детали · Перенос подписки · подтверждение
- **AP14** `design/cross-platform/screens-add-config-more.jsx:517` — A Добавление конфига · Desktop · advanced — ссылки и детали · Перенос подписки · локальный адрес, отказ
- **AP15** `design/cross-platform/screens-add-config-more.jsx:518` — A Добавление конфига · Desktop · advanced — ссылки и детали · Перенос подписки · пришёл по http
- **AM8** `design/cross-platform/screens-add-config-more.jsx:523` — A Добавление конфига · Mobile — QR, ссылки и детали · QR · сканер
- **AM9** `design/cross-platform/screens-add-config-more.jsx:524` — A Добавление конфига · Mobile — QR, ссылки и детали · QR · нет доступа к камере
- **AM19** `design/cross-platform/screens-add-config-more.jsx:525` — A Добавление конфига · Mobile — QR, ссылки и детали · QR · камера недоступна
- **AM10** `design/cross-platform/screens-add-config-more.jsx:526` — A Добавление конфига · Mobile — QR, ссылки и детали · Ссылка извне · подписка
- **AM16** `design/cross-platform/screens-add-config-more.jsx:532` — A Добавление конфига · Mobile — QR, ссылки и детали · Ссылка извне · один сервер
- **AM20** `design/cross-platform/screens-add-config-more.jsx:531` — A Добавление конфига · Mobile — QR, ссылки и детали · Ссылка извне · подписка по http
- **AM17** `design/cross-platform/screens-add-config-more.jsx:536` — A Добавление конфига · Mobile — QR, ссылки и детали · Ссылка извне · шаг 3, адрес скрыт
- **AM11** `design/cross-platform/screens-add-config-more.jsx:527` — A Добавление конфига · Mobile — QR, ссылки и детали · Ссылка на маршрутизацию · имя группы
- **AM12** `design/cross-platform/screens-add-config-more.jsx:528` — A Добавление конфига · Mobile — QR, ссылки и детали · Шаг 4 · детали подписки
- **AM13** `design/cross-platform/screens-add-config-more.jsx:529` — A Добавление конфига · Mobile — QR, ссылки и детали · Меню провайдера · Details
- **AM14** `design/cross-platform/screens-add-config-more.jsx:530` — A Добавление конфига · Mobile — QR, ссылки и детали · Детали из меню · выбор TLS fingerprint
- **AM21** `design/cross-platform/screens-add-config-more.jsx:533` — A Добавление конфига · Mobile — QR, ссылки и детали · Перенос подписки · подтверждение
- **AM22** `design/cross-platform/screens-add-config-more.jsx:534` — A Добавление конфига · Mobile — QR, ссылки и детали · Перенос подписки · локальный адрес, отказ
- **AM23** `design/cross-platform/screens-add-config-more.jsx:535` — A Добавление конфига · Mobile — QR, ссылки и детали · Перенос подписки · пришёл по http
- **SS1** `design/cross-platform/screens-server-selection.jsx:209` — S Выбор сервера · Desktop · simple · Главная, не подключено
- **SS2** `design/cross-platform/screens-server-selection.jsx:210` — S Выбор сервера · Desktop · simple · Главная, подключено
- **SS3** `design/cross-platform/screens-server-selection.jsx:211` — S Выбор сервера · Desktop · simple · Выбор провайдера
- **SS4** `design/cross-platform/screens-server-selection.jsx:212` — S Выбор сервера · Desktop · simple · Выбор сервера
- **SS5** `design/cross-platform/screens-server-selection.jsx:213` — S Выбор сервера · Desktop · simple · Share своего сервера
- **SS6** `design/cross-platform/screens-server-selection.jsx:215` — S Выбор сервера · Desktop · simple · Auto, исключённые серверы
- **SP1** `design/cross-platform/screens-server-selection.jsx:217` — S Выбор сервера · Desktop · advanced · Главная, не подключено
- **SP2** `design/cross-platform/screens-server-selection.jsx:218` — S Выбор сервера · Desktop · advanced · Главная, подключено
- **SP3** `design/cross-platform/screens-server-selection.jsx:219` — S Выбор сервера · Desktop · advanced · Share своего сервера
- **SP4** `design/cross-platform/screens-server-selection.jsx:221` — S Выбор сервера · Desktop · advanced · Auto, исключённые серверы
- **SM9** `design/cross-platform/screens-server-selection.jsx:231` — S Выбор сервера · Mobile · Главная, запуск
- **SM1** `design/cross-platform/screens-server-selection.jsx:223` — S Выбор сервера · Mobile · Главная, не подключено
- **SM2** `design/cross-platform/screens-server-selection.jsx:224` — S Выбор сервера · Mobile · Главная, подключено
- **SM6** `design/cross-platform/screens-server-selection.jsx:228` — S Выбор сервера · Mobile · Главная, свой сервер, не подключено
- **SM7** `design/cross-platform/screens-server-selection.jsx:229` — S Выбор сервера · Mobile · Главная, свой сервер, подключено
- **SM3** `design/cross-platform/screens-server-selection.jsx:225` — S Выбор сервера · Mobile · Выбор провайдера
- **SM4** `design/cross-platform/screens-server-selection.jsx:226` — S Выбор сервера · Mobile · Выбор сервера
- **SM10** `design/cross-platform/screens-server-selection.jsx:232` — S Выбор сервера · Mobile · Свои серверы, замер пинга
- **SM11** `design/cross-platform/screens-server-selection.jsx:233` — S Выбор сервера · Mobile · Свой сервер, переименование
- **SM5** `design/cross-platform/screens-server-selection.jsx:227` — S Выбор сервера · Mobile · Share своего сервера
- **SM8** `design/cross-platform/screens-server-selection.jsx:230` — S Выбор сервера · Mobile · Auto, исключённые серверы
- **NS1** `design/cross-platform/screens-settings.jsx:278` — N Настройки · Desktop · simple · General
- **NS8** `design/cross-platform/screens-settings.jsx:250` — N Настройки · Desktop · simple · Language
- **NS9** `design/cross-platform/screens-settings.jsx:261` — N Настройки · Desktop · simple · Mode
- **NS2** `design/cross-platform/screens-settings.jsx:285` — N Настройки · Desktop · simple · Routing, Standard
- **NS3** `design/cross-platform/screens-settings.jsx:292` — N Настройки · Desktop · simple · Add rule, тип
- **NS4** `design/cross-platform/screens-settings.jsx:299` — N Настройки · Desktop · simple · Add rule, страна
- **NS5** `design/cross-platform/screens-settings.jsx:306` — N Настройки · Desktop · simple · Add rule, сайт
- **NS6** `design/cross-platform/screens-settings.jsx:313` — N Настройки · Desktop · simple · Routing, Standard, DNS server
- **NS7** `design/cross-platform/screens-settings.jsx:320` — N Настройки · Desktop · simple · About
- **NP1** `design/cross-platform/screens-settings.jsx:326` — N Настройки · Desktop · advanced · General
- **NP18** `design/cross-platform/screens-settings.jsx:255` — N Настройки · Desktop · advanced · Language
- **NP24** `design/cross-platform/screens-settings.jsx:266` — N Настройки · Desktop · advanced · Mode
- **NP30** `design/cross-platform/screens-settings.jsx:271` — N Настройки · Desktop · advanced · Стратегия балансировщика
- **NP2** `design/cross-platform/screens-settings.jsx:333` — N Настройки · Desktop · advanced · Connection
- **NP19** `design/cross-platform/screens-settings.jsx:361` — N Настройки · Desktop · advanced · TLS fingerprint
- **NP27** `design/cross-platform/screens-settings.jsx:368` — N Настройки · Desktop · advanced · Ping address
- **NP28** `design/cross-platform/screens-settings.jsx:375` — N Настройки · Desktop · advanced · Ping address, свой адрес
- **NP29** `design/cross-platform/screens-settings.jsx:382` — N Настройки · Desktop · advanced · Ping address, адрес не читается
- **NP15** `design/cross-platform/screens-settings.jsx:340` — N Настройки · Desktop · advanced · Connection, Download updates, свой прокси
- **NP16** `design/cross-platform/screens-settings.jsx:347` — N Настройки · Desktop · advanced · Connection, Download updates, сервер
- **NP17** `design/cross-platform/screens-settings.jsx:354` — N Настройки · Desktop · advanced · Connection, Download updates, выбор сервера
- **NP3** `design/cross-platform/screens-settings.jsx:389` — N Настройки · Desktop · advanced · Routing, группа провайдера
- **NP6** `design/cross-platform/screens-settings.jsx:419` — N Настройки · Desktop · advanced · Routing, My rules, DNS
- **NP8** `design/cross-platform/screens-settings.jsx:394` — N Настройки · Desktop · advanced · Routing, таблица, Geo files
- **NP4** `design/cross-platform/screens-settings.jsx:399` — N Настройки · Desktop · advanced · Routing, текст
- **NP5** `design/cross-platform/screens-settings.jsx:404` — N Настройки · Desktop · advanced · Routing, раздельное туннелирование
- **NP25** `design/cross-platform/screens-settings.jsx:409` — N Настройки · Desktop · advanced · Routing, раздельное туннелирование, набранное имя
- **NP26** `design/cross-platform/screens-settings.jsx:414` — N Настройки · Desktop · advanced · Routing, раздельное туннелирование, запущенные
- **NP9** `design/cross-platform/screens-settings.jsx:424` — N Настройки · Desktop · advanced · Routing, ⋮ своей группы
- **NP10** `design/cross-platform/screens-settings.jsx:429` — N Настройки · Desktop · advanced · Routing, удаление группы
- **NP11** `design/cross-platform/screens-settings.jsx:434` — N Настройки · Desktop · advanced · Routing, New group
- **NP12** `design/cross-platform/screens-settings.jsx:439` — N Настройки · Desktop · advanced · Routing, What applies
- **NP13** `design/cross-platform/screens-settings.jsx:444` — N Настройки · Desktop · advanced · Routing, профиль по http ждёт Apply
- **NP14** `design/cross-platform/screens-settings.jsx:449` — N Настройки · Desktop · advanced · Routing, записи за бортом
- **NP20** `design/cross-platform/screens-settings.jsx:454` — N Настройки · Desktop · advanced · Routing, исход — сервер
- **NP21** `design/cross-platform/screens-settings.jsx:459` — N Настройки · Desktop · advanced · Routing, Route to
- **NP22** `design/cross-platform/screens-settings.jsx:464` — N Настройки · Desktop · advanced · Routing, Route to, серверы провайдера
- **NP23** `design/cross-platform/screens-settings.jsx:469` — N Настройки · Desktop · advanced · Routing, Route to, цепочка
- **NP7** `design/cross-platform/screens-settings.jsx:474` — N Настройки · Desktop · advanced · About
- **NM1** `design/cross-platform/screens-settings.jsx:480` — N Настройки · Mobile · Интерфейс
- **NM27** `design/cross-platform/screens-settings.jsx:260` — N Настройки · Mobile · Language
- **NM34** `design/cross-platform/screens-settings.jsx:276` — N Настройки · Mobile · Mode
- **NM35** `design/cross-platform/screens-settings.jsx:277` — N Настройки · Mobile · Mimic to app, смена облика
- **NM2** `design/cross-platform/screens-settings.jsx:481` — N Настройки · Mobile · Подключение
- **NM33** `design/cross-platform/screens-settings.jsx:482` — N Настройки · Mobile · Подключение, Advanced
- **NM36** `design/cross-platform/screens-settings.jsx:505` — N Настройки · Mobile · Engine
- **NM40** `design/cross-platform/screens-settings.jsx:506` — N Настройки · Mobile · Стратегия балансировщика
- **NM28** `design/cross-platform/screens-settings.jsx:510` — N Настройки · Mobile · TLS fingerprint
- **NM37** `design/cross-platform/screens-settings.jsx:507` — N Настройки · Mobile · Ping address
- **NM38** `design/cross-platform/screens-settings.jsx:508` — N Настройки · Mobile · Ping address, свой адрес
- **NM39** `design/cross-platform/screens-settings.jsx:509` — N Настройки · Mobile · Ping address, адрес не читается
- **NM3** `design/cross-platform/screens-settings.jsx:483` — N Настройки · Mobile · Routing, Standard
- **NM4** `design/cross-platform/screens-settings.jsx:484` — N Настройки · Mobile · Add rule, тип
- **NM5** `design/cross-platform/screens-settings.jsx:485` — N Настройки · Mobile · Add rule, приложение
- **NM6** `design/cross-platform/screens-settings.jsx:486` — N Настройки · Mobile · Routing, Standard, DNS server
- **NM7** `design/cross-platform/screens-settings.jsx:487` — N Настройки · Mobile · Routing, Advanced, текст
- **NM23** `design/cross-platform/screens-settings.jsx:497` — N Настройки · Mobile · Routing, правила
- **NM8** `design/cross-platform/screens-settings.jsx:488` — N Настройки · Mobile · Routing, Advanced, выбор
- **NM24** `design/cross-platform/screens-settings.jsx:498` — N Настройки · Mobile · Routing, Add rule
- **NM25** `design/cross-platform/screens-settings.jsx:499` — N Настройки · Mobile · Routing, Add rule, заполнено
- **NM26** `design/cross-platform/screens-settings.jsx:500` — N Настройки · Mobile · Routing, Edit rule
- **NM29** `design/cross-platform/screens-settings.jsx:501` — N Настройки · Mobile · Routing, исход — сервер
- **NM30** `design/cross-platform/screens-settings.jsx:502` — N Настройки · Mobile · Routing, Add rule, server
- **NM31** `design/cross-platform/screens-settings.jsx:503` — N Настройки · Mobile · Routing, Route to
- **NM32** `design/cross-platform/screens-settings.jsx:504` — N Настройки · Mobile · Routing, Route to, цепочка
- **NM9** `design/cross-platform/screens-settings.jsx:489` — N Настройки · Mobile · Routing, группа провайдера
- **NM10** `design/cross-platform/screens-settings.jsx:490` — N Настройки · Mobile · Routing, My rules, DNS
- **NM11** `design/cross-platform/screens-settings.jsx:491` — N Настройки · Mobile · Routing, ⋮ своей группы
- **NM12** `design/cross-platform/screens-settings.jsx:492` — N Настройки · Mobile · Routing, удаление группы
- **NM13** `design/cross-platform/screens-settings.jsx:493` — N Настройки · Mobile · Routing, New group
- **NM14** `design/cross-platform/screens-settings.jsx:496` — N Настройки · Mobile · Routing, What applies
- **NM15** `design/cross-platform/screens-settings.jsx:494` — N Настройки · Mobile · Routing, профиль по http ждёт Apply
- **NM16** `design/cross-platform/screens-settings.jsx:495` — N Настройки · Mobile · Routing, записи за бортом
- **NM17** `design/cross-platform/screens-settings.jsx:511` — N Настройки · Mobile · Download updates
- **NM18** `design/cross-platform/screens-settings.jsx:512` — N Настройки · Mobile · Download updates, свой прокси
- **NM19** `design/cross-platform/screens-settings.jsx:513` — N Настройки · Mobile · Download updates, сервер
- **NM20** `design/cross-platform/screens-settings.jsx:514` — N Настройки · Mobile · Download updates, выбор сервера
- **NM21** `design/cross-platform/screens-settings.jsx:515` — N Настройки · Mobile · Download updates, сброс на Auto
- **NM22** `design/cross-platform/screens-settings.jsx:516` — N Настройки · Mobile · Download updates, сброс на Direct
- **US1** `design/cross-platform/screens-notifications.jsx:11` — U Уведомления · Desktop · simple · Объявление провайдера
- **US2** `design/cross-platform/screens-notifications.jsx:12` — U Уведомления · Desktop · simple · Самое длинное объявление
- **UP1** `design/cross-platform/screens-notifications.jsx:13` — U Уведомления · Desktop · advanced · Объявление провайдера
- **UM1** `design/cross-platform/screens-notifications.jsx:14` — U Уведомления · Mobile · Объявление провайдера
- **UM2** `design/cross-platform/screens-notifications.jsx:15` — U Уведомления · Mobile · Самое длинное объявление
- **UM4** `design/cross-platform/screens-notifications.jsx:17` — U Уведомления · Mobile · Пусто
- **UM3** `design/cross-platform/screens-notifications.jsx:16` — U Уведомления · Mobile · Настройки, переключатели провайдеров
- **IP1** `design/cross-platform/screens-info.jsx:89` — I Сведения о подключении · Desktop · advanced · Логи
- **IP2** `design/cross-platform/screens-info.jsx:94` — I Сведения о подключении · Desktop · advanced · Логи, запись открыта
- **IP3** `design/cross-platform/screens-info.jsx:99` — I Сведения о подключении · Desktop · advanced · Routing Inspector, соединение открыто
- **IP6** `design/cross-platform/screens-info.jsx:104` — I Сведения о подключении · Desktop · advanced · Routing Inspector, фильтр по исходу
- **IP4** `design/cross-platform/screens-info.jsx:109` — I Сведения о подключении · Desktop · advanced · Поделиться, имена приложений видны
- **IP5** `design/cross-platform/screens-info.jsx:114` — I Сведения о подключении · Desktop · advanced · Поделиться, имена приложений скрыты
- **IM1** `design/cross-platform/screens-info.jsx:120` — I Сведения о подключении · Mobile · Сведения о подключении
- **IM2** `design/cross-platform/screens-info.jsx:121` — I Сведения о подключении · Mobile · Логи
- **IM3** `design/cross-platform/screens-info.jsx:122` — I Сведения о подключении · Mobile · Логи, запись открыта
- **IM4** `design/cross-platform/screens-info.jsx:123` — I Сведения о подключении · Mobile · Routing Inspector
- **IM5** `design/cross-platform/screens-info.jsx:124` — I Сведения о подключении · Mobile · Routing Inspector, соединение открыто
- **IM8** `design/cross-platform/screens-info.jsx:125` — I Сведения о подключении · Mobile · Routing Inspector, фильтр по исходу
- **IM6** `design/cross-platform/screens-info.jsx:126` — I Сведения о подключении · Mobile · Поделиться, имена приложений видны
- **IM7** `design/cross-platform/screens-info.jsx:127` — I Сведения о подключении · Mobile · Поделиться, имена приложений скрыты
- **DS1** `design/cross-platform/screens-support.jsx:38` — D Диагностика для поддержки · Desktop · simple · Провайдер
- **DS2** `design/cross-platform/screens-support.jsx:39` — D Диагностика для поддержки · Desktop · simple · Адреса проверки
- **DS3** `design/cross-platform/screens-support.jsx:40` — D Диагностика для поддержки · Desktop · simple · Прогон
- **DS4** `design/cross-platform/screens-support.jsx:41` — D Диагностика для поддержки · Desktop · simple · Итог, ссылка поддержки
- **DS5** `design/cross-platform/screens-support.jsx:42` — D Диагностика для поддержки · Desktop · simple · Итог, закрыть без сохранения
- **DP1** `design/cross-platform/screens-support.jsx:44` — D Диагностика для поддержки · Desktop · advanced · Провайдер
- **DP2** `design/cross-platform/screens-support.jsx:45` — D Диагностика для поддержки · Desktop · advanced · Прогон
- **DP3** `design/cross-platform/screens-support.jsx:46` — D Диагностика для поддержки · Desktop · advanced · Итог
- **DM1** `design/cross-platform/screens-support.jsx:48` — D Диагностика для поддержки · Mobile · Провайдер
- **DM2** `design/cross-platform/screens-support.jsx:49` — D Диагностика для поддержки · Mobile · Адреса проверки
- **DM5** `design/cross-platform/screens-support.jsx:50` — D Диагностика для поддержки · Mobile · Адреса проверки, правка: адрес удалён
- **DM3** `design/cross-platform/screens-support.jsx:51` — D Диагностика для поддержки · Mobile · Прогон
- **DM4** `design/cross-platform/screens-support.jsx:52` — D Диагностика для поддержки · Mobile · Итог

## Components

### `design/cross-platform/base.jsx`

- `Icon` :14 — The app's own icon font, GlitchIcons (glitch-icons.js): `size` is the artwork's longest side, and the element's box is size × size. — used by K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12 and 213 more (31 cards, 194 frames)
- `type` :24 — used by K3, K4, K5, K7, K8, K10, K11, K12, K14, K15, K16, K17 and 191 more (21 cards, 182 frames)
- `Spec` :56 — used by K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12 and 19 more (31 cards, 0 frames)
- `SpecGrid` :61 — columns: header labels; rows: [{ label, cells: [node…] }]. — used by K2, K3, K4, K8, K9, K10, K11, K12, K15, K17, K27
- `Specimen` :82 — A labelled specimen: the element, and a mono caption under it. — used by K1, K4, K5, K6, K7, K8, K10, K11, K12, K13, K14, K15 and 15 more (27 cards, 0 frames)
- `SpecRules` :94 — rules: [{ t: 'Заголовок', items: ['…'] }] The rules take the width the specimens give the card (at least 640) instead of widening it: unwrapped paragraphs wo… — used by K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12 and 19 more (31 cards, 0 frames)
- `Missing` :109 — used by no card or frame
- `XpSpec` :118 — Keyed by theme: <glitch-art> reads its colour token once, so a theme switch remounts the subtree. — used by no card or frame
- `platformOf` :126 — A frame's platform from its id — the second letter: S simple and P advanced are the desktop, M the phone. — used by no card or frame
- `XpScreen` :128 — used by no card or frame

### `design/cross-platform/kit-controls.jsx`

- `DocsLink` :105 — UI-kit F1 link: body-s, accent-blue, underlined, in a 24 row with an outward arrow 12. — used by K6, K7, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP1 and 18 more (2 cards, 28 frames)
- `FormatsToggle` :117 — The whole row is the button. — used by K6, K7, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP1 and 18 more (2 cards, 28 frames)
- `SupportedFormats` :127 — One layout for every width: the drawer's 504 body and the sheet's 358 column wrap the chips alike. — used by K6, K7, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP1 and 18 more (2 cards, 28 frames)
- `PasteRow` :185 — Paste stretches beside the phone's QR button and hugs its label on desktop, which has no QR. — used by K7, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP1, AP2 and 17 more (1 cards, 28 frames)
- `SubscriptionSummary` :195 — used by K7, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP1, AP2 and 17 more (1 cards, 28 frames)
- `FetchFailure` :215 — Step 3.1: the first fetch still failed once the loader's retries ran out. — used by K7, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP1, AP2 and 17 more (1 cards, 28 frames)
- `AddConfigStepper` :245 — step: '1' empty · '2.1' raw config, valid · '2.2' subscription link, valid · '2.3' http link, a warning · '3' fetching · '3.1' the fetch failed · '4' added. — used by K7, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP1, AP2 and 17 more (1 cards, 28 frames)
- `ExitDialog` :314 — used by AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AM1, AM2, AM3 and 6 more (0 cards, 18 frames)

### `design/cross-platform/kit-info.jsx`

- `AddressValue` :64 — An address in code-s fg, or the family's phrase in body-s muted-fg. — used by K22, IP1, IP2, IP3, IP6, IP4, IP5, IM1
- `StatusWord` :69 — used by K22, IP1, IP2, IP3, IP6, IP4, IP5, IM1
- `StripSlot` :75 — A slot of the strip: its parts 8 apart (an icon 12 and its value 4 apart), on the strip's centre line. — used by K22, IP1, IP2, IP3, IP6, IP4, IP5
- `ConnectionStrip` :83 — advanced, under the window header across the body: 40 (the desktop's 32 grid), padding 0 24, slots 24 apart, a 1 px border line under it. — used by K22, IP1, IP2, IP3, IP6, IP4, IP5
- `ConnectionSummaryCard` :136 — The phone's Info screen: K13's setting card with mobiledata_arrows and the status word in its colour; under the header the rows, no fill. — used by K22, IM1
- `ToolbarStrip` :176 — advanced: one 48 strip, padding 0 24, a 1 px border line under it, every control 32 on its centre line, 12 apart: the level, the search, the icon-btns in a 3… — used by K23, K24, IP1, IP2, IP3, IP6, IP4, IP5, IM2, IM3, IM4, IM5 and 3 more (2 cards, 13 frames)
- `ToolbarLine` :197 — used by K23, K24, IP1, IP2, IP3, IP6, IP4, IP5, IM2, IM3, IM4, IM5 and 3 more (2 cards, 13 frames)
- `StreamActions` :206 — Pause holds the stream (play_arrow resumes it), Clear empties the list — no dialog, Share opens K31 over the list: a preview of what leaves, then Copy or the… — used by K23, K24, IP1, IP2, IP3, IP6, IP4, IP5, IM2, IM3, IM4, IM5 and 3 more (2 cards, 13 frames)
- `PhoneStreamActions` :218 — The phone's stream actions, in the screen header (ScreenHeader `actions`): three F1 icon-btns 32, 8 apart — pause, clear (delete_forever) and share; they do… — used by K23, K24, IM2, IM3, IM4, IM5, IM8, IM6, IM7
- `ToolbarSearch` :228 — used by K23, K24, IP1, IP2, IP3, IP6, IP4, IP5, IM2, IM3, IM4, IM5 and 3 more (2 cards, 13 frames)
- `TableHeadLine` :233 — A table's head: 24, padding 0 16 (the rows' own), overline muted-fg, a 1 px border line under it. — used by K23, K24, IP1, IP2, IP3, IP6, IP4, IP5
- `RecordTable` :253 — A table's body: the head, 8, then the rows with no gap, the whole inset 8, so a row's 16 padding puts its text on the toolbar's 24 inset and a row's fill sto… — used by K23, K24, IP1, IP2, IP3, IP6, IP4, IP5
- `PhoneRecordList` :263 — The phone's list: rows with no gap, scrolling, ending in the floating navigation's room. — used by K23, K24, IM2, IM3, IM4, IM5, IM8, IM6, IM7
- `PhoneRecord` :268 — A phone row: 48, padding 8 12, radius 12, two code-s lines. — used by K23, K24, IM2, IM3, IM4, IM5, IM8, IM6, IM7
- `LogLevelSegmented` :296 — K14's segmented control, one colour: the selected level is the picked green. — used by K23, IP1, IP2, IP4, IM2, IM3, IM6, IM7
- `LogsToolbar` :303 — The Logs toolbar: «Log level» in label muted-fg and the level, the search, the stream actions. — used by K23, IP1, IP2, IP4, IM2, IM3, IM6, IM7
- `LogsTableHead` :331 — used by K23, IP1, IP2, IP4
- `LogRow` :337 — A log line: 32, padding 0 16, radius 12, code-s on one line each, cut with an ellipsis: the time in muted-fg, the level as the core writes it in its colour,… — used by K23, IP1, IP2, IP4
- `rowState` :348 — used by K23, K24, IP1, IP2, IP3, IP6, IP4, IP5, IM4, IM5, IM8
- `LogsTable` :350 — used by K23, IP1, IP2, IP4
- `PhoneLogRow` :361 — The phone's log line: the time in muted-fg and the level in its colour over the message in fg. — used by K23, IM2, IM3, IM6, IM7
- `outcomeOf` :408 — Which outcome a connection had: block and a rejected connection are reject, direct is direct, and whatever leaves through a server is proxy — the tags proxy… — used by K24, K25, IP3, IP6, IP5, IM4, IM5, IM8
- `outcomeColor` :419 — The core's outbound tag in its K16 colour: proxy and proxy-N accent-green, direct accent-blue, block and a rejected connection accent-pink, the core's own pl… — used by K24, K25, IP3, IP6, IP5, IM4, IM5, IM8
- `byOutcome` :430 — used by K24, IP3, IP6, IP5, IM4, IM5, IM8
- `OutcomeFilter` :436 — K14's segmented control, one colour, as the log level is: the selected tab is the picked green, the others strong-muted, and the outcomes keep their colours… — used by K24, IP3, IP6, IP5, IM4, IM5, IM8
- `InspectorToolbar` :443 — The Routing Inspector's toolbar: no level — the level drives logs, not the inspector — and the outcome filter in the level's place, before the search. — used by K24, IP3, IP6, IP5, IM4, IM5, IM8
- `NoConnections` :468 — A list with nothing to show — a filter no record falls under, a list just cleared, no connection yet: one line in body muted-fg on the rows' text inset, no i… — used by K24, IP3, IP6, IP5, IM4, IM5, IM8
- `InspectorTableHead` :485 — used by K24, IP3, IP6, IP5
- `NamedOutbound` :496 — The outbound of a connection that took a named server, group or chain (a rule's «server» outcome, K16): the target's name in fg with the glyph the Route to p… — used by K24, K25, IP3, IP6, IP5, IM4, IM5, IM8
- `InspectorRow` :518 — A connection: 32, padding 0 16, gap 8, radius 12, code-s: the time and network in muted-fg, host:port in strong-muted, source and inbound in fg, the outbound… — used by K24, IP3, IP6, IP5
- `InspectorTable` :534 — `filter`: the outcome tab; `selected` and `hover` count the rows it leaves. — used by K24, IP3, IP6, IP5
- `PhoneInspectorList` :544 — The phone's list of connections under the outcome tab. — used by K24, IM4, IM5, IM8
- `PhoneInspectorRow` :555 — The phone's connection: host:port in fg over the time, the network and the outbound in their colours, or the named target, which gives way first. — used by K24, IM4, IM5, IM8
- `DetailField` :603 — A field: the label in label-s muted-fg in a 96 column, 8, the value in code 14/20 on one line. — used by K25, IP2, IP3, IM3, IM5
- `detailValue` :620 — used by K25, IP2, IP3, IM3, IM5
- `columnTitle` :624 — The record's name: a log by its time, a connection by its host. — used by K25, IP2, IP3, IM3, IM5
- `sheetTitle` :625 — used by K25, IP2, IP3, IM3, IM5
- `copyAction` :627 — used by K25, IP2, IP3, IM3, IM5
- `RecordDetails` :633 — The two containers of the same fields. — used by K25, IP2, IP3, IM3, IM5
- `LogDetails` :655 — A log: named by its time; the level in its colour, the component, the whole message. — used by K25, IP2, IM3
- `splitAddress` :668 — host:port, IPv6 in brackets, as the core writes it → the host and the port. — used by K25, IP3, IM5
- `ConnectionDetails` :678 — A connection: named by its host; the port, network, source, inbound, the outbound in its colour or its named target, the engine, the time and the rule. — used by K25, IP3, IM5
- `asShown` :701 — used by IP4, IP5, IM6, IM7
- `asShared` :702 — used by K31, IP4, IP5, IM6, IM7
- `sharedTime` :705 — What leaves carries the time in UTC; the samples' device is three hours ahead of it. — used by K31, IP4, IP5, IM6, IM7
- `shareConnection` :733 — A Mihomo session's connections; a process rule names the app. — used by K31, IP5
- `logsOnScreen` :758 — The rows as the Logs table and the Routing Inspector show them. — used by IP4, IM6, IM7
- `connectionsOnScreen` :759 — used by IP5
- `logsShareText` :765 — What leaves, as the app writes it, for either position of the switch: logs one line a record — the time in UTC, the level, the component and the message (the… — used by K31, IP4, IM6, IM7
- `connectionsShareText` :766 — used by K31, IP5
- `HideAppNamesRow` :775 — «Hide app names»: one F19 row — visibility_off, the label, the F3 toggler — that toggles from anywhere on it. — used by K31, IP4, IP5, IM6, IM7
- `SharePreview` :785 — The preview: K7's config editor holding exactly the text that leaves, read-only — the filled look, no caret and no message line. — used by K31, IP4, IP5, IM6, IM7
- `ShareActions` :793 — used by K31, IP4, IP5, IM6, IM7
- `RecordShare` :807 — What Share opens in Logs (K23) and the Routing Inspector (K24): the F12 drawer on the desktop, the F6 sheet without × on the phone, titled «Share». — used by K31, IP4, IP5, IM6, IM7
- `infoPhoneStage` :836 — used by K22, K23, K24
- `tableStage` :841 — used by K23, K24
- `tableHeight` :975 — used by K24

### `design/cross-platform/kit-notifications.jsx`

- `AnnouncementCard` :55 — One provider's announcement: the F8 inbox card titled with the provider's name, its text as the body, the time it arrived in the footer; no action, since an… — used by K30, US1, US2, UP1, UM1, UM2, UM4
- `NotificationCentre` :61 — The centre's body: the announcements newest first, 12 apart; with none, one line in body muted-fg. — used by K30, US1, US2, UP1, UM1, UM2, UM4
- `NotificationsDrawer` :74 — used by US1, US2, UP1, UM1, UM2, UM4
- `AnnouncementSwitches` :92 — Settings, desktop: the section «Notifications» under General's rows, one 40 row per provider with a subscription — the provider's name as the label, the F3 t… — used by K30, NS1, NS8, NS9, NP1, NP18, NP24, NP30
- `PhoneAnnouncementSwitches` :103 — Settings, phone: the same section as one F19 block after INTERFACE, a 48 row per provider. — used by K30, NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28, NM37, NM38 and 13 more (1 cards, 24 frames)

### `design/cross-platform/kit-servers.jsx`

- `Flag` :22 — The flags are the app's rectangular 3:2 artwork (assets/images/sq-flags) with radius 4: 24 × 16 in the select-server-btn, 16 × 12 in rows. — used by K8, K10, K11, K12, K15, K16, K21, K22, K24, K25, K27, AS11 and 93 more (11 cards, 94 frames)
- `UnencryptedMark` :60 — used by K8, K10, K11, K12, K15, K16, K21, K22, K29, AS8, AS14, AS17 and 46 more (9 cards, 49 frames)
- `ProtocolLine` :73 — K8 — `protocol transport` in code-s: the protocol in its colour, one space, the transport in muted-fg; the transport is optional. — used by K8, K10, K11, K12, K15, K16, K21, K22, K29, AS8, AS14, AS17 and 46 more (9 cards, 49 frames)
- `StatusDots` :100 — used by K9, AS11, AS12, AS18, AS19, AS20, AM13, AM14, AM21, AM22, AM23, SS1 and 21 more (1 cards, 32 frames)
- `ConnectionStatus` :115 — K9 — the status under the mascot, centred. — used by K9, AS11, AS12, AS18, AS19, AS20, AM13, AM14, AM21, AM22, AM23, SS1 and 21 more (1 cards, 32 frames)
- `autoAcross` :167 — used by K10, K11, K12, K15, K16, K21, AS11, AP9, AP10, AP13, AP14, AP15 and 26 more (6 cards, 32 frames)
- `rowLook` :179 — A row has no ring in any state: a hover fill, and the selected row's SELECTED_ROW, which the pointer leaves as it is. — used by no card or frame
- `ListRow` :190 — The two-line row of the simple and mobile lists: LIST_ROW_TALL (kit-settings-shared.jsx) — 56 on the phone, 48 in the desktop drawer — padding 0 12, radius 1… — used by K8, K10, K11, K15, K16, K21, K26, AS11, AM13, SS3, SS4, SS6 and 30 more (7 cards, 35 frames)
- `TwoLines` :212 — used by K8, K10, K11, K12, K15, K16, K21, K26, AS11, AP9, AP10, AP13 and 41 more (8 cards, 45 frames)
- `RowRename` :224 — The F2 rename field in place of a row's text, focused; the row keeps its height, so the field drops its message line. — used by K8, K10, K11, K12, K15, K16, K21, K26, AS11, AP9, AP10, AP13 and 41 more (8 cards, 45 frames)
- `providerFact` :241 — K10 — the provider's meta is one fact, the most urgent, in its K4 colour: traffic ended; an expiry under 4 days (danger) or under a week (warning-fg); the tr… — used by K10, K15, K16, K21, K26, AS11, AM13, SS3, SS6, SM3, SM8, NP15 and 24 more (5 cards, 31 frames)
- `MetaLine` :250 — used by K10, K15, K16, K21, K26, AS11, AM13, SS3, SS6, SM3, SM8, NP15 and 24 more (5 cards, 31 frames)
- `TrailingSlot` :258 — A list row whose list holds a ⋮ or a chevron ends in a 32 slot after the ping — ⋮, the chevron 12 or nothing — so the pings of Auto, the providers and the se… — used by K10, K11, K15, K16, K21, K26, AS11, AM13, SS3, SS4, SS6, SM3 and 29 more (6 cards, 35 frames)
- `AutoRow` :265 — K10 / K11 — the Auto row: vpn_lock 16 centred in the list's lead column (32, the providers' ⋮; 16, the servers' flags), «Auto» over the app's strategy and it… — used by K10, K11, K15, K16, K21, AS11, AM13, SS3, SS4, SS6, SM3, SM4 and 15 more (5 cards, 22 frames)
- `leftOutCount` :291 — used by K10, K12, K15, K16, K21, AS11, AP9, AP10, AP13, AP14, AP15, AM13 and 21 more (5 cards, 28 frames)
- `LeftOutLines` :295 — used by K10, K12, K15, K16, K21, AS11, AP9, AP10, AP13, AP14, AP15, AM13 and 21 more (5 cards, 28 frames)
- `LeftOut` :315 — used by K10, K12, K15, K16, K21, AS11, AP9, AP10, AP13, AP14, AP15, AM13 and 21 more (5 cards, 28 frames)
- `ProviderRow` :343 — K10 — a provider: ⋮ at the left (my-config options for My own servers), the name over the meta line, the provider's best ping, and the chevron 12 in 32 that… — used by K10, K15, K16, K21, K26, AS11, AM13, SS3, SS6, SM3, SM8, NP15 and 24 more (5 cards, 31 frames)
- `ServerRow` :374 — K11 — a server: flag 16, the name over its protocol line, the ping; ⋮ only on my own servers, and no trailing slot on a provider's, where no row has one. — used by K8, K11, K16, K21, SS4, SM4, SM10, SM11, NP21, NP22, NP23, NM31 and 1 more (4 cards, 9 frames)
- `ProviderList` :409 — K10 — choose-provider: search, 12, the Auto row and the providers. — used by K10, K15, K16, K21, AS11, AM13, SS3, SS6, SM3, SM8, NP15, NP16 and 10 more (4 cards, 18 frames)
- `SUMMARY_TEXT` :444 — used by K11, K16, K21, SS4, SM4, SM10, SM11, NP21, NP22, NP23, NM31, NM32
- `SubscriptionSummary` :464 — K11 — the subscription summary at the top of choose-server, gap 8: [insecure warning] · traffic bar and value · status and refill · three F1 ghost icon-btns… — used by K11, K16, K21, SS4, SM4, SM10, SM11, NP21, NP22, NP23, NM31, NM32
- `OwnServersHead` :500 — K11 — My own servers' head, in the summary's place: they have no subscription, so only its last facts stay — the server count in body-s muted-fg at the left… — used by K11, K16, K21, SS4, SM4, SM10, SM11, NP21, NP22, NP23, NM31, NM32
- `ServerList` :512 — K11 — choose-server, sorted by ping: the summary (My own servers have their head in its place; none where a server is picked for something other than Home: `… — used by K11, K16, K21, SS4, SM4, SM10, SM11, NP21, NP22, NP23, NM31, NM32
- `TableLine` :543 — One line of the servers table: padding 0 16 0 8, gap 24, radius 12, no ring at rest. — used by K8, K12, AP9, AP10, AP13, AP14, AP15, SP1, SP2, SP3, SP4, UP1
- `TableRow` :581 — K12 — a server line, 32: flag 16, gap 8, the name in row-title. — used by K8, K12, AP9, AP10, AP13, AP14, AP15, SP1, SP2, SP3, SP4, UP1
- `TableAutoRow` :603 — K12 — the Auto line, 48: «Auto» over «<strategy> across all providers», the ping, the protocol, «-», the empty ⋮ slot. — used by K12, AP9, AP10, AP13, AP14, AP15, SP1, SP2, SP3, SP4, UP1
- `AutoChip` :622 — K12 — the «Automatic» chip: 24, radius 8, padding 0 8, label-s. — used by K12, AP9, AP10, AP13, AP14, AP15, SP1, SP2, SP3, SP4, UP1
- `GroupHeader` :633 — K12 — a group header, 40: the chevron 12 in 32, the name (label, strong-muted) and its count (body-s), a 1px border rule over the rest, pulse (measure the gr… — used by K12, AP9, AP10, AP13, AP14, AP15, SP1, SP2, SP3, SP4, UP1
- `TableGroup` :651 — K12 — a provider group: the header and, expanded, its 32 lines. — used by K12, AP9, AP10, AP13, AP14, AP15, SP1, SP2, SP3, SP4, UP1
- `ServersTableBody` :709 — K12 — the table under ServersTableHead: the Auto line, then the groups, gap 8. — used by K12, AP9, AP10, AP13, AP14, AP15, SP1, SP2, SP3, SP4, UP1
- `row` :734 — used by K8, K10, K11, K12, K13, K14, K15, K16, K17, K19, K20, K21 and 117 more (16 cards, 113 frames)
- `drawerStage` :887 — used by K10
- `sheetStage` :888 — used by K10
- `tableStage` :1074 — used by K8, K12
- `ServerNameRow` :1208 — A server as one F19 value row: its name in body-s fg and its K8 protocol, 8 apart. — used by K8, K29, AS8, AS14, AS17, AP7, AP12, AM10, AM16, AM20, SS5, SP3 and 1 more (2 cards, 11 frames)
- `qrModules` :1226 — A version-2 code's fixed patterns — three finders, their separators, the timing lines, the alignment square — over modules drawn from `seed`: a stand-in for… — used by K29, SS5, SP3, SM5
- `QrCode` :1259 — The link's QR code, 240: the ink on its paper — dark on light in every theme (--qr-ink, --qr-paper) — with a 20 quiet zone, radius 12 and a border ring. — used by K29, SS5, SP3, SM5
- `ShareServer` :1277 — Share — a server of the user's own: its QR code centred, 24 under it one F19 block — the server by name and protocol, and the text it was added from in full… — used by K29, SS5, SP3, SM5

### `design/cross-platform/kit-settings-about.jsx`

- `VersionRow` :26 — One version, a row of the versions' list: an F19 value row (SettingsGroupValueRow) — the name in label-s muted-fg on the label line, with copy at its right e… — used by K20, NS7, NP7, NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28 and 23 more (1 cards, 34 frames)
- `VersionsList` :38 — The versions as one list: one F19 block (surface, no ring, radius 8 on the desktop, 12 on the phone) of the rows, divided by its lines. — used by K20, NS7, NP7, NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28 and 23 more (1 cards, 34 frames)
- `SupportRow` :52 — The entry to the diagnostics for a provider's support (K26–K28): «Support» and the F1 secondary «Collect diagnostics». — used by K20, NS7, NP7, NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28 and 23 more (1 cards, 34 frames)
- `AboutTab` :72 — The desktop About tab: the versions, 24, the support row, in one 400 column centred in the body. — used by K20, NS7, NP7, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3
- `AboutPhone` :82 — The phone's ABOUT section: the versions, then Support, 24 apart, one F19 block each. — used by K20, NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28, NM37, NM38 and 13 more (1 cards, 24 frames)

### `design/cross-platform/kit-settings-connection.jsx`

- `tlsFingerprintsFor` :24 — used by no card or frame
- `fingerprintOptions` :32 — used by K15, NP2, NP19, NP27, NP28, NP29, NP15, NP16, NP17, NM28
- `FingerprintDesktopRow` :39 — used by K15, NP2, NP19, NP27, NP28, NP29, NP15, NP16, NP17
- `FingerprintRow` :52 — The phone: a row of the CONNECTION group, the current value at its right and ›; it opens the F6 sheet of the names, as Language does — the list is too long t… — used by K15, K21, NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28, NM37 and 14 more (2 cards, 24 frames)
- `FingerprintChoices` :56 — used by K15, NM28
- `FingerprintSheet` :64 — used by K15, NM28
- `probeInForce` :95 — The address in force: the stored one, or the default when none is stored (''). — used by K15, K21, NP2, NP19, NP27, NP28, NP29, NP15, NP16, NP17, NM1, NM27 and 22 more (2 cards, 32 frames)
- `ProbeAddressValue` :98 — An address as a row's value: code-s muted-fg, wrapping at its tokens and never cut (F2, «Width and wrap»). — used by K15, K21, NP27, NP28, NP29, NM1, NM27, NM34, NM35, NM2, NM33, NM36 and 17 more (2 cards, 27 frames)
- `ProbeAddressDesktopRow` :102 — The desktop: a described row of the Connection tab, as Download updates — the label, the description, and at the end the address in force and › 12; the whole… — used by K15, NP2, NP19, NP27, NP28, NP29, NP15, NP16, NP17
- `ProbeAddressRow` :108 — The phone: a row of the CONNECTION group, the address in force as its second line and the description under it, › 12; a tap raises the sheet. — used by K15, K21, NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28, NM37 and 14 more (2 cards, 24 frames)
- `ProbeAddressChoices` :115 — The panel's body: Default with the default address as its second line, Custom with the address field under it when chosen. — used by K15, NP27, NP28, NP29, NM37, NM38, NM39
- `ProbeAddressFooter` :134 — used by K15, NP27, NP28, NP29, NM37, NM38, NM39
- `ProbeAddressSheet` :137 — The setting's F6 sheet, without × on the phone. — used by K15, NM37, NM38, NM39
- `ProbeAddressDrawer` :146 — The setting's F12 drawer on the desktop. — used by K15, NP27, NP28, NP29
- `ConnectionRows` :158 — The Connection tab (advanced only): three described rows, each ending in its toggle, the TLS fingerprint (`fingerprint`: its value, the select's state, the e… — used by K15, NP2, NP19, NP27, NP28, NP29, NP15, NP16, NP17
- `ConnectionRow` :173 — The same setting as a row of the phone's CONNECTION group: icon, label and toggle, its one line under the label — the description in muted-fg, or the danger… — used by K15, K21, NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28, NM37 and 14 more (2 cards, 24 frames)
- `UpdatesRouteRow` :198 — The row of the CONNECTION group: the label, the current route at its right and ›; a tap opens the setting's sheet. — used by K15, K21, NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28, NM37 and 14 more (2 cards, 24 frames)
- `UpdatesDesktopRow` :205 — Desktop: a described row of the Connection tab — the label, «Subscriptions and geo files», and at the end the current route in body muted-fg and › 12; the wh… — used by K15, NP2, NP19, NP27, NP28, NP29, NP15, NP16, NP17
- `UpdatesProxyField` :216 — used by K15, NP15, NP16, NP17, NM17, NM18, NM19, NM20
- `UpdatesServerButton` :226 — The desktop's button ends in «Change» (32), the phone's in ›. — used by K15, NP15, NP16, NP17, NM17, NM18, NM19, NM20
- `UpdatesChoices` :232 — The container's body: on the phone the line saying what downloads, then the three routes as K16 choice rows, the chosen one carrying its proxy or its server. — used by K15, NP15, NP16, NP17, NM17, NM18, NM19, NM20
- `UpdatesSheet` :251 — The setting's F6 sheet, without × on the phone. — used by K15, NM17, NM18, NM19, NM20
- `UpdatesDrawer` :267 — The setting's F12 drawer on the desktop; `picker` as the sheet's. — used by NP15, NP16, NP17
- `KillSwitchRow` :291 — used by K15, K21, NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28, NM37 and 14 more (2 cards, 24 frames)
- `WifiOnlyRow` :296 — The background-download switch as a row of the phone's CONNECTION group: icon, label, toggle, 48. — used by K15, K21, NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28, NM37 and 14 more (2 cards, 24 frames)
- `ConnectionGroup` :307 — The phone's CONNECTION section: one F19 group, its rows depending on the mode. — used by K15, K21, NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28, NM37 and 14 more (2 cards, 24 frames)

### `design/cross-platform/kit-settings-dns.jsx`

- `DomainStrategyRow` :20 — dns-domain-strategy-setting on the desktop: a field row — the label in the 240 column, the strategies as the K14 segmented row at 32, 4 under it the engine n… — used by K16, K19, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 7 more (2 cards, 17 frames)
- `EngineTags` :36 — The engines' limits on a server field, as tags: 24, padding 0 8, radius 8, surface3, body-s strong-muted. — used by K16, K19, K21, NS2, NS3, NS4, NS5, NS6, NP3, NP6, NP8, NP4 and 35 more (3 cards, 44 frames)
- `DnsServerFields` :51 — dns-server's body: an F2 field in code holding the servers, one per line, each wrapping at its tokens' edges and never cut; 4 under it the formats in body-s… — used by K16, K19, K21, NS2, NS3, NS4, NS5, NS6, NP3, NP6, NP8, NP4 and 35 more (3 cards, 44 frames)
- `DnsServerRow` :65 — dns-server on the desktop: a field row — the label in the 240 column, its fields across the rest. — used by K16, K19, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 7 more (2 cards, 17 frames)
- `DnsRecordRow` :94 — One record: the domain in an F2 field in code, the icon-btn that removes the record on its first line (RemovableField); 4 under it the addresses in a second… — used by K16, K19, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10 and 26 more (3 cards, 35 frames)
- `DnsRecords` :108 — The records 8 apart, a 1 px border line between two, and the F1 link «Add record» with its icon. — used by K16, K19, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10 and 26 more (3 cards, 35 frames)
- `DnsHostsRow` :123 — dns-hosts on the desktop: a field row — the label in the 240 column, the records across the rest. — used by K16, K19, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 7 more (2 cards, 17 frames)
- `PhoneDnsHostsRow` :132 — The phone's records: a tall F19 row, its label line carrying the list's Edit (ListEditButton). — used by K19, K21, NM7, NM23, NM8, NM24, NM25, NM26, NM29, NM30, NM31, NM32 and 8 more (2 cards, 18 frames)
- `dnsOf` :147 — What a group's DNS section holds: every group's DNS is edited — a provider's, like its rules, until the subscription next updates (K16, the line under the gr… — used by K16, K19, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10 and 26 more (3 cards, 35 frames)
- `DnsSectionRow` :154 — The group's DNS on the desktop: a row of the group's list beside Split tunneling and Geo files, which expands in place like Geo files (K17) — opened, its con… — used by K16, K19, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 7 more (2 cards, 17 frames)
- `PhoneDnsRows` :177 — The group's DNS on the phone: rows of the block that holds Split tunneling and Geo files. — used by K19, K21, NM7, NM23, NM8, NM24, NM25, NM26, NM29, NM30, NM31, NM32 and 8 more (2 cards, 18 frames)
- `DnsStandard` :224 — Standard's DNS: the last section of Standard's Routing, desktop tab and phone screen alike — «DNS server», one list of choice rows: Automatic, Provider, the… — used by K16, K19, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6

### `design/cross-platform/kit-settings-geo.jsx`

- `GeodatStatus` :16 — The line under the URL: what the file is doing on the left in body-s, its size on the right in code-s. — used by K16, K17, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10 and 26 more (3 cards, 35 frames)
- `Geodat` :48 — geodat-settings, with no card of its own: a header line — the file's name in row-title and the refresh, an F1 ghost icon-btn (reset; 28 on the desktop, 32 on… — used by K16, K17, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10 and 26 more (3 cards, 35 frames)
- `GeoFilesRow` :74 — Geo files (advanced and the phone): a row of the selected group's section that expands in place (⌄, ⌃ opened). — used by K16, K17, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10 and 26 more (3 cards, 35 frames)

### `design/cross-platform/kit-settings-interface.jsx`

- `Segmented` :17 — The segmented control: one row of segments in a 1 px surface3 ring, radius 8, 32 tall on the phone and 28 on the desktop (--segment) — or, on a filled contai… — used by K14, K16, K18, K19, K21, K23, K24, AS10, AS12, AP10, AM12, AM14 and 64 more (7 cards, 69 frames)
- `modeLabel` :76 — used by K14, NS1, NS8, NS9, NP1, NP18, NP24, NP30, NM1, NM27, NM34, NM35 and 20 more (1 cards, 31 frames)
- `engineName` :86 — used by K14, K15, K21, NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28 and 15 more (3 cards, 24 frames)
- `EngineSegmented` :89 — `unavailable`: engine ids the loaded binary does not link (settings.engine.unavailable on hover). — used by K14, NS1, NS8, NS9, NP1, NP18, NP24, NP30
- `EngineRow` :97 — The phone's Engine, as Mode: a row of the CONNECTION group in Advanced, the engine as its second line and ›; a tap opens the F6 sheet without × of the three… — used by K14, K15, K21, NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28 and 15 more (3 cards, 24 frames)
- `EngineChoices` :101 — used by K14, NM36
- `EngineSheet` :113 — used by K14, NM36
- `SettingsSelect` :125 — The dropdown, which the UI-kit lacks: the F2 field's box (bg, 1 px strong-muted ring, fg on hover and while open; radius 8, padding 0 12) with the value in b… — used by K15, K16, K19, K21, AS8, AS14, AS17, AS10, AS12, AP7, AP12, AP10 and 32 more (4 cards, 40 frames)
- `OpensValue` :184 — The end of a desktop row that opens a container: the current value in body muted-fg and › 12. — used by K13, K14, K15, NS1, NS8, NS9, NP1, NP18, NP24, NP30, NP2, NP19 and 6 more (3 cards, 15 frames)
- `LanguageDesktopRow` :195 — used by K13, K14, NS1, NS8, NS9, NP1, NP18, NP24, NP30
- `LanguageRow` :199 — used by K14, NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28, NM37, NM38 and 13 more (1 cards, 24 frames)
- `LanguageChoices` :203 — used by K14, NS8, NP18, NM27
- `LanguageSheet` :211 — used by NM27
- `LanguageDrawer` :215 — used by NS8, NP18
- `ModeDesktopRow` :222 — Mode, as Language: a row with the active mode and ›, opening the F6 sheet without × on the phone and the F12 drawer on the desktop. — used by K14, NS1, NS8, NS9, NP1, NP18, NP24, NP30
- `ModeRow` :226 — used by K14, NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28, NM37, NM38 and 13 more (1 cards, 24 frames)
- `ModeChoices` :230 — used by K14, NS9, NP24, NM34
- `ModeSheet` :234 — used by NM34
- `ModeDrawer` :238 — used by NS9, NP24
- `ThemePicker` :255 — theme-setting: four swatches at the control height — 40 on the phone, 32 on the desktop (--control) — radius 8, the glyph 16. — used by K13, K14, NS1, NS8, NS9, NP1, NP18, NP24, NP30, NM1, NM27, NM34 and 21 more (2 cards, 31 frames)
- `ScaleSlider` :299 — used by K14, NS1, NS8, NS9, NP1, NP18, NP24, NP30, NM1, NM27, NM34, NM35 and 20 more (1 cards, 31 frames)
- `MimicRow` :353 — used by K14, NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28, NM37, NM38 and 13 more (1 cards, 24 frames)
- `ThemeRow` :389 — used by K14, NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28, NM37, NM38 and 13 more (1 cards, 24 frames)
- `MimicDialog` :399 — A tap on a tile other than the active one asks first, since Android closes the app's window when the launcher identity changes; the tunnel's service lives on… — used by K14, NM35
- `ScaleRow` :407 — used by K14, NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28, NM37, NM38 and 13 more (1 cards, 24 frames)
- `InterfaceGroup` :415 — used by K14, NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28, NM37, NM38 and 13 more (1 cards, 24 frames)
- `balancerEngine` :433 — used by K14, K15, K21, NS1, NS8, NS9, NP1, NP18, NP24, NP30, NM1, NM27 and 22 more (3 cards, 31 frames)
- `strategiesFor` :434 — used by K14, NP30, NM40
- `balancerEngines` :438 — The strategy rows the engine setting shows: both under Auto, the pinned engine's alone otherwise. — used by K14, K15, K21, NS1, NS8, NS9, NP1, NP18, NP24, NP30, NM1, NM27 and 22 more (3 cards, 31 frames)
- `BalancerStrategyDesktopRow` :445 — A balancer's strategy, as Mode and Engine: a row with the strategy in force and ›, titled with the engine's balancer, opening the F6 sheet without × on the p… — used by K14, NS1, NS8, NS9, NP1, NP18, NP24, NP30
- `BalancerStrategyRow` :449 — used by K14, K15, K21, NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28 and 15 more (3 cards, 24 frames)
- `BalancerStrategyChoices` :453 — used by K14, NP30, NM40
- `BalancerStrategySheet` :457 — used by K14, NM40
- `BalancerStrategyDrawer` :465 — used by NP30
- `GeneralRows` :475 — The General tab's rows, desktop: Mode first in both modes; on advanced Engine, and under it the balancer strategy rows: Xray's and Mihomo's under Auto, the p… — used by K14, NS1, NS8, NS9, NP1, NP18, NP24, NP30

### `design/cross-platform/kit-settings-page.jsx`

- `SettingsTab` :28 — settings-desktop-menu-item: 32 tall (--tab), padding 0 12, radius 8, gap 8; icon 16 and the label (Tektur 500 14/20). — used by K13, NS1, NS8, NS9, NS2, NS3, NS4, NS5, NS6, NS7, NP1, NP18 and 42 more (1 cards, 53 frames)
- `SettingsTabStrip` :57 — The strip at the top of the body, 40 (--tab-strip): padding 4 24 (the page's side padding) round the 32 tabs, which hug their labels at the left, 4 apart, an… — used by K13, NS1, NS8, NS9, NS2, NS3, NS4, NS5, NS6, NS7, NP1, NP18 and 42 more (1 cards, 53 frames)
- `SettingRow` :72 — The desktop setting row of General: the lead icon and the label take what is left, the control sits in a 360 column (a dropdown fills it, a segmented row or… — used by K13, K14, K30, NS1, NS8, NS9, NP1, NP18, NP24, NP30
- `DescribedRow` :91 — The desktop row with an explanation (Connection, FakeIp, Domain Strategy): the label in a 240 column (`labelWidth` widens it for a longer label), the descrip… — used by K13, K15, NP2, NP19, NP27, NP28, NP29, NP15, NP16, NP17
- `FieldRow` :106 — The desktop row whose control is a field or a list of them (the DNS servers, the records): the label in the 240 column, centred on the field's first 32 line,… — used by K16, K19, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 7 more (2 cards, 17 frames)
- `SettingCard` :119 — A stand-alone card: CARD's fill, padding 12, gap 8. — used by K22, IM1
- `SectionOverline` :137 — A section head of the phone page and of the groups list: overline in muted-fg. — used by K13, K14, K15, K16, K19, K21, K26, K30, AS8, AS14, AS17, AS10 and 101 more (8 cards, 105 frames)

### `design/cross-platform/kit-settings-phone.jsx`

- `NavRow` :14 — used by K21, NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28, NM37, NM38 and 14 more (1 cards, 25 frames)
- `NavGroup` :20 — ids: the rows of one block — routing under CONNECTION, logs and inspector on the Info screen. — used by K21, NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28, NM37, NM38 and 14 more (1 cards, 25 frames)
- `PhoneConnection` :32 — The phone's CONNECTION: its settings' group, then 24 under it the block of Routing — the section's link, which opens a screen of its own; a group's DNS is pa… — used by NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28, NM37, NM38, NM39 and 12 more (0 cards, 24 frames)
- `PhoneRuleRow` :57 — used by K21, NM7, NM23, NM8, NM24, NM25, NM26, NM29, NM30, NM31, NM32, NM9 and 7 more (1 cards, 18 frames)
- `PhoneRulesBar` :103 — Above the phone's rows: at rest the F1 secondary «Add rule» across the column and under it the filter chips; with a selection, the count and «Cancel» (F1 sec… — used by K21, NM7, NM23, NM8, NM24, NM25, NM26, NM29, NM30, NM31, NM32, NM9 and 7 more (1 cards, 18 frames)
- `RuleFormField` :135 — One labelled field of the rule's form: the label in row-title, 8 under it the control. — used by K21, NM24, NM25, NM26, NM30
- `RuleForm` :148 — The rule's form, the F6 sheet's body: Type (RuleTypeChoices: wrapping F1 secondaries 40, the chosen one green), Value (the F2 field in code with its message… — used by K21, NM24, NM25, NM26, NM30
- `RuleSheet` :170 — «Add rule» and a tap on a rule open this F6 sheet, without ×. — used by K21, NM24, NM25, NM26, NM30
- `PhoneGroupSection` :203 — The selected group's section on the phone: its header with ⋮ (`menu` opens it) — for a provider's group the reset line and its profile's state (`profile`), f… — used by K21, NM7, NM23, NM8, NM24, NM25, NM26, NM29, NM30, NM31, NM32, NM9 and 7 more (1 cards, 18 frames)
- `PhoneRoutingAdvanced` :223 — Advanced Routing on the phone's Routing screen, the desktop's columns stacked: the settings that belong to no group (Catch All, FakeIp) as one F19 block; the… — used by K21, NM7, NM23, NM8, NM24, NM25, NM26, NM29, NM30, NM31, NM32, NM9 and 7 more (1 cards, 18 frames)
- `phoneStage` :246 — used by K21

### `design/cross-platform/kit-settings-routing.jsx`

- `outcomesFor` :24 — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 11 more (2 cards, 21 frames)
- `OutboundSegment` :29 — `focus`: the keyboard is on this segment — the F1 ring outside it, 2px accent-blue at offset 2, drawn over its neighbours with its 2px gap painted bg, so the… — used by K16, K18, K21, NS3, NS4, NS5, NP3, NP6, NP8, NP4, NP5, NP25 and 31 more (3 cards, 40 frames)
- `OutboundSelector` :61 — rule-out-selector: the outbounds side by side, 24 tall, padding 0 8, label 14/20, the row rounded 8. — used by K16, K18, K21, NS3, NS4, NS5, NP3, NP6, NP8, NP4, NP5, NP25 and 31 more (3 cards, 40 frames)
- `OutboundChip` :72 — A rule's outbound on its own: one unselected segment, rounded 8 (the phone's rule card). — used by K16
- `groupLabel` :93 — used by K16, K21, K24, K25, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9 and 33 more (4 cards, 41 frames)
- `TargetName` :97 — One hop or server as a rule writes it: the flag 16 × 12 and the name in code-s fg, one line with an ellipsis (F7); a server that is gone takes warning 12 in… — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 25 more (2 cards, 35 frames)
- `RuleOutcome` :116 — A rule's outcome, as the table and the phone's row write it: an outbound's word in its accent; a named outcome in fg with its glyph, as everywhere a target i… — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 25 more (2 cards, 35 frames)
- `TargetLine` :152 — The named outcome inside a control, on one line: a server by its flag and name, a group as its provider's Auto, a chain's hops with arrow_forward 12 muted be… — used by K16, K21, K24, K25, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9 and 19 more (4 cards, 27 frames)
- `RouteTarget` :193 — The rule's target, once its outcome is «server»: the K14 select's box (bg, the strong-muted ring, fg under the pointer), the control's height — 32 on the des… — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 11 more (2 cards, 21 frames)
- `ChainHop` :224 — One hop of a chain: its number in code-s muted in a 12 column, the server as the home's select-server-btn on a surface2 plate (Change on the desktop, › on th… — used by K16, K21, NP21, NP22, NP23, NM31, NM32
- `ChainEditor` :251 — The chain: its hops 8 apart, in the order traffic takes them; under them, while it holds fewer than three, the F1 link «Add server»; then one body-s muted li… — used by K16, K21, NP21, NP22, NP23, NM31, NM32
- `RouteTargetBody` :275 — The picker's body. — used by K16, K21, NP21, NP22, NP23, NM31, NM32
- `chainFooter` :289 — A chain is confirmed by Done (F1 secondary across the footer, disabled until two hops are set); a server or a group is taken on the tap that picks it, and th… — used by K21, NP21, NP22, NP23, NM31, NM32
- `RouteTargetDrawer` :293 — The F12 drawer on the desktop, opened from the rule's target (the input row, or a rule in its edit); a provider's servers replace the providers under ← and t… — used by NP21, NP22, NP23
- `RouteTargetSheet` :303 — The phone: the picker replaces the rule's sheet content under ←, which goes back to the rule (F6, a step deeper); a provider's servers replace the providers… — used by K21, NM31, NM32
- `CatchAllRow` :315 — Catch All over Advanced Routing's columns: 40, the label, the selector at the column's edge. — used by no card or frame
- `DisclosureRow` :333 — A desktop row that opens elsewhere or expands in place (Split tunneling, Geo files): 40 (LIST_ROW), padding 0 12, radius 8, no fill or ring at rest — hover s… — used by K16, K17, K19, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9 and 27 more (4 cards, 35 frames)
- `SplitTunnelingLink` :351 — Split tunneling opens its drawer (desktop) or sheet (phone): a row of the group's section. — used by K16, K17, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10 and 26 more (3 cards, 35 frames)
- `Section` :361 — A section of a settings page: the overline title (and an optional control on its line), 12, then the rows `gap` apart (8; a desktop list passes LIST_GAP, 0). — used by K13, K14, K15, K16, K19, K21, K30, AS8, AS14, AS17, AS10, AS12 and 77 more (7 cards, 82 frames)
- `Sections` :374 — A page of sections, 24 apart. — used by K16, K21, AS8, AS14, AS17, AS10, AS12, AS18, AS19, AS20, AP7, AP12 and 71 more (2 cards, 81 frames)
- `Chip` :382 — A chip: the compact control's height — 32 on the phone, 24 on the desktop (--control-compact) — padding 0 12 (desktop 0 8), radius 8, the border ring, the la… — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 25 more (2 cards, 35 frames)
- `ChoiceRow` :418 — One choice of a set, as a row: 48 on the phone and 40 on the desktop (LIST_ROW), padding 0 12, radius 12, no ring — a list row has a hover fill only; the F3… — used by K14, K15, K16, K19, K21, NS9, NS2, NS3, NS4, NS5, NS6, NP24 and 56 more (5 cards, 63 frames)
- `ChoiceList` :453 — options: [{ id, label, description, lead, disabled, hint }]. — used by K14, K16, K19, NS9, NS2, NS3, NS4, NS5, NS6, NP24, NP30, NM34 and 6 more (3 cards, 15 frames)
- `CountryMark` :465 — A country's mark, 24 × 16: its flag, or with no flag in assets/images/flags its ISO code in micro on a surface3 plate of the same size. — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6
- `EntryMark` :492 — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6
- `EntryStatus` :501 — An entry's status line. — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6
- `ListRow` :530 — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6
- `ValueLine` :542 — The value and its tag on one line: the value in code-s (or the label role for a name), the tag in body-s muted after it. — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6
- `RemoveSlot` :553 — × 12 in the 32 trailing slot: removes, with an undo toast and no dialog. — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6
- `EntryRow` :561 — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6
- `DesktopRows` :574 — The desktop's entries are list rows with no gap between them; the phone's (`grouped`) one F19 block. — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6
- `EntryRows` :578 — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6
- `MoreRulesLine` :585 — The rules a mode cannot show stay untouched; one F1 link to the Mode setting counts them. — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6
- `PresetRow` :591 — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6
- `ProviderRuleLine` :601 — A provider's rule, read-only: 32 tall on the provider row's columns — the mark, the value and its tag, the outcome in its outbound's accent at the end. — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6
- `ProviderRuleGroup` :622 — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6
- `PriorityRow` :646 — «Priority»: the position of My rules in the group order, first or last. — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6
- `RoutingToolbar` :682 — The toolbar over Standard's lists. — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6
- `BlockRows` :701 — Block's rows: the preset first, then the entries. — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6
- `StandardRouting` :713 — Routing in Standard, desktop tab and phone screen alike: the toolbar, the mode's list, Block (the preset first), Provider rules (a row per provider, then Pri… — used by K16, NS2, NS3, NS4, NS5, NS6, NM3, NM4, NM5, NM6
- `StepSegments` :753 — The step indicator: one 4 segment per step, gap 8, sharing the width; the steps reached in accent-green, the rest surface3. — used by K16, K26, NS3, NS4, NS5, NM4, NM5, DS1, DS2, DS3, DS4, DS5 and 8 more (2 cards, 18 frames)
- `WizardTypeStep` :764 — Step 1: the four kinds as choice rows with their marks; a tap goes to step 2. — used by K16, NS3, NS4, NS5, NM4, NM5
- `WizardTextStep` :774 — used by K16, NS3, NS4, NS5, NM4, NM5
- `WizardCountryStep` :804 — Country: the F2 search over the countries as choice rows, each with its mark; one is picked. — used by K16, NS3, NS4, NS5, NM4, NM5
- `WizardFooter` :818 — The action and the button, pinned under step 2. — used by K16, NS3, NS4, NS5, NM4, NM5
- `AddRuleWizard` :839 — The wizard in its container. — used by NS3, NS4, NS5, NM4, NM5
- `ReconnectToast` :870 — While connected, every change raises the warning; disconnected, nothing is shown. — used by K16
- `UndoToast` :871 — used by K16, K19, K26, DM5
- `groupById` :896 — used by K16, K19, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10 and 26 more (3 cards, 35 frames)
- `groupName` :897 — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 25 more (2 cards, 35 frames)
- `appliesEverywhere` :898 — used by K16, NP12, NM14
- `groupApplies` :899 — used by K16, NP12, NM14
- `providerServers` :910 — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 25 more (2 cards, 35 frames)
- `serverGroupLabel` :911 — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 25 more (2 cards, 35 frames)
- `groupScope` :914 — A group's second line: where it applies. — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 25 more (2 cards, 35 frames)
- `UngroupedSettings` :931 — The settings that belong to no group, at the top of the groups column over a divider. — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 25 more (2 cards, 35 frames)
- `OrderedGroupRow` :960 — A group row: 48 (a list row with its second line), padding 0 12 0 4, radius 12 — the drag handle (drag_indicator 16 muted in 24), the order number in code-s… — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 25 more (2 cards, 35 frames)
- `PreviewAction` :985 — The way into the preview of one server's routing: not a setting, so it does not look like a row or a button of the list — the whole column's width, the contr… — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 25 more (2 cards, 35 frames)
- `OrderedGroupsList` :999 — The groups column: the settings that belong to no group, a 1 px border divider 12 above and under it, then every group in one ordered list — the user's and t… — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 25 more (2 cards, 35 frames)
- `groupMenu` :1033 — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 25 more (2 cards, 35 frames)
- `leftOut` :1045 — used by K10, K12, K15, K16, K21, AS11, AP9, AP10, AP13, AP14, AP15, AM13 and 51 more (5 cards, 58 frames)
- `ProviderProfileState` :1047 — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 25 more (2 cards, 35 frames)
- `RoutingGroupHeader` :1066 — The selected group's header: its name in the title role and its ⋮ (F18) at the column's edge, the menu right-aligned under it; a provider's group carries the… — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 25 more (2 cards, 35 frames)
- `LockedField` :1091 — A value the group cannot change, drawn as a locked field: the F2 field's box (bg, radius 8, 32 on both platforms, padding 0 12), its ring a step quieter than… — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 25 more (2 cards, 35 frames)
- `AppliesToChoice` :1108 — Where a group of the user's own applies, open under its row: «All servers» (the default), or «Selected servers» and, under its label, the server groups as ch… — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 25 more (2 cards, 35 frames)
- `AppliesToRow` :1131 — Every group says where it applies, as the first row of its head. — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 25 more (2 cards, 35 frames)
- `DeleteGroupDialog` :1164 — The confirmation Delete opens (F13): the title names the group, the body says its rules go with it (draft strings). — used by K16, NP10, NM12
- `NewGroupForm` :1184 — The New group form, the F12 drawer's body on the desktop and the F6 sheet's on the phone: «Name» over the F2 app-input, then the source as choice rows. — used by K16, NP11, NM13
- `NewGroupFooter` :1209 — used by K16, NP11, NM13
- `NewGroup` :1213 — used by NP11, NM13
- `dnsSource` :1242 — The group whose DNS a connection to `server` uses: the first in order that is on, applies to it and sets DNS. — used by K16, NP12, NM14
- `OutcomeWord` :1273 — An outcome's word in its outbound's accent, as a rule's outcome is written. — used by K16, NP12, NM14
- `AppliedRuleRow` :1281 — One applied rule, read-only: the parsed type as the input row's chip in a 96 column, the value in code-s (wrapping at its tokens, never cut), and at the end… — used by K16, NP12, NM14
- `SectionCount` :1300 — A section's count after its overline, in code-s muted. — used by K16, NP12, NM14
- `ServerPreview` :1309 — The preview's body, the F12 drawer's on the desktop and the F6 sheet's on the phone. — used by K16, NP12, NM14
- `ServerPreviewContainer` :1358 — used by NP12, NM14
- `RulesTableHead` :1379 — used by K16, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11, NP12 and 6 more (1 cards, 17 frames)
- `RuleActions` :1389 — used by K16, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11, NP12 and 6 more (1 cards, 17 frames)
- `RuleRow` :1416 — A rule: 32 tall, padding 8, radius 8, a list row of the Rules section — no fill or ring at rest, surface2 under the pointer; rows 4 apart, so two checked row… — used by K16, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11, NP12 and 6 more (1 cards, 17 frames)
- `RulesTable` :1474 — used by K16, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11, NP12 and 6 more (1 cards, 17 frames)
- `KindChip` :1487 — The parsed type as the field reads it: 24, padding 0 8, radius 8, code-s; one cue, the surface3 fill, no ring. — used by K16, K21, AS9, AP8, AM11, NP12, NM7, NM23, NM8, NM24, NM25, NM26 and 12 more (2 cards, 22 frames)
- `KeyHint` :1492 — A keycap: 20, padding 0 6, radius 4, the border ring, code-s; its word follows in body-s muted. — used by K16, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11, NP12 and 6 more (1 cards, 17 frames)
- `RuleTypeChoices` :1515 — K16 and K21: single-select wrapping F1 secondaries, 8 apart; the chosen one in the picked green (PICKED_TYPE). — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 11 more (2 cards, 21 frames)
- `RuleInputRow` :1527 — The always-open desktop input: Type choices, the F2 code field and its message, then Action. — used by K16, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11, NP12 and 6 more (1 cards, 17 frames)
- `ViewToggle` :1558 — `height`: var(--control) on the desktop's Rules toolbar, where every control is 32. — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 25 more (2 cards, 35 frames)
- `ToolbarSearch` :1566 — The search of the rules toolbar: the F2 search, compact, so every control on the line shares one height; a fixed 240 that never gives way. — used by K16, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11, NP12 and 6 more (1 cards, 17 frames)
- `RulesToolbar` :1574 — The Rules section's head: one 32 line — the overline «Rules», the search, «Table | Text», every control 32 (--control) on the line's centre; a primary sectio… — used by K16, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11, NP12 and 6 more (1 cards, 17 frames)
- `namedInTable` :1610 — The text view: an F2-boxed editor in code 14/20 with a 32 gutter of line numbers in muted-fg; a line wraps at its tokens' edges. — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 25 more (2 cards, 35 frames)
- `RulesTextEditor` :1612 — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 25 more (2 cards, 35 frames)
- `RulesCard` :1650 — The «Rules» section of Advanced, not a card: the rows lie on the page, as every list of the tab does. — used by K16, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11, NP12 and 6 more (1 cards, 17 frames)
- `AdvancedGroupHead` :1670 — The selected group's head over its rules: its header with ⋮, then Applies to, Split tunneling, Geo files and DNS as rows of one list with no gap between them. — used by K16, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11, NP12 and 6 more (1 cards, 17 frames)

### `design/cross-platform/kit-settings-shared.jsx`

- `SettingNotes` :19 — A setting's explanatory lines: the description in muted-fg, then a warning in warning-fg or a danger note in danger, each its own line. — used by K13, K15, K22, NP2, NP19, NP27, NP28, NP29, NP15, NP16, NP17, IM1
- `SettingsLeadIcon` :31 — An icon 16 centred in a 32 box: the lead of a setting row, a card header and a section card. — used by K13, K14, K22, K30, NS1, NS8, NS9, NP1, NP18, NP24, NP30, IM1
- `SettingsChevron` :43 — used by K26, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5 and 2 more (1 cards, 13 frames)
- `RemovableField` :62 — A row whose value is a field (a check address, a DNS record): the field, and on its first line the F1 ghost icon-btn that removes the row, 8 from it, centred… — used by K16, K19, K21, K26, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9 and 40 more (4 cards, 48 frames)
- `ListEditButton` :79 — The phone list's Edit mode, opened from its group's header: «Edit», and «Done» while the mode lasts — it switches a mode and goes nowhere, so it is the F1 se… — used by K19, K21, K26, NM7, NM23, NM8, NM24, NM25, NM26, NM29, NM30, NM31 and 22 more (3 cards, 31 frames)
- `stageFor` :105 — used by K14, K16, K17, K18, K19, K20, K30
- `desktopStageFor` :112 — The same stage in the desktop scope of the tokens, for a specimen of a desktop tab. — used by K14, K16, K17, K19, K20, K30
- `movesHere` :124 — A site or an app lives in one routing list at a time: adding one the opposite list holds moves it, and the picker and the field say so as a warning. — used by K16, K18, NS3, NS4, NS5, NP5, NP25, NP26, NM4, NM5
- `parsedKind` :129 — used by K16, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11, NP12 and 6 more (1 cards, 17 frames)
- `AppIcon` :156 — used by K16, K18, K21, NS2, NS3, NS4, NS5, NS6, NP3, NP6, NP8, NP4 and 35 more (3 cards, 44 frames)
- `RuleValue` :180 — An app rule's value in Advanced: the 16 icon on the value's first line, 8 before it. — used by K16, K21, NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11 and 25 more (2 cards, 35 frames)

### `design/cross-platform/kit-settings-split-tunneling.jsx`

- `RuleTypeRow` :7 — «Rule type»: which list the picked apps join, direct or proxy (never reject — VpnService cannot). — used by K18, NS3, NS4, NS5, NP5, NP25, NP26, NM4, NM5
- `AppRow` :24 — routing-select-app's row, a list row: 56 on the phone and 48 on the desktop (LIST_ROW_TALL), padding 0 12, radius 8, no fill or ring at rest — hover surface2… — used by K18, NS3, NS4, NS5, NP5, NP25, NP26, NM4, NM5
- `TypedProcessRow` :69 — The search's offer of what was typed as a process (Windows), the last row of the list: a list row of one line (LIST_ROW), padding 0 12, radius 8, no fill at… — used by K18, NS3, NS4, NS5, NP5, NP25, NP26, NM4, NM5
- `ProcessSearchLine` :101 — The search's line on Windows: the F2 search across the rest, at least 200, and the K14 segmented «Installed | Running» raised to the line's 32, as the rules… — used by K18, NS3, NS4, NS5, NP5, NP25, NP26, NM4, NM5
- `SplitTunnelingBody` :143 — The picker's body, shared by the F12 drawer (Windows: «Choose processes») and the F6 sheet (Android: «Choose apps»): the rule type, the list's label, the sea… — used by K18, NS3, NS4, NS5, NP5, NP25, NP26, NM4, NM5
- `SplitTunnelingFooter` :167 — The drawer's footer on Windows: «Browse…» opens the system's open-file dialog for programs (.exe), and the file's exe name joins the list as a typed one does. — used by K18, NP5, NP25, NP26

### `design/cross-platform/kit-shell.jsx`

- `ArtLayer` :5 — Single-colour art drawn as a mask, so the colour is a token and follows the theme. — used by K1, K21, K23, K24, AM0, AM1, AM2, AM3, AM4, AM5, AM15, AM18 and 84 more (4 cards, 92 frames)
- `ArtGlyph` :26 — used by K1, K21, K23, K24, AM0, AM1, AM2, AM3, AM4, AM5, AM15, AM18 and 84 more (4 cards, 92 frames)
- `LogoText` :37 — used by K1, AS0, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP0 and 154 more (1 cards, 165 frames)
- `WindowControl` :48 — ── Desktop win-header: top-bar + window controls ── — used by K1, AS0, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP0 and 91 more (1 cards, 102 frames)
- `HeaderBell` :62 — used by K1, AS0, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP0 and 154 more (1 cards, 165 frames)
- `WinHeader` :92 — The bar is 40 (--win-header), on the desktop's 32 grid: the app's add and notifications are ghost icon-btns 28, 8 apart; the window controls are 48 × 40 cells. — used by K1, AS0, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP0 and 91 more (1 cards, 102 frames)
- `IosStatusBar` :125 — ── Mobile header: iOS status bar 44 + top-bar 56 ── The iOS status bar is the device's own chrome, drawn at Apple's geometry, not the app's scale. — used by K1, K21, K23, K24, AM0, AM1, AM2, AM3, AM4, AM5, AM15, AM18 and 84 more (4 cards, 92 frames)
- `MobileHeader` :160 — used by K1, AM0, AM1, AM2, AM3, AM4, AM5, AM15, AM18, AM6, AM7, AM8 and 52 more (1 cards, 63 frames)
- `ScreenHeader` :190 — A pushed screen's header (Routing, DNS): the iOS status bar over the 56 top-bar, where the F1 ghost icon-btn arrow_back_ios returns to the screen under it an… — used by K21, K23, K24, NM3, NM4, NM5, NM6, NM7, NM23, NM8, NM24, NM25 and 20 more (3 cards, 29 frames)
- `QuickThemeToggler` :204 — ── quick-theme-toggler (161:8732): previews the theme it switches to, so its swatch never follows the active theme ── — used by K2, AS0, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP0 and 91 more (1 cards, 102 frames)
- `Rail` :240 — ── Rail: app-bar sidebar, 56 (--rail) ── Items are 40 squares (--rail-item), radius 8, 8 apart and 8 from the rail's edges; the active one is a surface2 fill… — used by K2, AS0, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP0 and 91 more (1 cards, 102 frames)
- `MobileNav` :294 — `floating` lays the bar over the bottom of a scrolling page, which then ends in MOBILE_NAV_AREA of padding so its last row can clear the pill. — used by AM0, AM1, AM2, AM3, AM4, AM5, AM15, AM18, AM6, AM7, AM8, AM9 and 80 more (0 cards, 92 frames)
- `EmptyState` :317 — ── Empty state "No servers" ── layout: desktop (simple body) · advanced (servers-table, text-to-button gap 16) · mobile (full-width button). — used by K3, AS0, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP0 and 34 more (1 cards, 45 frames)
- `TrafficBar` :333 — ── bottom-status-bar (11:6747) ── — used by K4, K11, K16, K21, AS11, AS12, AS18, AS19, AS20, AP9, AP10, AP13 and 83 more (4 cards, 91 frames)
- `DesktopStatusRow` :352 — used by K4, AS11, AS12, AS18, AS19, AS20, AP9, AP10, AP13, AP14, AP15, AM13 and 78 more (1 cards, 89 frames)
- `DetailCell` :372 — used by K4, AS11, AS12, AS18, AS19, AS20, AP9, AP10, AP13, AP14, AP15, AM13 and 78 more (1 cards, 89 frames)
- `StatusDetails` :385 — status-details/desktop (18:8266): floats above the bar when Details is open. — used by K4, AS11, AS12, AS18, AS19, AS20, AP9, AP10, AP13, AP14, AP15, AM13 and 78 more (1 cards, 89 frames)
- `SubscriptionsHeader` :420 — used by K4, AP0, AP1, AP2, AP3, AP5, AP11, AP6, AS11, AS12, AS18, AS19 and 88 more (1 cards, 99 frames)
- `StatusBar` :431 — variant: desktop-collapsed · desktop-opened · mobile-refill · type4 · advanced-mode connected: the desktop bar leads with the session's duration only while a… — used by K4, AS11, AS12, AS18, AS19, AS20, AP9, AP10, AP13, AP14, AP15, AM13 and 78 more (1 cards, 89 frames)
- `SubscriptionsFooter` :489 — The advanced footer under the details column, as drawn with no subscriptions (73:16021). — used by K4, AP0, AP1, AP2, AP3, AP5, AP11, AP6, AP7, AP12, AP8
- `ServersTableHead` :514 — used by K5, K12, AP0, AP1, AP2, AP3, AP5, AP11, AP6, AP7, AP12, AP8 and 10 more (2 cards, 20 frames)
- `AdvancedDetails` :558 — connected (29:10305): a green dot and the server's place, values in fg and the protocol in its K8 colour. — used by K5, AP0, AP1, AP2, AP3, AP5, AP11, AP6, AP7, AP12, AP8, AP9 and 9 more (1 cards, 20 frames)
- `ScrolledToEnd` :612 — A frame of a scrolled state: the nearest scrolling box around it shows its end, or `short` px before it so the top cut falls between rows; again once the fon… — used by AM14, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5 and 2 more (0 cards, 14 frames)
- `SimpleHome` :633 — No subscription yet, so no bottom-status-bar: the body takes the window under the top bar and centres the mascot and the empty state in it. — used by AS0, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AS8, AS14 and 4 more (0 cards, 16 frames)
- `AdvancedHome` :665 — drawer: the same F12 drawer as simple, at DRAWER_BOX; its scrim lies over the servers table, and the details column stays drawn under the panel. — used by AP0, AP1, AP2, AP3, AP5, AP11, AP6, AP7, AP12, AP8
- `MobileHome` :694 — sheet: the F6 sheet at MOBILE_OVERLAY_BOX. — used by AM0, AM1, AM2, AM3, AM4, AM5, AM15, AM18, AM6, AM7, AM8, AM9 and 7 more (0 cards, 19 frames)
- `Stage` :713 — The card is surface; components are shown on the app background they sit on. — used by K1, K2, K3, K4, K5, K8, K9, K10, K11, K12, K13, K14 and 17 more (29 cards, 0 frames)

### `design/cross-platform/kit-support.jsx`

- `DiagnosticsProviderList` :37 — One provider is picked: K10's choice rows, LIST_GAP apart — 8 on the phone, none in the drawer. — used by K26, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5 and 2 more (1 cards, 13 frames)
- `CheckAddressRow` :51 — One address: the F2 config field, wrapping at the URL's tokens and growing by 20 lines, with its message line, and the icon-btn that removes it on the field'… — used by K26, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5 and 2 more (1 cards, 13 frames)
- `CheckAddressesSection` :66 — «Check addresses», a section with no card: a 32 line with the overline and, at its right, the disclosure glyph in its 32 slot — ⌄ collapsed (the default), ⌃… — used by K26, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5 and 2 more (1 cards, 13 frames)
- `DiagnosticsProviderStep` :99 — Step 1: the providers and, 24 under them, the addresses' section; «Run» is the footer. — used by K26, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5 and 2 more (1 cards, 13 frames)
- `Millis` :131 — A number in code-s with «ms» in muted-fg, as K8 writes the ping. — used by K27, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5 and 2 more (1 cards, 13 frames)
- `ChecksPassed` :141 — «6/6»: every check passed in accent-green, some in accent-yellow. — used by K27, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5 and 2 more (1 cards, 13 frames)
- `DiagnosticServerRow` :149 — One server of the run, 32, padding 0 12, radius 12, no ring: flag 16, the name in body, then its state. — used by K27, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5 and 2 more (1 cards, 13 frames)
- `DiagnosticsListHead` :179 — The head over the rows: 24, overline muted-fg, a border line under it, the rows' padding and columns. — used by K27, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5 and 2 more (1 cards, 13 frames)
- `DiagnosticsProgress` :192 — «12 of 30 servers», one body-s muted-fg line: the step indicator above is the only bar. — used by K27, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5 and 2 more (1 cards, 13 frames)
- `sampleRun` :212 — A provider's servers in a run: the first `done` have a result, the next is being checked, the rest wait. — used by K28, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5 and 2 more (1 cards, 13 frames)
- `DiagnosticsList` :231 — The rows under their head; `height` fixes the list's own scroller (the phone's sheet), else it takes what its column leaves (the drawer). — used by DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5, DM3 and 1 more (0 cards, 13 frames)
- `DiagnosticsSummary` :269 — «28 of 30 servers answering» in the title role; a stopped run says so under it in body-s muted-fg, with the servers checked out of the provider's total (`tot… — used by K28, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5 and 2 more (1 cards, 13 frames)
- `failureCounts` :290 — The failures of a finished run, counted by kind. — used by K28, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5 and 2 more (1 cards, 13 frames)
- `DiagnosticsActions` :301 — The footer of step 3: «Open provider support», the F1 link in its external form, only when the provider set a support-url; then two F1 buttons of equal width… — used by K28, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5 and 2 more (1 cards, 13 frames)
- `DiagnosticsWizard` :323 — step: provider | run | done. — used by DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1, DM2, DM5, DM3 and 1 more (0 cards, 13 frames)
- `DiscardReportDialog` :370 — Closing step 3 before the report was saved or shared: the F13 dialog. — used by DS5
- `supportStage` :376 — used by K26, K27, K28
- `desktopSupportStage` :383 — The drawer's specimens, in the desktop scope of the tokens. — used by K26, K27, K28

### `design/cross-platform/screens-add-config-more.jsx`

- `masked` :16 — used by AS8, AS14, AS17, AS15, AS10, AS12, AS18, AS19, AS20, AP7, AP12, AP10 and 12 more (0 cards, 24 frames)
- `AddressText` :19 — An address or a resolver as a value of an F19 value row: code-s fg, wrapping where it must, never cut. — used by AS8, AS14, AS17, AS10, AS12, AP7, AP12, AP10, AM10, AM16, AM20, AM12 and 1 more (0 cards, 13 frames)
- `SubscriptionAddressRow` :24 — The subscription's address as an F19 value row: masked on one line until revealed, then in full, wrapping. — used by AS8, AS14, AS17, AS10, AS12, AS18, AS19, AS20, AP7, AP12, AP10, AP13 and 10 more (0 cards, 22 frames)
- `DetailsSection` :39 — A section of the details: its overline, 12, one F19 block. — used by AS8, AS14, AS17, AS10, AS12, AS18, AS19, AS20, AP7, AP12, AP10, AP13 and 10 more (0 cards, 22 frames)
- `ScannerStep` :53 — The stepper's step 1 with its input swapped: the F20 camera view where the field was, and 16 under it «Enter manually», the F1 primary across the row, which… — used by AM8, AM9, AM19
- `ServerConfirm` :85 — A single server's confirmation: SERVER — its name and K8 protocol, then what the link sets, each a value row in code-s (address and port, security, SNI, path… — used by AS8, AS14, AS17, AP7, AP12, AM10, AM16, AM20
- `ToneAddress` :122 — used by AS8, AS14, AS17, AS18, AS19, AS20, AP7, AP12, AP13, AP14, AP15, AM10 and 5 more (0 cards, 17 frames)
- `LinkConfirm` :135 — used by AS8, AS14, AS17, AP7, AP12, AM10, AM16, AM20
- `MoveConfirm` :182 — used by AS18, AS19, AS20, AP13, AP14, AP15, AM21, AM22, AM23
- `bypassesVpn` :249 — used by AS9, AP8, AM11
- `ImportRuleRow` :255 — One rule of the profile, read-only: K16's rule row at the width of a sheet — 32, padding 0 12, radius 12, surface2; the K16 kind chip, the value in code-s fg… — used by AS9, AP8, AM11
- `outsideCount` :286 — used by AS9, AP8, AM11
- `RoutingImport` :288 — used by AS9, AP8, AM11
- `ImportAction` :323 — used by AS9, AP8, AM11
- `SubscriptionDetails` :373 — Five sections, each an overline over one F19 block of value rows, so a label never runs into the value under the one before: the subscription's own address a… — used by AS10, AS12, AP10, AM12, AM14
- `sheetOn` :413 — used by AM8, AM9, AM19, AM10, AM16, AM20, AM17, AM11, AM12, AM13, AM14, AM21 and 2 more (0 cards, 14 frames)
- `AddSheet` :419 — used by AM8, AM9, AM19, AM10, AM16, AM20
- `StepFourDrawer` :421 — used by AS10
- `StepFourSheet` :427 — used by AM12
- `LinkedStepThreeDrawer` :433 — used by AS15
- `LinkedStepThreeSheet` :439 — used by AM17
- `ImportDrawer` :441 — used by AS9, AP8
- `ImportSheet` :447 — used by AM11
- `ConfirmDrawer` :449 — used by AS8, AS14, AS17, AP7, AP12
- `MoveDrawer` :455 — used by AS18, AS19, AS20, AP13, AP14, AP15
- `MoveSheet` :461 — used by AM21, AM22, AM23
- `ProviderMenuDrawer` :473 — used by AS11
- `ProviderMenuSheet` :479 — used by AM13
- `DetailsDrawer` :484 — From the menu: in simple and on the phone the details replace the provider list, with ←; in advanced the table's ⋮ opens them in a drawer of their own. — used by AS12, AP10
- `DetailsSheet` :491 — The details scrolled to their end (ScrolledToEnd), so the open select at their bottom is in view. — used by AM14
- `advancedGroups` :499 — used by AP9, AP10, AP13, AP14, AP15

### `design/cross-platform/screens-add-config.jsx`

- `titleFor` :11 — used by AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP1, AP2, AP3 and 12 more (0 cards, 24 frames)
- `DesktopDrawer` :13 — used by AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP1, AP2, AP3 and 3 more (0 cards, 15 frames)
- `exitWorkFor` :21 — used by AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AM1, AM2, AM3 and 6 more (0 cards, 18 frames)
- `SimpleStep` :23 — used by AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7
- `AdvancedStep` :27 — used by AP1, AP2, AP3, AP5, AP11, AP6
- `MobileStep` :31 — used by AM1, AM2, AM3, AM4, AM5, AM15, AM18, AM6, AM7

### `design/cross-platform/screens-info.jsx`

- `InfoWindow` :12 — drawer: an F12 drawer at DRAWER_BOX, its scrim over the strip, the tabs and the table; the rail stays outside it. — used by IP1, IP2, IP3, IP6, IP4, IP5
- `InfoMain` :40 — used by IM1
- `InfoScreen` :58 — A pushed screen: the back header with the stream actions, the toolbar fixed under it, the list scrolling to the nav's room. — used by IM2, IM3, IM4, IM5, IM8, IM6, IM7
- `PhoneLogs` :72 — used by IM2, IM3, IM6, IM7
- `PhoneInspector` :82 — used by IM4, IM5, IM8

### `design/cross-platform/screens-server-selection.jsx`

- `SimpleServerHome` :35 — drawer: the F12 drawer at DRAWER_BOX, above the status bar. — used by AS11, AS12, AS18, AS19, AS20, SS1, SS2, SS3, SS4, SS5, SS6, US1 and 1 more (0 cards, 13 frames)
- `ProviderDrawer` :66 — used by SS3
- `LeftOutDrawer` :74 — SS6, SM8: Auto across all providers is the selection and its engine leaves out links it cannot carry; the Auto row's line under it lists them (opened here). — used by SS6
- `ServerDrawer` :80 — used by SS4
- `AdvancedServerHome` :94 — The table runs to the window's bottom edge and scrolls under it. — used by AP9, AP10, AP13, AP14, AP15, SP1, SP2, SP3, SP4, UP1
- `MobileServerHome` :138 — subscription: false is a server of the user's own, which has no subscription and no status bar. — used by AM13, AM14, AM21, AM22, AM23, SM9, SM1, SM2, SM6, SM7, SM3, SM4 and 7 more (0 cards, 19 frames)
- `ProviderSheet` :162 — used by SM3
- `LeftOutSheet` :168 — used by SM8
- `ServerSheet` :174 — used by SM4
- `OwnServersSheet` :181 — SM10: My own servers: the head in the summary's place, with pulse. — used by SM10
- `RenameSheet` :188 — SM11: a server of the user's own renamed on the phone: the field and its two 48 targets take the row. — used by SM11
- `ShareDrawer` :196 — used by SS5, SP3
- `ShareSheet` :202 — used by SM5

### `design/cross-platform/screens-settings.jsx`

- `SettingsWindow` :14 — dialog: an F13 dialog over everything under the top bar, the drawer included. — used by NS1, NS8, NS9, NS2, NS3, NS4, NS5, NS6, NS7, NP1, NP18, NP24 and 35 more (0 cards, 47 frames)
- `useScrollToEnd` :33 — Scrolls a body to `short` px before its end. — used by NS1, NS8, NS9, NS2, NS3, NS4, NS5, NS6, NS7, NP1, NP18, NP24 and 81 more (0 cards, 93 frames)
- `useScrollToSection` :49 — Scrolls a body so the section titled `title` starts at its top. — used by NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28, NM37, NM38, NM39 and 34 more (0 cards, 46 frames)
- `SettingsPage` :68 — A tab whose content is one column, scrolling inside the body with the page's 24 padding: 640 centred on simple, 792 from the left on advanced. — used by NS1, NS8, NS9, NS2, NS3, NS4, NS5, NS6, NS7, NP1, NP18, NP24 and 18 more (0 cards, 30 frames)
- `GroupsTab` :82 — Advanced Routing: the groups column (256 between 24 paddings, a border line at its right) and the content column with the same 24, each scrolling on its own… — used by NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11, NP12, NP13 and 5 more (0 cards, 17 frames)
- `AdvancedRoutingTab` :99 — Routing in Advanced: the groups column (Catch All and FakeIp over the ordered groups, `selected` chosen), the selected group's head and rows, and 24 under th… — used by NP3, NP6, NP8, NP4, NP5, NP25, NP26, NP9, NP10, NP11, NP12, NP13 and 5 more (0 cards, 17 frames)
- `SplitTunnelingDrawer` :149 — used by NP5, NP25, NP26
- `AboutPage` :155 — used by NS7, NP7, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3
- `MobileSettings` :173 — Settings main. — used by NM1, NM27, NM34, NM35, NM2, NM33, NM36, NM40, NM28, NM37, NM38, NM39 and 12 more (0 cards, 24 frames)
- `MobileScreen` :207 — A pushed screen: the iOS status bar and the back header, its body scrolling, the bottom nav with settings active. — used by NM3, NM4, NM5, NM6, NM7, NM23, NM8, NM24, NM25, NM26, NM29, NM30 and 10 more (0 cards, 22 frames)
- `PhoneRouting` :228 — used by NM3, NM4, NM5, NM6
- `PhoneAdvanced` :235 — The phone's Advanced Routing screen, started at the selected group's section unless `scrolled`. — used by NM7, NM23, NM8, NM24, NM25, NM26, NM29, NM30, NM31, NM32, NM9, NM10 and 6 more (0 cards, 18 frames)
- `GeneralTab` :242 — The General tab: its rows (K14), then 24 under them the providers' notification switches (K30). — used by NS1, NS8, NS9, NP1, NP18, NP24, NP30

### `design/cross-platform/screens-support.jsx`

- `DesktopDiagnostics` :6 — used by DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3
- `PhoneDiagnostics` :15 — `toast`: an F8 toast over the sheet, where the phone's toast layer puts it (MOBILE_TOAST_BOX). — used by DM1, DM2, DM5, DM3, DM4

### `design/cross-platform/system.jsx`

- `ring` :5 — used by K5, K7, K8, K10, K11, K12, K13, K14, K15, K16, K17, K18 and 204 more (23 cards, 193 frames)
- `Loader` :17 — bars: 4, or 3 in the square buttons, where four run into the edges; 3 drops the yellow bar and the rest keep their heights and delays. — used by K1, K3, K5, K7, K8, K10, K11, K12, K14, K15, K16, K17 and 207 more (25 cards, 194 frames)
- `aberration` :38 — UI-kit F1 — buttons. — used by K3, K14, K16, K21, K26, K28, AS0, AS1, AS2, AS3, AS4, AS5 and 88 more (6 cards, 94 frames)
- `ButtonBox` :77 — Radius 8, gap 8, icon 16. — used by K3, K7, K14, K15, K16, K19, K20, K21, K23, K24, K25, K26 and 181 more (15 cards, 178 frames)
- `BtnPrimary` :111 — UI-kit F1 — btn-primary. — used by K3, K14, K16, K21, K26, K28, AS0, AS1, AS2, AS3, AS4, AS5 and 88 more (6 cards, 94 frames)
- `BtnSecondary` :118 — UI-kit F1 — btn-secondary. — used by K7, K14, K15, K16, K19, K20, K21, K23, K24, K25, K26, K28 and 177 more (14 cards, 175 frames)
- `BtnSecondaryIcon` :125 — UI-kit F1 — secondary-icon: the square secondary at the control height (40 on the phone, 32 on the desktop), icon only. — used by K7, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP1, AP2 and 20 more (1 cards, 31 frames)
- `BtnDanger` :141 — UI-kit F1 — btn-danger: the irreversible verb, only inside a confirmation dialog (F13). — used by K14, K16, K21, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7 and 17 more (3 cards, 26 frames)
- `IconBtn` :175 — UI-kit F1 — icon-btn, radius 8, icon 16: ghost by default — every header action (window, phone and screen headers, the sheet's and the drawer's ← and ×), a r… — used by K1, K5, K7, K8, K10, K11, K12, K14, K15, K16, K17, K18 and 204 more (22 cards, 194 frames)
- `RenameActions` :272 — The rename field's two actions, 24 boxes with a 12 icon, gap 4: × cancels, ✓ saves. — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 141 more (16 cards, 137 frames)
- `RenameTouchActions` :290 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 141 more (16 cards, 137 frames)
- `Caret` :299 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 141 more (16 cards, 137 frames)
- `addressSpans` :322 — used by K5, K7, K8, K10, K11, K12, K13, K14, K15, K16, K17, K18 and 170 more (20 cards, 162 frames)
- `breakAtTokens` :328 — Wrap opportunities at a token's edge — after / . — used by K5, K7, K8, K10, K11, K12, K13, K14, K15, K16, K17, K18 and 170 more (20 cards, 162 frames)
- `configFormat` :379 — The format the editor colours: a WireGuard or AmneziaWG INI opens with a [section], an xray JSON with a brace or a bracket, a mihomo YAML is mostly «key: val… — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 141 more (16 cards, 137 frames)
- `withinHighlightLimit` :388 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 141 more (16 cards, 137 frames)
- `flowSegments` :392 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 141 more (16 cards, 137 frames)
- `splitComment` :404 — A comment starts at a # that opens the line or follows a space, as YAML and wg-quick read it. — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 141 more (16 cards, 137 frames)
- `iniSegments` :411 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 141 more (16 cards, 137 frames)
- `yamlSegments` :420 — A top-level key with nothing after it (proxies:, rules:) heads a section, as [Peer] does in an INI. — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 141 more (16 cards, 137 frames)
- `lineSegments` :429 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 141 more (16 cards, 137 frames)
- `jsonFoldEnd` :441 — A JSON line folds when its last token opens an object or an array whose closing bracket stands further down, with at least one line between them to hide. — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 141 more (16 cards, 137 frames)
- `yamlFoldEnd` :463 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 141 more (16 cards, 137 frames)
- `foldRanges` :481 — Each line that folds, by index, with the index of the last line its fold hides. — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 141 more (16 cards, 137 frames)
- `highlightedLine` :487 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 141 more (16 cards, 137 frames)
- `ConfigLines` :505 — The value as numbered lines: the gutter is code-s muted-fg, right-aligned, as wide as the largest number; a line wrapped by width keeps its one number, and i… — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 141 more (16 cards, 137 frames)
- `useScrollThumb` :553 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 141 more (16 cards, 137 frames)
- `ConfigEditor` :584 — F2 config as the config editor (K7): the box grows with its value, and once its container — the sheet, the drawer — reaches its maximum height, it gives way… — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 141 more (16 cards, 137 frames)
- `Field` :648 — UI-kit F2 — app input, types `app-input`, `config`, `search` and `rename`. — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 141 more (16 cards, 137 frames)
- `BtnLink` :736 — used by K16, K18, K19, K21, K26, K28, NS2, NS3, NS4, NS5, NS6, NP3 and 51 more (6 cards, 57 frames)
- `Toggle` :763 — UI-kit F3 — toggler 36 × 20, fully round, no hue: the knob 16, inset 2. — used by K13, K15, K16, K21, K30, K31, NS1, NS8, NS9, NS2, NS3, NS4 and 81 more (6 cards, 87 frames)
- `Checkbox` :793 — UI-kit F3 — checkbox 16, radius 4, no fill: off is a 1px fg ring, on the ring and the check 12 in accent-green. — used by K14, K15, K16, K18, K19, K21, NS9, NS2, NS3, NS4, NS5, NS6 and 57 more (6 cards, 63 frames)
- `Radio` :821 — UI-kit F3 — radio 16, the checkbox's sibling for one choice of a set: a circle with no fill; off is a 1px fg ring, on the ring and a dot 8 in accent-green. — used by K10, K14, K15, K16, K19, K21, K26, AS11, AM13, SS3, SS6, SM3 and 77 more (7 cards, 82 frames)
- `maskOf` :850 — used by no card or frame
- `outline` :865 — CSS applies `filter` before `mask` on one element, so a 1px outline of masked art sits on a wrapper. — used by AS0, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP0, AP1 and 75 more (0 cards, 87 frames)
- `Visor` :885 — The visor at the extension's own 168 × 84, scaled onto the dog by ConnectBtn. — used by AS0, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP0, AP1 and 75 more (0 cards, 87 frames)
- `ConnectBtn` :926 — UI-kit F4 — connect-btn, the extension's mascot. — used by AS0, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP0, AP1 and 75 more (0 cards, 87 frames)
- `BottomNav` :969 — UI-kit F5 — bottom navigation pill: 56 tall, fully round, padding 8, gap 12; items 40 tall with a 24 icon, the active one a pill in accent-blue with its labe… — used by AM0, AM1, AM2, AM3, AM4, AM5, AM15, AM18, AM6, AM7, AM8, AM9 and 80 more (0 cards, 92 frames)
- `pingColor` :1020 — used by K8, K10, K11, K12, K15, K16, K21, K26, K27, AS11, AS12, AS18 and 66 more (9 cards, 69 frames)
- `Ping` :1024 — K8 — ping in code-s: the number in its level's colour, then «ms» in muted-fg; `unit` false is the advanced table's bare number. — used by K8, K10, K11, K12, K15, K16, K21, K26, K27, AS11, AS12, AS18 and 66 more (9 cards, 69 frames)
- `SelectServerBtn` :1041 — UI-kit F5 — select-server-btn, 56 tall: a card, so a fill and no ring — surface, radius 12 on the phone and 8 on the desktop (--round-card) — padding 8 12, g… — used by K15, K16, K21, AS11, AS12, AS18, AS19, AS20, AM13, AM14, AM21, AM22 and 37 more (3 cards, 46 frames)
- `ContentWarning` :1087 — UI-kit F5 — a warning in the content: accent-bg-yellow, the ring and the icon in accent-yellow, the words in warning-fg; padding 12, radius 12, gap 8, warnin… — used by AS9, AP8, AM11
- `MenuItem` :1131 — UI-kit F18 — a menu item, 48 tall on the phone and 32 on the desktop, padding 0 12, radius 8: a 16 icon, gap 12, the label in label 14/20. — used by K8, K10, K11, K12, K14, K15, K16, K19, K21, K26, AS8, AS14 and 94 more (10 cards, 96 frames)
- `MenuPanel` :1158 — The F18 panel on its own: surface2, 1px border ring, radius 12, padding 4, no shadow, 160–280 wide and hugging its items. — used by K8, K10, K11, K12, K15, K16, K21, K26, AS11, AP9, AP10, AP13 and 71 more (8 cards, 75 frames)
- `Menu` :1186 — UI-kit F18 — menu ⋮. — used by K8, K10, K11, K12, K15, K16, K21, K26, AS11, AP9, AP10, AP13 and 71 more (8 cards, 75 frames)
- `SettingsGroup` :1237 — UI-kit F19 — the settings group: the items of one section in one block. — used by K8, K13, K14, K15, K16, K17, K19, K20, K21, K29, K30, K31 and 108 more (12 cards, 108 frames)
- `SettingsGroupRow` :1264 — used by K13, K14, K15, K16, K17, K19, K20, K21, K30, K31, NS7, NP3 and 72 more (10 cards, 74 frames)
- `SettingsGroupValueRow` :1307 — UI-kit F19 — the value row: a fact read off a thing (an address, a resolver) or a setting whose control takes the row's width. — used by K8, K20, K29, AS8, AS14, AS17, AS10, AS12, AS18, AS19, AS20, AP7 and 50 more (3 cards, 59 frames)
- `CameraView` :1329 — used by AM8, AM9, AM19
- `useMoreBelow` :1376 — Tracks whether a scrolling body still hides content below its fold. — used by K14, K15, K21, K25, K31, AM1, AM2, AM3, AM4, AM5, AM15, AM18 and 70 more (5 cards, 77 frames)
- `Sheet` :1409 — used by K14, K15, K21, K25, K31, AM1, AM2, AM3, AM4, AM5, AM15, AM18 and 70 more (5 cards, 77 frames)
- `DrawerBody` :1473 — The body's scrollbar is thin and shows only under the pointer. — used by K15, K31, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP1 and 77 more (2 cards, 87 frames)
- `RightDrawer` :1502 — UI-kit F12 — drawer for both desktop modes and K30 notifications on the phone. — used by K15, K31, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AP1 and 77 more (2 cards, 87 frames)
- `DialogScope` :1541 — The affected object as a two-line card: the name in one line, the detail under it in at most two; the icon sits on the first line. — used by K14, K16, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AM1 and 12 more (2 cards, 22 frames)
- `Dialog` :1583 — used by K14, K16, AS1, AS2, AS3, AS4, AS5, AS13, AS16, AS6, AS7, AM1 and 12 more (2 cards, 22 frames)
- `ToastTimer` :1649 — used by K15, K16, K19, K26, NM21, NM22, DM5
- `Toast` :1657 — used by K15, K16, K19, K26, NM21, NM22, DM5
- `ToastStack` :1688 — used by no card or frame
- `InboxText` :1734 — used by K30, US1, US2, UP1, UM1, UM2, UM4
- `InboxCard` :1748 — F8's inbox card. — used by K30, US1, US2, UP1, UM1, UM2, UM4
- `SummaryRow` :1786 — A label/value row of the phone card: 24, the label in label-s muted-fg, the value at the right edge. — used by K8, K22, AS9, AP8, AM11, IM1

## Flow texts

### `design/cross-platform/flow-A.js` — A Добавление конфига

- :6 — 0 · Нет серверов
- :7 — 1 · Пустое поле
- :8 — 2.1 · Вставлен конфиг
- :9 — 2.2 · Вставлена подписка
- :10 — 2.3 · Подписка с предупреждением
- :11 — 3 · Загрузка подписки
- :12 — 3.1 · Загрузка не удалась
- :13 — 4 · Подписка добавлена
- :14 — 2.2 → закрыть · Закрыть без добавления
- :15 — QR · Сканер QR (только телефон)
- :16 — QR · без камеры · Нет доступа к камере
- :17 — QR · камера недоступна · Камера недоступна
- :18 — Ссылка · Ссылка извне
- :19 — Маршрутизация · Ссылка на профиль маршрутизации
- :20 — 4 · детали · Детали подписки при добавлении
- :21 — Перенос · Провайдер переносит подписку на другой адрес
- :22 — Details · Детали подписки из меню провайдера

### `design/cross-platform/flow-S.js` — S Выбор сервера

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

### `design/cross-platform/flow-N.js` — N Настройки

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
- :18 — 13 · Телефон: интерфейс
- :19 — 14 · Телефон: подключение
- :20 — 15 · Телефон: Routing, Standard
- :21 — 16 · Телефон: Add rule, тип
- :22 — 17 · Телефон: Add rule, приложение
- :23 — 18 · Телефон: Routing, Standard: DNS server
- :24 — 19 · Телефон: Routing, Advanced
- :25 — 20 · Routing, Geo files раскрыта
- :26 — 21 · Телефон: Routing, Advanced, выбор
- :27 — 22 · ⋮ своей группы
- :28 — 23 · Удаление группы
- :29 — 24 · New group
- :30 — 25 · What applies, desktop
- :31 — 26 · Телефон: группа провайдера
- :32 — 27 · Телефон: DNS группы
- :33 — 28 · Телефон: What applies
- :34 — 29 · Профиль по http ждёт
- :35 — 30 · Записи за бортом
- :36 — 31 · Телефон: Download updates
- :37 — 32 · Телефон: через свой прокси
- :38 — 33 · Телефон: через сервер
- :39 — 34 · Телефон: выбор сервера
- :40 — 35 · Телефон: сервер провайдера пропал
- :41 — 36 · Телефон: свой сервер удалён
- :42 — 37 · Download updates: свой прокси
- :43 — 38 · Download updates: сервер
- :44 — 39 · Download updates: выбор сервера
- :45 — 40 · Телефон: правила в покое
- :46 — 41 · Телефон: Add rule, пусто
- :47 — 42 · Телефон: Add rule, заполнено
- :48 — 43 · Телефон: Edit rule
- :49 — 44 · Language
- :50 — 45 · TLS fingerprint
- :51 — 46 · Routing, исход — сервер
- :52 — 47 · Route to
- :53 — 48 · Route to, серверы провайдера
- :54 — 49 · Route to, цепочка
- :55 — 50 · Телефон: Add rule, server
- :56 — 51 · Телефон: подключение, Advanced
- :57 — 52 · Mode
- :58 — 53 · Телефон: смена облика
- :59 — 54 · Раздельное туннелирование, набранное имя
- :60 — 55 · Раздельное туннелирование, запущенные
- :61 — 56 · Телефон: Engine
- :62 — 57 · Ping address
- :63 — 58 · Ping address, свой адрес
- :64 — 59 · Ping address, адрес не читается
- :65 — 60 · Стратегия балансировщика

### `design/cross-platform/flow-U.js` — U Уведомления

- :6 — 1 · Объявление провайдера
- :7 — 2 · Самое длинное объявление
- :8 — 3 · Пусто
- :9 — 4 · Настройки

### `design/cross-platform/flow-I.js` — I Сведения о подключении

- :6 — 1 · Сведения о подключении
- :7 — 2 · Логи
- :8 — 3 · Логи · запись открыта
- :9 — 4 · Routing Inspector
- :10 — 5 · Routing Inspector · соединение открыто
- :11 — 6 · Поделиться
- :12 — 7 · Поделиться · имена скрыты
- :13 — 8 · Routing Inspector · фильтр по исходу

### `design/cross-platform/flow-D.js` — D Диагностика для поддержки

- :6 — 0 · Вход
- :7 — 1 · Провайдер
- :8 — 2 · Адреса проверки
- :9 — 3 · Прогон
- :10 — 4 · Итог
