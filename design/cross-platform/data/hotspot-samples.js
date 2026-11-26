// Area: notify | H · The Wi-Fi hotspot's samples: the network as first started, a long name and an edited one, and the devices on
// it, a blocked one among them. Made up.

// The network as first started: the name is «Glitch» and four characters, so two computers differ; the password
// is 12 lower-case letters and digits without look-alikes (0 o, 1 l), so it is typed on a TV's on-screen keyboard.
const HOTSPOT_NETWORK = { name: 'Glitch 7F3A', password: 'k7rm2xqp9vtd', mask: '********', longName: 'Glitch hotspot, living room TV 2', edited: 'Glitch living room' };

// The devices: the host name and the address from the lease, the MAC Windows reports. A blocked device stays listed
// after the others, whether it is on the network or not: the block list is kept.
const HOTSPOT_DEVICES = [
  { name: 'LivingRoom-TV', ip: '192.168.137.12', mac: '5c:e8:83:4a:21:0f' },
  { name: 'PS5-0A3C', ip: '192.168.137.47', mac: '78:c8:81:0a:3c:91' },
  { name: null, ip: '192.168.137.88', mac: '3a:1f:9e:d2:44:07' },
  { name: 'Galaxy-S21', mac: 'a4:6c:f1:9b:02:5e', blocked: true },
];
const HOTSPOT_BLOCKED = HOTSPOT_DEVICES.filter((d) => d.blocked);

Object.assign(window, {
  HOTSPOT_NETWORK,
  HOTSPOT_DEVICES,
  HOTSPOT_BLOCKED,
});
