// Area: shell | K9 · Why there is no VPN, and the one step that works from there: what K9's cause, the tray (K49) and the notification
// (K46) are filled from, and the card's table. The words are the app's own, `connectFailure` in lib/i18n. The Russian is for the table alone.

// `title` the cause; `step` the button, only where a press on Connect cannot help. `listed`: a step to servers a page may show already.
// `waits`: the state's word under a session, in the place of «Reconnecting».
// `from`: the refusals of lib/data/connect_cause.dart it speaks for. `on`: which of the three orders it belongs to.
const CONNECT_CAUSES = {
  permission: { on: 'device', title: 'VPN permission denied', ru: ['Нет разрешения на VPN'], from: 'VpnPermissionDenied, VpnConsentMissing' },
  administrator: { on: 'device', title: 'Administrator rights required', ru: ['Нужны права администратора'], from: 'AdministratorRightsNeeded' },
  service: { on: 'device', title: 'VPN service not running', ru: ['Служба VPN не запущена'], from: 'ServiceNotRunning' },
  otherVpn: { on: 'device', title: 'Another VPN is active', ru: ['Активен другой VPN'], from: 'AnotherVpnActive, coreConflict' },
  tunnelLost: { on: 'device', title: 'VPN stopped by the system', ru: ['VPN отключён системой'], from: 'tunnelLost' },
  alwaysOn: { on: 'device', title: 'Always-on VPN: another app', step: 'VPN settings', ru: ['Постоянная VPN: другое приложение', 'Настройки VPN'], from: 'ConsentClosedAtOnce' },
  installedCopy: { on: 'device', title: 'Glitch is already running', step: 'Open', ru: ['Glitch уже запущен', 'Открыть'], from: 'adapterHeld' },
  port: { on: 'device', title: 'Port 10808 in use', step: 'Change port', ru: ['Порт 10808 занят', 'Сменить порт'], from: 'ProxyPortInUse' },
  proxyBlocked: { on: 'device', title: 'Kill switch blocks the proxy', step: 'VPN mode', ru: ['Kill switch блокирует прокси', 'Режим VPN'], from: 'KillSwitchBlocksProxy; AlwaysOnRequiresTunnel, with lockdown on' },
  alwaysOnProxy: { on: 'device', title: 'Always-on VPN blocks the proxy', step: 'VPN mode', ru: ['Постоянная VPN блокирует прокси', 'Режим VPN'], from: 'AlwaysOnRequiresTunnel, without lockdown' },
  proxyRefused: { on: 'device', title: 'Windows refused the system proxy', step: 'Proxy mode', ru: ['Windows отклонила системный прокси', 'Режим прокси'], from: 'SystemProxyRefused' },
  offline: { on: 'network', title: 'No internet', waits: 'Waiting for network', ru: ['Нет интернета', null, 'Ожидание сети'], from: 'the system reports no network' },
  server: { on: 'rest', title: 'Server not supported', step: 'Change server', listed: true, ru: ['Сервер не поддерживается', 'Другой сервер'], from: 'invalidConfig, invalidOptions, NoEngineCarriesGroup' },
  serverInEngine: { on: 'rest', title: 'Not supported in Xray', step: 'Change server', listed: true, ru: ['Не поддерживается в Xray', 'Другой сервер'], from: 'the same, with the engine chosen by hand and only the other one carrying the server; Mihomo alike' },
  rule: { on: 'rest', title: 'Invalid rule', step: 'Open', ru: ['Ошибка в правиле', 'Открыть'], from: 'RuleUnbuildable, RouteTargetsNotInBuild' },
  app: { on: 'rest', title: 'VPN failed to start', ru: ['VPN не запустился'], from: 'TunnelSetupFailed, tunnelNotPrepared, EngineStartFailed, startFailed, CoreRefusedStart, CoreUnavailable, LinkCheckFailed, ConfigsUnreadable, other' },
};

const CAUSE_ORDER = {
  device: '1 · the device does not let it start',
  network: '2 · no network',
  rest: '3 · the server, the rules, the rest',
};

// German, for the narrow frames.
const GERMAN_CAUSES = {
  server: { title: 'Server nicht unterstützt', step: 'Server wechseln', state: 'Fehler' },
  port: { title: 'Port 10808 belegt', step: 'Port ändern', state: 'Fehler' },
  offline: { title: 'Kein Internet', state: 'Warten auf Netzwerk' },
};

// Deleting what the session stands on.
const DELETE_IN_USE = {
  title: 'Delete provider?',
  body: "The VPN will disconnect. The provider's servers and rules will be deleted",
};

// Windows' notice at sign-in, while the kill switch holds and nothing connects by itself. A press on it connects.
const SIGN_IN_NOTICE = { title: 'Kill switch is blocking the internet', body: 'Connect' };

Object.assign(window, { CONNECT_CAUSES, CAUSE_ORDER, GERMAN_CAUSES, DELETE_IN_USE, SIGN_IN_NOTICE });
