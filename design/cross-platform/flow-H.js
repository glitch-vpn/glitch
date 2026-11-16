// Cross-platform app — flow H, the Wi-Fi hotspot («Точка доступа Wi-Fi», B-0486, Windows only): the step rules, the
// frame labels and the rows of frames the page draws for it. The page's renderVals() reads it from XP.flows; the
// strings are the page's documentation, in Russian.

const hotspotSteps = [
  { n: '1', name: 'Работает, устройства в сети', rule: 'K37. Переключатель «Wi-Fi hotspot» в Settings › Connection включён (NS14), VPN подключён в режиме VPN — точка доступа Windows работает от подключения VPN-адаптера, и всё, что к ней подключилось, идёт через туннель. В rail перед Settings — пункт wifi_tethering, он открывает экран. Колонка 640: блок точки доступа — «Wi-Fi hotspot» и «Running» второй строкой в accent-green-fg, Network name (поле F2), Password (скрыт, show, reset, copy), Band (Auto, 2.4 GHz, 5 GHz); через 24 DEVICES «3 of 8» — устройства в сети с адресом и MAC и «Block» в конце строки, заблокированное Galaxy-S21 — последним, «Blocked» и «Unblock». В HS1 «Block» у PS5-0A3C под курсором; в HP1 пароль показан и скопирован, выбран 5 GHz.' },
  { n: '2', name: 'Работает, никого', rule: 'Точка работает, в сети никого: под DEVICES одна строка «No devices connected» body muted-fg, без блока и без счёта (HS2).' },
  { n: '3', name: 'Включена, VPN не подключён', rule: 'Переключатель включён, VPN не подключён: «Starts when the VPN connects» второй строкой в muted-fg — точка запустится с подключением и остановится с ним. Имя, пароль и диапазон правятся и сейчас. Устройств нет; хранимые блокировки видны без счёта (HS3); статус-бар simple — не подключено.' },
  { n: '4', name: 'Запускается', rule: 'VPN подключился, Windows поднимает точку: «Starting…» в warning-fg (HS4). То же — после правки имени или пароля работающей точки: Windows перезапускает её, устройства подключаются заново. Секции DEVICES нет, пока точка не работает и блокировок нет.' },
  { n: '5', name: 'Не запустилась', rule: 'Windows не подняла точку: «Couldn’t start: Wi-Fi is off» в danger-fg и F1 secondary compact «Retry» в конце строки (HS5). Причина — статус тетеринга Windows несколькими словами («Wi-Fi is off», «Wi-Fi adapter is busy», «No Wi-Fi adapter») или сообщение, которое Windows даёт с ним. Retry запускает снова, следующее подключение VPN — тоже. Пункт в rail остаётся: переключатель включён.' },
  { n: '6', name: 'Недоступна', rule: 'Где Windows точку доступа не даёт, её нельзя включить: в Settings › Connection тоглер заперт 0.4 и выключен, причина второй строкой — «No Wi-Fi adapter» (NS15), «Turned off by your organization» (NP36), «Not supported by the Wi-Fi adapter», «Not available in this edition of Windows». В режиме Proxy и System proxy — «Only in VPN mode» (NS12, NP35). Пункта в rail нет.' },
];
const hotspotLabels = { 1: 'Работает, устройства в сети', 2: 'Работает, никого', 3: 'Включена, VPN не подключён', 4: 'Запускается', 5: 'Не запустилась' };
const hotspotFrames = (prefix, pairs) => pairs.map(([frame, step]) => ({ id: prefix + frame, label: hotspotLabels[step] }));
const hotspot = {
  id: 'H',
  name: 'Точка доступа Wi-Fi',
  short: 'Windows делится туннелем через свою точку доступа: переключатель в Settings › Connection, пункт rail, экран с сетью и устройствами; работает, никого, ждёт VPN, запускается, не запустилась, недоступна — simple, advanced.',
  note: 'Только Windows (B-0486). Точка доступа Windows запускается от подключения VPN-адаптера и работает только при подключённом VPN в режиме VPN: стартует с подключением, останавливается с ним, трафик клиентов вне туннеля не уходит никогда. Переключатель — последняя строка блока режима на вкладке Connection (K15); пока он включён, в rail перед Settings стоит пункт точки доступа, и его экран (K37) — страница настроек в колонке 640: блок точки доступа (состояние, имя сети, пароль, диапазон) и DEVICES. Отключить устройство Windows не умеет: блокировка своя, трафик заблокированного сбрасывается, оно остаётся в списке, список хранится. Кадры переключателя — в потоке N: NS14, NS15, NP36.',
  steps: hotspotSteps,
  rows: [
    { name: 'Desktop · simple', size: '744 × 730', note: 'Rail из трёх пунктов — home, точка доступа, settings; внизу статус-бар во всю ширину окна.', w: '744px', h: '730px', r: '16px', frames: hotspotFrames('HS', [[1, 1], [2, 2], [3, 3], [4, 4], [5, 5]]) },
    { name: 'Desktop · advanced', size: '1180 × 730', note: 'Rail из четырёх — home, Info, точка доступа, settings; статус-бара нет. Остальные состояния — как в simple.', w: '1180px', h: '730px', r: '16px', frames: hotspotFrames('HP', [[1, 1]]) },
  ],
};

XP.flows.H = hotspot;
