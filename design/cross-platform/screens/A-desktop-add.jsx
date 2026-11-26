// Area: add | AS0–AS7, AS13, AS16, AP0–AP3, AP5, AP6, AP11 · Adding a config on the desktop, simple and advanced: the empty home,
// then the stepper's steps (K7) in the F12 drawer over the body, with no QR. AS7 is step 2.2 being closed: the F13
// exit dialog over the container. AS13 and AP11 are step 3.1, the first fetch failed; AS16 is step 3.1 being closed.
// The titles and the exit's work are system/add-shared.jsx's.

function DesktopDrawer({ step, formats }) {
  return (
    <RightDrawer title={titleFor(step)}>
      <AddConfigStepper step={step} qr={false} formats={formats} width="100%" height="100%" />
    </RightDrawer>
  );
}

function SimpleStep({ step, formats = 'collapsed', closing = false }) {
  return <SimpleHome drawer={<DesktopDrawer step={step} formats={formats} />} dialog={closing ? <ExitDialog desktop work={exitWorkFor(step)} /> : null} />;
}

function AdvancedStep({ step, formats = 'collapsed' }) {
  return <AdvancedHome drawer={<DesktopDrawer step={step} formats={formats} />} />;
}

Object.assign(XP.screens, {
  AS0: () => <SimpleHome />,
  AS1: () => <SimpleStep step="1" formats="open" />,
  AS2: () => <SimpleStep step="2.1" />,
  AS3: () => <SimpleStep step="2.2" />,
  AS4: () => <SimpleStep step="2.3" />,
  AS5: () => <SimpleStep step="3" />,
  AS6: () => <SimpleStep step="4" />,
  AS7: () => <SimpleStep step="2.2" closing />,
  AS13: () => <SimpleStep step="3.1" />,
  AS16: () => <SimpleStep step="3.1" closing />,

  AP0: () => <AdvancedHome />,
  AP1: () => <AdvancedStep step="1" formats="open" />,
  AP2: () => <AdvancedStep step="2.1" />,
  AP3: () => <AdvancedStep step="2.2" />,
  AP5: () => <AdvancedStep step="3" />,
  AP6: () => <AdvancedStep step="4" />,
  AP11: () => <AdvancedStep step="3.1" />,
});
