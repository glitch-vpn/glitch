// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart';

import '../../core/theme/theme_variant.dart';
import '../sources/parsed_server.dart';
import '../vpn/engine_support.dart';

enum ProviderKind { manual, subscription }

enum SubscriptionState { ok, transient, paymentRequired, rejected, ended }

/// Why an update was refused, where the answer said more than the status does:
/// by the provider or by the app.
enum RefusalReason {
  deviceLimit,
  trafficUsed,
  ended,
  insecureRedirect,
  tooLarge,
}

/// What a notice says. An announcement is the provider's own text; the rest
/// are the client's: an update the provider refused for good, and a release of
/// the app.
enum NoticeKind { announcement, updateRefused, newVersion }

/// The cadence used when a subscription names none of its own with
/// `profile-update-interval`.
const defaultRefreshInterval = Duration(hours: 12);

/// How often the user lets a subscription refresh on its own. Auto leaves it to
/// the provider, and to `defaultRefreshInterval` when the provider names none.
enum RefreshInterval {
  auto(null),
  hour1(1),
  hour4(4),
  hour12(12),
  hour24(24);

  const RefreshInterval(this.hours);

  final int? hours;

  static RefreshInterval ofHours(int? hours) => values.firstWhere(
    (interval) => interval.hours == hours,
    orElse: () => auto,
  );
}

enum RuleKind {
  domain,
  full,
  keyword,
  regexp,
  geosite,
  geoip,
  app,
  process,
  ip,
}

/// What a rule does with a flow. [route] sends it to the target the rule's
/// [RuleTargets] row names.
enum RuleOutcome { proxy, direct, reject, route }

/// What a [RuleOutcome.route] rule names: one of the user's servers, a
/// provider's group (its Auto), a chain of servers, or a server a provider's
/// routing profile named, looked up among that provider's servers.
enum RuleTargetKind { server, group, chain, providerName }

/// A chain holds two or three servers; the core takes four, and the app keeps
/// one hop back.
const minChainHops = 2;
const maxChainHops = 3;

enum GeoTagKind { site, ip }

enum CatchAll { proxyAll, directAll }

/// How subscriptions and geo files are downloaded. The address of a proxy is kept
/// beside the choice, so choosing [directly] again leaves it for the next time.
/// [server] goes through a server of the app's, a provider's or the user's own,
/// which the `update_*` selection columns name.
enum UpdateRouteChoice { directly, proxy, server }

/// The Wi-Fi band the hotspot asks for; [auto] lets the adapter pick, and the
/// others are offered only where the adapter has them.
enum HotspotBandChoice { auto, ghz2_4, ghz5 }

/// What a connect starts: the tunnel, a local proxy the apps are pointed at by
/// hand, or a local proxy the system's own proxy setting is pointed at.
enum ConnectionMode { vpn, proxy, systemProxy }

/// The Home the app opens (K43).
enum HomeStyle { button, list, table }

/// What the connect button wears, apart from Reduce motion (K43).
enum ConnectLookChoice { glitchDog, powerComet }

/// Where Standard takes its resolvers from. Custom's addresses stay in the
/// default group's `dns_servers`.
enum StandardDns {
  automatic,
  provider,
  cloudflare,
  quad9,
  adguard,
  google,
  custom,
}

@DataClassName('ConfigProvider')
class Providers extends Table {
  static const nameLimit = 128;

  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: nameLimit)();
  TextColumn get kind => textEnum<ProviderKind>()();
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();
  IntColumn get sortIndex => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  BoolColumn get deletable => boolean().withDefault(const Constant(true))();

  /// Null until the user first picks from this group.
  DateTimeColumn get lastUsedAt => dateTime().nullable()();

  /// A uTLS fingerprint passed to the engine for this provider's servers. Null
  /// passes none, so the link's own stands. It is stored as given: the engine
  /// that carries the group decides at connect whether it lists the name.
  TextColumn get fingerprint => text().nullable()();

  /// The user folded this group in the advanced servers table. It lives on the
  /// group's row, so deleting the group drops it.
  BoolColumn get folded => boolean().withDefault(const Constant(false))();
}

@DataClassName('SavedServer')
@TableIndex(
  name: 'servers_provider_link',
  columns: {#providerId, #rawLink},
  unique: true,
)
class Servers extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get providerId =>
      integer().references(Providers, #id, onDelete: KeyAction.cascade)();
  TextColumn get rawLink => text()();
  TextColumn get protocol => textEnum<ServerProtocol>()();
  TextColumn get transport => text().nullable()();
  TextColumn get name => text()();
  TextColumn get host => text()();
  IntColumn get port => integer()();
  TextColumn get countryCode => text().nullable()();
  IntColumn get sortIndex => integer().withDefault(const Constant(0))();
  DateTimeColumn get addedAt => dateTime()();
  IntColumn get lastPingMs => integer().nullable()();
  DateTimeColumn get lastPingAt => dateTime().nullable()();
  BoolColumn get alive => boolean().nullable()();

  /// A refresh that no longer lists the server cannot delete it while the
  /// tunnel is running on it, so the row is marked instead and swept once the
  /// session ends.
  BoolColumn get pendingRemoval =>
      boolean().withDefault(const Constant(false))();

  /// The user marked the server. A refresh that keeps the row keeps the mark
  /// and one that deletes the row takes it along, which is the identity the
  /// selection and the rules follow.
  BoolColumn get favourite => boolean().withDefault(const Constant(false))();
}

@DataClassName('Settings')
class AppSettings extends Table {
  IntColumn get id => integer()();
  TextColumn get themeMode =>
      textEnum<AppThemeMode>().withDefault(const Constant('dark'))();
  TextColumn get lightPalette =>
      textEnum<LightPalette>().withDefault(const Constant('neutral'))();
  RealColumn get interfaceScale => real().withDefault(const Constant(1))();

  /// Null until the person touches the toggle; the device's verdict stands then.
  BoolColumn get reduceMotion => boolean().nullable()();
  TextColumn get localeCode => text().nullable()();

  TextColumn get homeStyle =>
      textEnum<HomeStyle>().withDefault(const Constant('button'))();

  /// Null until the person chooses; the platform's default look stands then.
  TextColumn get connectLook => textEnum<ConnectLookChoice>().nullable()();
  TextColumn get engineMode =>
      textEnum<EngineMode>().withDefault(const Constant('auto'))();
  IntColumn get selectedServerId =>
      integer().nullable().references(
        Servers,
        #id,
        onDelete: KeyAction.setNull,
      )();
  IntColumn get selectedBalancerProviderId =>
      integer().nullable().references(
        Providers,
        #id,
        onDelete: KeyAction.setNull,
      )();

  /// Auto across every provider is a selection of its own that names no row, so
  /// it is a flag rather than a value of either column above, both of which are
  /// foreign keys. At most one of [selectedServerId],
  /// [selectedBalancerProviderId], [selectedFavourites] and this is set.
  BoolColumn get selectedAllProviders =>
      boolean().withDefault(const Constant(false))();

  /// Favourites' Auto names no row either: the group is not a provider. Set
  /// alone among the selection columns, which the selection type holds, since
  /// the table cannot gain a check on an existing database.
  BoolColumn get selectedFavourites =>
      boolean().withDefault(const Constant(false))();

  /// The server in [selectedServerId] was picked from Favourites rather than
  /// from its own provider's group. Meaningful only with a selected server.
  BoolColumn get selectedServerFromFavourites =>
      boolean().withDefault(const Constant(false))();

  /// The balancer strategy of every Auto that runs on xray, across all
  /// providers or inside one; null is the engine's own. Its SQL name is
  /// `balancer_strategy`, as existing databases hold it.
  TextColumn get xrayBalancerStrategy =>
      text().named('balancer_strategy').nullable()();

  /// The same for an Auto that runs on mihomo; null is the engine's own.
  TextColumn get mihomoBalancerStrategy => text().nullable()();

  TextColumn get catchAll =>
      textEnum<CatchAll>().withDefault(const Constant('proxyAll'))();
  BoolColumn get shareHwid => boolean().withDefault(const Constant(true))();

  /// Null means "not minted yet", not "sharing is off" — [shareHwid] is the
  /// switch. The identifier is minted on first use by the settings repository,
  /// because sqlite cannot add a NOT NULL column without a constant default and
  /// a constant would be the same value on every install.
  TextColumn get hwid => text().nullable()();
  BoolColumn get disableIpv6 => boolean().withDefault(const Constant(false))();
  BoolColumn get disableUdp => boolean().withDefault(const Constant(false))();
  BoolColumn get fakeIp => boolean().withDefault(const Constant(true))();

  /// Standard's choice of resolvers; the groups' own DNS fields are Advanced's.
  TextColumn get standardDns =>
      textEnum<StandardDns>().withDefault(const Constant('automatic'))();

  /// The running choice and its ordered server ids as JSON. The core names its
  /// pick by position in that list. Null when there is no recorded session.
  TextColumn get connectedServerIds => text().nullable()();

  /// A JSON object of the running session's `SessionProxy`, written and cleared
  /// with [connectedServerIds]. Null for a tunnel and when none is running.
  TextColumn get connectedProxy => text().nullable()();

  /// What a connect starts.
  TextColumn get connectionMode =>
      textEnum<ConnectionMode>().withDefault(const Constant('vpn'))();

  /// The port the proxy modes listen on, on this device.
  IntColumn get proxyPort => integer().withDefault(const Constant(10808))();

  /// Whether the proxy asks for [proxyLogin] and [proxyPassword]. Proxy's
  /// choice only: System proxy never asks.
  BoolColumn get proxyAuth => boolean().withDefault(const Constant(true))();

  /// Null until the first choice of a proxy mode mints both
  /// (`settings_repository.dart`), since sqlite cannot default a column to a
  /// random value. Stored together or not at all.
  TextColumn get proxyLogin => text().nullable()();
  TextColumn get proxyPassword => text().nullable()();

  /// The uTLS fingerprint that replaces each server's own at connect; null
  /// leaves them. The name is kept as chosen: which engine lists it is settled
  /// at connect, since the engine itself may only be settled there.
  TextColumn get tlsFingerprint => text().nullable()();

  /// How subscriptions and geo files download.
  TextColumn get updateRoute =>
      textEnum<UpdateRouteChoice>().withDefault(const Constant('directly'))();

  /// The proxy address, credentials inside it, that [updateRoute] `proxy` dials.
  TextColumn get updateProxy => text().nullable()();

  /// What [updateRoute] `server` goes through, as the three selection columns
  /// above name a selection: one server, one provider's Auto, or Auto across
  /// every provider. All are empty under any other choice.
  @ReferenceName('updateServerSettings')
  IntColumn get updateServerId =>
      integer().nullable().references(
        Servers,
        #id,
        onDelete: KeyAction.setNull,
      )();
  @ReferenceName('updateBalancerSettings')
  IntColumn get updateBalancerProviderId =>
      integer().nullable().references(
        Providers,
        #id,
        onDelete: KeyAction.setNull,
      )();
  BoolColumn get updateAllProviders =>
      boolean().withDefault(const Constant(false))();

  /// The provider of [updateServerId], kept so that a server the store no longer
  /// holds still says whose Auto the choice falls back to. Cleared with the
  /// provider.
  @ReferenceName('updateServerProviderSettings')
  IntColumn get updateServerProviderId =>
      integer().nullable().references(
        Providers,
        #id,
        onDelete: KeyAction.setNull,
      )();

  /// A JSON list of the addresses a diagnostics run requests through each server
  /// under test (`check_addresses.dart`); null is the defaults, and an empty list
  /// is no checks.
  TextColumn get checkAddresses => text().nullable()();

  /// The address the core's liveness probe, a balancer's health check and every
  /// ping request through a server (`check_addresses.dart`); null is the first
  /// of the default check addresses.
  TextColumn get probeAddress => text().nullable()();

  /// Whether a download nobody asked for waits for a network with no limit.
  BoolColumn get backgroundWifiOnly =>
      boolean().withDefault(const Constant(false))();

  /// Advanced rather than Standard, on every platform (`routingDepthOf`); the
  /// desktop also draws its Advanced shell by it, and the phone one shell.
  BoolColumn get desktopAdvanced =>
      boolean().withDefault(const Constant(false))();

  /// A JSON object of the widths the user set on the advanced servers table's
  /// columns (`servers_table_column_widths.dart`); null keeps every default.
  TextColumn get serversTableColumnWidths => text().nullable()();

  /// The same for the Routing Inspector's table; null keeps every default.
  TextColumn get inspectorColumnWidths => text().nullable()();

  /// The fold of the advanced servers table's Favourites, which has no row of
  /// its own as a provider's group does.
  BoolColumn get favouritesFolded =>
      boolean().withDefault(const Constant(false))();

  /// The Windows hotspot's switch in Settings › Connection.
  BoolColumn get hotspotEnabled =>
      boolean().withDefault(const Constant(false))();

  /// Whether the hotspot's devices lose the internet while the VPN is off,
  /// rather than going out directly.
  BoolColumn get hotspotBlockWhileVpnOff =>
      boolean().withDefault(const Constant(true))();

  /// Null until the first switch-on mints a name and a passphrase
  /// (`hotspot_repository.dart`), since sqlite cannot default a column to a
  /// random value.
  TextColumn get hotspotName => text().nullable()();
  TextColumn get hotspotPassphrase => text().nullable()();
  TextColumn get hotspotBand =>
      textEnum<HotspotBandChoice>().withDefault(const Constant('auto'))();

  /// The first-run stepper was finished or skipped. A database that already
  /// held servers when this column arrived starts true: an existing install
  /// does not see the stepper.
  BoolColumn get firstRunDone => boolean().withDefault(const Constant(false))();

  /// How many times the notifications' rationale was shown: the first
  /// Connected, once more in a later session, then never.
  IntColumn get notificationRationaleShownCount =>
      integer().withDefault(const Constant(0))();

  /// «Don't ask again» on the notifications' rationale.
  BoolColumn get notificationRationaleDeclined =>
      boolean().withDefault(const Constant(false))();

  /// Settings › Notifications › App updates: the daily check of the release
  /// and its notice, one switch for both.
  BoolColumn get appUpdateChecks =>
      boolean().withDefault(const Constant(true))();

  /// Settings › Notifications › Test versions: whether the check offers
  /// pre-releases. Null follows the version that runs.
  BoolColumn get testVersions => boolean().nullable()();

  /// Read by nothing: the stored choice of the «Subscription ending» switch.
  BoolColumn get endingNotices => boolean().withDefault(const Constant(true))();

  /// Settings › Notifications › Announcements › All providers: off silences every
  /// provider without touching their own switches.
  BoolColumn get announcementsEnabled =>
      boolean().withDefault(const Constant(true))();

  /// When the daily check last reached the release; null before the first.
  DateTimeColumn get lastAppUpdateCheckAt => dateTime().nullable()();

  /// The version whose window was shown, so each version opens it once.
  TextColumn get appUpdateShownVersion => text().nullable()();

  /// Start automatically: the system's boot and package-replace receivers.
  /// Off until the user turns it on.
  BoolColumn get startWithSystem =>
      boolean().withDefault(const Constant(false))();

  /// Connects when the interface starts, including a boot or a replaced
  /// package.
  BoolColumn get connectOnLaunch =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  /// Each pair of nullable ids can express "a server and a balancer at once",
  /// which the selection type cannot, so sqlite refuses the row rather than
  /// letting the two columns disagree.
  @override
  List<String> get customConstraints => [
    'CHECK (selected_server_id IS NULL OR selected_balancer_provider_id IS NULL)',
    'CHECK (update_server_id IS NULL OR update_balancer_provider_id IS NULL)',
  ];
}

@DataClassName('Subscription')
class Subscriptions extends Table {
  IntColumn get providerId =>
      integer().references(Providers, #id, onDelete: KeyAction.cascade)();
  TextColumn get url => text()();
  TextColumn get fallbackUrl => text().nullable()();
  TextColumn get moveUrl => text().nullable()();
  IntColumn get revision => integer().withDefault(const Constant(0))();

  /// The `autorouting` address the last response named, kept to be shown and to
  /// be read again when the subscription answers `304`. Null once a response
  /// names none.
  TextColumn get autoroutingUrl => text().nullable()();

  /// Both validators are stored exactly as the server sent them — an ETag keeps
  /// its quotes and any weak prefix — because they go back on the wire
  /// unchanged and any normalisation makes the conditional request miss.
  TextColumn get etag => text().nullable()();
  TextColumn get lastModified => text().nullable()();

  /// The cadence the provider asked for with `profile-update-interval`, as the
  /// last response named it.
  IntColumn get updateIntervalHours => integer().nullable()();

  /// The user's own cadence, [RefreshInterval.hours]. Null is Auto: the
  /// provider's [updateIntervalHours], or `defaultRefreshInterval` when it names
  /// none.
  IntColumn get refreshIntervalHours => integer().nullable()();
  DateTimeColumn get lastFetchAt => dateTime().nullable()();
  DateTimeColumn get lastSuccessAt => dateTime().nullable()();
  TextColumn get state =>
      textEnum<SubscriptionState>().withDefault(const Constant('ok'))();
  TextColumn get keptListReason => textEnum<RefusalReason>().nullable()();
  DateTimeColumn get refusalExpiresAt => dateTime().nullable()();
  DateTimeColumn get refusalRefillAt => dateTime().nullable()();
  TextColumn get supportUrl => text().nullable()();
  TextColumn get webPageUrl => text().nullable()();
  IntColumn get trafficUp => integer().nullable()();
  IntColumn get trafficDown => integer().nullable()();
  IntColumn get trafficTotal => integer().nullable()();
  DateTimeColumn get expiresAt => dateTime().nullable()();
  DateTimeColumn get refillAt => dateTime().nullable()();
  BoolColumn get hideTraffic => boolean().withDefault(const Constant(false))();

  /// The user's switch for this provider's announcement. It is theirs, so no
  /// response writes it.
  BoolColumn get announceEnabled =>
      boolean().withDefault(const Constant(true))();

  /// Read by nothing.
  DateTimeColumn get expiresAtSeenAt => dateTime().nullable()();

  /// The longest announcement the client keeps, in characters.
  static const announceLimit = 300;

  @override
  Set<Column<Object>> get primaryKey => {providerId};
}

/// [dedupeKey] says what makes two notices one: the announcement's text,
/// a run of refused updates, or the release version. The unique
/// index holds one standing notice per key and every insert ignores a
/// conflict, so a background run and the interface cannot add one twice.
@DataClassName('Notice')
@TableIndex.sql(
  'CREATE UNIQUE INDEX notices_standing ON notices '
  '(kind, IFNULL(provider_id, 0), dedupe_key) WHERE withdrawn_at IS NULL',
)
@TableIndex(
  name: 'notices_provider_arrived',
  columns: {#providerId, #arrivedAt},
)
class Notices extends Table {
  /// The longest response text an update refusal keeps, in characters.
  static const refusedTextLimit = Subscriptions.announceLimit;

  /// Announcements kept for each provider; the oldest go as a newer one arrives.
  static const announcementsPerProvider = 20;

  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => textEnum<NoticeKind>()();

  /// Null only on [NoticeKind.newVersion], which belongs to the app.
  IntColumn get providerId =>
      integer().nullable().references(
        Providers,
        #id,
        onDelete: KeyAction.cascade,
      )();

  /// An announcement's text, or the response text of an update refusal. Null on
  /// the kinds that say nothing of their own.
  // A newVersion's body is the release's notes as a stored map of locale to
  // text, which NoticeItem.releaseNotes carries and no screen draws as text.
  TextColumn get body => text().nullable()();

  /// Read by nothing.
  DateTimeColumn get endsAt => dateTime().nullable()();

  /// The release a [NoticeKind.newVersion] names, and whether it carries a
  /// security fix.
  TextColumn get version => text().nullable()();
  BoolColumn get security => boolean().withDefault(const Constant(false))();

  /// The status of the refusal an [NoticeKind.updateRefused] reports.
  IntColumn get statusCode => integer().nullable()();

  /// Null where the refusal gave none.
  TextColumn get refusalReason => textEnum<RefusalReason>().nullable()();
  TextColumn get dedupeKey => text()();
  DateTimeColumn get arrivedAt => dateTime()();

  /// When the source stopped standing behind the notice: the provider sent
  /// another text or none, or the refusals ended. The row stays as history.
  DateTimeColumn get withdrawnAt => dateTime().nullable()();
  DateTimeColumn get readAt => dateTime().nullable()();
  DateTimeColumn get dismissedAt => dateTime().nullable()();

  /// When the system notification was posted, or decided against.
  DateTimeColumn get pushedAt => dateTime().nullable()();
}

@DataClassName('RuleGroup')
class RuleGroups extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Null on every group of the user's own: the default one and each created
  /// from a routing link.
  IntColumn get providerId =>
      integer().nullable().references(
        Providers,
        #id,
        onDelete: KeyAction.cascade,
      )();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();

  /// The one group the user's rules are typed into. It is permanent, and
  /// labelled from i18n rather than from data, which is why [name] is nullable:
  /// a group created from a routing link is named by the user and is not it.
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  TextColumn get name => text().nullable()();
  TextColumn get geoipUrl => text().nullable()();
  TextColumn get geositeUrl => text().nullable()();
  TextColumn get domainStrategy => text().nullable()();
  TextColumn get dnsServers => text().nullable()();
  TextColumn get dnsDirectServers => text().nullable()();
  TextColumn get dnsHosts => text().nullable()();

  /// Whose profile a provider's group holds: true for the address the
  /// subscription stands at (a withdrawal too, which leaves it empty), false for
  /// one it has moved from, null while no profile was delivered. The rules of an
  /// app list are always the current address's: the write that moves the
  /// subscription replaces them.
  BoolColumn get deliveredByCurrentAddress => boolean().nullable()();

  /// Whether the user changed a provider's group since its last profile.
  BoolColumn get providerContentEdited =>
      boolean().withDefault(const Constant(false))();

  /// How many entries of the profile a provider delivered were left out because
  /// the app would not apply them; zero on every group of the user's own.
  IntColumn get droppedEntryCount => integer().withDefault(const Constant(0))();

  /// A group of the user's own applies to the server groups [RuleGroupScopes]
  /// lists, and to none at all when it lists none; false applies it to every
  /// server. Always false on a provider's group, which applies to its own
  /// provider only. Only the user writes it.
  BoolColumn get scopedToServerGroups =>
      boolean().withDefault(const Constant(false))();

  /// The place in the one ordered list of groups; the lower is read first.
  IntColumn get position => integer().withDefault(const Constant(0))();
}

/// A server group (a provider, the user's own servers included) a group of the
/// user's own applies to, while [RuleGroups.scopedToServerGroups] is set.
/// Deleting either side removes the row, so a deleted provider leaves every
/// set it was in.
@DataClassName('RuleGroupScope')
class RuleGroupScopes extends Table {
  IntColumn get groupId =>
      integer().references(RuleGroups, #id, onDelete: KeyAction.cascade)();
  IntColumn get providerId =>
      integer().references(Providers, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => {groupId, providerId};
}

@DataClassName('RoutingRule')
class Rules extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get groupId =>
      integer().references(RuleGroups, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => textEnum<RuleKind>()();
  TextColumn get value => text()();
  TextColumn get outcome => textEnum<RuleOutcome>()();
  IntColumn get sortIndex => integer().withDefault(const Constant(0))();

  /// What the check of a `geoip:` or `geosite:` tag against its group's geo file
  /// found: true when the file carries the tag, false when it does not, null
  /// while the file's inventory is unknown and for every other kind of rule. It
  /// is written when a rule or its group's addresses arrive or change, and when
  /// a file's inventory is recorded — never worked out on the way to the screen.
  BoolColumn get geoTagPresent => boolean().nullable()();

  /// True on a rule made from a provider's `per-app-proxy-list` header rather
  /// than from its routing profile. A new profile replaces the profile's rules
  /// and leaves these; a response without the list removes them and leaves the
  /// profile's.
  BoolColumn get fromAppList => boolean().withDefault(const Constant(false))();
}

/// Where one [RuleOutcome.route] rule sends its traffic. The reference to a
/// server or a provider is cleared when that row is deleted, and the row is then
/// a missing target; [name] is what it was called, kept to say so.
@DataClassName('RuleTarget')
class RuleTargets extends Table {
  IntColumn get ruleId =>
      integer().references(Rules, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => textEnum<RuleTargetKind>()();

  /// The server of a [RuleTargetKind.server] target.
  IntColumn get serverId =>
      integer().nullable().references(
        Servers,
        #id,
        onDelete: KeyAction.setNull,
      )();

  /// The provider of a [RuleTargetKind.group] or [RuleTargetKind.providerName]
  /// target, and of a [RuleTargetKind.chain] whose servers a profile named.
  IntColumn get providerId =>
      integer().nullable().references(
        Providers,
        #id,
        onDelete: KeyAction.setNull,
      )();

  /// The label the target had when it was chosen, or the name a profile gave.
  TextColumn get name => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {ruleId};
}

/// The servers of a [RuleTargetKind.chain] target, entry hop first.
@DataClassName('RuleTargetHop')
class RuleTargetHops extends Table {
  IntColumn get ruleId =>
      integer().references(Rules, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  IntColumn get serverId =>
      integer().nullable().references(
        Servers,
        #id,
        onDelete: KeyAction.setNull,
      )();
  TextColumn get label => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {ruleId, position};
}

@DataClassName('GeoSource')
class GeoSources extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get url => text().unique()();

  /// The digest and size of the file held on disk: the upstream file cut down
  /// to the categories the rules use, which may be nothing. Null until a fetch
  /// lands. `sha256` names the blob and the namespace of its tags.
  TextColumn get sha256 => text().nullable()();
  IntColumn get bytes => integer().nullable()();

  /// The digest and size of the file the address served, which the held file
  /// was cut from. The published `.sha256` sidecar is checked against this one.
  /// For a file refused for size, the size that refused it.
  TextColumn get upstreamSha256 => text().nullable()();
  IntColumn get upstreamBytes => integer().nullable()();
  TextColumn get etag => text().nullable()();
  TextColumn get lastModified => text().nullable()();
  DateTimeColumn get fetchedAt => dateTime().nullable()();

  /// When the held file was fetched: `fetchedAt` is also stamped by an attempt
  /// that gave nothing to keep, a refusal included, and this is not.
  DateTimeColumn get heldAt => dateTime().nullable()();

  /// Until when nobody but a person looks for a newer release of a file the app
  /// carries. Only the row of such a file has it. That row holds the fetched
  /// release, whole, or null in [sha256] while there is none.
  DateTimeColumn get nextTryAt => dateTime().nullable()();
  BoolColumn get refusedTooLarge =>
      boolean().withDefault(const Constant(false))();
}

@DataClassName('GeoTag')
@TableIndex(
  name: 'geo_tags_source_kind_tag',
  columns: {#sourceId, #kind, #tag},
  unique: true,
)
class GeoTags extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sourceId =>
      integer().references(GeoSources, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => textEnum<GeoTagKind>()();
  TextColumn get tag => text()();
  IntColumn get entries => integer()();
  IntColumn get bytes => integer()();

  /// Whether the held file carries this record. The rows list every tag the
  /// upstream file had, so a rule is checked against the whole list and a tag
  /// the held file lacks is fetched rather than reported missing.
  BoolColumn get held => boolean().withDefault(const Constant(true))();
}

/// What started an automatic connect. The stored value is the constant's name;
/// [phrase] is the words the log line uses.
enum AutomaticStartTrigger {
  connectOnLaunch('connect on launch'),
  boot('boot'),
  appUpdate('app update'),
  serviceRestart('service restart'),
  alwaysOn('always-on'),
  quickAction('tile or shortcut');

  const AutomaticStartTrigger(this.phrase);

  final String phrase;
}

/// One automatic start: when it happened, what started it, and either that it
/// connected or the reason it declined. The newest [kept] stay.
@DataClassName('AutomaticStartRow')
class AutomaticStarts extends Table {
  static const kept = 20;

  IntColumn get id => integer().autoIncrement()();

  /// Epoch milliseconds, so two events in one second stay ordered.
  IntColumn get at => integer()();
  TextColumn get trigger => textEnum<AutomaticStartTrigger>()();
  BoolColumn get connected => boolean()();

  /// Null when [connected]. The log's reason, with no address and no server.
  TextColumn get reason => text().nullable()();
}

/// A device the user blocked on the hotspot, kept while it is away and across
/// launches. [lastName] is what the device last called itself, so the list can
/// still name it.
class HotspotBlockedDevices extends Table {
  /// Upper case, colon-separated.
  TextColumn get mac => text()();
  TextColumn get lastName => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {mac};
}
