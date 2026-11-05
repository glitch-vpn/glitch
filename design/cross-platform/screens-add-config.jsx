// Cross-platform app — Add Config flow screens (AS* simple, AP* advanced, AM* mobile).
// The empty homes AS0 / AP0 / AM0 are registered by kit-shell.jsx; this file adds the steps on top
// of them, each in a UI-kit container. Desktop, both modes: the F12 drawer over the body, with no QR.
// Mobile: the F6 sheet without ×, capped at 675 — 80 % of the 844 screen, not of the box under the
// status bar. AS7 / AM7 are step 2.2 being closed: the F13 exit dialog over the container. AS13, AP11
// and AM15 are step 3.1, the first fetch failed; AS16 / AM18 are step 3.1 being closed.

const ADDED_TITLE = 'Subscription added';
const ADD_TITLE = 'Add configuration';

const titleFor = (step) => (step === '4' ? ADDED_TITLE : ADD_TITLE);

function DesktopDrawer({ step, formats }) {
  return (
    <RightDrawer title={titleFor(step)}>
      <AddConfigStepper step={step} qr={false} formats={formats} width="100%" height="100%" />
    </RightDrawer>
  );
}

const exitWorkFor = (step) => (step === '3.1' ? 'failed' : 'checked');

function SimpleStep({ step, formats = 'collapsed', closing = false }) {
  return <SimpleHome drawer={<DesktopDrawer step={step} formats={formats} />} dialog={closing ? <ExitDialog desktop work={exitWorkFor(step)} /> : null} />;
}

function AdvancedStep({ step, formats = 'collapsed' }) {
  return <AdvancedHome drawer={<DesktopDrawer step={step} formats={formats} />} />;
}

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

Object.assign(XP.screens, {
  AS1: () => <SimpleStep step="1" formats="open" />,
  AS2: () => <SimpleStep step="2.1" />,
  AS3: () => <SimpleStep step="2.2" />,
  AS4: () => <SimpleStep step="2.3" />,
  AS5: () => <SimpleStep step="3" />,
  AS6: () => <SimpleStep step="4" />,
  AS7: () => <SimpleStep step="2.2" closing />,
  AS13: () => <SimpleStep step="3.1" />,
  AS16: () => <SimpleStep step="3.1" closing />,

  AP1: () => <AdvancedStep step="1" formats="open" />,
  AP2: () => <AdvancedStep step="2.1" />,
  AP3: () => <AdvancedStep step="2.2" />,
  AP5: () => <AdvancedStep step="3" />,
  AP6: () => <AdvancedStep step="4" />,
  AP11: () => <AdvancedStep step="3.1" />,

  AM1: () => <MobileStep step="1" />,
  AM2: () => <MobileStep step="2.1" />,
  AM3: () => <MobileStep step="2.2" />,
  AM4: () => <MobileStep step="2.3" />,
  AM5: () => <MobileStep step="3" />,
  AM6: () => <MobileStep step="4" />,
  AM7: () => <MobileStep step="2.2" closing />,
  AM15: () => <MobileStep step="3.1" />,
  AM18: () => <MobileStep step="3.1" closing />,
});
