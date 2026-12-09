// Area: info | K25 · A record's details: the column beside the advanced table and the phone's sheet, a log's fields and a
// connection's. Its rules: K25-record-details.rules.md.

// ── K25: the record's details ──

const DETAIL_LABEL_COLUMN = 96;
const DETAIL_VALUE = { ...T.code, color: 'var(--fg)' };

// A field: the label in label-s muted-fg in a 96 column, 8, the value in code 14/20 on one line. `stacked`
// puts the value under its label, 4 apart, wrapping freely (the log message). A value of several lines (a
// chain's hops) keeps its label on its first line.
function DetailField({ label, stacked = false, children }) {
  if (stacked) {
    return (
      <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
        <span style={{ ...INFO_LABEL, height: 20, display: 'flex', alignItems: 'center' }}>{label}</span>
        <span style={{ ...DETAIL_VALUE, overflowWrap: 'anywhere' }}>{children}</span>
      </div>
    );
  }
  return (
    <div style={{ minHeight: 20, display: 'flex', alignItems: 'flex-start', gap: 8, minWidth: 0 }}>
      <span style={{ ...INFO_LABEL, width: DETAIL_LABEL_COLUMN, flexShrink: 0, height: 20, display: 'flex', alignItems: 'center' }}>{label}</span>
      <div style={{ flex: 1, minWidth: 0, minHeight: 20, display: 'flex', alignItems: 'center' }}>{children}</div>
    </div>
  );
}

const detailValue = (text, color = 'var(--fg)') => <span style={{ ...DETAIL_VALUE, color, ...INFO_ONE_LINE }}>{text}</span>;

// The record's name: a log by its time, a connection by its host. The column's header sets it in code 14/20
// on one line; the sheet keeps F6's title role, which wraps to two lines and is never cut.
const columnTitle = (text) => <span style={{ ...DETAIL_VALUE, ...INFO_ONE_LINE, display: 'block' }}>{text}</span>;
const sheetTitle = (text) => <span style={{ overflowWrap: 'anywhere' }}>{text}</span>;

const copyAction = (copied, block) => <BtnSecondary size={block ? 'regular' : 'compact'} block={block} icon="copy" label="Copy JSON" copied={copied} />;

// The containers of the same fields. column (advanced): padding 16, gap 12; the header 32 — the record's
// name and the F1 icon-btn × at the right; the fields 12 apart; «Copy JSON», an F1 secondary compact, pinned
// at the bottom. sheet (phone): the F6 sheet without ×, the name as its title, the fields in its body and
// «Copy JSON» a full-width F1 secondary as its footer. drawer (the simple window, B-0632, a proposal; the tablet, K36):
// the F12 drawer over the page, the sheet's arrangement at the desktop's sizes — the name as F12's title, wrapping to
// two lines and never cut, ×, the fields in its body, «Copy JSON» a full-width F1 secondary 32 as its footer.
// `copied`: the second after a copy.
function RecordDetails({ title, container = 'column', copied = false, children }) {
  const fields = <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>{children}</div>;
  if (container === 'drawer') {
    return (
      <RightDrawer title={sheetTitle(title)} footer={copyAction(copied, true)}>
        {fields}
      </RightDrawer>
    );
  }
  if (container === 'sheet') {
    return (
      <Sheet title={sheetTitle(title)} close={false} footer={copyAction(copied, true)}>
        {fields}
      </Sheet>
    );
  }
  return (
    <div style={{ width: DETAILS_COLUMN, height: '100%', flexShrink: 0, boxSizing: 'border-box', padding: 16, boxShadow: 'inset 1px 0 0 0 var(--border)', display: 'flex', flexDirection: 'column', gap: 12, minHeight: 0 }}>
      <div style={{ height: 32, display: 'flex', alignItems: 'center', gap: 8, flexShrink: 0 }}>
        <div style={{ flex: 1, minWidth: 0 }}>{columnTitle(title)}</div>
        <IconBtn icon="close" />
      </div>
      <div style={{ flex: 1, minHeight: 0, overflowX: 'hidden', overflowY: 'auto', scrollbarWidth: 'thin' }}>{fields}</div>
      <div style={{ display: 'flex', flexShrink: 0 }}>{copyAction(copied, false)}</div>
    </div>
  );
}

// A log: named by its time; the level in its colour, the component, the whole message.
function LogDetails({ log = SAMPLE_LOGS[4], container, copied }) {
  return (
    <RecordDetails title={log.time} container={container} copied={copied}>
      <DetailField label="Level">{detailValue(log.level, LEVEL_COLOR[log.level])}</DetailField>
      <DetailField label="Component">{detailValue(log.component)}</DetailField>
      <DetailField label="Message" stacked>
        {log.message}
      </DetailField>
    </RecordDetails>
  );
}

// host:port, IPv6 in brackets, as the core writes it → the host and the port.
function splitAddress(address) {
  const at = address.lastIndexOf(':');
  return { host: address.slice(0, at).replace(/^\[|\]$/g, ''), port: address.slice(at + 1) };
}

const ENGINE_NAME = { mihomo: 'Mihomo', xray: 'Xray-Core' };

// A connection: named by its host; the port, network, source, inbound, the outbound in its colour or its
// named target, the engine, the time and the rule. Xray-Core reports no rule: the rule's line says so in
// body-s muted-fg.
function ConnectionDetails({ connection = SAMPLE_CONNECTIONS[0], engine = 'mihomo', container, copied }) {
  const c = connection;
  const { host, port } = splitAddress(c.host);
  return (
    <RecordDetails title={host} container={container} copied={copied}>
      <DetailField label="Port">{detailValue(port)}</DetailField>
      <DetailField label="Network">{detailValue(c.network)}</DetailField>
      <DetailField label="Source">{detailValue(c.source)}</DetailField>
      <DetailField label="Inbound">{detailValue(c.inbound)}</DetailField>
      <DetailField label="Outbound">{c.target ? <NamedOutbound target={c.target} text={T.code} stacked /> : detailValue(c.outbound, outcomeColor(c.outbound))}</DetailField>
      <DetailField label="Engine">{detailValue(ENGINE_NAME[engine])}</DetailField>
      <DetailField label="Time">{detailValue(c.time)}</DetailField>
      <DetailField label="Rule">{engine === 'mihomo' ? detailValue(c.rule) : <span style={{ ...INFO_NOTE, ...INFO_ONE_LINE }}>{`Not reported by ${ENGINE_NAME[engine]}`}</span>}</DetailField>
    </RecordDetails>
  );
}

XP.specs.K25 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="the advanced column — a log record, 344">
        <Stage platform="desktop" width={DETAILS_COLUMN} height={506}><LogDetails /></Stage>
      </Specimen>
      <Specimen caption="a route · Mihomo — the rule">
        <Stage platform="desktop" width={DETAILS_COLUMN} height={506}><ConnectionDetails /></Stage>
      </Specimen>
      <Specimen caption="a route · Xray-Core — a note in the rule's place; the JSON copied">
        <Stage platform="desktop" width={DETAILS_COLUMN} height={506}><ConnectionDetails engine="xray" copied /></Stage>
      </Specimen>
      <Specimen caption="a route · the outcome — a chain of three: the servers one per line with a number, the exit always visible">
        <Stage platform="desktop" width={DETAILS_COLUMN} height={506}><ConnectionDetails connection={SAMPLE_CONNECTIONS[8]} /></Stage>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="the phone's F6 sheet, no × — a log record">
        <Stage width={390} height={480}><LogDetails log={SAMPLE_LOGS[10]} container="sheet" /></Stage>
      </Specimen>
      <Specimen caption="the phone's sheet — a route · Xray-Core">
        <Stage width={390} height={480}><ConnectionDetails container="sheet" engine="xray" /></Stage>
      </Specimen>
      <Specimen caption="the sheet — an IPv6 host: the title in F6's title role, with no ellipsis">
        <Stage width={390} height={480}><ConnectionDetails connection={SAMPLE_CONNECTIONS[1]} container="sheet" engine="xray" /></Stage>
      </Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K25-record-details.rules.md')} />
  </Spec>
);

Object.assign(window, {
  DetailField,
  RecordDetails,
  LogDetails,
  ConnectionDetails,
});
