// Area: link | DM6–DM11 · Receive from TV on the phone (K38, B-0473): Settings › About opens it in the F6 sheet over the settings
// page — the address and the code, receiving from a named TV and a nameless one, then what came: a diagnostics
// report, logs. The TV's end is TV29, TV30, TV33 (K34).

const PhoneReceive = (receive) => <MobileSettings {...ABOUT_CUT} sheet={<ReceiveFromTv container="sheet" {...receive} />} />;

Object.assign(XP.screens, {
  DM6: () => <PhoneReceive step="form" form={EMPTY_FORM} connect="disabled" />,
  DM7: () => <PhoneReceive step="receiving" />,
  DM11: () => <PhoneReceive step="receiving" tv={NAMELESS_TV} />,
  DM8: () => <PhoneReceive step="report" />,
  DM9: () => <PhoneReceive step="logs" />,
});
