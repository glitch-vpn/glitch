// Area: tv | TV76–TV80 · Android TV, the Routing Inspector's recording: flow T's row of frames and their labels, drawn by
// screens/T-tv-inspector.jsx.
// The strings are the design's documentation.

const labels = {
  76: 'Routing Inspector before the first recording (B-0577) — Start recording is already at the end of the tab row, as in TV78, the list is the header and «Nothing recorded»; the tabs and Send are off. D-pad: focus on Start recording in the tab row (the only stop); ↑ — «Info» in the bar; Back — Info',
  77: 'Recording is on — at the end of the tab row a dot, «4:48 left» and Stop, the list fills. D-pad: focus on Stop (it took Start’s place); ← the outcome tabs; ↑ — Send in the bar; ↓ the rows; Home on the remote — the recording goes on',
  78: 'Recording stopped — «1,284 routes» and Start recording at the end of the tab row; a new recording writes into the same buffer. D-pad: it ended with the screen open — focus on Start recording (in Stop’s place); ↑ — Send (the device link, with «Hide app names», as TV33); Back — Info',
  79: 'Back from another app during the recording — the list is full of video and messenger traffic, the view at the end, «2:31 left». D-pad: focus where it was — on Stop; Back — Info',
  80: 'Info during the recording — the Routing Inspector row has a second line: a dot and «2:31 left»; outside the app on TV there is no mark. D-pad: focus on Routing Inspector, OK opens the recording screen (TV79); ↑ from Logs — navigation',
};

// The frames' status (design/cross-platform/README.md, *Status*), by id; a frame not listed is unmarked.
const status = {
  TV76: 'approved 2026-11-25 B-0577', TV77: 'approved 2026-11-25 B-0577', TV78: 'approved 2026-11-25 B-0577',
  TV79: 'approved 2026-11-25 B-0577', TV80: 'approved 2026-11-25 B-0577',
};

const frame = (n) => ({ id: 'TV' + n, label: labels[n], status: status['TV' + n] });

XP.flows.T.rows.push(
  { name: 'Android TV · Routing Inspector, recording', size: '960 × 540', note: 'K24 (the Recording block), K35; B-0577. The recording status and button sit at the end of the outcome tab row, Send in the bar.', w: '960px', h: '540px', r: '0px', frames: [76, 77, 78, 79, 80].map(frame) },
);
