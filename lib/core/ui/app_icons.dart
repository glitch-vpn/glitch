// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../theme/glitch_icons.g.dart';

/// Names the design's icons by role rather than by glyph, so a screen asks for
/// "the icon that measures latency" and the mapping to `earthquake` lives here.
///
/// The glyphs come from the project's own font, built from the same Figma
/// vectors the design is drawn with. A stock icon font cannot reproduce it:
/// its glyphs share one em box and fill it by wildly different amounts, so one
/// size renders visibly different icons. Here every glyph is normalised to its
/// longest side — the rule the design itself uses — which is what lets a single
/// correction turn a design size into a font size.
class AppIcons {
  const AppIcons();

  IconData get home => GlitchIcons.home;
  IconData get info => GlitchIcons.mobiledataArrows;
  IconData get settings => GlitchIcons.settings;

  /// The Wi-Fi hotspot's navigation item and its switch (K37).
  IconData get hotspot => GlitchIcons.wifiTethering;

  /// «Share Wi-Fi»: the code that joins the hotspot's network.
  IconData get shareNetwork => GlitchIcons.qrCode;

  /// A device on the hotspot's network; a blocked one is [blocked].
  IconData get device => GlitchIcons.devices;

  /// K38's «Send to TV»: the step's link and its Send.
  IconData get sendToTv => GlitchIcons.send;

  /// Send on a television's screen, which opens a link to a phone or computer.
  IconData get sendToDevice => GlitchIcons.send;

  /// K38's sent state.
  IconData get sent => GlitchIcons.checkCircle;

  IconData get connect => GlitchIcons.playArrow;

  /// Connect on launch (K51). The glyph of [connect], so it stays out of [all].
  IconData get connectOnLaunch => GlitchIcons.playArrow;

  /// Power Comet's sign: Connect on Home in every state (K40).
  IconData get power => GlitchIcons.powerSettingsNew;

  /// Start automatically (K51). The glyph of [power], so it stays out of [all].
  IconData get startWithSystem => GlitchIcons.powerSettingsNew;

  IconData get disconnect => GlitchIcons.pause;

  /// Holds and resumes a stream (K23, K24).
  IconData get pauseStream => GlitchIcons.pause;
  IconData get resumeStream => GlitchIcons.playArrow;

  IconData get themeLight => GlitchIcons.lightMode;
  IconData get themeDark => GlitchIcons.darkMode;

  IconData get expand => GlitchIcons.arrowForwardIos;
  IconData get collapse => GlitchIcons.arrowBackIos;
  IconData get back => GlitchIcons.arrowBack;
  IconData get chevronUp => GlitchIcons.keyboardArrowUp;
  IconData get chevronDown => GlitchIcons.keyboardArrowDown;

  IconData get rename => GlitchIcons.pencil;
  IconData get add => GlitchIcons.add;

  /// A caution: F5's warning in the content and the mark on a rule that sends
  /// traffic outside the VPN.
  IconData get warning => GlitchIcons.warning;
  IconData get check => GlitchIcons.check;

  IconData get moveAddress => GlitchIcons.arrowForward;

  /// Between the servers of a chain; the glyph of [moveAddress], so it stays out
  /// of [all] too.
  IconData get chainNext => GlitchIcons.arrowForward;
  IconData get close => GlitchIcons.close;
  IconData get minimize => GlitchIcons.remove; // K1 draws it as remove
  IconData get delete => GlitchIcons.deleteForever;
  IconData get more => GlitchIcons.moreVert;
  IconData get refresh => GlitchIcons.reset;
  IconData get paste => GlitchIcons.contentPaste;
  IconData get copy => GlitchIcons.copy;
  IconData get share => GlitchIcons.share;
  IconData get download => GlitchIcons.download;
  IconData get upload => GlitchIcons.upload;

  /// K22's session length, beside the clock value in the connection strip.
  IconData get sessionTime => GlitchIcons.avgTime;

  IconData get externalLink => GlitchIcons.arrowOutward;
  IconData get search => GlitchIcons.search;

  IconData get scanQr => GlitchIcons.qrScan;
  IconData get notifications => GlitchIcons.notifications;

  /// The notification centre's head and the kinds of notice the app writes
  /// itself (K46): a subscription about to end, one that ended, one its
  /// server refuses.
  IconData get noticeProviderFilter => GlitchIcons.categorySearch;
  IconData get markAllAsRead => GlitchIcons.markAllAsRead;
  IconData get clearAll => GlitchIcons.playlistRemove;
  IconData get notificationSettings => GlitchIcons.tune;
  IconData get noticeEnding => GlitchIcons.avgTime;
  IconData get noticeEnded => GlitchIcons.timerOff;
  IconData get noticeRefused => GlitchIcons.block;

  IconData get vpnLock => GlitchIcons.vpnLock;

  /// Battery usage under Start automatically (K51).
  IconData get battery => GlitchIcons.bolt;
  IconData get shieldLock => GlitchIcons.shieldLock;

  /// The app's own mark, as it heads a notification (K45's sample).
  IconData get appMark => GlitchIcons.glitchIcon;

  /// A value the user cannot change, at the end of a locked field.
  IconData get lock => GlitchIcons.lock;
  IconData get globe => GlitchIcons.public;
  IconData get account => GlitchIcons.accountCircle;
  IconData get support => GlitchIcons.helpCenter;

  /// The Support row of About on the phone (K20).
  IconData get supportAgent => GlitchIcons.supportAgent;
  IconData get measurePing => GlitchIcons.pulse;

  /// The open-source licences' row of About (K20) and its sheet's header.
  IconData get description => GlitchIcons.description;

  /// The Telegram group row of About (K20).
  IconData get telegram => GlitchIcons.telegram;

  /// A subscription's details: the provider menu's item.
  IconData get details => GlitchIcons.info;

  /// The eye. The address's eye shows what it does now: `visibility` while the address
  /// is in full, `visibilityOff` while it is masked.
  /// It is also the glyph of «See what applies to a server», which reads what
  /// is in force: the design draws the one glyph for both.
  IconData get addressShown => GlitchIcons.visibility;
  IconData get addressMasked => GlitchIcons.visibilityOff;

  IconData get layoutGrid => GlitchIcons.gridView;

  /// The handle that drags a routing group to its place in the order.
  IconData get dragHandle => GlitchIcons.dragIndicator;

  IconData get language => GlitchIcons.language;
  IconData get disguise => GlitchIcons.visibilityOff;

  /// K31's «Hide app names» row.
  IconData get hideAppNames => GlitchIcons.visibilityOff;

  IconData get interfaceScale => GlitchIcons.designServices;

  /// K40's Reduce motion row.
  IconData get reduceMotion => GlitchIcons.speed;

  /// K35's Interface section in the television's list of sections.
  IconData get interfaceSection => GlitchIcons.palette;
  IconData get mode => GlitchIcons.tune;
  IconData get engine => GlitchIcons.build;
  IconData get shareHwid => GlitchIcons.personAlert;
  IconData get routing => GlitchIcons.route;
  IconData get selectApp => GlitchIcons.categorySearch;

  /// The Info destination's Logs entry (K21's link row, K13's tab).
  IconData get logs => GlitchIcons.clarify;

  /// The Routing Inspector's entry: the glyph of [selectApp], so it stays out of
  /// [all].
  IconData get inspector => GlitchIcons.categorySearch;
  IconData get dns => GlitchIcons.dns;

  /// An IP address or range as a routing entry (`lan`), and a block list's mark.
  IconData get ipAddress => GlitchIcons.lan;

  /// Settings › Connection's mode (K15). The glyph of [ipAddress], so it stays
  /// out of [all].
  IconData get connectionMode => GlitchIcons.lan;

  /// The proxy's login, on the question that turns it off (K15).
  IconData get proxyLogin => GlitchIcons.key;
  IconData get blocked => GlitchIcons.block;
  IconData get disableIpv6 => GlitchIcons.globe2Question;
  IconData get disableUdp => GlitchIcons.phoneCancel;

  /// The exit dialog of an add flow: what was checked and is not added.
  IconData get discardPending => GlitchIcons.playlistRemove;

  /// A server the user marked (K33): the filled star, and the outline of one
  /// that is not marked. The glyph is the state; colour does not carry it.
  IconData get favourite => GlitchIcons.star;
  IconData get favouriteOutline => GlitchIcons.starOutline;

  /// The television's ways to add a config (TV18): a file, and a typed link.
  IconData get importFromFile => GlitchIcons.hardDrive;
  IconData get typeLink => GlitchIcons.editNote;

  /// Edit config in an own server's options, and the dialog that drops an
  /// unsaved edit (K7). The glyph of [typeLink], so it stays out of [all].
  IconData get editConfig => GlitchIcons.editNote;

  /// TV18's first way: a config sent from the user's phone or computer.
  IconData get receiveFromDevice => GlitchIcons.smartphone;

  /// MIUI and HyperOS Autostart (K51). The glyph of [receiveFromDevice], so it
  /// stays out of [all].
  IconData get xiaomiAutostart => GlitchIcons.smartphone;

  /// A device-link code that has closed (TV22).
  IconData get linkClosed => GlitchIcons.timerOff;

  /// A TV with no network address to listen on (TV69, TV70).
  IconData get tvNoNetwork => GlitchIcons.wifiOff;

  /// A TV that did not answer at its address, after the camera (AM28).
  IconData get tvNotReached => GlitchIcons.lan;

  /// F13's exit dialog.
  IconData get exitApp => GlitchIcons.logout;

  List<IconData> get all => [
    home,
    info,
    settings,
    hotspot,
    connect,
    disconnect,
    themeLight,
    themeDark,
    expand,
    collapse,
    warning,
    back,
    chevronUp,
    chevronDown,
    rename,
    add,
    check,
    moveAddress,
    close,
    minimize,
    delete,
    more,
    refresh,
    paste,
    copy,
    share,
    download,
    upload,
    sessionTime,
    externalLink,
    search,
    scanQr,
    notifications,
    noticeProviderFilter,
    markAllAsRead,
    clearAll,
    notificationSettings,
    noticeEnding,
    noticeEnded,
    noticeRefused,
    vpnLock,
    battery,
    shieldLock,
    appMark,
    lock,
    globe,
    account,
    support,
    supportAgent,
    description,
    telegram,
    measurePing,
    details,
    addressShown,
    addressMasked,
    layoutGrid,
    dragHandle,
    language,
    interfaceScale,
    reduceMotion,
    disguise,
    hideAppNames,
    mode,
    engine,
    shareHwid,
    routing,
    selectApp,
    logs,
    dns,
    ipAddress,
    proxyLogin,
    blocked,
    disableIpv6,
    disableUdp,
    discardPending,
    favourite,
    favouriteOutline,
    importFromFile,
    typeLink,
    receiveFromDevice,
    linkClosed,
    tvNoNetwork,
    tvNotReached,
    exitApp,
    shareNetwork,
    device,
    sendToTv,
    sendToDevice,
    sent,
  ];
}
