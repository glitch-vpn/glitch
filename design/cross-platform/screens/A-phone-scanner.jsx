// Area: add | AM8, AM9, AM19, AM32 · The «Scan QR code» sheet, phone only (B-0024, B-0473): the camera reading, a code that is
// not Glitch's, the camera denied or unavailable. A TV's code read here is in screens/A-phone-send-to-tv.jsx.

// The one scanner (F20's QrScanSheet), opened by the home's top-bar QR: a config or a subscription goes on to Add
// configuration's confirmation, a TV's code to Send to TV or Receive from TV connected, a routing profile to its
// import; anything else reads «Not a Glitch code» under the camera, which keeps reading.
const NOT_GLITCH = 'Not a Glitch code';
const scanHome = (scanner) => <MobileServerHome sheet={<QrScanSheet {...scanner} />} />;

Object.assign(XP.screens, {
  AM8: () => scanHome({}),
  AM32: () => scanHome({ message: NOT_GLITCH }),
  AM9: () => scanHome({ camera: 'denied' }),
  AM19: () => scanHome({ camera: 'unavailable' }),
});
