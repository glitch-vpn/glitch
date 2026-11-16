// Cross-platform app — K30, the notification centre: a provider's announcement as an F8 inbox card, the
// centre in its container (the viewport-bounded F12 right drawer on every shell), the empty
// centre, and the providers' switches in Settings. The header's bell that opens it is K1's.

// Announcements keep 300 characters. Cards wrap within the drawer's available column and the centre
// scrolls as one body; cards never scroll internally.
const ANNOUNCE_BUDGET = 300;

// The providers' own text, so the at-budget Russian one stands beside English ones. A link is live only
// where it points at the subscription's host, its support-url or its profile-web-page-url.
const ANNOUNCEMENTS = {
  maintenance: {
    provider: 'Glitch VPN',
    unread: true,
    time: '2 h ago',
    body: [
      'Servers in Frankfurt restart tonight from 02:00 to 03:00 UTC. Status: ',
      { link: 'glitchvpn.net/status', live: true },
      '. Partner offer: ',
      { link: 'vpn-deals.example/glitch', live: false },
    ],
  },
  newServers: { provider: 'SecureNet VPN', unread: false, time: '3 days ago', body: 'New servers in Istanbul and Warsaw are in the list.' },
  tableMaintenance: {
    provider: 'StreamGuard VPN',
    unread: true,
    time: '2 h ago',
    body: ['Servers in Frankfurt restart tonight from 02:00 to 03:00 UTC. Status: ', { link: 'streamguard.example/status', live: true }, '.'],
  },
  tableServers: { provider: 'SecureNet Pro', unread: false, time: '3 days ago', body: 'New servers in Istanbul and Warsaw are in the list.' },
  budgetRu: {
    provider: 'SecureNet VPN',
    unread: true,
    time: '1 h ago',
    body: [
      'Плановые работы на серверах в Германии и Нидерландах пройдут в ночь на субботу с 02:00 до 04:00 по Москве. В это время подключение может прерываться на несколько минут. Если сервер не отвечает, выберите Auto. Новые серверы в Турции и в Казахстане уже в списке. Статус работ: ',
      { link: 'securenet.example/status', live: true },
      '.',
    ],
  },
  budgetEn: {
    provider: 'Glitch VPN',
    unread: true,
    time: '2 h ago',
    body: [
      "Maintenance on our servers in Germany and the Netherlands runs on Saturday night from 02:00 to 04:00 UTC. Connections might drop for a few minutes during this window. If a server doesn't answer, pick Auto or another. New servers in Turkey and Kazakhstan are in the list. Status: ",
      { link: 'glitchvpn.net/status', live: true },
      '.',
    ],
  },
};

// One provider's announcement: the F8 inbox card titled with the provider's name, its text as the body, the
// time it arrived in the footer; no action, since an announcement carries none.
function AnnouncementCard({ announcement, width }) {
  const { provider, body, time, unread } = announcement;
  return <InboxCard title={provider} body={body} time={time} unread={unread} width={width} />;
}

// The centre's body: the announcements newest first, 12 apart; with none, one line in body muted-fg.
function NotificationCentre({ announcements = [] }) {
  if (announcements.length === 0) {
    return <span style={{ ...T.body, color: 'var(--muted-fg)' }}>No notifications</span>;
  }
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      {announcements.map((a, i) => (
        <AnnouncementCard key={i} announcement={a} />
      ))}
    </div>
  );
}

function NotificationsDrawer({ announcements }) {
  return (
    <RightDrawer title="Notifications">
      <NotificationCentre announcements={announcements} />
    </RightDrawer>
  );
}

// The providers whose subscriptions the frames hold; SpeedyVPN's notices are off.
const ANNOUNCEMENT_SWITCHES = [
  { name: 'Glitch VPN', on: true },
  { name: 'SecureNet VPN', on: true },
  { name: 'SpeedyVPN', on: false },
];

// Settings, desktop: the section «Announcements» under General's block, one F19 block with a 40 row per
// provider with a subscription — the provider's name as the label, the F3 toggler at the row's right padding.
// With no subscription the section is not drawn.
function AnnouncementSwitches({ providers = ANNOUNCEMENT_SWITCHES }) {
  return (
    <Section title="Announcements">
      <SettingsGroup>
        {providers.map((p) => (
          <SettingsGroupRow key={p.name} density="desktop" label={p.name} control={<Toggle on={p.on} />} />
        ))}
      </SettingsGroup>
    </Section>
  );
}

// Settings, phone: the same section as one F19 block after INTERFACE, a 48 row per provider.
function PhoneAnnouncementSwitches({ providers = ANNOUNCEMENT_SWITCHES }) {
  return (
    <Section title="Announcements">
      <SettingsGroup>
        {providers.map((p) => (
          <SettingsGroupRow key={p.name} label={p.name} control={<Toggle on={p.on} />} />
        ))}
      </SettingsGroup>
    </Section>
  );
}

XP.specs.K30 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="объявление · телефон 358 — не прочитано; живая ссылка и ссылка текстом">
        {stageFor(PHONE_COLUMN + 32, <AnnouncementCard announcement={ANNOUNCEMENTS.maintenance} />)}
      </Specimen>
      <Specimen caption="объявление · прочитано">
        {stageFor(PHONE_COLUMN + 32, <AnnouncementCard announcement={ANNOUNCEMENTS.newServers} />)}
      </Specimen>
      <Specimen caption="объявление · дровер 504">
        {desktopStageFor(SET_DRAWER_BODY + 32, <AnnouncementCard announcement={ANNOUNCEMENTS.maintenance} />)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption={`на пределе — ${ANNOUNCE_BUDGET} символов · телефон: кириллица 7 строк, латиница 7`}>
        {stageFor(PHONE_COLUMN + 32, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <AnnouncementCard announcement={ANNOUNCEMENTS.budgetRu} />
            <AnnouncementCard announcement={{ ...ANNOUNCEMENTS.budgetEn, unread: false }} />
          </div>
        ))}
      </Specimen>
      <Specimen caption={`на пределе — ${ANNOUNCE_BUDGET} символов · дровер: кириллица 5 строк`}>
        {desktopStageFor(SET_DRAWER_BODY + 32, <AnnouncementCard announcement={ANNOUNCEMENTS.budgetRu} />)}
      </Specimen>
      <Specimen caption="пустой центр — одна строка">
        {stageFor(PHONE_COLUMN + 32, <NotificationCentre />)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="настройки · desktop, под строками General — по строке на провайдера, SpeedyVPN выключен">
        {desktopStageFor(STAGE_SIMPLE, <AnnouncementSwitches />)}
      </Specimen>
      <Specimen caption="настройки · телефон — блок F19 после INTERFACE">
        {stageFor(PHONE_COLUMN + 32, <PhoneAnnouncementSwitches />)}
      </Specimen>
    </div>
    <SpecRules
      columns={4}
      rules={[
        {
          t: 'Центр уведомлений',
          items: [
            'Открывается колокольчиком шапки (K1): на всех оболочках — правый дровер F12 «Notifications» с ×, на всю высоту доступной области; ширина min(536, ширина области). На телефоне шириной 390 дровер занимает всю ширину экрана; общий максимум — 536. Закрывается также системной кнопкой назад и нажатием на доступный скрим. Других путей нет; уведомлений ОС, тостов и баннеров объявление не даёт — у текста провайдера одно место.',
            'Тело — карточки F8 одна под другой через 12, новые сверху. Карточка на всю колонку контейнера: 358 на телефоне 390, 504 на desktop; отступы тела по 16, на узком экране колонка сужается. Пусто — одна строка «No notifications» (body muted-fg), без иллюстрации.',
            'Непрочитанное — заливка surface2, кольцо border и точка accent-pink 8 в кольце 12, как в F8: при открытии центра точки пульсируют 2 раза (F11: кольцо scale 1 → 1.6, opacity .5 → .15, 0.9s), затем стоят; при reduced motion пульса нет. Прочитанное — surface и кольцо surface3, слот точки остаётся. Центр читает всё, что показал, на самом устройстве, без задержки: точки на карточках и на колокольчике гаснут, когда центр закрывается, — пока он открыт, видно, что пришло нового. Пока есть непрочитанное, на колокольчике шапки точка (K1).',
          ],
        },
        {
          t: 'Объявление провайдера',
          items: [
            'Одна карточка на провайдера: заголовок — имя провайдера, как в списке K10, одной строкой с многоточием (F7); оно и помечает текст как провайдерский — своих сообщений у приложения в центре нет. Тело — текст объявления, футер — время, когда этот текст пришёл (code-s muted-fg: относительно до 7 дней, потом дата). Действия (cta) нет.',
            'Текст простой, без разметки и без своих переводов строки: переносится по ширине целиком, без многоточия и без прокрутки внутри карточки. Ссылка живая, только если ведёт на хост самой подписки, её support-url или profile-web-page-url: размером текста, accent-blue, подчёркнута 1px с отступом 3, как ссылка F1, нажатие открывает браузер. Любая другая ссылка — обычный текст тела.',
            'Новый ответ подписки заменяет текст: изменившийся текст снова непрочитан и встаёт наверх, тот же — остаётся как был. × убирает карточку до следующего, другого текста. Удалена подписка — уходит и карточка.',
          ],
        },
        {
          t: `Бюджет — ${ANNOUNCE_BUDGET} символов`,
          items: [
            `Объявление длиннее ${ANNOUNCE_BUDGET} символов обрезается при чтении подписки. Карточка переносит текст целиком по доступной ширине: кириллица и латиница на 300 символов — 7 строк в 334 телефона и 5 в 480 desktop.`,
            `Иероглифы шире: ${ANNOUNCE_BUDGET} знаков китайского — 14 строк телефона. Когда карточки не помещаются по высоте, прокручивается всё тело дровера; внутри карточки прокрутки нет.`,
          ],
        },
        {
          t: 'Переключатели в Настройках',
          items: [
            'Секция «Announcements» (settings.announcementsSection): строка на каждого провайдера с подпиской — имя провайдера и тумблер F3, включён по умолчанию; своих серверов (My own servers) тут нет — объявлений у них не бывает. Нет подписок — нет и секции.',
            'Desktop: под строками General (NS1, NP1), через 24 — overline и строки 40 без зазора, тумблер у правого края колонки контролов 360. Телефон: блок F19 сразу после INTERFACE, строки 48; нажатие по всей строке переключает.',
            'Выключенный провайдер пропадает из центра и не зажигает точку колокольчика; включён снова — его текущее объявление возвращается таким, каким было, прочитанным или нет.',
          ],
        },
      ]}
    />
  </Spec>
);

Object.assign(window, {
  ANNOUNCE_BUDGET,
  ANNOUNCEMENTS,
  ANNOUNCEMENT_SWITCHES,
  AnnouncementCard,
  NotificationCentre,
  NotificationsDrawer,
  AnnouncementSwitches,
  PhoneAnnouncementSwitches,
});
