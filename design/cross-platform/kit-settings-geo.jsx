// Cross-platform app — K17, geo files: the Geo files row that expands in place and a geodat's states.

// ── K17: geo files ──

const GEO_FILES = {
  geoip: { name: 'Geoip.dat', url: 'https://github.com/v2fly/geoip/releases/latest/download/geoip.dat' },
  geosite: { name: 'Geosite.dat', url: 'https://github.com/v2fly/domain-list-community/releases/latest/download/dlc.dat' },
};

const META_LINE = { display: 'flex', alignItems: 'center', gap: 12, minHeight: 16 };

// The line under the URL: what the file is doing on the left in body-s, its size on the right in code-s.
// state: missing | loaded | downloading | failed.
// The bar's 4 line is reserved in every state, so the status line does not move when a download starts
// or ends.
function GeodatStatus({ state, updated = '02.08.2026 14:01', size = '32 MB', done = 12, total = 32 }) {
  const text = {
    missing: { words: 'Not downloaded yet', style: SET_DESCRIPTION },
    loaded: { words: `Updated ${updated}`, style: SET_DESCRIPTION },
    downloading: { words: 'Downloading…', style: SET_DESCRIPTION },
    failed: { words: 'The geo database could not be downloaded', style: SET_DANGER },
  }[state];
  const amount = { loaded: size, downloading: `${done} MB / ${total} MB` }[state];
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
      <div style={{ height: 4, borderRadius: 999, background: state === 'downloading' ? 'var(--surface3)' : 'transparent', overflow: 'hidden' }}>
        {state === 'downloading' && (
          <div style={{ width: `${(done / total) * 100}%`, height: '100%', borderRadius: 999, background: 'var(--accent-green)' }} />
        )}
      </div>
      <div style={META_LINE}>
        <span style={{ ...text.style, flex: 1, ...ONE_LINE }}>{text.words}</span>
        {amount && <span style={{ ...T.codeS, color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{amount}</span>}
      </div>
    </div>
  );
}

// geodat-settings, with no card of its own: a header line — the file's name in row-title and the refresh,
// an F1 ghost icon-btn (reset; 28 on the desktop, 32 on the phone) at the right edge that turns into its
// loader while the file downloads; 8 under it the URL in the F2 config field across the full width,
// wrapping over as many 20 lines as the address needs and never cut (no message line, the status takes
// its place); then the status line. It stands in the Geo files row's opened content, on the desktop page
// and in the phone's F19 row alike. `builtIn`: no address was set — the user's group with its field
// emptied, or a provider's group whose profile names none — so the file comes from the built-in address:
// the field is empty and shows that address as its placeholder, muted-fg, wrapped at its tokens like a
// value.
function Geodat({ file = 'geoip', state = 'missing', builtIn = false, ...status }) {
  const { name, url } = GEO_FILES[file];
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
      <div style={{ minHeight: 'var(--icon-btn)', display: 'flex', alignItems: 'center', gap: 12 }}>
        <span style={{ ...SET_LABEL, flex: 1, ...ONE_LINE }}>{name}</span>
        <span title="Refresh" style={{ display: 'flex' }}>
          <IconBtn icon="reset" state={state === 'downloading' ? 'loading' : 'calm'} />
        </span>
      </div>
      {builtIn ? (
        <Field type="config" value="" placeholder={breakAtTokens(url)} messageLine={false} />
      ) : (
        <Field type="config" value={url} messageLine={false} />
      )}
      <GeodatStatus state={state} {...status} />
    </div>
  );
}

const GEO_FILES_ROW = { icon: 'public', title: 'Geo files' };

// Geo files (advanced and the phone): a row of the selected group's section that expands in place (⌄,
// ⌃ opened). Desktop: K16's DisclosureRow; opened, its content follows under it with no card, inset to
// the label (40) — geoip over geosite 24 apart. Phone (`phone`): a tall F19 row of the group's block
// holding the two geodats 24 apart.
function GeoFilesRow({ kind = 'collapsed', geoip = 'loaded', geosite = 'downloading', phone = false }) {
  const open = kind === 'expanded';
  const files = (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24, minWidth: 0 }}>
      <Geodat file="geoip" state={geoip} />
      <Geodat file="geosite" state={geosite} />
    </div>
  );
  if (phone) {
    return (
      <SettingsGroupRow icon={GEO_FILES_ROW.icon} label={GEO_FILES_ROW.title} trail={open ? 'expanded' : 'collapsed'}>
        {open ? files : null}
      </SettingsGroupRow>
    );
  }
  return (
    <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
      <DisclosureRow icon={GEO_FILES_ROW.icon} title={GEO_FILES_ROW.title} kind={kind} />
      {open && (
        <div style={{ padding: '8px 12px 8px 44px', display: 'flex', flexDirection: 'column', minWidth: 0 }}>
          {files}
        </div>
      )}
    </div>
  );
}

const GEO_STATES = ['missing', 'loaded', 'downloading', 'failed'];
const GEO_CAPTION = { missing: 'не скачан', loaded: 'загружен', downloading: 'скачивается', failed: 'не скачался' };

XP.specs.K17 = () => (
  <Spec>
    <SpecGrid
      columns={GEO_STATES.map((s) => GEO_CAPTION[s])}
      labelWidth={96}
      align="start"
      gap="16px 24px"
      rows={[
        { label: 'desktop', cells: GEO_STATES.map((s) => <Stage platform="desktop" width={360} padding={16}><Geodat state={s} /></Stage>) },
        { label: 'phone', cells: GEO_STATES.map((s) => <Stage width={360} padding={12} style={SET_SURFACE}><Geodat state={s} /></Stage>) },
        {
          label: 'встроенный адрес · desktop',
          cells: GEO_STATES.map((s) => <Stage platform="desktop" width={360} padding={16}><Geodat state={s} builtIn /></Stage>),
        },
      ]}
    />
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Geo files, desktop advanced — строка раскрыта: geoip загружен, geosite скачивается; без карточки">
        {desktopStageFor(ROUTING_RIGHT_ADVANCED + 32, (
          <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
            <SplitTunnelingLink />
            <GeoFilesRow kind="expanded" />
          </div>
        ))}
      </Specimen>
      <Specimen caption="Geo files, телефон — строки блока F19: Split tunneling, Geo files раскрыта (две geodat в высокой строке)">
        {stageFor(PHONE_COLUMN + 32, (
          <SettingsGroup>
            <SplitTunnelingLink phone />
            <GeoFilesRow kind="expanded" phone />
          </SettingsGroup>
        ))}
      </Specimen>
    </div>
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Состав',
          items: [
            'Шапка файла: имя файла row-title слева, «Обновить» — F1 ghost icon-btn с reset у правого края (28 на десктопе, 32 на телефоне); пока файл скачивается, вместо иконки лоадер F1 (3 полосы). Своей карточки у файла нет.',
            'Под шапкой через 8 URL — поле F2 config в code 14/20 во всю ширину: адрес переносится на столько строк по 20, сколько ему нужно (32, 52, 72…), и никогда не обрезается — прокручивать поле не нужно. Строки сообщения нет — её место занимает строка статуса.',
            'Desktop — строка Geo files в списке группы рядом со Split tunneling (строки 40 без зазора); раскрыта — под ней без карточки, с отступом до подписи (44): geoip над geosite через 24, каждый — шапка, поле, статус. Телефон — Split tunneling и Geo files — строки одного блока F19; раскрытая Geo files — высокая строка, в ней обе geodat через 24.',
          ],
        },
        {
          t: 'Статус',
          items: [
            'Не скачан — «Not downloaded yet», body-s muted-fg. Загружен — «Updated 02.08.2026 14:01» и размер «32 MB» code-s справа.',
            'Скачивается — полоса 4 (дорожка surface3, заливка accent-green), под ней «Downloading…» и «12 MB / 32 MB» code-s справа. Место полосы оставлено во всех состояниях, поэтому строка статуса не сдвигается, когда загрузка начинается или кончается.',
            'Не скачался — причина из geo.refresh.* в danger, одной строкой.',
          ],
        },
        {
          t: 'Встроенный адрес',
          items: [
            'Адрес не задан — пользователь очистил поле своей группы, или профиль провайдера его не назвал: файл качается со встроенного адреса. Поле тогда пустое, а встроенный адрес стоит в нём плейсхолдером — muted-fg, тем же code 14/20, с переносом по токенам, как значение. Значение в fg — адрес, который кто-то задал; плейсхолдер — запасной.',
            'Больше ничего его не отмечает: ни подписи, ни тега — плейсхолдер и есть отметка. Строка статуса и «Обновить» работают как обычно и качают со встроенного адреса.',
            'Ввод заменяет плейсхолдер; очищенное поле снова показывает встроенный адрес. Поле пустое — не ошибка: строки сообщения нет, кольцо strong-muted.',
          ],
        },
        {
          t: 'Где',
          items: [
            'Geo files — только advanced и телефон; на simple её нет. Ждать ли Wi-Fi для фоновых загрузок — общая настройка приложения, не здесь: только на телефоне, в CONNECTION (K15); desktop качает в фоне в любой сети.',
            'Одна и та же строка свёрнута и раскрыта: раскрытие сдвигает строки ниже, но не перестраивает ряд (NP3, NP8).',
            'Карточек в карточках нет: на телефоне содержимое — внутри строки блока F19, на десктопе — на странице под строкой.',
          ],
        },
      ]}
    />
  </Spec>
);

Object.assign(window, {
  GEO_FILES,
  GeodatStatus,
  Geodat,
  GeoFilesRow,
});
