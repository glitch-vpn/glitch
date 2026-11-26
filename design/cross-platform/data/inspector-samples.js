// Area: info | K24 · Routing Inspector, the recording's sample routes (B-0577): what a recording holds after the person has
// used other apps — a video app, a messenger, the system's own checks — for the phone, the desktop and the TV frames.

const recordedConnection = (time, network, host, outbound, rule, source = '10.0.14.23:5' + time.slice(6, 8) + '17') => ({ time, network, host, source, inbound: 'tun', outbound, rule });

// The first twelve seconds of a recording: what the device does by itself, the list still filling.
const RECORDING_FIRST = [
  recordedConnection('12:47:00.448', 'udp', 'api.telegram.org:443', 'proxy-2', 'GeoSite telegram'),
  recordedConnection('12:47:01.766', 'tcp', 'connectivitycheck.gstatic.com:80', 'direct', 'GeoSite google'),
  recordedConnection('12:47:03.018', 'tcp', 'mtalk.google.com:5228', 'proxy', 'GeoSite google'),
  recordedConnection('12:47:04.512', 'udp', 'ya.ru:443', 'direct', 'GeoSite category-ru'),
  recordedConnection('12:47:06.230', 'tcp', 'play.googleapis.com:443', 'proxy', 'GeoSite google'),
  recordedConnection('12:47:08.905', 'tcp', 'pagead2.googlesyndication.com:443', 'block', 'GeoSite ads'),
  recordedConnection('12:47:10.377', 'tcp', 'time.android.com:123', 'direct', 'Match'),
  recordedConnection('12:47:11.640', 'udp', 'api.telegram.org:443', 'proxy-2', 'GeoSite telegram'),
];

// Two and a half minutes in, while another app was in front: a video app, its thumbnails and its ads, a messenger.
const RECORDING_BACKGROUND = [
  recordedConnection('12:49:21.204', 'tcp', 'youtubei.googleapis.com:443', 'proxy', 'GeoSite youtube'),
  recordedConnection('12:49:21.377', 'udp', 'rr3---sn-4g5e6nsz.googlevideo.com:443', 'proxy', 'GeoSite youtube'),
  recordedConnection('12:49:21.402', 'tcp', 'i.ytimg.com:443', 'proxy', 'GeoSite youtube'),
  recordedConnection('12:49:21.588', 'tcp', 'googleads.g.doubleclick.net:443', 'block', 'GeoSite ads'),
  recordedConnection('12:49:22.031', 'tcp', 'yt3.ggpht.com:443', 'proxy', 'GeoSite youtube'),
  recordedConnection('12:49:22.610', 'udp', 'rr5---sn-4g5edns6.googlevideo.com:443', 'proxy', 'GeoSite youtube'),
  recordedConnection('12:49:24.118', 'tcp', 'play.googleapis.com:443', 'proxy', 'GeoSite google'),
  recordedConnection('12:49:25.940', 'tcp', 'pagead2.googlesyndication.com:443', 'block', 'GeoSite ads'),
  recordedConnection('12:49:31.072', 'udp', 'api.telegram.org:443', 'proxy-2', 'GeoSite telegram'),
  recordedConnection('12:49:33.455', 'tcp', 'www.youtube.com:443', 'proxy', 'GeoSite youtube'),
  recordedConnection('12:49:38.201', 'tcp', 'time.android.com:123', 'direct', 'Match'),
  recordedConnection('12:49:41.734', 'udp', 'rr3---sn-4g5e6nsz.googlevideo.com:443', 'proxy', 'GeoSite youtube'),
  recordedConnection('12:49:44.019', 'tcp', 's.youtube.com:443', 'proxy', 'GeoSite youtube'),
  recordedConnection('12:49:47.388', 'tcp', 'sberbank.ru:443', 'direct', 'GeoSite category-ru'),
  recordedConnection('12:49:52.660', 'tcp', 'jnn-pa.googleapis.com:443', 'proxy', 'GeoSite google'),
  recordedConnection('12:49:58.903', 'udp', 'rr1---sn-4g5ednsl.googlevideo.com:443', 'proxy', 'GeoSite youtube'),
  recordedConnection('12:50:03.127', 'tcp', 'i.ytimg.com:443', 'proxy', 'GeoSite youtube'),
  recordedConnection('12:50:06.540', 'tcp', 'connectivitycheck.gstatic.com:80', 'direct', 'GeoSite google'),
  recordedConnection('12:50:09.281', 'tcp', 'www.youtube.com:443', 'proxy', 'GeoSite youtube'),
];

// What the stopped buffer ends with: the last seconds of the five minutes.
const RECORDING_LAST = [
  recordedConnection('12:51:48.019', 'tcp', 'web.telegram.org:443', 'proxy-2', 'GeoSite telegram'),
  recordedConnection('12:51:49.330', 'udp', 'rr3---sn-4g5e6nsz.googlevideo.com:443', 'proxy', 'GeoSite youtube'),
  recordedConnection('12:51:50.902', 'tcp', 'googleads.g.doubleclick.net:443', 'block', 'GeoSite ads'),
  recordedConnection('12:51:52.115', 'tcp', 'i.ytimg.com:443', 'proxy', 'GeoSite youtube'),
  recordedConnection('12:51:53.478', 'tcp', 'gosuslugi.ru:443', 'direct', 'GeoSite category-ru'),
  recordedConnection('12:51:55.064', 'tcp', 'mtalk.google.com:5228', 'proxy', 'GeoSite google'),
  recordedConnection('12:51:56.722', 'udp', 'api.telegram.org:443', 'proxy-2', 'GeoSite telegram'),
  recordedConnection('12:51:58.391', 'tcp', 'www.youtube.com:443', 'proxy', 'GeoSite youtube'),
  recordedConnection('12:51:59.807', 'tcp', 'play.googleapis.com:443', 'proxy', 'GeoSite google'),
  recordedConnection('12:52:01.250', 'udp', 'rr5---sn-4g5edns6.googlevideo.com:443', 'proxy', 'GeoSite youtube'),
  recordedConnection('12:52:02.613', 'tcp', 'pagead2.googlesyndication.com:443', 'block', 'GeoSite ads'),
  recordedConnection('12:52:03.940', 'tcp', 'ya.ru:443', 'direct', 'GeoSite category-ru'),
];

Object.assign(window, { RECORDING_FIRST, RECORDING_BACKGROUND, RECORDING_LAST });
