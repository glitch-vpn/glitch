// Area: onboarding | OM27–OM29, OS5–OS7 · Opening saved data before Home (#61, lost-key).

const savedData = {
  waiting: { title: 'System keychain not responding', action: 'again' },
  locked: { title: 'Saved data unavailable on this device' },
};
const startOverLabel = 'Start over';
const windowsRecoveryHint = 'If your Windows password was reset, changing it back may restore access.';

function SavedDataScreen({ desktop = false, waiting = false, recovery = false, confirm = false }) {
  const reason = waiting ? savedData.waiting : { ...savedData.locked, action: recovery ? 'again' : 'startOver', body: desktop && windowsRecoveryHint };
  return (
    <div style={FILL}>
      {desktop ? <WinHeader rail={false} blocked /> : <IosStatusBar plate="var(--bg)" />}
      <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 16, padding: 16 }}>
        <Icon name="lock" size={32} color="var(--muted-fg)" />
        <WaitingState layout={desktop ? 'desktop' : 'mobile'} reason={reason} words={{ startOver: startOverLabel }}
          focus={recovery} primaryFirst={recovery} second={recovery ? startOverLabel : null} />
      </div>
      {confirm && (
        <div style={desktop ? DESKTOP_DIALOG_BOX : MOBILE_OVERLAY_BOX}>
          <Dialog desktop={desktop} focus={desktop ? 'cancel' : null} icon="delete_forever" title="Start over?"
            body="All Glitch data on this device will be deleted, including subscriptions, servers, rules and settings."
            verb="Delete data" />
        </div>
      )}
    </div>
  );
}

Object.assign(XP.screens, {
  OM27: () => <SavedDataScreen waiting />,
  OM28: () => <SavedDataScreen />,
  OM29: () => <SavedDataScreen confirm />,
  OS5: () => <SavedDataScreen desktop waiting />,
  OS6: () => <SavedDataScreen desktop recovery />,
  OS7: () => <SavedDataScreen desktop confirm />,
});
