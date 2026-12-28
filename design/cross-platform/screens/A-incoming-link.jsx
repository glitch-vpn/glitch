// Area: add | AM45–AM50, AP18–AP19, TV209–TV210 · A link from another app while a panel holds work.

const LINK_QUESTION = {
  input: 'Open the link? Your input will be lost',
  run: 'Open the link? Diagnostics will stop',
  report: 'Open the link? The report will be lost',
  previous: 'Open the link? The previous one will not be added',
  transfer: 'Open the link? The TV connection will end',
  received: 'Open the link? The received config will be lost',
  question: 'Open this link?',
};

function IncomingLink({ reason, desktop = false, children }) {
  return (
    <div style={FILL}>
      {children}
      <div style={desktop ? DESKTOP_TOAST_BOX : MOBILE_TOAST_BOX}>
        <Toast title={LINK_QUESTION[reason]} action="Open" width={desktop ? undefined : MOBILE_TOAST_WIDTH} />
      </div>
    </div>
  );
}

function LinkDuringDiagnostics({ desktop = false, done = false }) {
  const wizard = (
    <DiagnosticsWizard container={desktop ? 'drawer' : 'sheet'} step={done ? 'done' : 'run'} provider="My own servers"
      rows={sampleRun({ count: 2, done: done ? 2 : 0 })} left="0:10" />
  );
  return (
    <IncomingLink reason={done ? 'report' : 'run'} desktop={desktop}>
      {desktop ? <AdvancedServerHome groups={TABLE_GROUPS} drawer={wizard} /> : <MobileServerHome sheet={wizard} />}
    </IncomingLink>
  );
}

// Open alone holds the D-pad. The Add in the band regains focus on Back.
function TvLinkDuringAdd({ received = false }) {
  const toast = (
    <TvToastLayer>
      <Toast remote title={received ? LINK_QUESTION.received : LINK_QUESTION.previous} action="Open" />
    </TvToastLayer>
  );
  return (
    <TvScreen back="Home" title={ADD_TITLE} main actions={<BtnSecondary label="Add" icon="add" />} overlay={toast}>
      <LinkConfirm kind={received ? 'server' : 'subscription'} server={received ? TV_RECEIVED_AWG : undefined}
        height="auto" controls={false} fingerprint={false} action={false} />
    </TvScreen>
  );
}

Object.assign(XP.screens, {
  AM45: () => (
    <IncomingLink reason="input">
      <MobileServerHome sheet={<RuleSheet type="domain" value="example.org" outcome="proxy" />} />
    </IncomingLink>
  ),
  AM46: () => <LinkDuringDiagnostics />,
  AM47: () => <LinkDuringDiagnostics done />,
  AM48: () => (
    <IncomingLink reason="previous">
      <MobileHome sheet={<Sheet title={ADD_TITLE} icon="vpn_lock" close={false}><LinkConfirm kind="subscription" /></Sheet>} />
    </IncomingLink>
  ),
  AM49: () => (
    <IncomingLink reason="transfer">
      <MobileServerHome sheet={<SendToTv container="sheet" step="choose" selected="router" />} />
    </IncomingLink>
  ),
  AM50: () => (
    <IncomingLink reason="question">
      <PhoneAdvanced selected="work" rules={WORK_RULES} filters={ruleFilters(WORK_RULES)} dialog={<DeleteGroupDialog />} />
    </IncomingLink>
  ),
  AP18: () => (
    <IncomingLink reason="input" desktop>
      <AdvancedServerHome groups={TABLE_GROUPS} drawer={<RuleDrawer type="domain" value="example.org" outcome="proxy" />} />
    </IncomingLink>
  ),
  AP19: () => <LinkDuringDiagnostics desktop />,
  TV209: () => <TvLinkDuringAdd received />,
  TV210: () => <TvLinkDuringAdd />,
});
