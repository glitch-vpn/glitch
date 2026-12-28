// Area: settings | NM88–NM92, NM94–NM97, NP53–NP57, NP59–NP61 · Routing groups, import and export.

const RECORDS_ONLY = {
  name: 'Home',
  facts: [
    ['Custom DNS records', '1', true],
    ['Applies to', 'All servers'],
    ['Priority', String(ROUTING_GROUPS.length + 1)],
  ],
  records: [{ type: 'DNS', value: 'nas.home.example', addresses: ['192.168.1.9', 'fd00::9'] }],
  rules: [],
};

function FileGroup({ desktop = false, summary = false, end = false, taken = false, refused = false, file = FILE_PROFILE }) {
  const form = refused ? {} : { file, source: 'file', name: file.name, nameState: taken ? 'error' : 'filled', summary, end };
  const panel = <NewGroup container={desktop ? 'drawer' : 'sheet'} {...form} />;
  const toast = refused && <Toast title="Profile refused" width={desktop ? undefined : MOBILE_TOAST_WIDTH} />;
  return desktop ? (
    <SettingsWindow advanced tab="routing" drawer={panel} toast={toast}>
      <AdvancedRoutingTab />
    </SettingsWindow>
  ) : <PhoneAdvanced sheet={panel} toast={toast} />;
}

function GroupExport({ desktop = false, empty = false, onlyTargets = false }) {
  const rows = empty ? [] : onlyTargets ? PHONE_NAMED_RULES.filter(row => row.outcome === 'route') : PHONE_NAMED_RULES;
  const filters = ruleFilters(rows);
  const warning = empty ? 'No rules' : onlyTargets ? EXPORT_OMISSIONS : null;
  const toast = warning && <Toast title={warning} width={desktop ? undefined : MOBILE_TOAST_WIDTH} />;
  const dialog = !warning && <ExportGroupDialog desktop={desktop} count={rows.filter(row => row.outcome === 'route').length} />;
  return desktop ? (
    <SettingsWindow advanced tab="routing" dialog={dialog} toast={toast}>
      <AdvancedRoutingTab selected="work" rows={rows} filters={filters} geoFiles="Not downloaded yet" />
    </SettingsWindow>
  ) : <PhoneAdvanced selected="work" scrolled={dialog ? 40 : false} rules={rows} filters={filters} geoFiles="Not downloaded yet" dialog={dialog} toast={toast} />;
}

Object.assign(XP.screens, {
  NM97: () => <FileGroup file={RECORDS_ONLY} />,
  NM88: () => <FileGroup />,
  NM96: () => <FileGroup summary />,
  NM89: () => <FileGroup end />,
  NM90: () => <GroupExport />,
  NM91: () => <GroupExport onlyTargets />,
  NM92: () => <GroupExport empty />,
  NM94: () => <FileGroup taken file={FILE_WITH_OMISSIONS} />,
  NM95: () => <FileGroup refused />,
  NP61: () => <FileGroup desktop file={RECORDS_ONLY} />,
  NP53: () => <FileGroup desktop />,
  NP54: () => <FileGroup desktop end />,
  NP55: () => <GroupExport desktop />,
  NP56: () => <GroupExport desktop onlyTargets />,
  NP57: () => <GroupExport desktop empty />,
  NP59: () => <FileGroup desktop taken file={FILE_WITH_OMISSIONS} />,
  NP60: () => <FileGroup desktop refused />,
});
