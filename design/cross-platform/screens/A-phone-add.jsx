// Area: add | AM0–AM7, AM15, AM18, AM35 · Adding a config on the phone: the empty home, then the stepper's steps (K7) in the F6 sheet
// without ×, capped at 675 — 80 % of the 844 screen, not of the box under the status bar. AM7 is step 2.2 being
// closed: the F13 exit dialog over the container. AM15 is step 3.1, the first fetch failed; AM18 is step 3.1 being
// closed. The titles and the exit's work are system/add-shared.jsx's.

function MobileStep({ step, closing = false }) {
  return (
    <MobileHome
      sheet={
        <Sheet title={titleFor(step)} icon="vpn_lock" close={false} maxHeight={PHONE_SHEET_MAX}>
          <AddConfigStepper step={step} width="100%" />
        </Sheet>
      }
      dialog={closing ? <ExitDialog work={exitWorkFor(step)} /> : null}
    />
  );
}

// AM35 a small phone at text size 2.0, the caret in the field: the header has scrolled away, the handle stays (F6, #909).
const TypingOnSmallPhone = () => (
  <SmallPhone keyboard>
    <MobileHome
      sheet={
        <Sheet title={titleFor('2.2')} icon="vpn_lock" close={false} maxHeight="100%" short scrolled>
          <AddConfigStepper step="2.2" width="100%" height={0} maxHeight="none" value="https://spellbox.io/sub/8f3a" typing />
        </Sheet>
      }
    />
  </SmallPhone>
);

Object.assign(XP.screens, {
  AM0: () => <MobileHome />,
  AM1: () => <MobileStep step="1" />,
  AM2: () => <MobileStep step="2.1" />,
  AM3: () => <MobileStep step="2.2" />,
  AM4: () => <MobileStep step="2.3" />,
  AM5: () => <MobileStep step="3" />,
  AM6: () => <MobileStep step="4" />,
  AM7: () => <MobileStep step="2.2" closing />,
  AM15: () => <MobileStep step="3.1" />,
  AM18: () => <MobileStep step="3.1" closing />,
  AM35: () => <TypingOnSmallPhone />,
});
