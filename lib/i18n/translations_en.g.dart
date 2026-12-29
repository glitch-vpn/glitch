///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'translations.g.dart';

// Path: <root>
typedef TranslationsEn = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	dynamic operator[](String key) => $meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations

	/// en: 'Glitch'
	String get appName => 'Glitch';

	late final Translations$navigation$en navigation = Translations$navigation$en.internal(_root);
	late final Translations$common$en common = Translations$common$en.internal(_root);
	late final Translations$connect$en connect = Translations$connect$en.internal(_root);
	late final Translations$connectFailure$en connectFailure = Translations$connectFailure$en.internal(_root);
	late final Translations$connectionInfo$en connectionInfo = Translations$connectionInfo$en.internal(_root);
	late final Translations$logs$en logs = Translations$logs$en.internal(_root);
	late final Translations$inspector$en inspector = Translations$inspector$en.internal(_root);
	late final Translations$stream$en stream = Translations$stream$en.internal(_root);
	late final Translations$shareSheet$en shareSheet = Translations$shareSheet$en.internal(_root);
	late final Translations$record$en record = Translations$record$en.internal(_root);
	late final Translations$home$en home = Translations$home$en.internal(_root);
	late final Translations$addConfig$en addConfig = Translations$addConfig$en.internal(_root);
	late final Translations$editConfig$en editConfig = Translations$editConfig$en.internal(_root);
	late final Translations$configImport$en configImport = Translations$configImport$en.internal(_root);
	late final Translations$storeFailure$en storeFailure = Translations$storeFailure$en.internal(_root);
	late final Translations$providerGroup$en providerGroup = Translations$providerGroup$en.internal(_root);
	late final Translations$subscription$en subscription = Translations$subscription$en.internal(_root);
	late final Translations$serverSelection$en serverSelection = Translations$serverSelection$en.internal(_root);
	late final Translations$ping$en ping = Translations$ping$en.internal(_root);
	late final Translations$statusBar$en statusBar = Translations$statusBar$en.internal(_root);
	late final Translations$duration$en duration = Translations$duration$en.internal(_root);
	late final Translations$url$en url = Translations$url$en.internal(_root);
	late final Translations$geo$en geo = Translations$geo$en.internal(_root);
	late final Translations$routingRules$en routingRules = Translations$routingRules$en.internal(_root);
	late final Translations$balancer$en balancer = Translations$balancer$en.internal(_root);
	late final Translations$settings$en settings = Translations$settings$en.internal(_root);
	late final Translations$routingImport$en routingImport = Translations$routingImport$en.internal(_root);
	late final Translations$routingLink$en routingLink = Translations$routingLink$en.internal(_root);
	late final Translations$diagnostics$en diagnostics = Translations$diagnostics$en.internal(_root);
	late final Translations$accessibility$en accessibility = Translations$accessibility$en.internal(_root);
	late final Translations$tray$en tray = Translations$tray$en.internal(_root);
	late final Translations$notification$en notification = Translations$notification$en.internal(_root);
	late final Translations$notificationCentre$en notificationCentre = Translations$notificationCentre$en.internal(_root);
	late final Translations$subscriptionDetails$en subscriptionDetails = Translations$subscriptionDetails$en.internal(_root);
	late final Translations$linkConfirm$en linkConfirm = Translations$linkConfirm$en.internal(_root);
	late final Translations$hotspot$en hotspot = Translations$hotspot$en.internal(_root);
	late final Translations$proxy$en proxy = Translations$proxy$en.internal(_root);
	late final Translations$deviceLink$en deviceLink = Translations$deviceLink$en.internal(_root);
	late final Translations$scanner$en scanner = Translations$scanner$en.internal(_root);
	late final Translations$onboarding$en onboarding = Translations$onboarding$en.internal(_root);
	late final Translations$vpnConsent$en vpnConsent = Translations$vpnConsent$en.internal(_root);
	late final Translations$batteryRequest$en batteryRequest = Translations$batteryRequest$en.internal(_root);
	late final Translations$linkWarning$en linkWarning = Translations$linkWarning$en.internal(_root);
	late final Translations$appUpdate$en appUpdate = Translations$appUpdate$en.internal(_root);
}

// Path: navigation
class Translations$navigation$en {
	Translations$navigation$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Home'
	String get home => 'Home';

	/// en: 'Info'
	String get info => 'Info';

	/// en: 'Settings'
	String get settings => 'Settings';
}

// Path: common
class Translations$common$en {
	Translations$common$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Cancel'
	String get cancel => 'Cancel';

	/// en: 'Add'
	String get add => 'Add';

	/// en: 'Edit'
	String get edit => 'Edit';

	/// en: 'Done'
	String get done => 'Done';

	/// en: 'Save'
	String get save => 'Save';

	/// en: 'Delete'
	String get delete => 'Delete';

	/// en: 'Undo'
	String get undo => 'Undo';

	/// en: 'Refresh'
	String get refresh => 'Refresh';

	/// en: 'Search'
	String get search => 'Search';

	/// en: 'Fold'
	String get fold => 'Fold';

	/// en: 'Unfold'
	String get unfold => 'Unfold';

	/// en: 'Skip'
	String get skip => 'Skip';

	/// en: 'Next'
	String get next => 'Next';

	/// en: 'Back'
	String get back => 'Back';

	/// en: 'Continue'
	String get kContinue => 'Continue';

	/// en: 'Not now'
	String get notNow => 'Not now';

	/// en: 'Scan with your phone's camera'
	String get scanWithPhone => 'Scan with your phone\'s camera';

	/// en: 'Close'
	String get close => 'Close';

	/// en: 'Show'
	String get show => 'Show';

	/// en: 'No internet'
	String get noInternet => 'No internet';
}

// Path: connect
class Translations$connect$en {
	Translations$connect$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'CONNECT'
	String get connect => 'CONNECT';

	/// en: 'DISCONNECT'
	String get disconnect => 'DISCONNECT';

	/// en: 'RETRY'
	String get error => 'RETRY';
}

// Path: connectFailure
class Translations$connectFailure$en {
	Translations$connectFailure$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Nothing to connect to'
	String get nothingSelected => 'Nothing to connect to';

	/// en: 'VPN permission denied'
	String get permissionDenied => 'VPN permission denied';

	/// en: 'The choice could not be saved and will be gone at the next launch'
	String get selectionNotSaved => 'The choice could not be saved and will be gone at the next launch';

	/// en: 'Another VPN is active'
	String get coreConflict => 'Another VPN is active';

	/// en: 'VPN stopped by the system'
	String get tunnelLost => 'VPN stopped by the system';

	/// en: 'VPN failed to start'
	String get other => 'VPN failed to start';

	/// en: 'Couldn't switch. Still on $server.'
	String couldNotSwitch({required Object server}) => 'Couldn\'t switch. Still on ${server}.';

	/// en: 'Couldn't apply the change'
	String get changeNotApplied => 'Couldn\'t apply the change';

	/// en: 'Couldn't confirm the server switch'
	String get switchUnconfirmed => 'Couldn\'t confirm the server switch';

	/// en: 'Port $port in use'
	String portInUse({required Object port}) => 'Port ${port} in use';

	/// en: 'Not enough storage'
	String get notEnoughStorage => 'Not enough storage';

	/// en: 'Windows refused the system proxy'
	String get systemProxyRefused => 'Windows refused the system proxy';

	/// en: 'Server not supported'
	String get serverNotSupported => 'Server not supported';

	/// en: 'Not supported in $engine'
	String notSupportedInEngine({required Object engine}) => 'Not supported in ${engine}';

	/// en: 'VPN service not running'
	String get serviceNotRunning => 'VPN service not running';

	/// en: 'Always-on VPN: another app'
	String get alwaysOnElsewhere => 'Always-on VPN: another app';

	/// en: 'Always-on VPN blocks the proxy'
	String get alwaysOnBlocksProxy => 'Always-on VPN blocks the proxy';

	/// en: 'Glitch is already running'
	String get appAlreadyRunning => '${_root.appName} is already running';

	/// en: 'Invalid rule'
	String get invalidRule => 'Invalid rule';
}

// Path: connectionInfo
class Translations$connectionInfo$en {
	Translations$connectionInfo$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Connection info'
	String get title => 'Connection info';

	/// en: 'Provider'
	String get provider => 'Provider';

	/// en: 'Server Name'
	String get serverName => 'Server Name';

	/// en: 'Country'
	String get country => 'Country';

	/// en: 'Protocol'
	String get protocol => 'Protocol';

	/// en: 'IPv4'
	String get ipv4 => 'IPv4';

	/// en: 'IPv6'
	String get ipv6 => 'IPv6';

	late final Translations$connectionInfo$address$en address = Translations$connectionInfo$address$en.internal(_root);

	/// en: 'Downloaded'
	String get downloaded => 'Downloaded';

	/// en: 'Uploaded'
	String get uploaded => 'Uploaded';

	/// en: 'Duration'
	String get duration => 'Duration';

	/// en: 'Server not selected'
	String get notSelected => 'Server not selected';

	late final Translations$connectionInfo$live$en live = Translations$connectionInfo$live$en.internal(_root);
	late final Translations$connectionInfo$state$en state = Translations$connectionInfo$state$en.internal(_root);
}

// Path: logs
class Translations$logs$en {
	Translations$logs$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Logs'
	String get title => 'Logs';

	/// en: 'Log level'
	String get level => 'Log level';

	/// en: 'Level'
	String get levelHead => 'Level';

	late final Translations$logs$levels$en levels = Translations$logs$levels$en.internal(_root);

	/// en: 'Search logs'
	String get search => 'Search logs';
}

// Path: inspector
class Translations$inspector$en {
	Translations$inspector$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Routing Inspector'
	String get title => 'Routing Inspector';

	/// en: 'Search hosts'
	String get search => 'Search hosts';

	/// en: 'Net'
	String get networkHead => 'Net';

	/// en: 'Host'
	String get hostHead => 'Host';

	/// en: 'Start recording'
	String get startRecording => 'Start recording';

	/// en: 'Stop'
	String get stopRecording => 'Stop';

	/// en: '$time left'
	String timeLeft({required Object time}) => '${time} left';

	/// en: 'Nothing recorded'
	String get nothingRecorded => 'Nothing recorded';

	/// en: 'No routes'
	String get noRoutes => 'No routes';

	/// en: 'Routes'
	String get routes => 'Routes';

	/// en: '(one) {$count route} (other) {$count routes}'
	String routeCount({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${count} route',
		other: '${count} routes',
	);
}

// Path: stream
class Translations$stream$en {
	Translations$stream$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Pause'
	String get pause => 'Pause';

	/// en: 'Resume'
	String get resume => 'Resume';

	/// en: 'Clear'
	String get clear => 'Clear';
}

// Path: shareSheet
class Translations$shareSheet$en {
	Translations$shareSheet$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Hide app names'
	String get hideAppNames => 'Hide app names';

	/// en: 'Copy'
	String get copy => 'Copy';
}

// Path: record
class Translations$record$en {
	Translations$record$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Time'
	String get time => 'Time';

	/// en: 'Level'
	String get level => 'Level';

	/// en: 'Component'
	String get component => 'Component';

	/// en: 'Message'
	String get message => 'Message';

	/// en: 'Network'
	String get network => 'Network';

	/// en: 'Source'
	String get source => 'Source';

	/// en: 'Inbound'
	String get inbound => 'Inbound';

	/// en: 'Outbound'
	String get outbound => 'Outbound';

	/// en: 'Rule'
	String get rule => 'Rule';

	/// en: 'Port'
	String get port => 'Port';

	/// en: 'Engine'
	String get engine => 'Engine';

	/// en: 'Copy JSON'
	String get copyJson => 'Copy JSON';

	/// en: 'Not reported by $engine'
	String notReported({required Object engine}) => 'Not reported by ${engine}';
}

// Path: home
class Translations$home$en {
	Translations$home$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$home$exit$en exit = Translations$home$exit$en.internal(_root);

	/// en: 'Balancer'
	String get balancer => 'Balancer';

	/// en: 'Updated: $date'
	String updated({required Object date}) => 'Updated: ${date}';

	late final Translations$home$empty$en empty = Translations$home$empty$en.internal(_root);

	/// en: 'Delete'
	String get delete => 'Delete';

	late final Translations$home$confirmDelete$en confirmDelete = Translations$home$confirmDelete$en.internal(_root);

	/// en: 'Rename'
	String get rename => 'Rename';

	late final Translations$home$deleteServer$en deleteServer = Translations$home$deleteServer$en.internal(_root);
	late final Translations$home$status$en status = Translations$home$status$en.internal(_root);

	/// en: 'Internet blocked by kill switch'
	String get killSwitchHolds => 'Internet blocked by kill switch';

	late final Translations$home$action$en action = Translations$home$action$en.internal(_root);
}

// Path: addConfig
class Translations$addConfig$en {
	Translations$addConfig$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Add configuration'
	String get title => 'Add configuration';

	/// en: 'Add configuration'
	String get titleShort => 'Add configuration';

	/// en: 'Add'
	String get submit => 'Add';

	/// en: '$count added'
	String added({required Object count}) => '${count} added';

	/// en: '$count already in the group'
	String duplicates({required Object count}) => '${count} already in the group';

	/// en: '$count could not be read'
	String rejected({required Object count}) => '${count} could not be read';

	/// en: '$count could not be saved'
	String unstored({required Object count}) => '${count} could not be saved';

	/// en: 'unsupported format'
	String get unsupportedFormat => 'unsupported format';

	/// en: '$entry: $reason'
	String rejectedEntry({required Object entry, required Object reason}) => '${entry}: ${reason}';

	/// en: 'Subscription added'
	String get addedTitle => 'Subscription added';

	/// en: 'Paste config or subscription link'
	String get fieldPlaceholder => 'Paste config or subscription link';

	/// en: 'Receive from phone or computer'
	String get tvReceiveFromPhone => 'Receive from phone or computer';

	/// en: 'Receive from another device'
	String get tvReceiveTitle => 'Receive from another device';

	/// en: 'Type a link'
	String get tvTypeLink => 'Type a link';

	/// en: 'Import from file'
	String get tvImportFromFile => 'Import from file';

	/// en: 'This file could not be read'
	String get tvFileUnreadable => 'This file could not be read';

	/// en: 'Config or subscription link'
	String get tvFieldPlaceholder => 'Config or subscription link';

	/// en: 'insecure http link'
	String get insecureLink => 'insecure http link';

	/// en: 'link to a local address'
	String get localLink => 'link to a local address';

	/// en: 'Fetching server configs…'
	String get fetching => 'Fetching server configs…';

	/// en: 'Config subscription'
	String get subscriptionKind => 'Config subscription';

	/// en: 'valid'
	String get valid => 'valid';

	/// en: 'Done'
	String get done => 'Done';

	late final Translations$addConfig$camera$en camera = Translations$addConfig$camera$en.internal(_root);
	late final Translations$addConfig$formats$en formats = Translations$addConfig$formats$en.internal(_root);
	late final Translations$addConfig$facts$en facts = Translations$addConfig$facts$en.internal(_root);
	late final Translations$addConfig$failure$en failure = Translations$addConfig$failure$en.internal(_root);
	late final Translations$addConfig$exit$en exit = Translations$addConfig$exit$en.internal(_root);

	/// en: '$app links are not supported'
	String appLinks({required Object app}) => '${app} links are not supported';

	/// en: 'Only one link is allowed'
	String get oneLinkOnly => 'Only one link is allowed';

	/// en: 'No link or config found'
	String get noLinkOrConfig => 'No link or config found';
}

// Path: editConfig
class Translations$editConfig$en {
	Translations$editConfig$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Edit config'
	String get title => 'Edit config';

	/// en: '(one) {$n server found, keep one} (other) {$n servers found, keep one}'
	String severalServers({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} server found, keep one',
		other: '${n} servers found, keep one',
	);

	/// en: 'Already in My own servers'
	String get duplicate => 'Already in ${_root.serverSelection.myOwnServers}';

	late final Translations$editConfig$discard$en discard = Translations$editConfig$discard$en.internal(_root);
}

// Path: configImport
class Translations$configImport$en {
	Translations$configImport$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Open the link? Your input will be lost'
	String get openLosesInput => 'Open the link? Your input will be lost';

	/// en: 'Open the link? Diagnostics will stop'
	String get openStopsDiagnostics => 'Open the link? Diagnostics will stop';

	/// en: 'Open the link? The previous one will not be added'
	String get openDropsPrevious => 'Open the link? The previous one will not be added';

	/// en: 'Open the link? The TV connection will end'
	String get openEndsTvLink => 'Open the link? The TV connection will end';

	/// en: 'Open the link? The report will be lost'
	String get openLosesReport => 'Open the link? The report will be lost';

	/// en: 'Open the link? The received config will be lost'
	String get openLosesReceived => 'Open the link? The received config will be lost';

	/// en: 'AmneziaVPN key with full access'
	String get fullAccessAmneziaKey => 'AmneziaVPN key with full access';

	/// en: 'Unsupported scheme "$scheme"'
	String unsupportedScheme({required Object scheme}) => 'Unsupported scheme "${scheme}"';

	/// en: 'Not a config link'
	String get notAConfigLink => 'Not a config link';

	/// en: 'This link could not be read'
	String get malformedLink => 'This link could not be read';

	/// en: 'This link has no server address'
	String get missingEndpoint => 'This link has no server address';
}

// Path: storeFailure
class Translations$storeFailure$en {
	Translations$storeFailure$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Saved servers could not be loaded'
	String get title => 'Saved servers could not be loaded';

	/// en: 'System keychain not responding'
	String get keyUnavailable => 'System keychain not responding';

	/// en: 'Saved data unavailable on this device'
	String get unavailableHere => 'Saved data unavailable on this device';

	/// en: 'Start over'
	String get startOver => 'Start over';

	/// en: 'If your Windows password was reset, changing it back may restore access.'
	String get windowsPassword => 'If your Windows password was reset, changing it back may restore access.';

	/// en: 'Start over?'
	String get confirm => 'Start over?';

	/// en: 'All Glitch data on this device will be deleted, including subscriptions, servers, rules and settings.'
	String get loss => 'All ${_root.appName} data on this device will be deleted, including subscriptions, servers, rules and settings.';

	/// en: 'Delete data'
	String get deleteData => 'Delete data';

	/// en: 'The local database could not be opened.'
	String get unreadable => 'The local database could not be opened.';

	/// en: 'The local database could not be written, so this change was not saved.'
	String get notSaved => 'The local database could not be written, so this change was not saved.';

	/// en: 'Try again'
	String get retry => 'Try again';
}

// Path: providerGroup
class Translations$providerGroup$en {
	Translations$providerGroup$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '"$name" cannot be deleted'
	String permanent({required Object name}) => '"${name}" cannot be deleted';

	/// en: 'Name cannot be empty'
	String get nameEmpty => 'Name cannot be empty';

	/// en: 'This group no longer exists'
	String get missing => 'This group no longer exists';

	/// en: 'Name cannot be empty'
	String get serverNameEmpty => 'Name cannot be empty';

	/// en: 'This server no longer exists'
	String get serverMissing => 'This server no longer exists';

	/// en: 'Servers are managed by "$name"'
	String serverManaged({required Object name}) => 'Servers are managed by "${name}"';

	/// en: 'You're connected through "$name". Disconnect to delete it'
	String serverConnected({required Object name}) => 'You\'re connected through "${name}". Disconnect to delete it';

	/// en: 'You're connected through a server in "$name". Disconnect to delete the group'
	String groupConnected({required Object name}) => 'You\'re connected through a server in "${name}". Disconnect to delete the group';

	/// en: '"$name" cannot be brought back because its group is gone'
	String serverGroupMissing({required Object name}) => '"${name}" cannot be brought back because its group is gone';

	/// en: '"$name" cannot be brought back because the same link is in the group again'
	String serverAlreadyInGroup({required Object name}) => '"${name}" cannot be brought back because the same link is in the group again';
}

// Path: subscription
class Translations$subscription$en {
	Translations$subscription$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Updating…'
	String get updating => 'Updating…';

	/// en: 'This is not a subscription address'
	String get urlInvalid => 'This is not a subscription address';

	/// en: 'Limit: $value'
	String limit({required Object value}) => 'Limit: ${value}';

	/// en: 'Limit (reached): $value'
	String limitReached({required Object value}) => 'Limit (reached): ${value}';

	/// en: 'Expires: $date'
	String expires({required Object date}) => 'Expires: ${date}';

	/// en: 'Expired'
	String get expired => 'Expired';

	/// en: 'Warning: the provider uses an insecure connection (http)'
	String get insecure => 'Warning: the provider uses an insecure connection (http)';

	/// en: 'Payment required. Contact the provider'
	String get paymentRequired => 'Payment required. Contact the provider';

	/// en: 'Update failed, will retry'
	String get updateFailed => 'Update failed, will retry';

	/// en: 'The provider rejected the update'
	String get updateRejected => 'The provider rejected the update';

	late final Translations$subscription$expiresIn$en expiresIn = Translations$subscription$expiresIn$en.internal(_root);

	/// en: 'refill $date'
	String refill({required Object date}) => 'refill ${date}';

	/// en: 'resets on: $date'
	String resetsOn({required Object date}) => 'resets on: ${date}';

	/// en: 'Updated at $date'
	String updatedAt({required Object date}) => 'Updated at ${date}';

	/// en: 'Not downloaded yet'
	String get geoFilesNotDownloaded => 'Not downloaded yet';

	late final Translations$subscription$noServers$en noServers = Translations$subscription$noServers$en.internal(_root);
	late final Translations$subscription$bypassKillSwitch$en bypassKillSwitch = Translations$subscription$bypassKillSwitch$en.internal(_root);

	/// en: 'Last try $time, next $next'
	String triedAtNext({required Object time, required Object next}) => 'Last try ${time}, next ${next}';

	/// en: 'Last try $time'
	String triedAt({required Object time}) => 'Last try ${time}';

	/// en: 'Paste link'
	String get pasteLink => 'Paste link';
}

// Path: serverSelection
class Translations$serverSelection$en {
	Translations$serverSelection$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Favourites'
	String get favourites => 'Favourites';

	/// en: 'No servers found'
	String get noResults => 'No servers found';

	late final Translations$serverSelection$serverMenu$en serverMenu = Translations$serverSelection$serverMenu$en.internal(_root);

	/// en: 'Update'
	String get update => 'Update';

	/// en: 'My own servers'
	String get myOwnServers => 'My own servers';

	/// en: 'Choose a provider'
	String get chooseProvider => 'Choose a provider';

	late final Translations$serverSelection$search$en search = Translations$serverSelection$search$en.internal(_root);
	late final Translations$serverSelection$auto$en auto = Translations$serverSelection$auto$en.internal(_root);
	late final Translations$serverSelection$meta$en meta = Translations$serverSelection$meta$en.internal(_root);

	/// en: '(one) {$n server} (other) {$n servers}'
	String serverCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} server',
		other: '${n} servers',
	);

	/// en: 'Ping all'
	String get pingAll => 'Ping all';

	/// en: 'Stop'
	String get stop => 'Stop';

	/// en: 'Stop ping, $measured of $total'
	String stopPing({required Object measured, required Object total}) => 'Stop ping, ${measured} of ${total}';

	/// en: 'Update all'
	String get updateAll => 'Update all';

	/// en: '(one) {$n subscription couldn't be updated} (other) {$n subscriptions couldn't be updated}'
	String updateAllFailed({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} subscription couldn\'t be updated',
		other: '${n} subscriptions couldn\'t be updated',
	);

	late final Translations$serverSelection$summary$en summary = Translations$serverSelection$summary$en.internal(_root);

	/// en: 'Account'
	String get account => 'Account';

	/// en: 'Renew'
	String get renew => 'Renew';

	/// en: 'Support'
	String get support => 'Support';

	/// en: 'Details'
	String get details => 'Details';

	/// en: 'Share'
	String get share => 'Share';

	late final Translations$serverSelection$shareRows$en shareRows = Translations$serverSelection$shareRows$en.internal(_root);

	/// en: 'Change'
	String get change => 'Change';

	/// en: 'unencrypted'
	String get unencrypted => 'unencrypted';

	/// en: 'TLS unverified'
	String get tlsUnverified => 'TLS unverified';

	late final Translations$serverSelection$table$en table = Translations$serverSelection$table$en.internal(_root);
}

// Path: ping
class Translations$ping$en {
	Translations$ping$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'ms'
	String get unit => 'ms';

	/// en: 'n/a'
	String get unavailable => 'n/a';
}

// Path: statusBar
class Translations$statusBar$en {
	Translations$statusBar$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Subscriptions'
	String get subscriptions => 'Subscriptions';

	/// en: 'none yet'
	String get none => 'none yet';

	/// en: 'Manage all'
	String get manageAll => 'Manage all';

	/// en: '$n more'
	String more({required Object n}) => '${n} more';

	/// en: 'nothing running low'
	String get nothingRunningLow => 'nothing running low';
}

// Path: duration
class Translations$duration$en {
	Translations$duration$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'h'
	String get hours => 'h';
}

// Path: url
class Translations$url$en {
	Translations$url$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Only http and https addresses are supported'
	String get schemeUnsupported => 'Only http and https addresses are supported';
}

// Path: geo
class Translations$geo$en {
	Translations$geo$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'This geo database is no longer set up'
	String get sourceMissing => 'This geo database is no longer set up';

	/// en: 'Couldn't prepare the geo databases'
	String get prepFailed => 'Couldn\'t prepare the geo databases';

	/// en: 'Geo files damaged'
	String get filesDamaged => 'Geo files damaged';

	/// en: 'Some traffic bypasses the VPN'
	String get sitesBypassVpn => 'Some traffic bypasses the VPN';

	/// en: 'Some traffic bypasses the proxy'
	String get sitesBypassProxy => 'Some traffic bypasses the proxy';

	late final Translations$geo$refresh$en refresh = Translations$geo$refresh$en.internal(_root);
}

// Path: routingRules
class Translations$routingRules$en {
	Translations$routingRules$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'This rule group no longer exists'
	String get groupMissing => 'This rule group no longer exists';

	/// en: 'Rules from "$name" are replaced on every update'
	String groupManaged({required Object name}) => 'Rules from "${name}" are replaced on every update';

	/// en: 'This rule no longer exists'
	String get ruleMissing => 'This rule no longer exists';

	/// en: 'Value cannot be empty'
	String get valueEmpty => 'Value cannot be empty';

	/// en: 'An app rule can route traffic but not block it'
	String get appCannotReject => 'An app rule can route traffic but not block it';

	/// en: '"$value" is not a rule this app can apply'
	String entryInvalid({required Object value}) => '"${value}" is not a rule this app can apply';
}

// Path: balancer
class Translations$balancer$en {
	Translations$balancer$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Xray balancer'
	String get xrayTitle => 'Xray balancer';

	/// en: 'Mihomo balancer'
	String get mihomoTitle => 'Mihomo balancer';

	/// en: 'Default'
	String get kDefault => 'Default';

	/// en: 'Least ping'
	String get leastping => 'Least ping';

	/// en: 'Random'
	String get random => 'Random';

	/// en: 'Round robin'
	String get roundrobin => 'Round robin';

	/// en: 'URL test'
	String get urlTest => 'URL test';

	/// en: 'Fallback'
	String get fallback => 'Fallback';

	/// en: 'Load balance'
	String get loadBalance => 'Load balance';

	/// en: 'Load balance (hash)'
	String get loadBalanceHash => 'Load balance (hash)';
}

// Path: settings
class Translations$settings$en {
	Translations$settings$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Settings'
	String get title => 'Settings';

	/// en: 'Interface'
	String get interfaceSection => 'Interface';

	/// en: 'Connection'
	String get connectionSection => 'Connection';

	/// en: 'Announcements'
	String get announcementsSection => 'Announcements';

	late final Translations$settings$reduceMotion$en reduceMotion = Translations$settings$reduceMotion$en.internal(_root);

	/// en: 'Minimize to tray on close'
	String get minimizeToTrayOnClose => 'Minimize to tray on close';

	/// en: 'Launch at sign-in'
	String get launchAtSignIn => 'Launch at sign-in';

	late final Translations$settings$homeStyle$en homeStyle = Translations$settings$homeStyle$en.internal(_root);
	late final Translations$settings$connectButton$en connectButton = Translations$settings$connectButton$en.internal(_root);
	late final Translations$settings$advancedSettings$en advancedSettings = Translations$settings$advancedSettings$en.internal(_root);
	late final Translations$settings$language$en language = Translations$settings$language$en.internal(_root);
	late final Translations$settings$theme$en theme = Translations$settings$theme$en.internal(_root);
	late final Translations$settings$scale$en scale = Translations$settings$scale$en.internal(_root);
	late final Translations$settings$hwid$en hwid = Translations$settings$hwid$en.internal(_root);
	late final Translations$settings$routing$en routing = Translations$settings$routing$en.internal(_root);
	late final Translations$settings$dns$en dns = Translations$settings$dns$en.internal(_root);
	late final Translations$settings$disableIpv6$en disableIpv6 = Translations$settings$disableIpv6$en.internal(_root);
	late final Translations$settings$disableUdp$en disableUdp = Translations$settings$disableUdp$en.internal(_root);
	late final Translations$settings$tlsFingerprint$en tlsFingerprint = Translations$settings$tlsFingerprint$en.internal(_root);
	late final Translations$settings$pingAddress$en pingAddress = Translations$settings$pingAddress$en.internal(_root);

	/// en: 'Connect on launch'
	String get connectOnLaunch => 'Connect on launch';

	late final Translations$settings$autostart$en autostart = Translations$settings$autostart$en.internal(_root);
	late final Translations$settings$tab$en tab = Translations$settings$tab$en.internal(_root);

	/// en: 'About'
	String get aboutSection => 'About';

	late final Translations$settings$engine$en engine = Translations$settings$engine$en.internal(_root);
	late final Translations$settings$mimic$en mimic = Translations$settings$mimic$en.internal(_root);
	late final Translations$settings$updates$en updates = Translations$settings$updates$en.internal(_root);

	/// en: 'Background downloads on Wi-Fi only'
	String get backgroundWifiOnly => 'Background downloads on Wi-Fi only';

	late final Translations$settings$about$en about = Translations$settings$about$en.internal(_root);
	late final Translations$settings$killSwitch$en killSwitch = Translations$settings$killSwitch$en.internal(_root);
	late final Translations$settings$notifications$en notifications = Translations$settings$notifications$en.internal(_root);
}

// Path: routingImport
class Translations$routingImport$en {
	Translations$routingImport$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Import routing profile'
	String get title => 'Import routing profile';

	/// en: 'Name'
	String get name => 'Name';

	/// en: 'Rules'
	String get rules => 'Rules';

	/// en: 'DNS through VPN'
	String get dnsThroughVpn => 'DNS through VPN';

	/// en: 'DNS bypassing VPN'
	String get dnsBypassVpn => 'DNS bypassing VPN';

	/// en: 'A group with this name exists'
	String get nameTaken => 'A group with this name exists';

	/// en: '(one) {$n rule sends traffic outside the VPN} (other) {$n rules send traffic outside the VPN}'
	String outsideVpn({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} rule sends traffic outside the VPN',
		other: '${n} rules send traffic outside the VPN',
	);
}

// Path: routingLink
class Translations$routingLink$en {
	Translations$routingLink$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$routingLink$refused$en refused = Translations$routingLink$refused$en.internal(_root);
}

// Path: diagnostics
class Translations$diagnostics$en {
	Translations$diagnostics$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Diagnostics'
	String get title => 'Diagnostics';

	/// en: 'Diagnostics report'
	String get reportTitle => 'Diagnostics report';

	/// en: 'Check addresses'
	String get checkAddresses => 'Check addresses';

	/// en: 'Add address'
	String get addAddress => 'Add address';

	/// en: 'Address removed'
	String get addressRemoved => 'Address removed';

	/// en: 'Run'
	String get run => 'Run';

	/// en: 'Stop'
	String get stop => 'Stop';

	/// en: 'Waiting'
	String get waiting => 'Waiting';

	/// en: 'Connect'
	String get connect => 'Connect';

	/// en: 'Checks'
	String get checks => 'Checks';

	/// en: '(one) {$done of $n server} (other) {$done of $n servers}'
	String progress({required num n, required Object done}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${done} of ${n} server',
		other: '${done} of ${n} servers',
	);

	/// en: '(other) {$n servers, $checked to check}'
	String serversToCheck({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		other: '${n} servers, ${checked} to check',
	);

	/// en: '(one) {$answering of $n server answering} (other) {$answering of $n servers answering}'
	String answering({required num n, required Object answering}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${answering} of ${n} server answering',
		other: '${answering} of ${n} servers answering',
	);

	/// en: '(one) {Stopped at $checked of $n server} (other) {Stopped at $checked of $n servers}'
	String stoppedAt({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Stopped at ${checked} of ${n} server',
		other: 'Stopped at ${checked} of ${n} servers',
	);

	/// en: 'Open provider support'
	String get openProviderSupport => 'Open provider support';

	/// en: 'The report could not be saved'
	String get saveFailed => 'The report could not be saved';

	late final Translations$diagnostics$failure$en failure = Translations$diagnostics$failure$en.internal(_root);
	late final Translations$diagnostics$discard$en discard = Translations$diagnostics$discard$en.internal(_root);
}

// Path: accessibility
class Translations$accessibility$en {
	Translations$accessibility$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Add to favourites'
	String get addFavourite => 'Add to favourites';

	/// en: 'Remove from favourites'
	String get removeFavourite => 'Remove from favourites';

	/// en: 'Ping server'
	String get pingServer => 'Ping server';

	/// en: 'Add configuration'
	String get add => 'Add configuration';

	/// en: 'Scan QR code'
	String get scanQr => 'Scan QR code';

	/// en: 'Notifications'
	String get notifications => 'Notifications';

	/// en: 'Back'
	String get back => 'Back';

	/// en: 'Back to top'
	String get backToTop => 'Back to top';

	/// en: 'Close'
	String get close => 'Close';

	/// en: 'Minimize'
	String get minimize => 'Minimize';

	/// en: 'Paste'
	String get paste => 'Paste';

	/// en: 'Update'
	String get update => 'Update';

	/// en: 'Copy'
	String get copy => 'Copy';

	/// en: 'Share'
	String get share => 'Share';

	/// en: 'Show address'
	String get showAddress => 'Show address';

	/// en: 'Hide address'
	String get hideAddress => 'Hide address';

	/// en: 'More options'
	String get moreOptions => 'More options';

	/// en: 'Connect'
	String get connect => 'Connect';

	/// en: 'Disconnect'
	String get disconnect => 'Disconnect';

	/// en: 'Cancel connection'
	String get cancelConnection => 'Cancel connection';

	/// en: 'Retry'
	String get retry => 'Retry';

	/// en: 'Connecting'
	String get connecting => 'Connecting';
}

// Path: tray
class Translations$tray$en {
	Translations$tray$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$tray$status$en status = Translations$tray$status$en.internal(_root);

	/// en: 'Connect'
	String get connect => 'Connect';

	/// en: 'Disconnect'
	String get disconnect => 'Disconnect';

	/// en: 'Show window'
	String get showWindow => 'Show window';

	/// en: 'Quit Glitch'
	String get quit => 'Quit ${_root.appName}';

	/// en: 'Glitch $status'
	String tooltip({required Object status}) => '${_root.appName}\n${status}';

	late final Translations$tray$firstClose$en firstClose = Translations$tray$firstClose$en.internal(_root);

	/// en: 'Proxy $address'
	String proxy({required Object address}) => 'Proxy ${address}';

	/// en: 'System proxy $address'
	String systemProxy({required Object address}) => 'System proxy ${address}';

	/// en: 'VPN isn't connected. Administrator rights needed'
	String get signInNeedsAdministrator => 'VPN isn\'t connected. Administrator rights needed';

	/// en: 'Kill switch is blocking the internet'
	String get signInKillSwitch => 'Kill switch is blocking the internet';
}

// Path: notification
class Translations$notification$en {
	Translations$notification$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Glitch'
	String get title => _root.appName;

	/// en: 'VPN status'
	String get channel => 'VPN status';

	/// en: 'Connecting…'
	String get connecting => 'Connecting…';

	/// en: 'Connected'
	String get connected => 'Connected';

	/// en: 'Disconnecting…'
	String get disconnecting => 'Disconnecting…';

	/// en: 'Disconnect'
	String get disconnectAction => 'Disconnect';

	late final Translations$notification$units$en units = Translations$notification$units$en.internal(_root);

	/// en: 'App updates'
	String get channelUpdates => 'App updates';

	/// en: 'Announcements'
	String get channelAnnouncements => 'Announcements';

	/// en: 'Proxy $address'
	String proxy({required Object address}) => 'Proxy ${address}';
}

// Path: notificationCentre
class Translations$notificationCentre$en {
	Translations$notificationCentre$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Notifications'
	String get title => 'Notifications';

	/// en: 'No notifications'
	String get empty => 'No notifications';

	late final Translations$notificationCentre$time$en time = Translations$notificationCentre$time$en.internal(_root);

	/// en: 'Mark all as read'
	String get markAllRead => 'Mark all as read';

	/// en: 'Notification settings'
	String get settings => 'Notification settings';

	/// en: 'Clear all'
	String get clearAll => 'Clear all';

	/// en: 'Notifications cleared'
	String get cleared => 'Notifications cleared';

	/// en: 'Dismiss'
	String get dismiss => 'Dismiss';

	/// en: 'Unread'
	String get unread => 'Unread';

	late final Translations$notificationCentre$group$en group = Translations$notificationCentre$group$en.internal(_root);
	late final Translations$notificationCentre$kind$en kind = Translations$notificationCentre$kind$en.internal(_root);

	/// en: '(one) {$n new notification} (other) {$n new notifications}'
	String several({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} new notification',
		other: '${n} new notifications',
	);

	/// en: 'New notification'
	String get private => 'New notification';
}

// Path: subscriptionDetails
class Translations$subscriptionDetails$en {
	Translations$subscriptionDetails$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Subscription details'
	String get title => 'Subscription details';

	late final Translations$subscriptionDetails$section$en section = Translations$subscriptionDetails$section$en.internal(_root);
	late final Translations$subscriptionDetails$row$en row = Translations$subscriptionDetails$row$en.internal(_root);

	/// en: 'Auto'
	String get intervalAuto => 'Auto';

	/// en: 'From the settings'
	String get fromSettings => 'From the settings';
}

// Path: linkConfirm
class Translations$linkConfirm$en {
	Translations$linkConfirm$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$linkConfirm$section$en section = Translations$linkConfirm$section$en.internal(_root);
	late final Translations$linkConfirm$row$en row = Translations$linkConfirm$row$en.internal(_root);
}

// Path: hotspot
class Translations$hotspot$en {
	Translations$hotspot$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Wi-Fi hotspot'
	String get title => 'Wi-Fi hotspot';

	late final Translations$hotspot$state$en state = Translations$hotspot$state$en.internal(_root);
	late final Translations$hotspot$reason$en reason = Translations$hotspot$reason$en.internal(_root);
	late final Translations$hotspot$unavailable$en unavailable = Translations$hotspot$unavailable$en.internal(_root);

	/// en: 'Retry'
	String get retry => 'Retry';

	/// en: 'Share Wi-Fi'
	String get share => 'Share Wi-Fi';

	/// en: 'Wi-Fi network'
	String get network => 'Wi-Fi network';

	/// en: 'Network name'
	String get name => 'Network name';

	/// en: 'Password'
	String get password => 'Password';

	/// en: 'At least $min characters'
	String passwordShort({required Object min}) => 'At least ${min} characters';

	/// en: 'At most $max characters'
	String passwordLong({required Object max}) => 'At most ${max} characters';

	/// en: 'Latin letters, digits and symbols only'
	String get passwordChars => 'Latin letters, digits and symbols only';

	/// en: 'Up to $max devices can be blocked'
	String blockLimit({required Object max}) => 'Up to ${max} devices can be blocked';

	/// en: 'Band'
	String get band => 'Band';

	/// en: 'Auto'
	String get bandAuto => 'Auto';

	/// en: '2.4 GHz'
	String get band24 => '2.4 GHz';

	/// en: '5 GHz'
	String get band5 => '5 GHz';

	/// en: 'Block connections without VPN'
	String get blockWithoutVpn => 'Block connections without VPN';

	/// en: 'Kill switch is on'
	String get blockLockedByKillSwitch => 'Kill switch is on';

	/// en: 'Devices'
	String get devices => 'Devices';

	/// en: '$count of $max'
	String deviceCount({required Object count, required Object max}) => '${count} of ${max}';

	/// en: 'No devices connected'
	String get noDevices => 'No devices connected';

	/// en: 'Unnamed device'
	String get unnamedDevice => 'Unnamed device';

	/// en: 'Block'
	String get block => 'Block';

	/// en: 'Unblock'
	String get unblock => 'Unblock';

	/// en: 'Blocked'
	String get blocked => 'Blocked';

	/// en: 'Show password'
	String get showPassword => 'Show password';

	/// en: 'Hide password'
	String get hidePassword => 'Hide password';

	/// en: 'New password'
	String get newPassword => 'New password';
}

// Path: proxy
class Translations$proxy$en {
	Translations$proxy$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$proxy$mode$en mode = Translations$proxy$mode$en.internal(_root);

	/// en: 'Apps that don't use the proxy connect directly'
	String get scope => 'Apps that don\'t use the proxy connect directly';

	/// en: 'Auth'
	String get auth => 'Auth';

	/// en: 'No auth'
	String get noAuth => 'No auth';

	/// en: 'Login'
	String get login => 'Login';

	/// en: 'Latin letters, digits and - . _ ~'
	String get characters => 'Latin letters, digits and - . _ ~';

	late final Translations$proxy$warning$en warning = Translations$proxy$warning$en.internal(_root);
	late final Translations$proxy$port$en port = Translations$proxy$port$en.internal(_root);
	late final Translations$proxy$disableAuth$en disableAuth = Translations$proxy$disableAuth$en.internal(_root);

	/// en: 'Proxy not running'
	String get notRunning => 'Proxy not running';

	/// en: 'System proxy not running'
	String get systemNotRunning => 'System proxy not running';

	/// en: 'Copy as URL'
	String get copyAsUrl => 'Copy as URL';
}

// Path: deviceLink
class Translations$deviceLink$en {
	Translations$deviceLink$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Send to TV'
	String get sendToTv => 'Send to TV';

	/// en: 'Receive from TV'
	String get receiveFromTv => 'Receive from TV';

	/// en: 'Send to another device'
	String get sendToAnotherDevice => 'Send to another device';

	/// en: 'In Glitch on the other device, choose Send to TV and enter the address and code'
	String get chooseSendToTv => 'In ${_root.appName} on the other device, choose Send to TV and enter the address and code';

	/// en: 'In Glitch on the other device, choose Receive from TV and enter the address and code'
	String get chooseReceiveFromTv => 'In ${_root.appName} on the other device, choose Receive from TV and enter the address and code';

	/// en: 'Scan with your phone's camera'
	String get scanWithCamera => 'Scan with your phone\'s camera';

	/// en: 'Same network on both devices'
	String get sameNetwork => 'Same network on both devices';

	/// en: 'Address'
	String get address => 'Address';

	/// en: 'Code'
	String get code => 'Code';

	/// en: 'Closes in $time'
	String closesIn({required Object time}) => 'Closes in ${time}';

	/// en: 'Code expired'
	String get codeExpired => 'Code expired';

	/// en: 'New code'
	String get newCode => 'New code';

	/// en: 'Send'
	String get send => 'Send';

	/// en: '(one) {$n record} (other) {$n records}'
	String records({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} record',
		other: '${n} records',
	);

	/// en: 'Sent to $name'
	String sentTo({required Object name}) => 'Sent to ${name}';

	/// en: 'Press Add on the TV'
	String get pressAddOnTv => 'Press Add on the TV';

	/// en: 'Shown on the TV under the QR code'
	String get codeSource => 'Shown on the TV under the QR code';

	/// en: 'Connect'
	String get connect => 'Connect';

	/// en: '(one) {Wrong code, $n try left} (other) {Wrong code, $n tries left}'
	String wrongCode({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Wrong code, ${n} try left',
		other: 'Wrong code, ${n} tries left',
	);

	/// en: 'Code expired. Press New code on the TV'
	String get codeExpiredHint => 'Code expired. Press New code on the TV';

	/// en: 'Press New code on the TV'
	String get pressNewCode => 'Press New code on the TV';

	/// en: 'TV not reached'
	String get tvNotReached => 'TV not reached';

	/// en: 'Scan again'
	String get scanAgain => 'Scan again';

	/// en: 'Too large to transfer'
	String get tooLarge => 'Too large to transfer';

	/// en: 'Connection lost. Try again'
	String get connectionLost => 'Connection lost. Try again';

	/// en: 'Data can't be read'
	String get unreadableData => 'Data can\'t be read';

	/// en: 'Connection closed'
	String get closed => 'Connection closed';

	/// en: 'To $name'
	String to({required Object name}) => 'To ${name}';

	/// en: 'From $name'
	String from({required Object name}) => 'From ${name}';

	/// en: 'Receiving from $name'
	String receivingFrom({required Object name}) => 'Receiving from ${name}';

	/// en: 'Receiving from another device'
	String get receivingFromAnotherDevice => 'Receiving from another device';

	/// en: 'TV'
	String get tvName => 'TV';

	/// en: 'No network connection'
	String get noNetwork => 'No network connection';

	/// en: 'Connect the TV to Wi-Fi or Ethernet'
	String get noNetworkHint => 'Connect the TV to Wi-Fi or Ethernet';

	/// en: 'Sending to $name'
	String sendingTo({required Object name}) => 'Sending to ${name}';

	/// en: 'Sending to another device'
	String get sendingToAnotherDevice => 'Sending to another device';
}

// Path: scanner
class Translations$scanner$en {
	Translations$scanner$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Scan QR code'
	String get title => 'Scan QR code';

	/// en: 'Not a Glitch code'
	String get notGlitchCode => 'Not a ${_root.appName} code';

	/// en: 'Connecting'
	String get connecting => 'Connecting';
}

// Path: onboarding
class Translations$onboarding$en {
	Translations$onboarding$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$onboarding$addServers$en addServers = Translations$onboarding$addServers$en.internal(_root);

	/// en: 'Change it later in Settings'
	String get changeLater => 'Change it later in Settings';

	late final Translations$onboarding$homeStyle$en homeStyle = Translations$onboarding$homeStyle$en.internal(_root);
	late final Translations$onboarding$mode$en mode = Translations$onboarding$mode$en.internal(_root);

	/// en: 'Other ways'
	String get otherWays => 'Other ways';

	late final Translations$onboarding$vpnDisclosure$en vpnDisclosure = Translations$onboarding$vpnDisclosure$en.internal(_root);
	late final Translations$onboarding$notifications$en notifications = Translations$onboarding$notifications$en.internal(_root);
}

// Path: vpnConsent
class Translations$vpnConsent$en {
	Translations$vpnConsent$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Another app is set as always-on VPN'
	String get alwaysOnElsewhere => 'Another app is set as always-on VPN';

	/// en: 'VPN settings'
	String get vpnSettings => 'VPN settings';

	/// en: 'Another VPN app took over the connection'
	String get taken => 'Another VPN app took over the connection';
}

// Path: batteryRequest
class Translations$batteryRequest$en {
	Translations$batteryRequest$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'The system stopped the VPN in the background'
	String get stoppedBySystem => 'The system stopped the VPN in the background';
}

// Path: linkWarning
class Translations$linkWarning$en {
	Translations$linkWarning$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Open this link?'
	String get title => 'Open this link?';

	/// en: 'Not a Glitch link. Open at your own risk.'
	String get line => 'Not a ${_root.appName} link. Open at your own risk.';

	/// en: 'Open'
	String get open => 'Open';
}

// Path: appUpdate
class Translations$appUpdate$en {
	Translations$appUpdate$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Glitch $version'
	String title({required Object version}) => '${_root.appName} ${version}';

	/// en: 'Installed'
	String get installed => 'Installed';

	/// en: 'This version fixes a security issue.'
	String get securityNote => 'This version fixes a security issue.';

	/// en: 'Later'
	String get later => 'Later';

	/// en: 'Update'
	String get update => 'Update';

	late final Translations$appUpdate$opens$en opens = Translations$appUpdate$opens$en.internal(_root);

	/// en: 'Install'
	String get install => 'Install';

	/// en: 'The VPN pauses during the install and reconnects by itself.'
	String get disconnects => 'The VPN pauses during the install and reconnects by itself.';

	/// en: 'The VPN stops during the install. Open the app to reconnect.'
	String get stopsDuringInstall => 'The VPN stops during the install. Open the app to reconnect.';

	/// en: 'The VPN connects by itself after the install.'
	String get connectsAfterInstall => 'The VPN connects by itself after the install.';

	/// en: 'Settings › Connection › Start automatically'
	String get autostartPath => 'Settings › Connection › Start automatically';

	late final Translations$appUpdate$failed$en failed = Translations$appUpdate$failed$en.internal(_root);

	/// en: 'Try again'
	String get tryAgain => 'Try again';

	/// en: 'Open release'
	String get openRelease => 'Open release';

	late final Translations$appUpdate$allow$en allow = Translations$appUpdate$allow$en.internal(_root);

	/// en: 'Open settings'
	String get openSettings => 'Open settings';

	late final Translations$appUpdate$tvAllow$en tvAllow = Translations$appUpdate$tvAllow$en.internal(_root);
}

// Path: connectionInfo.address
class Translations$connectionInfo$address$en {
	Translations$connectionInfo$address$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Not reported yet'
	String get pending => 'Not reported yet';

	/// en: 'Off for this session'
	String get disabled => 'Off for this session';

	/// en: 'Could not be checked'
	String get failed => 'Could not be checked';

	/// en: 'Not available'
	String get absent => 'Not available';
}

// Path: connectionInfo.live
class Translations$connectionInfo$live$en {
	Translations$connectionInfo$live$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '(one) {Balancing across $n server} (other) {Balancing across $n servers}'
	String balancing({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Balancing across ${n} server',
		other: 'Balancing across ${n} servers',
	);
}

// Path: connectionInfo.state
class Translations$connectionInfo$state$en {
	Translations$connectionInfo$state$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Connected'
	String get connected => 'Connected';

	/// en: 'Connecting'
	String get connecting => 'Connecting';

	/// en: 'VPN is off, connecting'
	String get tunnelGone => 'VPN is off, connecting';

	/// en: 'Reconnecting'
	String get reconnecting => 'Reconnecting';

	/// en: 'Disconnecting'
	String get disconnecting => 'Disconnecting';

	/// en: 'Disconnected'
	String get disconnected => 'Disconnected';

	/// en: 'Error'
	String get error => 'Error';
}

// Path: logs.levels
class Translations$logs$levels$en {
	Translations$logs$levels$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Off'
	String get off => 'Off';

	/// en: 'Error'
	String get errors => 'Error';

	/// en: 'Info'
	String get info => 'Info';

	/// en: 'Debug'
	String get debug => 'Debug';
}

// Path: home.exit
class Translations$home$exit$en {
	Translations$home$exit$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Exit Glitch?'
	String get title => 'Exit ${_root.appName}?';

	/// en: 'The VPN stays on.'
	String get body => 'The VPN stays on.';

	/// en: 'Exit'
	String get verb => 'Exit';
}

// Path: home.empty
class Translations$home$empty$en {
	Translations$home$empty$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'No servers'
	String get title => 'No servers';

	/// en: 'Add your VPN subscription or your own config'
	String get description => 'Add your VPN subscription or your own config';

	/// en: 'Add configuration'
	String get action => 'Add configuration';
}

// Path: home.confirmDelete
class Translations$home$confirmDelete$en {
	Translations$home$confirmDelete$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Delete provider?'
	String get providerTitle => 'Delete provider?';

	/// en: 'Its servers and routing group are deleted too.'
	String get providerBody => 'Its servers and routing group are deleted too.';

	/// en: 'The VPN will disconnect. The provider's servers and rules will be deleted'
	String get providerInUseBody => 'The VPN will disconnect. The provider\'s servers and rules will be deleted';

	/// en: 'The VPN will disconnect'
	String get serverInUseBody => 'The VPN will disconnect';

	/// en: 'The VPN will disconnect, Kill switch will block the internet. The provider's servers and rules will be deleted'
	String get providerInUseKillSwitchBody => 'The VPN will disconnect, Kill switch will block the internet. The provider\'s servers and rules will be deleted';

	/// en: 'The VPN will disconnect, Kill switch will block the internet'
	String get serverInUseKillSwitchBody => 'The VPN will disconnect, Kill switch will block the internet';

	/// en: 'The proxy will disconnect. The provider's servers and rules will be deleted'
	String get providerInUseProxyBody => 'The proxy will disconnect. The provider\'s servers and rules will be deleted';

	/// en: 'The proxy will disconnect'
	String get serverInUseProxyBody => 'The proxy will disconnect';

	/// en: 'Delete server?'
	String get serverTitle => 'Delete server?';
}

// Path: home.deleteServer
class Translations$home$deleteServer$en {
	Translations$home$deleteServer$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Server deleted'
	String get message => 'Server deleted';

	/// en: 'Undo'
	String get undo => 'Undo';
}

// Path: home.status
class Translations$home$status$en {
	Translations$home$status$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Not connected'
	String get notConnected => 'Not connected';

	/// en: 'No server'
	String get noServer => 'No server';

	/// en: 'Collecting information'
	String get collecting => 'Collecting information';

	/// en: 'Switching'
	String get switching => 'Switching';

	/// en: 'Switching to $server'
	String switchingTo({required Object server}) => 'Switching to ${server}';

	/// en: 'Waiting for network'
	String get waitingForNetwork => 'Waiting for network';
}

// Path: home.action
class Translations$home$action$en {
	Translations$home$action$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Change server'
	String get changeServer => 'Change server';

	/// en: 'Change port'
	String get changePort => 'Change port';

	/// en: 'VPN mode'
	String get vpnMode => 'VPN mode';

	/// en: 'Proxy mode'
	String get proxyMode => 'Proxy mode';

	/// en: 'Connect'
	String get connect => 'Connect';
}

// Path: addConfig.camera
class Translations$addConfig$camera$en {
	Translations$addConfig$camera$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Camera access is off'
	String get off => 'Camera access is off';

	/// en: 'Allow access'
	String get allow => 'Allow access';

	/// en: 'Camera is unavailable'
	String get unavailable => 'Camera is unavailable';
}

// Path: addConfig.formats
class Translations$addConfig$formats$en {
	Translations$addConfig$formats$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Supported formats'
	String get toggle => 'Supported formats';

	/// en: 'Deep links'
	String get deepLinks => 'Deep links';

	/// en: 'Server links'
	String get serverLinks => 'Server links';

	/// en: 'Config files'
	String get configFiles => 'Config files';

	/// en: 'Read more on $host'
	String docs({required Object host}) => 'Read more on ${host}';
}

// Path: addConfig.facts
class Translations$addConfig$facts$en {
	Translations$addConfig$facts$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Servers'
	String get servers => 'Servers';

	/// en: 'Traffic limit'
	String get trafficLimit => 'Traffic limit';

	/// en: 'Limit resets'
	String get trafficReset => 'Limit resets';

	/// en: 'Expires'
	String get expires => 'Expires';
}

// Path: addConfig.failure
class Translations$addConfig$failure$en {
	Translations$addConfig$failure$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Server unavailable ($status)'
	String serverUnavailable({required Object status}) => 'Server unavailable (${status})';

	/// en: 'Too many requests ($status)'
	String tooManyRequests({required Object status}) => 'Too many requests (${status})';

	/// en: 'Timed out'
	String get timeout => 'Timed out';

	/// en: 'TLS handshake failed'
	String get tls => 'TLS handshake failed';

	/// en: 'Not found ($status)'
	String notFound({required Object status}) => 'Not found (${status})';

	/// en: 'Rejected by the provider ($status)'
	String rejected({required Object status}) => 'Rejected by the provider (${status})';

	/// en: 'Couldn't be fetched'
	String get other => 'Couldn\'t be fetched';
}

// Path: addConfig.exit
class Translations$addConfig$exit$en {
	Translations$addConfig$exit$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Stop adding?'
	String get title => 'Stop adding?';

	/// en: 'Nothing will be saved.'
	String get body => 'Nothing will be saved.';

	/// en: 'Stop'
	String get verb => 'Stop';
}

// Path: editConfig.discard
class Translations$editConfig$discard$en {
	Translations$editConfig$discard$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Discard changes?'
	String get title => 'Discard changes?';

	/// en: 'The server keeps its config.'
	String get body => 'The server keeps its config.';

	/// en: 'Discard'
	String get verb => 'Discard';
}

// Path: subscription.expiresIn
class Translations$subscription$expiresIn$en {
	Translations$subscription$expiresIn$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '(one) {Expires in $n day} (other) {Expires in $n days}'
	String days({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Expires in ${n} day',
		other: 'Expires in ${n} days',
	);

	/// en: '(one) {Expires in $n hour} (other) {Expires in $n hours}'
	String hours({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Expires in ${n} hour',
		other: 'Expires in ${n} hours',
	);

	/// en: '(one) {Expires in $n minute} (other) {Expires in $n minutes}'
	String minutes({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Expires in ${n} minute',
		other: 'Expires in ${n} minutes',
	);
}

// Path: subscription.noServers
class Translations$subscription$noServers$en {
	Translations$subscription$noServers$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Address unreachable'
	String get unreachable => 'Address unreachable';

	/// en: '$host, timed out'
	String hostTimedOut({required Object host}) => '${host}, timed out';

	/// en: 'Device limit reached'
	String get deviceLimit => 'Device limit reached';

	/// en: 'Subscription expired'
	String get expired => 'Subscription expired';

	/// en: 'Traffic used up'
	String get trafficUsed => 'Traffic used up';

	/// en: 'Resets $date'
	String resets({required Object date}) => 'Resets ${date}';

	/// en: 'No subscription at this link'
	String get noSubscription => 'No subscription at this link';

	/// en: 'Subscription is too large'
	String get tooLarge => 'Subscription is too large';

	/// en: 'Link leads to insecure http'
	String get insecureRedirect => 'Link leads to insecure http';

	/// en: 'Unsupported server format'
	String get unsupportedFormat => 'Unsupported server format';

	/// en: 'Download blocked by Kill switch'
	String get killSwitch => 'Download blocked by Kill switch';

	/// en: 'Connect or turn off Kill switch'
	String get connectOrTurnOff => 'Connect or turn off Kill switch';

	/// en: 'Restart the computer'
	String get restartComputer => 'Restart the computer';

	late final Translations$subscription$noServers$letThrough$en letThrough = Translations$subscription$noServers$letThrough$en.internal(_root);
}

// Path: subscription.bypassKillSwitch
class Translations$subscription$bypassKillSwitch$en {
	Translations$subscription$bypassKillSwitch$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Update "$name" bypassing Kill switch?'
	String update({required Object name}) => 'Update "${name}" bypassing Kill switch?';

	/// en: 'Update all subscriptions bypassing Kill switch?'
	String get updateAll => 'Update all subscriptions bypassing Kill switch?';

	/// en: 'Add subscription bypassing Kill switch?'
	String get add => 'Add subscription bypassing Kill switch?';

	/// en: 'The request to $host goes without the VPN.'
	String request({required Object host}) => 'The request to ${host} goes without the VPN.';

	/// en: 'The request to $host goes without the VPN or encryption.'
	String requestUnencrypted({required Object host}) => 'The request to ${host} goes without the VPN or encryption.';

	/// en: 'The requests to the providers go without the VPN.'
	String get requests => 'The requests to the providers go without the VPN.';

	/// en: 'The requests to the providers go without the VPN, not all encrypted.'
	String get requestsPartlyUnencrypted => 'The requests to the providers go without the VPN, not all encrypted.';

	/// en: '$request To update through the VPN, connect first.'
	String connectToUpdate({required Object request}) => '${request} To update through the VPN, connect first.';

	/// en: '$request To load it through the VPN, connect first.'
	String connectToLoad({required Object request}) => '${request} To load it through the VPN, connect first.';
}

// Path: serverSelection.serverMenu
class Translations$serverSelection$serverMenu$en {
	Translations$serverSelection$serverMenu$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Add to favourites'
	String get addFavourite => 'Add to favourites';

	/// en: 'Remove from favourites'
	String get removeFavourite => 'Remove from favourites';

	/// en: 'Check ping'
	String get checkPing => 'Check ping';

	/// en: 'Edit config'
	String get editConfig => 'Edit config';
}

// Path: serverSelection.search
class Translations$serverSelection$search$en {
	Translations$serverSelection$search$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Search by name, protocol or country'
	String get all => 'Search by name, protocol or country';

	/// en: 'Search all servers'
	String get allServers => 'Search all servers';

	/// en: 'Search in $provider'
	String inProvider({required Object provider}) => 'Search in ${provider}';
}

// Path: serverSelection.auto
class Translations$serverSelection$auto$en {
	Translations$serverSelection$auto$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Auto'
	String get title => 'Auto';

	/// en: 'Automatic'
	String get chip => 'Automatic';

	/// en: 'All providers'
	String get allProviders => 'All providers';
}

// Path: serverSelection.meta
class Translations$serverSelection$meta$en {
	Translations$serverSelection$meta$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Payment required'
	String get paymentRequired => 'Payment required';

	/// en: 'traffic ended'
	String get trafficEnded => 'traffic ended';

	/// en: '$used of $limit $unit'
	String traffic({required Object used, required Object limit, required Object unit}) => '${used} of ${limit} ${unit}';
}

// Path: serverSelection.summary
class Translations$serverSelection$summary$en {
	Translations$serverSelection$summary$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Limit (reached)'
	String get limitReached => 'Limit (reached)';

	/// en: 'Check ping'
	String get checkPing => 'Check ping';
}

// Path: serverSelection.shareRows
class Translations$serverSelection$shareRows$en {
	Translations$serverSelection$shareRows$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Server'
	String get server => 'Server';

	/// en: 'Link'
	String get link => 'Link';

	/// en: 'Config'
	String get config => 'Config';
}

// Path: serverSelection.table
class Translations$serverSelection$table$en {
	Translations$serverSelection$table$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Server'
	String get server => 'Server';

	/// en: 'Ping'
	String get ping => 'Ping';

	/// en: 'Updated'
	String get updated => 'Updated';
}

// Path: geo.refresh
class Translations$geo$refresh$en {
	Translations$geo$refresh$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'The geo database is too large to download'
	String get tooLarge => 'The geo database is too large to download';

	/// en: 'The geo database could not be downloaded'
	String get unreachable => 'The geo database could not be downloaded';

	/// en: 'The downloaded file is not a valid geo database'
	String get unparseable => 'The downloaded file is not a valid geo database';
}

// Path: settings.reduceMotion
class Translations$settings$reduceMotion$en {
	Translations$settings$reduceMotion$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Reduce motion'
	String get title => 'Reduce motion';

	/// en: 'Still logo and connect button'
	String get description => 'Still logo and connect button';
}

// Path: settings.homeStyle
class Translations$settings$homeStyle$en {
	Translations$settings$homeStyle$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Home style'
	String get title => 'Home style';

	/// en: 'Button'
	String get button => 'Button';

	/// en: 'List'
	String get list => 'List';

	/// en: 'Table'
	String get table => 'Table';
}

// Path: settings.connectButton
class Translations$settings$connectButton$en {
	Translations$settings$connectButton$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Connect button'
	String get title => 'Connect button';

	/// en: 'Glitch Dog'
	String get glitchDog => 'Glitch Dog';

	/// en: 'Power Comet'
	String get powerComet => 'Power Comet';
}

// Path: settings.advancedSettings
class Translations$settings$advancedSettings$en {
	Translations$settings$advancedSettings$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Advanced settings'
	String get title => 'Advanced settings';

	/// en: 'Routing, DNS and connection in full'
	String get description => 'Routing, DNS and connection in full';
}

// Path: settings.language
class Translations$settings$language$en {
	Translations$settings$language$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Language'
	String get title => 'Language';

	/// en: 'English'
	String get en => 'English';

	/// en: 'Русский'
	String get ru => 'Русский';

	/// en: 'Deutsch'
	String get de => 'Deutsch';

	/// en: 'Español'
	String get es => 'Español';

	/// en: 'Türkçe'
	String get tr => 'Türkçe';

	/// en: '中文'
	String get zh => '中文';
}

// Path: settings.theme
class Translations$settings$theme$en {
	Translations$settings$theme$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'App theme'
	String get title => 'App theme';

	/// en: 'Dark'
	String get dark => 'Dark';

	/// en: 'Light Neutral'
	String get lightNeutral => 'Light Neutral';

	/// en: 'Light Rose'
	String get lightRose => 'Light Rose';

	/// en: 'Light Cyan'
	String get lightCyan => 'Light Cyan';
}

// Path: settings.scale
class Translations$settings$scale$en {
	Translations$settings$scale$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Interface scale'
	String get title => 'Interface scale';
}

// Path: settings.hwid
class Translations$settings$hwid$en {
	Translations$settings$hwid$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Share HWID with providers'
	String get title => 'Share HWID with providers';

	/// en: 'Lets providers enforce device limits'
	String get description => 'Lets providers enforce device limits';

	late final Translations$settings$hwid$change$en change = Translations$settings$hwid$change$en.internal(_root);
	late final Translations$settings$hwid$turnOff$en turnOff = Translations$settings$hwid$turnOff$en.internal(_root);
}

// Path: settings.routing
class Translations$settings$routing$en {
	Translations$settings$routing$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Routing'
	String get title => 'Routing';

	late final Translations$settings$routing$catchAll$en catchAll = Translations$settings$routing$catchAll$en.internal(_root);

	/// en: 'My rules'
	String get userRules => 'My rules';

	/// en: 'Provider rules'
	String get providerRules => 'Provider rules';

	/// en: 'Rules'
	String get rulesLabel => 'Rules';

	/// en: 'No rules'
	String get noRules => 'No rules';

	/// en: 'No rules, all traffic direct'
	String get noRulesAllDirect => 'No rules, all traffic direct';

	/// en: 'Add rule'
	String get addRule => 'Add rule';

	/// en: 'Open rule'
	String get openRule => 'Open rule';

	late final Translations$settings$routing$invalid$en invalid = Translations$settings$routing$invalid$en.internal(_root);
	late final Translations$settings$routing$ruleKind$en ruleKind = Translations$settings$routing$ruleKind$en.internal(_root);
	late final Translations$settings$routing$ruleOutcome$en ruleOutcome = Translations$settings$routing$ruleOutcome$en.internal(_root);
	late final Translations$settings$routing$appPicker$en appPicker = Translations$settings$routing$appPicker$en.internal(_root);

	/// en: 'value'
	String get entityHint => 'value';

	late final Translations$settings$routing$textView$en textView = Translations$settings$routing$textView$en.internal(_root);
	late final Translations$settings$routing$geo$en geo = Translations$settings$routing$geo$en.internal(_root);
	late final Translations$settings$routing$viewMode$en viewMode = Translations$settings$routing$viewMode$en.internal(_root);
	late final Translations$settings$routing$scope$en scope = Translations$settings$routing$scope$en.internal(_root);

	/// en: 'Applies to'
	String get appliesTo => 'Applies to';

	/// en: 'The first group that applies wins'
	String get orderNote => 'The first group that applies wins';

	late final Translations$settings$routing$fakeIp$en fakeIp = Translations$settings$routing$fakeIp$en.internal(_root);
	late final Translations$settings$routing$dns$en dns = Translations$settings$routing$dns$en.internal(_root);
	late final Translations$settings$routing$domainStrategy$en domainStrategy = Translations$settings$routing$domainStrategy$en.internal(_root);
	late final Translations$settings$routing$dnsServer$en dnsServer = Translations$settings$routing$dnsServer$en.internal(_root);
	late final Translations$settings$routing$group$en group = Translations$settings$routing$group$en.internal(_root);
	late final Translations$settings$routing$newGroup$en newGroup = Translations$settings$routing$newGroup$en.internal(_root);
	late final Translations$settings$routing$profile$en profile = Translations$settings$routing$profile$en.internal(_root);
	late final Translations$settings$routing$preview$en preview = Translations$settings$routing$preview$en.internal(_root);

	/// en: 'Choose apps'
	String get chooseApps => 'Choose apps';

	/// en: 'Choose processes'
	String get chooseProcesses => 'Choose processes';

	late final Translations$settings$routing$mode$en mode = Translations$settings$routing$mode$en.internal(_root);
	late final Translations$settings$routing$list$en list = Translations$settings$routing$list$en.internal(_root);
	late final Translations$settings$routing$outcome$en outcome = Translations$settings$routing$outcome$en.internal(_root);
	late final Translations$settings$routing$route$en route = Translations$settings$routing$route$en.internal(_root);
	late final Translations$settings$routing$entryKind$en entryKind = Translations$settings$routing$entryKind$en.internal(_root);
	late final Translations$settings$routing$entryStatus$en entryStatus = Translations$settings$routing$entryStatus$en.internal(_root);
	late final Translations$settings$routing$entryLeftOut$en entryLeftOut = Translations$settings$routing$entryLeftOut$en.internal(_root);

	/// en: '(one) {$n more rule in Advanced mode} (other) {$n more rules in Advanced mode}'
	String moreRules({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} more rule in Advanced mode',
		other: '${n} more rules in Advanced mode',
	);

	/// en: '(one) {$n rule with a server is in Table} (other) {$n rules with a server are in Table}'
	String namedInTable({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} rule with a server is in Table',
		other: '${n} rules with a server are in Table',
	);

	/// en: 'Ads and trackers'
	String get adsPreset => 'Ads and trackers';

	/// en: 'Its servers only'
	String get ownServers => 'Its servers only';

	late final Translations$settings$routing$outOfForce$en outOfForce = Translations$settings$routing$outOfForce$en.internal(_root);

	/// en: 'Priority'
	String get priority => 'Priority';

	/// en: '(one) {Rule removed} (other) {$n rules removed}'
	String removed({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Rule removed',
		other: '${n} rules removed',
	);

	/// en: 'Split tunneling'
	String get splitTunneling => 'Split tunneling';

	/// en: '(one) {$n app} (other) {$n apps}'
	String appCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} app',
		other: '${n} apps',
	);

	late final Translations$settings$routing$wizard$en wizard = Translations$settings$routing$wizard$en.internal(_root);
	late final Translations$settings$routing$form$en form = Translations$settings$routing$form$en.internal(_root);

	/// en: '$count selected'
	String selected({required Object count}) => '${count} selected';

	late final Translations$settings$routing$filter$en filter = Translations$settings$routing$filter$en.internal(_root);
}

// Path: settings.dns
class Translations$settings$dns$en {
	Translations$settings$dns$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '1.1.1.1'
	String get serverPlaceholder => '1.1.1.1';

	/// en: 'Supported formats: ip (port optional), https://, quic://, tls://, tcp://'
	String get serverFormats => 'Supported formats: ip (port optional), https://, quic://, tls://, tcp://';
}

// Path: settings.disableIpv6
class Translations$settings$disableIpv6$en {
	Translations$settings$disableIpv6$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Disable IPv6'
	String get title => 'Disable IPv6';

	/// en: 'Prevents IPv6 leaks'
	String get description => 'Prevents IPv6 leaks';
}

// Path: settings.disableUdp
class Translations$settings$disableUdp$en {
	Translations$settings$disableUdp$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Disable UDP'
	String get title => 'Disable UDP';

	/// en: 'Breaks QUIC, DoH and WebRTC'
	String get warning => 'Breaks QUIC, DoH and WebRTC';
}

// Path: settings.tlsFingerprint
class Translations$settings$tlsFingerprint$en {
	Translations$settings$tlsFingerprint$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'TLS fingerprint'
	String get title => 'TLS fingerprint';

	/// en: 'Overrides the server fingerprint'
	String get description => 'Overrides the server fingerprint';

	/// en: 'From the server'
	String get fromServer => 'From the server';
}

// Path: settings.pingAddress
class Translations$settings$pingAddress$en {
	Translations$settings$pingAddress$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Ping address'
	String get title => 'Ping address';

	/// en: 'Also used to check the connection'
	String get description => 'Also used to check the connection';

	/// en: 'Default'
	String get kDefault => 'Default';

	/// en: 'Custom'
	String get custom => 'Custom';
}

// Path: settings.autostart
class Translations$settings$autostart$en {
	Translations$settings$autostart$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Start automatically'
	String get title => 'Start automatically';

	/// en: 'Starts with the device'
	String get description => 'Starts with the device';

	late final Translations$settings$autostart$vpnAccess$en vpnAccess = Translations$settings$autostart$vpnAccess$en.internal(_root);
	late final Translations$settings$autostart$batteryUsage$en batteryUsage = Translations$settings$autostart$batteryUsage$en.internal(_root);

	/// en: 'Autostart'
	String get xiaomiAutostart => 'Autostart';

	/// en: 'Can't be checked'
	String get unreadable => 'Can\'t be checked';

	/// en: 'On'
	String get on => 'On';

	/// en: 'Off'
	String get off => 'Off';
}

// Path: settings.tab
class Translations$settings$tab$en {
	Translations$settings$tab$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'General'
	String get general => 'General';

	/// en: 'Connection'
	String get connection => 'Connection';

	/// en: 'About'
	String get about => 'About';
}

// Path: settings.engine
class Translations$settings$engine$en {
	Translations$settings$engine$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Engine'
	String get title => 'Engine';

	/// en: 'AUTO'
	String get auto => 'AUTO';

	/// en: 'Not in this build'
	String get unavailable => 'Not in this build';
}

// Path: settings.mimic
class Translations$settings$mimic$en {
	Translations$settings$mimic$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Disguise as app'
	String get title => 'Disguise as app';

	/// en: 'Home screen name and icon'
	String get description => 'Home screen name and icon';

	/// en: 'Fast Weather'
	String get weather => 'Fast Weather';

	/// en: 'Easy Cam'
	String get camera => 'Easy Cam';

	/// en: 'Glitch'
	String get glitch => _root.appName;

	late final Translations$settings$mimic$confirm$en confirm = Translations$settings$mimic$confirm$en.internal(_root);
}

// Path: settings.updates
class Translations$settings$updates$en {
	Translations$settings$updates$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Download updates'
	String get title => 'Download updates';

	/// en: 'Subscriptions and geo files'
	String get description => 'Subscriptions and geo files';

	/// en: 'Direct'
	String get direct => 'Direct';

	/// en: 'Through my proxy'
	String get proxy => 'Through my proxy';

	/// en: 'Through a server'
	String get server => 'Through a server';

	/// en: 'Updates now go through $provider Auto'
	String providerReset({required Object provider}) => 'Updates now go through ${provider} Auto';

	/// en: 'Updates now go directly'
	String get ownReset => 'Updates now go directly';

	/// en: 'Not a proxy address'
	String get proxyInvalid => 'Not a proxy address';
}

// Path: settings.about
class Translations$settings$about$en {
	Translations$settings$about$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Core'
	String get core => 'Core';

	/// en: 'Support'
	String get support => 'Support';

	/// en: 'Collect diagnostics'
	String get collectDiagnostics => 'Collect diagnostics';

	/// en: 'Telegram group'
	String get telegramGroup => 'Telegram group';

	late final Translations$settings$about$licences$en licences = Translations$settings$about$licences$en.internal(_root);
	late final Translations$settings$about$update$en update = Translations$settings$about$update$en.internal(_root);
}

// Path: settings.killSwitch
class Translations$settings$killSwitch$en {
	Translations$settings$killSwitch$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Kill switch'
	String get title => 'Kill switch';

	/// en: 'Set in Android VPN settings'
	String get description => 'Set in Android VPN settings';

	/// en: 'On'
	String get on => 'On';

	/// en: 'Off'
	String get off => 'Off';

	/// en: 'No internet while the VPN is off'
	String get windowsDescription => 'No internet while the VPN is off';

	/// en: 'The VPN service isn't running'
	String get unavailable => 'The VPN service isn\'t running';

	/// en: 'The VPN service needs a restart'
	String get needsRestart => 'The VPN service needs a restart';

	/// en: 'The VPN service doesn't start automatically'
	String get serviceNotAutomatic => 'The VPN service doesn\'t start automatically';

	late final Translations$settings$killSwitch$confirm$en confirm = Translations$settings$killSwitch$confirm$en.internal(_root);
	late final Translations$settings$killSwitch$launchOff$en launchOff = Translations$settings$killSwitch$launchOff$en.internal(_root);

	/// en: 'Kill switch is on. Connect first.'
	String get connectFirst => 'Kill switch is on. Connect first.';

	late final Translations$settings$killSwitch$keep$en keep = Translations$settings$killSwitch$keep$en.internal(_root);

	/// en: 'Kill switch is off. It was not kept.'
	String get notKept => 'Kill switch is off. It was not kept.';
}

// Path: settings.notifications
class Translations$settings$notifications$en {
	Translations$settings$notifications$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '$on of $total on'
	String announcementsOn({required Object on, required Object total}) => '${on} of ${total} on';

	/// en: 'Off'
	String get off => 'Off';

	/// en: 'Test versions'
	String get testVersions => 'Test versions';

	/// en: 'System notifications'
	String get systemSection => 'System notifications';

	/// en: 'Sound'
	String get sound => 'Sound';

	/// en: 'Silent'
	String get silent => 'Silent';
}

// Path: routingLink.refused
class Translations$routingLink$refused$en {
	Translations$routingLink$refused$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Geo file address refused'
	String get geoAddress => 'Geo file address refused';

	/// en: 'DNS server list refused'
	String get resolvers => 'DNS server list refused';

	/// en: 'Domain Strategy refused'
	String get domainStrategy => 'Domain Strategy refused';

	/// en: 'Profile refused'
	String get profile => 'Profile refused';
}

// Path: diagnostics.failure
class Translations$diagnostics$failure$en {
	Translations$diagnostics$failure$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Connection refused'
	String get refused => 'Connection refused';

	/// en: 'Unreachable'
	String get unreachable => 'Unreachable';

	/// en: 'TLS handshake failed'
	String get tlsHandshake => 'TLS handshake failed';

	/// en: 'DNS lookup failed'
	String get nameNotResolved => 'DNS lookup failed';

	/// en: 'Connection closed'
	String get closed => 'Connection closed';

	/// en: 'Protocol not supported'
	String get notCarried => 'Protocol not supported';

	/// en: 'Engine refused'
	String get engineRefused => 'Engine refused';

	/// en: 'Connection failed'
	String get other => 'Connection failed';
}

// Path: diagnostics.discard
class Translations$diagnostics$discard$en {
	Translations$diagnostics$discard$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Discard the report?'
	String get title => 'Discard the report?';

	/// en: 'It is not saved or shared yet.'
	String get body => 'It is not saved or shared yet.';

	/// en: 'Discard'
	String get verb => 'Discard';
}

// Path: tray.status
class Translations$tray$status$en {
	Translations$tray$status$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Not connected'
	String get notConnected => 'Not connected';

	/// en: 'Connecting to $server…'
	String connecting({required Object server}) => 'Connecting to ${server}…';

	/// en: 'Switching to $server'
	String switching({required Object server}) => 'Switching to ${server}';

	/// en: 'Connected to $server'
	String connected({required Object server}) => 'Connected to ${server}';

	/// en: 'Connection failed'
	String get failed => 'Connection failed';
}

// Path: tray.firstClose
class Translations$tray$firstClose$en {
	Translations$tray$firstClose$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Still running in the tray'
	String get title => 'Still running in the tray';

	/// en: 'To quit, use the tray icon's menu.'
	String get body => 'To quit, use the tray icon\'s menu.';
}

// Path: notification.units
class Translations$notification$units$en {
	Translations$notification$units$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'B'
	String get bytes => 'B';

	/// en: 'KB'
	String get kilobytes => 'KB';

	/// en: 'MB'
	String get megabytes => 'MB';

	/// en: 'GB'
	String get gigabytes => 'GB';

	/// en: 'TB'
	String get terabytes => 'TB';
}

// Path: notificationCentre.time
class Translations$notificationCentre$time$en {
	Translations$notificationCentre$time$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Just now'
	String get now => 'Just now';

	/// en: '$n min ago'
	String minutes({required Object n}) => '${n} min ago';

	/// en: '$n h ago'
	String hours({required Object n}) => '${n} h ago';

	/// en: '(one) {$n day ago} (other) {$n days ago}'
	String days({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} day ago',
		other: '${n} days ago',
	);

	/// en: 'Yesterday'
	String get yesterday => 'Yesterday';
}

// Path: notificationCentre.group
class Translations$notificationCentre$group$en {
	Translations$notificationCentre$group$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Today'
	String get today => 'Today';

	/// en: 'This week'
	String get thisWeek => 'This week';
}

// Path: notificationCentre.kind
class Translations$notificationCentre$kind$en {
	Translations$notificationCentre$kind$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$notificationCentre$kind$version$en version = Translations$notificationCentre$kind$version$en.internal(_root);
	late final Translations$notificationCentre$kind$security$en security = Translations$notificationCentre$kind$security$en.internal(_root);
	late final Translations$notificationCentre$kind$refused$en refused = Translations$notificationCentre$kind$refused$en.internal(_root);
}

// Path: subscriptionDetails.section
class Translations$subscriptionDetails$section$en {
	Translations$subscriptionDetails$section$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Subscription'
	String get subscription => 'Subscription';

	/// en: 'Updates'
	String get updates => 'Updates';

	/// en: 'Routing profile'
	String get routingProfile => 'Routing profile';

	/// en: 'Connection'
	String get connection => 'Connection';
}

// Path: subscriptionDetails.row
class Translations$subscriptionDetails$row$en {
	Translations$subscriptionDetails$row$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Address'
	String get address => 'Address';

	/// en: 'Updated'
	String get updated => 'Updated';

	/// en: 'Interval'
	String get interval => 'Interval';

	/// en: 'Through VPN'
	String get throughVpn => 'Through VPN';

	/// en: 'Bypass VPN'
	String get bypassVpn => 'Bypass VPN';

	/// en: 'TLS fingerprint'
	String get tlsFingerprint => 'TLS fingerprint';
}

// Path: linkConfirm.section
class Translations$linkConfirm$section$en {
	Translations$linkConfirm$section$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Server'
	String get server => 'Server';
}

// Path: linkConfirm.row
class Translations$linkConfirm$row$en {
	Translations$linkConfirm$row$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Name'
	String get name => 'Name';

	/// en: 'SNI'
	String get sni => 'SNI';

	/// en: 'Path'
	String get path => 'Path';
}

// Path: hotspot.state
class Translations$hotspot$state$en {
	Translations$hotspot$state$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Running'
	String get running => 'Running';

	/// en: 'Running without internet'
	String get runningNoInternet => 'Running without internet';

	/// en: 'Running without VPN'
	String get runningNoVpn => 'Running without VPN';

	/// en: 'Starting…'
	String get starting => 'Starting…';

	/// en: 'Couldn't start'
	String get failed => 'Couldn\'t start';

	/// en: 'Couldn't start: $reason'
	String failedWith({required Object reason}) => 'Couldn\'t start: ${reason}';
}

// Path: hotspot.reason
class Translations$hotspot$reason$en {
	Translations$hotspot$reason$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Wi-Fi is off'
	String get wifiOff => 'Wi-Fi is off';

	/// en: 'Wi-Fi adapter is busy'
	String get busy => 'Wi-Fi adapter is busy';

	/// en: 'No Wi-Fi adapter'
	String get noAdapter => 'No Wi-Fi adapter';

	/// en: 'No internet connection'
	String get noConnection => 'No internet connection';

	/// en: 'Adapter can't host a hotspot'
	String get cannotHost => 'Adapter can\'t host a hotspot';

	/// en: 'Band unavailable beside your Wi-Fi'
	String get bandUnavailable => 'Band unavailable beside your Wi-Fi';

	/// en: 'Windows sharing service is broken'
	String get sharingBroken => 'Windows sharing service is broken';

	/// en: 'VPN service isn't responding'
	String get serviceUnavailable => 'VPN service isn\'t responding';

	/// en: 'Administrator rights required'
	String get needsAdmin => 'Administrator rights required';
}

// Path: hotspot.unavailable
class Translations$hotspot$unavailable$en {
	Translations$hotspot$unavailable$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'No Wi-Fi adapter'
	String get noAdapter => 'No Wi-Fi adapter';

	/// en: 'Not supported by the Wi-Fi adapter'
	String get hardware => 'Not supported by the Wi-Fi adapter';

	/// en: 'No internet connection'
	String get noConnection => 'No internet connection';
}

// Path: proxy.mode
class Translations$proxy$mode$en {
	Translations$proxy$mode$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Connection mode'
	String get title => 'Connection mode';

	/// en: 'VPN'
	String get vpn => 'VPN';

	/// en: 'Proxy'
	String get proxy => 'Proxy';

	/// en: 'System proxy'
	String get systemProxy => 'System proxy';
}

// Path: proxy.warning
class Translations$proxy$warning$en {
	Translations$proxy$warning$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Block connections without VPN is on'
	String get blockWithoutVpn => 'Block connections without VPN is on';

	/// en: 'Kill switch blocks the proxy'
	String get killSwitch => 'Kill switch blocks the proxy';
}

// Path: proxy.port
class Translations$proxy$port$en {
	Translations$proxy$port$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Port in use by another app'
	String get inUse => 'Port in use by another app';

	/// en: 'From 1024 to 65535'
	String get range => 'From 1024 to 65535';
}

// Path: proxy.disableAuth
class Translations$proxy$disableAuth$en {
	Translations$proxy$disableAuth$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Turn off auth?'
	String get title => 'Turn off auth?';

	/// en: 'Any app on this device can use the proxy.'
	String get body => 'Any app on this device can use the proxy.';
}

// Path: onboarding.addServers
class Translations$onboarding$addServers$en {
	Translations$onboarding$addServers$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Add servers'
	String get title => 'Add servers';

	/// en: 'Paste link or config'
	String get pasteLink => 'Paste link or config';

	/// en: 'From a provider or another device'
	String get scanDescription => 'From a provider or another device';
}

// Path: onboarding.homeStyle
class Translations$onboarding$homeStyle$en {
	Translations$onboarding$homeStyle$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Large Connect button'
	String get captionButton => 'Large Connect button';

	/// en: 'Servers on Home'
	String get captionList => 'Servers on Home';

	/// en: 'Servers in a table'
	String get captionTable => 'Servers in a table';
}

// Path: onboarding.mode
class Translations$onboarding$mode$en {
	Translations$onboarding$mode$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Settings mode'
	String get title => 'Settings mode';

	/// en: 'Standard'
	String get standard => 'Standard';

	/// en: 'Connect and choose servers'
	String get standardDescription => 'Connect and choose servers';

	/// en: 'Advanced'
	String get advanced => 'Advanced';
}

// Path: onboarding.vpnDisclosure
class Translations$onboarding$vpnDisclosure$en {
	Translations$onboarding$vpnDisclosure$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'VPN connection'
	String get title => 'VPN connection';

	/// en: 'Glitch connects through Android's VPN service.'
	String get line => '${_root.appName} connects through Android\'s VPN service.';

	/// en: 'Traffic goes through the server you chose'
	String get routeTitle => 'Traffic goes through the server you chose';

	/// en: 'Your routing rules decide which traffic.'
	String get routeDescription => 'Your routing rules decide which traffic.';

	/// en: 'No telemetry'
	String get telemetryTitle => 'No telemetry';

	/// en: 'Glitch reports nothing about you. Whoever runs the server sees the traffic it carries.'
	String get telemetryDescription => '${_root.appName} reports nothing about you. Whoever runs the server sees the traffic it carries.';

	/// en: 'Android asks you to allow the connection next.'
	String get next => 'Android asks you to allow the connection next.';

	/// en: 'Glitch connects through Android's VPN service. Kill switch works only for apps allowed to use it.'
	String get killSwitchLine => '${_root.appName} connects through Android\'s VPN service. Kill switch works only for apps allowed to use it.';

	/// en: 'Android asks you to allow the connection next, then its VPN settings open.'
	String get killSwitchNext => 'Android asks you to allow the connection next, then its VPN settings open.';
}

// Path: onboarding.notifications
class Translations$onboarding$notifications$en {
	Translations$onboarding$notifications$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Notifications'
	String get title => 'Notifications';

	/// en: 'Connection status, announcements and app updates.'
	String get line => 'Connection status, announcements and app updates.';

	/// en: 'Android asks you to allow notifications next.'
	String get next => 'Android asks you to allow notifications next.';

	/// en: 'Don't ask again'
	String get dontAskAgain => 'Don\'t ask again';
}

// Path: appUpdate.opens
class Translations$appUpdate$opens$en {
	Translations$appUpdate$opens$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Opens Google Play.'
	String get play => 'Opens Google Play.';

	/// en: 'Opens the release on GitHub.'
	String get release => 'Opens the release on GitHub.';

	/// en: 'Downloads $size MB, then Android asks to install it.'
	String download({required Object size}) => 'Downloads ${size} MB, then Android asks to install it.';
}

// Path: appUpdate.failed
class Translations$appUpdate$failed$en {
	Translations$appUpdate$failed$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'No connection. The download stopped.'
	String get network => 'No connection. The download stopped.';

	/// en: 'The file arrived damaged and was deleted.'
	String get damaged => 'The file arrived damaged and was deleted.';

	/// en: 'Android didn't install the update.'
	String get refused => 'Android didn\'t install the update.';
}

// Path: appUpdate.allow
class Translations$appUpdate$allow$en {
	Translations$appUpdate$allow$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Allow installs from Glitch'
	String get title => 'Allow installs from ${_root.appName}';

	/// en: 'Android asks once. Turn on Allow from this source, then come back.'
	String get line => 'Android asks once. Turn on Allow from this source, then come back.';
}

// Path: appUpdate.tvAllow
class Translations$appUpdate$tvAllow$en {
	Translations$appUpdate$tvAllow$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Android installs updates only from apps you allow.'
	String get line => 'Android installs updates only from apps you allow.';

	/// en: 'Open settings, turn on Glitch, then press Back.'
	String get steps => 'Open settings, turn on ${_root.appName}, then press Back.';

	/// en: 'If settings do not open'
	String get where => 'If settings do not open';

	/// en: 'Settings › Device Preferences › Security & restrictions › Unknown sources'
	String get path => 'Settings › Device Preferences › Security & restrictions › Unknown sources';
}

// Path: subscription.noServers.letThrough
class Translations$subscription$noServers$letThrough$en {
	Translations$subscription$noServers$letThrough$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Kill switch blocked the download'
	String get notLetThrough => 'Kill switch blocked the download';

	/// en: 'Download interrupted'
	String get interrupted => 'Download interrupted';
}

// Path: settings.hwid.change
class Translations$settings$hwid$change$en {
	Translations$settings$hwid$change$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Change HWID'
	String get title => 'Change HWID';

	late final Translations$settings$hwid$change$confirm$en confirm = Translations$settings$hwid$change$confirm$en.internal(_root);
}

// Path: settings.hwid.turnOff
class Translations$settings$hwid$turnOff$en {
	Translations$settings$hwid$turnOff$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Turn off HWID sharing?'
	String get title => 'Turn off HWID sharing?';

	/// en: 'Providers with a device limit will send a notice instead of servers.'
	String get body => 'Providers with a device limit will send a notice instead of servers.';
}

// Path: settings.routing.catchAll
class Translations$settings$routing$catchAll$en {
	Translations$settings$routing$catchAll$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Catch All'
	String get title => 'Catch All';

	/// en: 'Where traffic goes when no rule matches it'
	String get description => 'Where traffic goes when no rule matches it';
}

// Path: settings.routing.invalid
class Translations$settings$routing$invalid$en {
	Translations$settings$routing$invalid$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Category not found in the geosite file'
	String get geosite => 'Category not found in the geosite file';

	/// en: 'Country not found in the geoip file'
	String get geoip => 'Country not found in the geoip file';

	/// en: 'Must not contain characters: ,'
	String get comma => 'Must not contain characters: ,';

	/// en: 'No space allowed next to a comma'
	String get regexpSpace => 'No space allowed next to a comma';

	/// en: 'This rule can't be applied'
	String get other => 'This rule can\'t be applied';

	/// en: 'Not a domain'
	String get domain => 'Not a domain';

	/// en: 'Not an IP address'
	String get ipAddress => 'Not an IP address';

	/// en: 'Not a DNS server address'
	String get dnsServer => 'Not a DNS server address';
}

// Path: settings.routing.ruleKind
class Translations$settings$routing$ruleKind$en {
	Translations$settings$routing$ruleKind$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'domain'
	String get domain => 'domain';

	/// en: 'full'
	String get full => 'full';

	/// en: 'keyword'
	String get keyword => 'keyword';

	/// en: 'regexp'
	String get regexp => 'regexp';

	/// en: 'geosite'
	String get geosite => 'geosite';

	/// en: 'geoip'
	String get geoip => 'geoip';

	/// en: 'app'
	String get app => 'app';

	/// en: 'process'
	String get process => 'process';

	/// en: 'ip/cidr'
	String get ip => 'ip/cidr';
}

// Path: settings.routing.ruleOutcome
class Translations$settings$routing$ruleOutcome$en {
	Translations$settings$routing$ruleOutcome$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'proxy'
	String get proxy => 'proxy';

	/// en: 'direct'
	String get direct => 'direct';

	/// en: 'reject'
	String get reject => 'reject';

	/// en: 'Server'
	String get route => 'Server';
}

// Path: settings.routing.appPicker
class Translations$settings$routing$appPicker$en {
	Translations$settings$routing$appPicker$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Search'
	String get search => 'Search';

	/// en: 'Hide system apps'
	String get hideSystemApps => 'Hide system apps';

	/// en: 'Installed'
	String get installed => 'Installed';

	/// en: 'Running'
	String get running => 'Running';

	/// en: 'Use $name'
	String useName({required Object name}) => 'Use ${name}';

	/// en: 'No apps found'
	String get empty => 'No apps found';

	/// en: 'Selecting apps isn't available on this device'
	String get unsupported => 'Selecting apps isn\'t available on this device';

	/// en: 'The installed apps couldn't be loaded'
	String get loadFailed => 'The installed apps couldn\'t be loaded';
}

// Path: settings.routing.textView
class Translations$settings$routing$textView$en {
	Translations$settings$routing$textView$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'block'
	String get block => 'block';

	/// en: '"$line" is not a rule type'
	String unknownType({required Object line}) => '"${line}" is not a rule type';

	/// en: '"$line" is not an action'
	String unknownAction({required Object line}) => '"${line}" is not an action';

	/// en: '"$line" is not a valid rule'
	String malformed({required Object line}) => '"${line}" is not a valid rule';

	/// en: '"$line" is an app rule and cannot block traffic'
	String appCannotBlock({required Object line}) => '"${line}" is an app rule and cannot block traffic';
}

// Path: settings.routing.geo
class Translations$settings$routing$geo$en {
	Translations$settings$routing$geo$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Geoip.dat'
	String get geoip => 'Geoip.dat';

	/// en: 'Geosite.dat'
	String get geosite => 'Geosite.dat';

	/// en: 'Updated $date'
	String updated({required Object date}) => 'Updated ${date}';

	/// en: 'Not downloaded yet'
	String get never => 'Not downloaded yet';

	/// en: 'Downloading…'
	String get downloading => 'Downloading…';

	/// en: 'Geo files'
	String get title => 'Geo files';

	/// en: '$done MB / $total MB'
	String progress({required Object done, required Object total}) => '${done} MB / ${total} MB';
}

// Path: settings.routing.viewMode
class Translations$settings$routing$viewMode$en {
	Translations$settings$routing$viewMode$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Table'
	String get table => 'Table';

	/// en: 'Text'
	String get text => 'Text';
}

// Path: settings.routing.scope
class Translations$settings$routing$scope$en {
	Translations$settings$routing$scope$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '$provider servers'
	String provider({required Object provider}) => '${provider} servers';

	/// en: 'All servers'
	String get all => 'All servers';

	/// en: 'Selected servers'
	String get selected => 'Selected servers';

	/// en: 'No servers'
	String get none => 'No servers';

	/// en: 'Applies to no servers'
	String get appliesToNone => 'Applies to no servers';
}

// Path: settings.routing.fakeIp
class Translations$settings$routing$fakeIp$en {
	Translations$settings$routing$fakeIp$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Enable FakeIp'
	String get title => 'Enable FakeIp';

	/// en: 'Shows domains in Routing Inspector'
	String get description => 'Shows domains in Routing Inspector';

	/// en: 'DNS leak: your internet provider will see the sites of the chosen apps'
	String get dnsLeak => 'DNS leak: your internet provider will see the sites of the chosen apps';
}

// Path: settings.routing.dns
class Translations$settings$routing$dns$en {
	Translations$settings$routing$dns$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'DNS'
	String get title => 'DNS';

	/// en: 'DNS through VPN'
	String get servers => 'DNS through VPN';

	/// en: 'DNS bypassing VPN'
	String get directServers => 'DNS bypassing VPN';

	/// en: 'DoT: Mihomo only'
	String get dotNote => 'DoT: Mihomo only';

	late final Translations$settings$routing$dns$hosts$en hosts = Translations$settings$routing$dns$hosts$en.internal(_root);
}

// Path: settings.routing.domainStrategy
class Translations$settings$routing$domainStrategy$en {
	Translations$settings$routing$domainStrategy$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Domain Strategy'
	String get label => 'Domain Strategy';

	/// en: 'Xray-Core only'
	String get engineNote => 'Xray-Core only';

	/// en: 'IpIfNonMatch and IpOnDemand can leak DNS'
	String get warning => 'IpIfNonMatch and IpOnDemand can leak DNS';

	/// en: 'AsIs'
	String get asis => 'AsIs';

	/// en: 'IpIfNonMatch'
	String get ifNonMatch => 'IpIfNonMatch';

	/// en: 'IpOnDemand'
	String get onDemand => 'IpOnDemand';
}

// Path: settings.routing.dnsServer
class Translations$settings$routing$dnsServer$en {
	Translations$settings$routing$dnsServer$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'DNS server'
	String get title => 'DNS server';

	/// en: 'Automatic'
	String get automatic => 'Automatic';

	/// en: 'Provider'
	String get provider => 'Provider';

	/// en: 'Custom'
	String get custom => 'Custom';

	/// en: 'Not set by provider'
	String get notSetByProvider => 'Not set by provider';

	late final Translations$settings$routing$dnsServer$outOfForce$en outOfForce = Translations$settings$routing$dnsServer$outOfForce$en.internal(_root);
}

// Path: settings.routing.group
class Translations$settings$routing$group$en {
	Translations$settings$routing$group$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'New group'
	String get kNew => 'New group';

	/// en: 'Rename'
	String get rename => 'Rename';

	/// en: 'Export'
	String get export => 'Export';

	/// en: 'Delete'
	String get delete => 'Delete';

	/// en: 'Delete "$name"?'
	String deleteTitle({required Object name}) => 'Delete "${name}"?';

	/// en: 'Its rules are deleted with it.'
	String get deleteBody => 'Its rules are deleted with it.';

	/// en: 'Changes are reset when the subscription updates'
	String get providerReset => 'Changes are reset when the subscription updates';

	/// en: '(one) {Export without $n rule?} (other) {Export without $n rules?}'
	String exportWithout({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Export without ${n} rule?',
		other: 'Export without ${n} rules?',
	);

	/// en: 'Rules to servers, Auto and chains will not be in the file'
	String get notInFile => 'Rules to servers, Auto and chains will not be in the file';
}

// Path: settings.routing.newGroup
class Translations$settings$routing$newGroup$en {
	Translations$settings$routing$newGroup$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Name'
	String get name => 'Name';

	/// en: 'Rules'
	String get rules => 'Rules';

	/// en: 'Empty'
	String get empty => 'Empty';

	/// en: 'Copy rules from another group'
	String get fromGroup => 'Copy rules from another group';

	/// en: 'Import from file'
	String get fromFile => 'Import from file';

	/// en: 'Import from link'
	String get fromLink => 'Import from link';

	/// en: 'Create'
	String get create => 'Create';

	/// en: 'The group will be off'
	String get createdOff => 'The group will be off';
}

// Path: settings.routing.profile
class Translations$settings$routing$profile$en {
	Translations$settings$routing$profile$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '(one) {$n entry left out} (other) {$n entries left out}'
	String leftOut({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} entry left out',
		other: '${n} entries left out',
	);
}

// Path: settings.routing.preview
class Translations$settings$routing$preview$en {
	Translations$settings$routing$preview$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'See what applies to a server'
	String get action => 'See what applies to a server';

	/// en: 'What applies'
	String get title => 'What applies';

	/// en: 'Groups'
	String get groups => 'Groups';

	/// en: 'From $group'
	String from({required Object group}) => 'From ${group}';

	/// en: 'Through the VPN'
	String get throughVpn => 'Through the VPN';

	/// en: 'Bypassing the VPN'
	String get bypassVpn => 'Bypassing the VPN';

	/// en: 'Block'
	String get block => 'Block';

	/// en: 'Direct'
	String get direct => 'Direct';

	/// en: 'Proxy'
	String get proxy => 'Proxy';

	/// en: 'Everything else'
	String get everythingElse => 'Everything else';
}

// Path: settings.routing.mode
class Translations$settings$routing$mode$en {
	Translations$settings$routing$mode$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Routing mode'
	String get title => 'Routing mode';

	/// en: 'All through VPN'
	String get proxy => 'All through VPN';

	/// en: 'Selected only'
	String get direct => 'Selected only';
}

// Path: settings.routing.list
class Translations$settings$routing$list$en {
	Translations$settings$routing$list$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Bypass VPN'
	String get bypass => 'Bypass VPN';

	/// en: 'Through VPN'
	String get through => 'Through VPN';

	/// en: 'Block'
	String get block => 'Block';
}

// Path: settings.routing.outcome
class Translations$settings$routing$outcome$en {
	Translations$settings$routing$outcome$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Direct'
	String get direct => 'Direct';

	/// en: 'Proxy'
	String get proxy => 'Proxy';

	/// en: 'Block'
	String get block => 'Block';
}

// Path: settings.routing.route
class Translations$settings$routing$route$en {
	Translations$settings$routing$route$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Route to'
	String get title => 'Route to';

	/// en: 'Server'
	String get server => 'Server';

	/// en: 'Chain'
	String get chain => 'Chain';

	/// en: 'The chain won't be saved.'
	String get discardChain => 'The chain won\'t be saved.';

	/// en: 'Choose a server'
	String get chooseServer => 'Choose a server';

	/// en: 'Choose'
	String get choose => 'Choose';

	/// en: 'Add server'
	String get addServer => 'Add server';

	/// en: 'Already in the chain'
	String get inChain => 'Already in the chain';

	/// en: 'Traffic goes through each server in order and exits at the last'
	String get exitNote => 'Traffic goes through each server in order and exits at the last';

	/// en: '$provider Auto'
	String group({required Object provider}) => '${provider} Auto';

	late final Translations$settings$routing$route$missing$en missing = Translations$settings$routing$route$missing$en.internal(_root);
}

// Path: settings.routing.entryKind
class Translations$settings$routing$entryKind$en {
	Translations$settings$routing$entryKind$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Site'
	String get site => 'Site';

	/// en: 'App'
	String get app => 'App';

	/// en: 'Country'
	String get country => 'Country';

	/// en: 'IP address'
	String get ip => 'IP address';
}

// Path: settings.routing.entryStatus
class Translations$settings$routing$entryStatus$en {
	Translations$settings$routing$entryStatus$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'IP only'
	String get ipOnly => 'IP only';

	/// en: 'Overrides $provider rule'
	String overrides({required Object provider}) => 'Overrides ${provider} rule';

	/// en: '$done / $total MB'
	String progress({required Object done, required Object total}) => '${done} / ${total} MB';
}

// Path: settings.routing.entryLeftOut
class Translations$settings$routing$entryLeftOut$en {
	Translations$settings$routing$entryLeftOut$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Not supported on Android'
	String get android => 'Not supported on Android';

	/// en: 'Not supported in Proxy mode'
	String get proxy => 'Not supported in Proxy mode';

	/// en: 'Not supported by $engine'
	String engine({required Object engine}) => 'Not supported by ${engine}';

	/// en: 'Chain not supported by $engine'
	String chainEngine({required Object engine}) => 'Chain not supported by ${engine}';

	/// en: 'Geo file missing'
	String get geoMissing => 'Geo file missing';
}

// Path: settings.routing.outOfForce
class Translations$settings$routing$outOfForce$en {
	Translations$settings$routing$outOfForce$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Not in force under the general Auto'
	String get everyProviderAuto => 'Not in force under the general Auto';

	/// en: 'Not in force for the chosen servers'
	String get chosenServers => 'Not in force for the chosen servers';

	/// en: 'This provider's Auto'
	String get providerAuto => 'This provider\'s Auto';
}

// Path: settings.routing.wizard
class Translations$settings$routing$wizard$en {
	Translations$settings$routing$wizard$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Step $step of $steps'
	String step({required Object step, required Object steps}) => 'Step ${step} of ${steps}';

	/// en: 'Domain'
	String get domain => 'Domain';

	/// en: 'IP address or range'
	String get ipRange => 'IP address or range';

	/// en: 'Apps can't be blocked'
	String get appsNotBlocked => 'Apps can\'t be blocked';

	/// en: 'Add $count'
	String addCount({required Object count}) => 'Add ${count}';

	/// en: 'Browse…'
	String get browse => 'Browse…';

	/// en: 'Rule type'
	String get ruleType => 'Rule type';

	late final Translations$settings$routing$wizard$movesHere$en movesHere = Translations$settings$routing$wizard$movesHere$en.internal(_root);
}

// Path: settings.routing.form
class Translations$settings$routing$form$en {
	Translations$settings$routing$form$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Type'
	String get type => 'Type';

	/// en: 'Value'
	String get value => 'Value';

	/// en: 'Action'
	String get action => 'Action';

	/// en: 'Edit rule'
	String get editTitle => 'Edit rule';
}

// Path: settings.routing.filter
class Translations$settings$routing$filter$en {
	Translations$settings$routing$filter$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'All'
	String get all => 'All';

	/// en: 'Errors'
	String get errors => 'Errors';

	/// en: 'Unsupported'
	String get unsupported => 'Unsupported';
}

// Path: settings.autostart.vpnAccess
class Translations$settings$autostart$vpnAccess$en {
	Translations$settings$autostart$vpnAccess$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'VPN access'
	String get title => 'VPN access';

	/// en: 'Allowed'
	String get allowed => 'Allowed';

	/// en: 'Not allowed'
	String get notAllowed => 'Not allowed';
}

// Path: settings.autostart.batteryUsage
class Translations$settings$autostart$batteryUsage$en {
	Translations$settings$autostart$batteryUsage$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Battery usage'
	String get title => 'Battery usage';

	/// en: 'Unrestricted'
	String get unrestricted => 'Unrestricted';

	/// en: 'Optimized'
	String get optimized => 'Optimized';

	/// en: 'Restricted'
	String get restricted => 'Restricted';
}

// Path: settings.mimic.confirm
class Translations$settings$mimic$confirm$en {
	Translations$settings$mimic$confirm$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Switch to $identity?'
	String title({required Object identity}) => 'Switch to ${identity}?';

	/// en: 'The app closes. The VPN stays on.'
	String get body => 'The app closes. The VPN stays on.';

	/// en: 'Switch'
	String get action => 'Switch';

	/// en: 'The app closes. The proxy stays on.'
	String get proxyBody => 'The app closes. The proxy stays on.';

	/// en: 'The app closes.'
	String get offBody => 'The app closes.';

	/// en: '$status Android still shows Glitch in notifications and the app list.'
	String disclosure({required Object status}) => '${status} Android still shows ${_root.appName} in notifications and the app list.';
}

// Path: settings.about.licences
class Translations$settings$about$licences$en {
	Translations$settings$about$licences$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Open-source licences'
	String get title => 'Open-source licences';

	/// en: 'Licences'
	String get backLabel => 'Licences';

	/// en: 'This app as a whole is licensed under GPL-3.0'
	String get note => 'This app as a whole is licensed under GPL-3.0';

	/// en: 'Source code'
	String get sourceCode => 'Source code';

	/// en: 'Go modules'
	String get goModules => 'Go modules';

	late final Translations$settings$about$licences$groups$en groups = Translations$settings$about$licences$groups$en.internal(_root);
}

// Path: settings.about.update
class Translations$settings$about$update$en {
	Translations$settings$about$update$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Check now'
	String get checkNow => 'Check now';

	/// en: 'Check for updates'
	String get check => 'Check for updates';

	/// en: 'Up to date'
	String get upToDate => 'Up to date';

	/// en: 'Checking…'
	String get checking => 'Checking…';

	/// en: '$version is available'
	String available({required Object version}) => '${version} is available';

	/// en: '$version fixes a security issue'
	String securityFix({required Object version}) => '${version} fixes a security issue';

	/// en: 'What's new'
	String get whatsNew => 'What\'s new';

	/// en: 'Couldn't reach GitHub'
	String get failed => 'Couldn\'t reach GitHub';

	/// en: 'Automatic checks off'
	String get off => 'Automatic checks off';
}

// Path: settings.killSwitch.confirm
class Translations$settings$killSwitch$confirm$en {
	Translations$settings$killSwitch$confirm$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Turn on kill switch?'
	String get title => 'Turn on kill switch?';

	/// en: 'Apps reach the internet only through the VPN, even after you disconnect or restart. Glitch also launches at sign-in. If the app doesn't open, search the Start menu for Kill switch.'
	String get body => 'Apps reach the internet only through the VPN, even after you disconnect or restart. ${_root.appName} also launches at sign-in. If the app doesn\'t open, search the Start menu for Kill switch.';

	/// en: 'Turn on'
	String get action => 'Turn on';
}

// Path: settings.killSwitch.launchOff
class Translations$settings$killSwitch$launchOff$en {
	Translations$settings$killSwitch$launchOff$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Kill switch stays on after a restart'
	String get title => 'Kill switch stays on after a restart';
}

// Path: settings.killSwitch.keep
class Translations$settings$killSwitch$keep$en {
	Translations$settings$killSwitch$keep$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Keep kill switch on?'
	String get title => 'Keep kill switch on?';

	/// en: '(one) {Turns off in $n second unless you keep it.} (other) {Turns off in $n seconds unless you keep it.}'
	String body({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Turns off in ${n} second unless you keep it.',
		other: 'Turns off in ${n} seconds unless you keep it.',
	);

	/// en: 'Turn off'
	String get turnOff => 'Turn off';

	/// en: 'Keep'
	String get keep => 'Keep';
}

// Path: notificationCentre.kind.version
class Translations$notificationCentre$kind$version$en {
	Translations$notificationCentre$kind$version$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'New version'
	String get title => 'New version';

	/// en: 'Glitch $version is available'
	String text({required Object version}) => '${_root.appName} ${version} is available';
}

// Path: notificationCentre.kind.security
class Translations$notificationCentre$kind$security$en {
	Translations$notificationCentre$kind$security$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Security update'
	String get title => 'Security update';

	/// en: 'Glitch $version fixes a security issue'
	String text({required Object version}) => '${_root.appName} ${version} fixes a security issue';
}

// Path: notificationCentre.kind.refused
class Translations$notificationCentre$kind$refused$en {
	Translations$notificationCentre$kind$refused$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Couldn't update the subscription'
	String get text => 'Couldn\'t update the subscription';

	/// en: 'HTTP $code'
	String code({required Object code}) => 'HTTP ${code}';
}

// Path: settings.hwid.change.confirm
class Translations$settings$hwid$change$confirm$en {
	Translations$settings$hwid$change$confirm$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Change HWID?'
	String get title => 'Change HWID?';

	/// en: 'Providers will count one more device; at the device limit, remove the old one from your account to keep getting servers.'
	String get body => 'Providers will count one more device; at the device limit, remove the old one from your account to keep getting servers.';

	/// en: 'Change'
	String get action => 'Change';
}

// Path: settings.routing.dns.hosts
class Translations$settings$routing$dns$hosts$en {
	Translations$settings$routing$dns$hosts$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Custom DNS records'
	String get title => 'Custom DNS records';

	/// en: 'Add record'
	String get add => 'Add record';

	/// en: 'Record removed'
	String get removed => 'Record removed';
}

// Path: settings.routing.dnsServer.outOfForce
class Translations$settings$routing$dnsServer$outOfForce$en {
	Translations$settings$routing$dnsServer$outOfForce$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Not in force under the general Auto'
	String get everyProviderAuto => _root.settings.routing.outOfForce.everyProviderAuto;

	/// en: 'Not in force for the chosen servers'
	String get chosenServers => _root.settings.routing.outOfForce.chosenServers;

	/// en: 'Instead of the provider'
	String get instead => 'Instead of the provider';
}

// Path: settings.routing.route.missing
class Translations$settings$routing$route$missing$en {
	Translations$settings$routing$route$missing$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Server not found, traffic blocked'
	String get server => 'Server not found, traffic blocked';

	/// en: 'Chain server not found, traffic blocked'
	String get chain => 'Chain server not found, traffic blocked';
}

// Path: settings.routing.wizard.movesHere
class Translations$settings$routing$wizard$movesHere$en {
	Translations$settings$routing$wizard$movesHere$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Moves from Bypass VPN'
	String get bypass => 'Moves from Bypass VPN';

	/// en: 'Moves from Through VPN'
	String get through => 'Moves from Through VPN';

	/// en: 'Moves from Block'
	String get block => 'Moves from Block';
}

// Path: settings.about.licences.groups
class Translations$settings$about$licences$groups$en {
	Translations$settings$about$licences$groups$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'App'
	String get app => 'App';

	/// en: 'Core and engines'
	String get core => 'Core and engines';

	/// en: 'Fonts and icons'
	String get fonts => 'Fonts and icons';

	/// en: 'Flutter packages'
	String get packages => 'Flutter packages';
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'appName' => 'Glitch',
			'navigation.home' => 'Home',
			'navigation.info' => 'Info',
			'navigation.settings' => 'Settings',
			'common.cancel' => 'Cancel',
			'common.add' => 'Add',
			'common.edit' => 'Edit',
			'common.done' => 'Done',
			'common.save' => 'Save',
			'common.delete' => 'Delete',
			'common.undo' => 'Undo',
			'common.refresh' => 'Refresh',
			'common.search' => 'Search',
			'common.fold' => 'Fold',
			'common.unfold' => 'Unfold',
			'common.skip' => 'Skip',
			'common.next' => 'Next',
			'common.back' => 'Back',
			'common.kContinue' => 'Continue',
			'common.notNow' => 'Not now',
			'common.scanWithPhone' => 'Scan with your phone\'s camera',
			'common.close' => 'Close',
			'common.show' => 'Show',
			'common.noInternet' => 'No internet',
			'connect.connect' => 'CONNECT',
			'connect.disconnect' => 'DISCONNECT',
			'connect.error' => 'RETRY',
			'connectFailure.nothingSelected' => 'Nothing to connect to',
			'connectFailure.permissionDenied' => 'VPN permission denied',
			'connectFailure.selectionNotSaved' => 'The choice could not be saved and will be gone at the next launch',
			'connectFailure.coreConflict' => 'Another VPN is active',
			'connectFailure.tunnelLost' => 'VPN stopped by the system',
			'connectFailure.other' => 'VPN failed to start',
			'connectFailure.couldNotSwitch' => ({required Object server}) => 'Couldn\'t switch. Still on ${server}.',
			'connectFailure.changeNotApplied' => 'Couldn\'t apply the change',
			'connectFailure.switchUnconfirmed' => 'Couldn\'t confirm the server switch',
			'connectFailure.portInUse' => ({required Object port}) => 'Port ${port} in use',
			'connectFailure.notEnoughStorage' => 'Not enough storage',
			'connectFailure.systemProxyRefused' => 'Windows refused the system proxy',
			'connectFailure.serverNotSupported' => 'Server not supported',
			'connectFailure.notSupportedInEngine' => ({required Object engine}) => 'Not supported in ${engine}',
			'connectFailure.serviceNotRunning' => 'VPN service not running',
			'connectFailure.alwaysOnElsewhere' => 'Always-on VPN: another app',
			'connectFailure.alwaysOnBlocksProxy' => 'Always-on VPN blocks the proxy',
			'connectFailure.appAlreadyRunning' => '${_root.appName} is already running',
			'connectFailure.invalidRule' => 'Invalid rule',
			'connectionInfo.title' => 'Connection info',
			'connectionInfo.provider' => 'Provider',
			'connectionInfo.serverName' => 'Server Name',
			'connectionInfo.country' => 'Country',
			'connectionInfo.protocol' => 'Protocol',
			'connectionInfo.ipv4' => 'IPv4',
			'connectionInfo.ipv6' => 'IPv6',
			'connectionInfo.address.pending' => 'Not reported yet',
			'connectionInfo.address.disabled' => 'Off for this session',
			'connectionInfo.address.failed' => 'Could not be checked',
			'connectionInfo.address.absent' => 'Not available',
			'connectionInfo.downloaded' => 'Downloaded',
			'connectionInfo.uploaded' => 'Uploaded',
			'connectionInfo.duration' => 'Duration',
			'connectionInfo.notSelected' => 'Server not selected',
			'connectionInfo.live.balancing' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Balancing across ${n} server', other: 'Balancing across ${n} servers', ), 
			'connectionInfo.state.connected' => 'Connected',
			'connectionInfo.state.connecting' => 'Connecting',
			'connectionInfo.state.tunnelGone' => 'VPN is off, connecting',
			'connectionInfo.state.reconnecting' => 'Reconnecting',
			'connectionInfo.state.disconnecting' => 'Disconnecting',
			'connectionInfo.state.disconnected' => 'Disconnected',
			'connectionInfo.state.error' => 'Error',
			'logs.title' => 'Logs',
			'logs.level' => 'Log level',
			'logs.levelHead' => 'Level',
			'logs.levels.off' => 'Off',
			'logs.levels.errors' => 'Error',
			'logs.levels.info' => 'Info',
			'logs.levels.debug' => 'Debug',
			'logs.search' => 'Search logs',
			'inspector.title' => 'Routing Inspector',
			'inspector.search' => 'Search hosts',
			'inspector.networkHead' => 'Net',
			'inspector.hostHead' => 'Host',
			'inspector.startRecording' => 'Start recording',
			'inspector.stopRecording' => 'Stop',
			'inspector.timeLeft' => ({required Object time}) => '${time} left',
			'inspector.nothingRecorded' => 'Nothing recorded',
			'inspector.noRoutes' => 'No routes',
			'inspector.routes' => 'Routes',
			'inspector.routeCount' => ({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${count} route', other: '${count} routes', ), 
			'stream.pause' => 'Pause',
			'stream.resume' => 'Resume',
			'stream.clear' => 'Clear',
			'shareSheet.hideAppNames' => 'Hide app names',
			'shareSheet.copy' => 'Copy',
			'record.time' => 'Time',
			'record.level' => 'Level',
			'record.component' => 'Component',
			'record.message' => 'Message',
			'record.network' => 'Network',
			'record.source' => 'Source',
			'record.inbound' => 'Inbound',
			'record.outbound' => 'Outbound',
			'record.rule' => 'Rule',
			'record.port' => 'Port',
			'record.engine' => 'Engine',
			'record.copyJson' => 'Copy JSON',
			'record.notReported' => ({required Object engine}) => 'Not reported by ${engine}',
			'home.exit.title' => 'Exit ${_root.appName}?',
			'home.exit.body' => 'The VPN stays on.',
			'home.exit.verb' => 'Exit',
			'home.balancer' => 'Balancer',
			'home.updated' => ({required Object date}) => 'Updated: ${date}',
			'home.empty.title' => 'No servers',
			'home.empty.description' => 'Add your VPN subscription or your own config',
			'home.empty.action' => 'Add configuration',
			'home.delete' => 'Delete',
			'home.confirmDelete.providerTitle' => 'Delete provider?',
			'home.confirmDelete.providerBody' => 'Its servers and routing group are deleted too.',
			'home.confirmDelete.providerInUseBody' => 'The VPN will disconnect. The provider\'s servers and rules will be deleted',
			'home.confirmDelete.serverInUseBody' => 'The VPN will disconnect',
			'home.confirmDelete.providerInUseKillSwitchBody' => 'The VPN will disconnect, Kill switch will block the internet. The provider\'s servers and rules will be deleted',
			'home.confirmDelete.serverInUseKillSwitchBody' => 'The VPN will disconnect, Kill switch will block the internet',
			'home.confirmDelete.providerInUseProxyBody' => 'The proxy will disconnect. The provider\'s servers and rules will be deleted',
			'home.confirmDelete.serverInUseProxyBody' => 'The proxy will disconnect',
			'home.confirmDelete.serverTitle' => 'Delete server?',
			'home.rename' => 'Rename',
			'home.deleteServer.message' => 'Server deleted',
			'home.deleteServer.undo' => 'Undo',
			'home.status.notConnected' => 'Not connected',
			'home.status.noServer' => 'No server',
			'home.status.collecting' => 'Collecting information',
			'home.status.switching' => 'Switching',
			'home.status.switchingTo' => ({required Object server}) => 'Switching to ${server}',
			'home.status.waitingForNetwork' => 'Waiting for network',
			'home.killSwitchHolds' => 'Internet blocked by kill switch',
			'home.action.changeServer' => 'Change server',
			'home.action.changePort' => 'Change port',
			'home.action.vpnMode' => 'VPN mode',
			'home.action.proxyMode' => 'Proxy mode',
			'home.action.connect' => 'Connect',
			'addConfig.title' => 'Add configuration',
			'addConfig.titleShort' => 'Add configuration',
			'addConfig.submit' => 'Add',
			'addConfig.added' => ({required Object count}) => '${count} added',
			'addConfig.duplicates' => ({required Object count}) => '${count} already in the group',
			'addConfig.rejected' => ({required Object count}) => '${count} could not be read',
			'addConfig.unstored' => ({required Object count}) => '${count} could not be saved',
			'addConfig.unsupportedFormat' => 'unsupported format',
			'addConfig.rejectedEntry' => ({required Object entry, required Object reason}) => '${entry}: ${reason}',
			'addConfig.addedTitle' => 'Subscription added',
			'addConfig.fieldPlaceholder' => 'Paste config or subscription link',
			'addConfig.tvReceiveFromPhone' => 'Receive from phone or computer',
			'addConfig.tvReceiveTitle' => 'Receive from another device',
			'addConfig.tvTypeLink' => 'Type a link',
			'addConfig.tvImportFromFile' => 'Import from file',
			'addConfig.tvFileUnreadable' => 'This file could not be read',
			'addConfig.tvFieldPlaceholder' => 'Config or subscription link',
			'addConfig.insecureLink' => 'insecure http link',
			'addConfig.localLink' => 'link to a local address',
			'addConfig.fetching' => 'Fetching server configs…',
			'addConfig.subscriptionKind' => 'Config subscription',
			'addConfig.valid' => 'valid',
			'addConfig.done' => 'Done',
			'addConfig.camera.off' => 'Camera access is off',
			'addConfig.camera.allow' => 'Allow access',
			'addConfig.camera.unavailable' => 'Camera is unavailable',
			'addConfig.formats.toggle' => 'Supported formats',
			'addConfig.formats.deepLinks' => 'Deep links',
			'addConfig.formats.serverLinks' => 'Server links',
			'addConfig.formats.configFiles' => 'Config files',
			'addConfig.formats.docs' => ({required Object host}) => 'Read more on ${host}',
			'addConfig.facts.servers' => 'Servers',
			'addConfig.facts.trafficLimit' => 'Traffic limit',
			'addConfig.facts.trafficReset' => 'Limit resets',
			'addConfig.facts.expires' => 'Expires',
			'addConfig.failure.serverUnavailable' => ({required Object status}) => 'Server unavailable (${status})',
			'addConfig.failure.tooManyRequests' => ({required Object status}) => 'Too many requests (${status})',
			'addConfig.failure.timeout' => 'Timed out',
			'addConfig.failure.tls' => 'TLS handshake failed',
			'addConfig.failure.notFound' => ({required Object status}) => 'Not found (${status})',
			'addConfig.failure.rejected' => ({required Object status}) => 'Rejected by the provider (${status})',
			'addConfig.failure.other' => 'Couldn\'t be fetched',
			'addConfig.exit.title' => 'Stop adding?',
			'addConfig.exit.body' => 'Nothing will be saved.',
			'addConfig.exit.verb' => 'Stop',
			'addConfig.appLinks' => ({required Object app}) => '${app} links are not supported',
			'addConfig.oneLinkOnly' => 'Only one link is allowed',
			'addConfig.noLinkOrConfig' => 'No link or config found',
			'editConfig.title' => 'Edit config',
			'editConfig.severalServers' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} server found, keep one', other: '${n} servers found, keep one', ), 
			'editConfig.duplicate' => 'Already in ${_root.serverSelection.myOwnServers}',
			'editConfig.discard.title' => 'Discard changes?',
			'editConfig.discard.body' => 'The server keeps its config.',
			'editConfig.discard.verb' => 'Discard',
			'configImport.openLosesInput' => 'Open the link? Your input will be lost',
			'configImport.openStopsDiagnostics' => 'Open the link? Diagnostics will stop',
			'configImport.openDropsPrevious' => 'Open the link? The previous one will not be added',
			'configImport.openEndsTvLink' => 'Open the link? The TV connection will end',
			'configImport.openLosesReport' => 'Open the link? The report will be lost',
			'configImport.openLosesReceived' => 'Open the link? The received config will be lost',
			'configImport.fullAccessAmneziaKey' => 'AmneziaVPN key with full access',
			'configImport.unsupportedScheme' => ({required Object scheme}) => 'Unsupported scheme "${scheme}"',
			'configImport.notAConfigLink' => 'Not a config link',
			'configImport.malformedLink' => 'This link could not be read',
			'configImport.missingEndpoint' => 'This link has no server address',
			'storeFailure.title' => 'Saved servers could not be loaded',
			'storeFailure.keyUnavailable' => 'System keychain not responding',
			'storeFailure.unavailableHere' => 'Saved data unavailable on this device',
			'storeFailure.startOver' => 'Start over',
			'storeFailure.windowsPassword' => 'If your Windows password was reset, changing it back may restore access.',
			'storeFailure.confirm' => 'Start over?',
			'storeFailure.loss' => 'All ${_root.appName} data on this device will be deleted, including subscriptions, servers, rules and settings.',
			'storeFailure.deleteData' => 'Delete data',
			'storeFailure.unreadable' => 'The local database could not be opened.',
			'storeFailure.notSaved' => 'The local database could not be written, so this change was not saved.',
			'storeFailure.retry' => 'Try again',
			'providerGroup.permanent' => ({required Object name}) => '"${name}" cannot be deleted',
			'providerGroup.nameEmpty' => 'Name cannot be empty',
			'providerGroup.missing' => 'This group no longer exists',
			'providerGroup.serverNameEmpty' => 'Name cannot be empty',
			'providerGroup.serverMissing' => 'This server no longer exists',
			'providerGroup.serverManaged' => ({required Object name}) => 'Servers are managed by "${name}"',
			'providerGroup.serverConnected' => ({required Object name}) => 'You\'re connected through "${name}". Disconnect to delete it',
			'providerGroup.groupConnected' => ({required Object name}) => 'You\'re connected through a server in "${name}". Disconnect to delete the group',
			'providerGroup.serverGroupMissing' => ({required Object name}) => '"${name}" cannot be brought back because its group is gone',
			'providerGroup.serverAlreadyInGroup' => ({required Object name}) => '"${name}" cannot be brought back because the same link is in the group again',
			'subscription.updating' => 'Updating…',
			'subscription.urlInvalid' => 'This is not a subscription address',
			'subscription.limit' => ({required Object value}) => 'Limit: ${value}',
			'subscription.limitReached' => ({required Object value}) => 'Limit (reached): ${value}',
			'subscription.expires' => ({required Object date}) => 'Expires: ${date}',
			'subscription.expired' => 'Expired',
			'subscription.insecure' => 'Warning: the provider uses an insecure connection (http)',
			'subscription.paymentRequired' => 'Payment required. Contact the provider',
			'subscription.updateFailed' => 'Update failed, will retry',
			'subscription.updateRejected' => 'The provider rejected the update',
			'subscription.expiresIn.days' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Expires in ${n} day', other: 'Expires in ${n} days', ), 
			'subscription.expiresIn.hours' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Expires in ${n} hour', other: 'Expires in ${n} hours', ), 
			'subscription.expiresIn.minutes' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Expires in ${n} minute', other: 'Expires in ${n} minutes', ), 
			'subscription.refill' => ({required Object date}) => 'refill ${date}',
			'subscription.resetsOn' => ({required Object date}) => 'resets on: ${date}',
			'subscription.updatedAt' => ({required Object date}) => 'Updated at ${date}',
			'subscription.geoFilesNotDownloaded' => 'Not downloaded yet',
			'subscription.noServers.unreachable' => 'Address unreachable',
			'subscription.noServers.hostTimedOut' => ({required Object host}) => '${host}, timed out',
			'subscription.noServers.deviceLimit' => 'Device limit reached',
			'subscription.noServers.expired' => 'Subscription expired',
			'subscription.noServers.trafficUsed' => 'Traffic used up',
			'subscription.noServers.resets' => ({required Object date}) => 'Resets ${date}',
			'subscription.noServers.noSubscription' => 'No subscription at this link',
			'subscription.noServers.tooLarge' => 'Subscription is too large',
			'subscription.noServers.insecureRedirect' => 'Link leads to insecure http',
			'subscription.noServers.unsupportedFormat' => 'Unsupported server format',
			'subscription.noServers.killSwitch' => 'Download blocked by Kill switch',
			'subscription.noServers.connectOrTurnOff' => 'Connect or turn off Kill switch',
			'subscription.noServers.restartComputer' => 'Restart the computer',
			'subscription.noServers.letThrough.notLetThrough' => 'Kill switch blocked the download',
			'subscription.noServers.letThrough.interrupted' => 'Download interrupted',
			'subscription.bypassKillSwitch.update' => ({required Object name}) => 'Update "${name}" bypassing Kill switch?',
			'subscription.bypassKillSwitch.updateAll' => 'Update all subscriptions bypassing Kill switch?',
			'subscription.bypassKillSwitch.add' => 'Add subscription bypassing Kill switch?',
			'subscription.bypassKillSwitch.request' => ({required Object host}) => 'The request to ${host} goes without the VPN.',
			'subscription.bypassKillSwitch.requestUnencrypted' => ({required Object host}) => 'The request to ${host} goes without the VPN or encryption.',
			'subscription.bypassKillSwitch.requests' => 'The requests to the providers go without the VPN.',
			'subscription.bypassKillSwitch.requestsPartlyUnencrypted' => 'The requests to the providers go without the VPN, not all encrypted.',
			'subscription.bypassKillSwitch.connectToUpdate' => ({required Object request}) => '${request} To update through the VPN, connect first.',
			'subscription.bypassKillSwitch.connectToLoad' => ({required Object request}) => '${request} To load it through the VPN, connect first.',
			'subscription.triedAtNext' => ({required Object time, required Object next}) => 'Last try ${time}, next ${next}',
			'subscription.triedAt' => ({required Object time}) => 'Last try ${time}',
			'subscription.pasteLink' => 'Paste link',
			'serverSelection.favourites' => 'Favourites',
			'serverSelection.noResults' => 'No servers found',
			'serverSelection.serverMenu.addFavourite' => 'Add to favourites',
			'serverSelection.serverMenu.removeFavourite' => 'Remove from favourites',
			'serverSelection.serverMenu.checkPing' => 'Check ping',
			'serverSelection.serverMenu.editConfig' => 'Edit config',
			'serverSelection.update' => 'Update',
			'serverSelection.myOwnServers' => 'My own servers',
			'serverSelection.chooseProvider' => 'Choose a provider',
			'serverSelection.search.all' => 'Search by name, protocol or country',
			'serverSelection.search.allServers' => 'Search all servers',
			'serverSelection.search.inProvider' => ({required Object provider}) => 'Search in ${provider}',
			'serverSelection.auto.title' => 'Auto',
			'serverSelection.auto.chip' => 'Automatic',
			'serverSelection.auto.allProviders' => 'All providers',
			'serverSelection.meta.paymentRequired' => 'Payment required',
			'serverSelection.meta.trafficEnded' => 'traffic ended',
			'serverSelection.meta.traffic' => ({required Object used, required Object limit, required Object unit}) => '${used} of ${limit} ${unit}',
			'serverSelection.serverCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} server', other: '${n} servers', ), 
			'serverSelection.pingAll' => 'Ping all',
			'serverSelection.stop' => 'Stop',
			'serverSelection.stopPing' => ({required Object measured, required Object total}) => 'Stop ping, ${measured} of ${total}',
			'serverSelection.updateAll' => 'Update all',
			'serverSelection.updateAllFailed' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} subscription couldn\'t be updated', other: '${n} subscriptions couldn\'t be updated', ), 
			'serverSelection.summary.limitReached' => 'Limit (reached)',
			'serverSelection.summary.checkPing' => 'Check ping',
			'serverSelection.account' => 'Account',
			'serverSelection.renew' => 'Renew',
			'serverSelection.support' => 'Support',
			'serverSelection.details' => 'Details',
			'serverSelection.share' => 'Share',
			'serverSelection.shareRows.server' => 'Server',
			'serverSelection.shareRows.link' => 'Link',
			'serverSelection.shareRows.config' => 'Config',
			'serverSelection.change' => 'Change',
			'serverSelection.unencrypted' => 'unencrypted',
			'serverSelection.tlsUnverified' => 'TLS unverified',
			'serverSelection.table.server' => 'Server',
			'serverSelection.table.ping' => 'Ping',
			'serverSelection.table.updated' => 'Updated',
			'ping.unit' => 'ms',
			'ping.unavailable' => 'n/a',
			'statusBar.subscriptions' => 'Subscriptions',
			'statusBar.none' => 'none yet',
			'statusBar.manageAll' => 'Manage all',
			'statusBar.more' => ({required Object n}) => '${n} more',
			'statusBar.nothingRunningLow' => 'nothing running low',
			'duration.hours' => 'h',
			'url.schemeUnsupported' => 'Only http and https addresses are supported',
			'geo.sourceMissing' => 'This geo database is no longer set up',
			'geo.prepFailed' => 'Couldn\'t prepare the geo databases',
			'geo.filesDamaged' => 'Geo files damaged',
			'geo.sitesBypassVpn' => 'Some traffic bypasses the VPN',
			'geo.sitesBypassProxy' => 'Some traffic bypasses the proxy',
			'geo.refresh.tooLarge' => 'The geo database is too large to download',
			'geo.refresh.unreachable' => 'The geo database could not be downloaded',
			'geo.refresh.unparseable' => 'The downloaded file is not a valid geo database',
			'routingRules.groupMissing' => 'This rule group no longer exists',
			'routingRules.groupManaged' => ({required Object name}) => 'Rules from "${name}" are replaced on every update',
			'routingRules.ruleMissing' => 'This rule no longer exists',
			'routingRules.valueEmpty' => 'Value cannot be empty',
			'routingRules.appCannotReject' => 'An app rule can route traffic but not block it',
			'routingRules.entryInvalid' => ({required Object value}) => '"${value}" is not a rule this app can apply',
			'balancer.xrayTitle' => 'Xray balancer',
			'balancer.mihomoTitle' => 'Mihomo balancer',
			'balancer.kDefault' => 'Default',
			'balancer.leastping' => 'Least ping',
			'balancer.random' => 'Random',
			'balancer.roundrobin' => 'Round robin',
			'balancer.urlTest' => 'URL test',
			'balancer.fallback' => 'Fallback',
			'balancer.loadBalance' => 'Load balance',
			'balancer.loadBalanceHash' => 'Load balance (hash)',
			'settings.title' => 'Settings',
			'settings.interfaceSection' => 'Interface',
			'settings.connectionSection' => 'Connection',
			'settings.announcementsSection' => 'Announcements',
			'settings.reduceMotion.title' => 'Reduce motion',
			'settings.reduceMotion.description' => 'Still logo and connect button',
			'settings.minimizeToTrayOnClose' => 'Minimize to tray on close',
			'settings.launchAtSignIn' => 'Launch at sign-in',
			'settings.homeStyle.title' => 'Home style',
			'settings.homeStyle.button' => 'Button',
			'settings.homeStyle.list' => 'List',
			'settings.homeStyle.table' => 'Table',
			'settings.connectButton.title' => 'Connect button',
			'settings.connectButton.glitchDog' => 'Glitch Dog',
			'settings.connectButton.powerComet' => 'Power Comet',
			'settings.advancedSettings.title' => 'Advanced settings',
			'settings.advancedSettings.description' => 'Routing, DNS and connection in full',
			'settings.language.title' => 'Language',
			'settings.language.en' => 'English',
			'settings.language.ru' => 'Русский',
			'settings.language.de' => 'Deutsch',
			'settings.language.es' => 'Español',
			'settings.language.tr' => 'Türkçe',
			'settings.language.zh' => '中文',
			'settings.theme.title' => 'App theme',
			'settings.theme.dark' => 'Dark',
			'settings.theme.lightNeutral' => 'Light Neutral',
			'settings.theme.lightRose' => 'Light Rose',
			'settings.theme.lightCyan' => 'Light Cyan',
			'settings.scale.title' => 'Interface scale',
			'settings.hwid.title' => 'Share HWID with providers',
			'settings.hwid.description' => 'Lets providers enforce device limits',
			'settings.hwid.change.title' => 'Change HWID',
			'settings.hwid.change.confirm.title' => 'Change HWID?',
			'settings.hwid.change.confirm.body' => 'Providers will count one more device; at the device limit, remove the old one from your account to keep getting servers.',
			'settings.hwid.change.confirm.action' => 'Change',
			'settings.hwid.turnOff.title' => 'Turn off HWID sharing?',
			'settings.hwid.turnOff.body' => 'Providers with a device limit will send a notice instead of servers.',
			'settings.routing.title' => 'Routing',
			'settings.routing.catchAll.title' => 'Catch All',
			'settings.routing.catchAll.description' => 'Where traffic goes when no rule matches it',
			'settings.routing.userRules' => 'My rules',
			'settings.routing.providerRules' => 'Provider rules',
			'settings.routing.rulesLabel' => 'Rules',
			'settings.routing.noRules' => 'No rules',
			'settings.routing.noRulesAllDirect' => 'No rules, all traffic direct',
			'settings.routing.addRule' => 'Add rule',
			'settings.routing.openRule' => 'Open rule',
			'settings.routing.invalid.geosite' => 'Category not found in the geosite file',
			'settings.routing.invalid.geoip' => 'Country not found in the geoip file',
			'settings.routing.invalid.comma' => 'Must not contain characters: ,',
			'settings.routing.invalid.regexpSpace' => 'No space allowed next to a comma',
			'settings.routing.invalid.other' => 'This rule can\'t be applied',
			'settings.routing.invalid.domain' => 'Not a domain',
			'settings.routing.invalid.ipAddress' => 'Not an IP address',
			'settings.routing.invalid.dnsServer' => 'Not a DNS server address',
			'settings.routing.ruleKind.domain' => 'domain',
			'settings.routing.ruleKind.full' => 'full',
			'settings.routing.ruleKind.keyword' => 'keyword',
			'settings.routing.ruleKind.regexp' => 'regexp',
			'settings.routing.ruleKind.geosite' => 'geosite',
			'settings.routing.ruleKind.geoip' => 'geoip',
			'settings.routing.ruleKind.app' => 'app',
			'settings.routing.ruleKind.process' => 'process',
			'settings.routing.ruleKind.ip' => 'ip/cidr',
			'settings.routing.ruleOutcome.proxy' => 'proxy',
			'settings.routing.ruleOutcome.direct' => 'direct',
			'settings.routing.ruleOutcome.reject' => 'reject',
			'settings.routing.ruleOutcome.route' => 'Server',
			'settings.routing.appPicker.search' => 'Search',
			'settings.routing.appPicker.hideSystemApps' => 'Hide system apps',
			'settings.routing.appPicker.installed' => 'Installed',
			'settings.routing.appPicker.running' => 'Running',
			'settings.routing.appPicker.useName' => ({required Object name}) => 'Use ${name}',
			'settings.routing.appPicker.empty' => 'No apps found',
			'settings.routing.appPicker.unsupported' => 'Selecting apps isn\'t available on this device',
			'settings.routing.appPicker.loadFailed' => 'The installed apps couldn\'t be loaded',
			'settings.routing.entityHint' => 'value',
			'settings.routing.textView.block' => 'block',
			'settings.routing.textView.unknownType' => ({required Object line}) => '"${line}" is not a rule type',
			'settings.routing.textView.unknownAction' => ({required Object line}) => '"${line}" is not an action',
			'settings.routing.textView.malformed' => ({required Object line}) => '"${line}" is not a valid rule',
			'settings.routing.textView.appCannotBlock' => ({required Object line}) => '"${line}" is an app rule and cannot block traffic',
			'settings.routing.geo.geoip' => 'Geoip.dat',
			'settings.routing.geo.geosite' => 'Geosite.dat',
			'settings.routing.geo.updated' => ({required Object date}) => 'Updated ${date}',
			'settings.routing.geo.never' => 'Not downloaded yet',
			'settings.routing.geo.downloading' => 'Downloading…',
			'settings.routing.geo.title' => 'Geo files',
			'settings.routing.geo.progress' => ({required Object done, required Object total}) => '${done} MB / ${total} MB',
			'settings.routing.viewMode.table' => 'Table',
			'settings.routing.viewMode.text' => 'Text',
			'settings.routing.scope.provider' => ({required Object provider}) => '${provider} servers',
			'settings.routing.scope.all' => 'All servers',
			'settings.routing.scope.selected' => 'Selected servers',
			'settings.routing.scope.none' => 'No servers',
			'settings.routing.scope.appliesToNone' => 'Applies to no servers',
			'settings.routing.appliesTo' => 'Applies to',
			'settings.routing.orderNote' => 'The first group that applies wins',
			'settings.routing.fakeIp.title' => 'Enable FakeIp',
			'settings.routing.fakeIp.description' => 'Shows domains in Routing Inspector',
			'settings.routing.fakeIp.dnsLeak' => 'DNS leak: your internet provider will see the sites of the chosen apps',
			'settings.routing.dns.title' => 'DNS',
			'settings.routing.dns.servers' => 'DNS through VPN',
			'settings.routing.dns.directServers' => 'DNS bypassing VPN',
			'settings.routing.dns.dotNote' => 'DoT: Mihomo only',
			'settings.routing.dns.hosts.title' => 'Custom DNS records',
			'settings.routing.dns.hosts.add' => 'Add record',
			'settings.routing.dns.hosts.removed' => 'Record removed',
			'settings.routing.domainStrategy.label' => 'Domain Strategy',
			'settings.routing.domainStrategy.engineNote' => 'Xray-Core only',
			'settings.routing.domainStrategy.warning' => 'IpIfNonMatch and IpOnDemand can leak DNS',
			'settings.routing.domainStrategy.asis' => 'AsIs',
			'settings.routing.domainStrategy.ifNonMatch' => 'IpIfNonMatch',
			'settings.routing.domainStrategy.onDemand' => 'IpOnDemand',
			'settings.routing.dnsServer.title' => 'DNS server',
			'settings.routing.dnsServer.automatic' => 'Automatic',
			'settings.routing.dnsServer.provider' => 'Provider',
			'settings.routing.dnsServer.custom' => 'Custom',
			'settings.routing.dnsServer.notSetByProvider' => 'Not set by provider',
			'settings.routing.dnsServer.outOfForce.everyProviderAuto' => _root.settings.routing.outOfForce.everyProviderAuto,
			'settings.routing.dnsServer.outOfForce.chosenServers' => _root.settings.routing.outOfForce.chosenServers,
			'settings.routing.dnsServer.outOfForce.instead' => 'Instead of the provider',
			'settings.routing.group.kNew' => 'New group',
			'settings.routing.group.rename' => 'Rename',
			'settings.routing.group.export' => 'Export',
			'settings.routing.group.delete' => 'Delete',
			'settings.routing.group.deleteTitle' => ({required Object name}) => 'Delete "${name}"?',
			'settings.routing.group.deleteBody' => 'Its rules are deleted with it.',
			'settings.routing.group.providerReset' => 'Changes are reset when the subscription updates',
			'settings.routing.group.exportWithout' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Export without ${n} rule?', other: 'Export without ${n} rules?', ), 
			'settings.routing.group.notInFile' => 'Rules to servers, Auto and chains will not be in the file',
			'settings.routing.newGroup.name' => 'Name',
			'settings.routing.newGroup.rules' => 'Rules',
			'settings.routing.newGroup.empty' => 'Empty',
			'settings.routing.newGroup.fromGroup' => 'Copy rules from another group',
			'settings.routing.newGroup.fromFile' => 'Import from file',
			'settings.routing.newGroup.fromLink' => 'Import from link',
			'settings.routing.newGroup.create' => 'Create',
			'settings.routing.newGroup.createdOff' => 'The group will be off',
			'settings.routing.profile.leftOut' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} entry left out', other: '${n} entries left out', ), 
			'settings.routing.preview.action' => 'See what applies to a server',
			'settings.routing.preview.title' => 'What applies',
			'settings.routing.preview.groups' => 'Groups',
			'settings.routing.preview.from' => ({required Object group}) => 'From ${group}',
			'settings.routing.preview.throughVpn' => 'Through the VPN',
			'settings.routing.preview.bypassVpn' => 'Bypassing the VPN',
			'settings.routing.preview.block' => 'Block',
			'settings.routing.preview.direct' => 'Direct',
			'settings.routing.preview.proxy' => 'Proxy',
			'settings.routing.preview.everythingElse' => 'Everything else',
			'settings.routing.chooseApps' => 'Choose apps',
			'settings.routing.chooseProcesses' => 'Choose processes',
			'settings.routing.mode.title' => 'Routing mode',
			'settings.routing.mode.proxy' => 'All through VPN',
			'settings.routing.mode.direct' => 'Selected only',
			'settings.routing.list.bypass' => 'Bypass VPN',
			'settings.routing.list.through' => 'Through VPN',
			'settings.routing.list.block' => 'Block',
			'settings.routing.outcome.direct' => 'Direct',
			'settings.routing.outcome.proxy' => 'Proxy',
			'settings.routing.outcome.block' => 'Block',
			'settings.routing.route.title' => 'Route to',
			'settings.routing.route.server' => 'Server',
			'settings.routing.route.chain' => 'Chain',
			'settings.routing.route.discardChain' => 'The chain won\'t be saved.',
			'settings.routing.route.chooseServer' => 'Choose a server',
			'settings.routing.route.choose' => 'Choose',
			'settings.routing.route.addServer' => 'Add server',
			'settings.routing.route.inChain' => 'Already in the chain',
			_ => null,
		} ?? switch (path) {
			'settings.routing.route.exitNote' => 'Traffic goes through each server in order and exits at the last',
			'settings.routing.route.group' => ({required Object provider}) => '${provider} Auto',
			'settings.routing.route.missing.server' => 'Server not found, traffic blocked',
			'settings.routing.route.missing.chain' => 'Chain server not found, traffic blocked',
			'settings.routing.entryKind.site' => 'Site',
			'settings.routing.entryKind.app' => 'App',
			'settings.routing.entryKind.country' => 'Country',
			'settings.routing.entryKind.ip' => 'IP address',
			'settings.routing.entryStatus.ipOnly' => 'IP only',
			'settings.routing.entryStatus.overrides' => ({required Object provider}) => 'Overrides ${provider} rule',
			'settings.routing.entryStatus.progress' => ({required Object done, required Object total}) => '${done} / ${total} MB',
			'settings.routing.entryLeftOut.android' => 'Not supported on Android',
			'settings.routing.entryLeftOut.proxy' => 'Not supported in Proxy mode',
			'settings.routing.entryLeftOut.engine' => ({required Object engine}) => 'Not supported by ${engine}',
			'settings.routing.entryLeftOut.chainEngine' => ({required Object engine}) => 'Chain not supported by ${engine}',
			'settings.routing.entryLeftOut.geoMissing' => 'Geo file missing',
			'settings.routing.moreRules' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} more rule in Advanced mode', other: '${n} more rules in Advanced mode', ), 
			'settings.routing.namedInTable' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} rule with a server is in Table', other: '${n} rules with a server are in Table', ), 
			'settings.routing.adsPreset' => 'Ads and trackers',
			'settings.routing.ownServers' => 'Its servers only',
			'settings.routing.outOfForce.everyProviderAuto' => 'Not in force under the general Auto',
			'settings.routing.outOfForce.chosenServers' => 'Not in force for the chosen servers',
			'settings.routing.outOfForce.providerAuto' => 'This provider\'s Auto',
			'settings.routing.priority' => 'Priority',
			'settings.routing.removed' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Rule removed', other: '${n} rules removed', ), 
			'settings.routing.splitTunneling' => 'Split tunneling',
			'settings.routing.appCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} app', other: '${n} apps', ), 
			'settings.routing.wizard.step' => ({required Object step, required Object steps}) => 'Step ${step} of ${steps}',
			'settings.routing.wizard.domain' => 'Domain',
			'settings.routing.wizard.ipRange' => 'IP address or range',
			'settings.routing.wizard.appsNotBlocked' => 'Apps can\'t be blocked',
			'settings.routing.wizard.addCount' => ({required Object count}) => 'Add ${count}',
			'settings.routing.wizard.browse' => 'Browse…',
			'settings.routing.wizard.ruleType' => 'Rule type',
			'settings.routing.wizard.movesHere.bypass' => 'Moves from Bypass VPN',
			'settings.routing.wizard.movesHere.through' => 'Moves from Through VPN',
			'settings.routing.wizard.movesHere.block' => 'Moves from Block',
			'settings.routing.form.type' => 'Type',
			'settings.routing.form.value' => 'Value',
			'settings.routing.form.action' => 'Action',
			'settings.routing.form.editTitle' => 'Edit rule',
			'settings.routing.selected' => ({required Object count}) => '${count} selected',
			'settings.routing.filter.all' => 'All',
			'settings.routing.filter.errors' => 'Errors',
			'settings.routing.filter.unsupported' => 'Unsupported',
			'settings.dns.serverPlaceholder' => '1.1.1.1',
			'settings.dns.serverFormats' => 'Supported formats: ip (port optional), https://, quic://, tls://, tcp://',
			'settings.disableIpv6.title' => 'Disable IPv6',
			'settings.disableIpv6.description' => 'Prevents IPv6 leaks',
			'settings.disableUdp.title' => 'Disable UDP',
			'settings.disableUdp.warning' => 'Breaks QUIC, DoH and WebRTC',
			'settings.tlsFingerprint.title' => 'TLS fingerprint',
			'settings.tlsFingerprint.description' => 'Overrides the server fingerprint',
			'settings.tlsFingerprint.fromServer' => 'From the server',
			'settings.pingAddress.title' => 'Ping address',
			'settings.pingAddress.description' => 'Also used to check the connection',
			'settings.pingAddress.kDefault' => 'Default',
			'settings.pingAddress.custom' => 'Custom',
			'settings.connectOnLaunch' => 'Connect on launch',
			'settings.autostart.title' => 'Start automatically',
			'settings.autostart.description' => 'Starts with the device',
			'settings.autostart.vpnAccess.title' => 'VPN access',
			'settings.autostart.vpnAccess.allowed' => 'Allowed',
			'settings.autostart.vpnAccess.notAllowed' => 'Not allowed',
			'settings.autostart.batteryUsage.title' => 'Battery usage',
			'settings.autostart.batteryUsage.unrestricted' => 'Unrestricted',
			'settings.autostart.batteryUsage.optimized' => 'Optimized',
			'settings.autostart.batteryUsage.restricted' => 'Restricted',
			'settings.autostart.xiaomiAutostart' => 'Autostart',
			'settings.autostart.unreadable' => 'Can\'t be checked',
			'settings.autostart.on' => 'On',
			'settings.autostart.off' => 'Off',
			'settings.tab.general' => 'General',
			'settings.tab.connection' => 'Connection',
			'settings.tab.about' => 'About',
			'settings.aboutSection' => 'About',
			'settings.engine.title' => 'Engine',
			'settings.engine.auto' => 'AUTO',
			'settings.engine.unavailable' => 'Not in this build',
			'settings.mimic.title' => 'Disguise as app',
			'settings.mimic.description' => 'Home screen name and icon',
			'settings.mimic.weather' => 'Fast Weather',
			'settings.mimic.camera' => 'Easy Cam',
			'settings.mimic.glitch' => _root.appName,
			'settings.mimic.confirm.title' => ({required Object identity}) => 'Switch to ${identity}?',
			'settings.mimic.confirm.body' => 'The app closes. The VPN stays on.',
			'settings.mimic.confirm.action' => 'Switch',
			'settings.mimic.confirm.proxyBody' => 'The app closes. The proxy stays on.',
			'settings.mimic.confirm.offBody' => 'The app closes.',
			'settings.mimic.confirm.disclosure' => ({required Object status}) => '${status} Android still shows ${_root.appName} in notifications and the app list.',
			'settings.updates.title' => 'Download updates',
			'settings.updates.description' => 'Subscriptions and geo files',
			'settings.updates.direct' => 'Direct',
			'settings.updates.proxy' => 'Through my proxy',
			'settings.updates.server' => 'Through a server',
			'settings.updates.providerReset' => ({required Object provider}) => 'Updates now go through ${provider} Auto',
			'settings.updates.ownReset' => 'Updates now go directly',
			'settings.updates.proxyInvalid' => 'Not a proxy address',
			'settings.backgroundWifiOnly' => 'Background downloads on Wi-Fi only',
			'settings.about.core' => 'Core',
			'settings.about.support' => 'Support',
			'settings.about.collectDiagnostics' => 'Collect diagnostics',
			'settings.about.telegramGroup' => 'Telegram group',
			'settings.about.licences.title' => 'Open-source licences',
			'settings.about.licences.backLabel' => 'Licences',
			'settings.about.licences.note' => 'This app as a whole is licensed under GPL-3.0',
			'settings.about.licences.sourceCode' => 'Source code',
			'settings.about.licences.goModules' => 'Go modules',
			'settings.about.licences.groups.app' => 'App',
			'settings.about.licences.groups.core' => 'Core and engines',
			'settings.about.licences.groups.fonts' => 'Fonts and icons',
			'settings.about.licences.groups.packages' => 'Flutter packages',
			'settings.about.update.checkNow' => 'Check now',
			'settings.about.update.check' => 'Check for updates',
			'settings.about.update.upToDate' => 'Up to date',
			'settings.about.update.checking' => 'Checking…',
			'settings.about.update.available' => ({required Object version}) => '${version} is available',
			'settings.about.update.securityFix' => ({required Object version}) => '${version} fixes a security issue',
			'settings.about.update.whatsNew' => 'What\'s new',
			'settings.about.update.failed' => 'Couldn\'t reach GitHub',
			'settings.about.update.off' => 'Automatic checks off',
			'settings.killSwitch.title' => 'Kill switch',
			'settings.killSwitch.description' => 'Set in Android VPN settings',
			'settings.killSwitch.on' => 'On',
			'settings.killSwitch.off' => 'Off',
			'settings.killSwitch.windowsDescription' => 'No internet while the VPN is off',
			'settings.killSwitch.unavailable' => 'The VPN service isn\'t running',
			'settings.killSwitch.needsRestart' => 'The VPN service needs a restart',
			'settings.killSwitch.serviceNotAutomatic' => 'The VPN service doesn\'t start automatically',
			'settings.killSwitch.confirm.title' => 'Turn on kill switch?',
			'settings.killSwitch.confirm.body' => 'Apps reach the internet only through the VPN, even after you disconnect or restart. ${_root.appName} also launches at sign-in. If the app doesn\'t open, search the Start menu for Kill switch.',
			'settings.killSwitch.confirm.action' => 'Turn on',
			'settings.killSwitch.launchOff.title' => 'Kill switch stays on after a restart',
			'settings.killSwitch.connectFirst' => 'Kill switch is on. Connect first.',
			'settings.killSwitch.keep.title' => 'Keep kill switch on?',
			'settings.killSwitch.keep.body' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Turns off in ${n} second unless you keep it.', other: 'Turns off in ${n} seconds unless you keep it.', ), 
			'settings.killSwitch.keep.turnOff' => 'Turn off',
			'settings.killSwitch.keep.keep' => 'Keep',
			'settings.killSwitch.notKept' => 'Kill switch is off. It was not kept.',
			'settings.notifications.announcementsOn' => ({required Object on, required Object total}) => '${on} of ${total} on',
			'settings.notifications.off' => 'Off',
			'settings.notifications.testVersions' => 'Test versions',
			'settings.notifications.systemSection' => 'System notifications',
			'settings.notifications.sound' => 'Sound',
			'settings.notifications.silent' => 'Silent',
			'routingImport.title' => 'Import routing profile',
			'routingImport.name' => 'Name',
			'routingImport.rules' => 'Rules',
			'routingImport.dnsThroughVpn' => 'DNS through VPN',
			'routingImport.dnsBypassVpn' => 'DNS bypassing VPN',
			'routingImport.nameTaken' => 'A group with this name exists',
			'routingImport.outsideVpn' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} rule sends traffic outside the VPN', other: '${n} rules send traffic outside the VPN', ), 
			'routingLink.refused.geoAddress' => 'Geo file address refused',
			'routingLink.refused.resolvers' => 'DNS server list refused',
			'routingLink.refused.domainStrategy' => 'Domain Strategy refused',
			'routingLink.refused.profile' => 'Profile refused',
			'diagnostics.title' => 'Diagnostics',
			'diagnostics.reportTitle' => 'Diagnostics report',
			'diagnostics.checkAddresses' => 'Check addresses',
			'diagnostics.addAddress' => 'Add address',
			'diagnostics.addressRemoved' => 'Address removed',
			'diagnostics.run' => 'Run',
			'diagnostics.stop' => 'Stop',
			'diagnostics.waiting' => 'Waiting',
			'diagnostics.connect' => 'Connect',
			'diagnostics.checks' => 'Checks',
			'diagnostics.progress' => ({required num n, required Object done}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${done} of ${n} server', other: '${done} of ${n} servers', ), 
			'diagnostics.serversToCheck' => ({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, other: '${n} servers, ${checked} to check', ), 
			'diagnostics.answering' => ({required num n, required Object answering}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${answering} of ${n} server answering', other: '${answering} of ${n} servers answering', ), 
			'diagnostics.stoppedAt' => ({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Stopped at ${checked} of ${n} server', other: 'Stopped at ${checked} of ${n} servers', ), 
			'diagnostics.openProviderSupport' => 'Open provider support',
			'diagnostics.saveFailed' => 'The report could not be saved',
			'diagnostics.failure.refused' => 'Connection refused',
			'diagnostics.failure.unreachable' => 'Unreachable',
			'diagnostics.failure.tlsHandshake' => 'TLS handshake failed',
			'diagnostics.failure.nameNotResolved' => 'DNS lookup failed',
			'diagnostics.failure.closed' => 'Connection closed',
			'diagnostics.failure.notCarried' => 'Protocol not supported',
			'diagnostics.failure.engineRefused' => 'Engine refused',
			'diagnostics.failure.other' => 'Connection failed',
			'diagnostics.discard.title' => 'Discard the report?',
			'diagnostics.discard.body' => 'It is not saved or shared yet.',
			'diagnostics.discard.verb' => 'Discard',
			'accessibility.addFavourite' => 'Add to favourites',
			'accessibility.removeFavourite' => 'Remove from favourites',
			'accessibility.pingServer' => 'Ping server',
			'accessibility.add' => 'Add configuration',
			'accessibility.scanQr' => 'Scan QR code',
			'accessibility.notifications' => 'Notifications',
			'accessibility.back' => 'Back',
			'accessibility.backToTop' => 'Back to top',
			'accessibility.close' => 'Close',
			'accessibility.minimize' => 'Minimize',
			'accessibility.paste' => 'Paste',
			'accessibility.update' => 'Update',
			'accessibility.copy' => 'Copy',
			'accessibility.share' => 'Share',
			'accessibility.showAddress' => 'Show address',
			'accessibility.hideAddress' => 'Hide address',
			'accessibility.moreOptions' => 'More options',
			'accessibility.connect' => 'Connect',
			'accessibility.disconnect' => 'Disconnect',
			'accessibility.cancelConnection' => 'Cancel connection',
			'accessibility.retry' => 'Retry',
			'accessibility.connecting' => 'Connecting',
			'tray.status.notConnected' => 'Not connected',
			'tray.status.connecting' => ({required Object server}) => 'Connecting to ${server}…',
			'tray.status.switching' => ({required Object server}) => 'Switching to ${server}',
			'tray.status.connected' => ({required Object server}) => 'Connected to ${server}',
			'tray.status.failed' => 'Connection failed',
			'tray.connect' => 'Connect',
			'tray.disconnect' => 'Disconnect',
			'tray.showWindow' => 'Show window',
			'tray.quit' => 'Quit ${_root.appName}',
			'tray.tooltip' => ({required Object status}) => '${_root.appName}\n${status}',
			'tray.firstClose.title' => 'Still running in the tray',
			'tray.firstClose.body' => 'To quit, use the tray icon\'s menu.',
			'tray.proxy' => ({required Object address}) => 'Proxy ${address}',
			'tray.systemProxy' => ({required Object address}) => 'System proxy ${address}',
			'tray.signInNeedsAdministrator' => 'VPN isn\'t connected. Administrator rights needed',
			'tray.signInKillSwitch' => 'Kill switch is blocking the internet',
			'notification.title' => _root.appName,
			'notification.channel' => 'VPN status',
			'notification.connecting' => 'Connecting…',
			'notification.connected' => 'Connected',
			'notification.disconnecting' => 'Disconnecting…',
			'notification.disconnectAction' => 'Disconnect',
			'notification.units.bytes' => 'B',
			'notification.units.kilobytes' => 'KB',
			'notification.units.megabytes' => 'MB',
			'notification.units.gigabytes' => 'GB',
			'notification.units.terabytes' => 'TB',
			'notification.channelUpdates' => 'App updates',
			'notification.channelAnnouncements' => 'Announcements',
			'notification.proxy' => ({required Object address}) => 'Proxy ${address}',
			'notificationCentre.title' => 'Notifications',
			'notificationCentre.empty' => 'No notifications',
			'notificationCentre.time.now' => 'Just now',
			'notificationCentre.time.minutes' => ({required Object n}) => '${n} min ago',
			'notificationCentre.time.hours' => ({required Object n}) => '${n} h ago',
			'notificationCentre.time.days' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} day ago', other: '${n} days ago', ), 
			'notificationCentre.time.yesterday' => 'Yesterday',
			'notificationCentre.markAllRead' => 'Mark all as read',
			'notificationCentre.settings' => 'Notification settings',
			'notificationCentre.clearAll' => 'Clear all',
			'notificationCentre.cleared' => 'Notifications cleared',
			'notificationCentre.dismiss' => 'Dismiss',
			'notificationCentre.unread' => 'Unread',
			'notificationCentre.group.today' => 'Today',
			'notificationCentre.group.thisWeek' => 'This week',
			'notificationCentre.kind.version.title' => 'New version',
			'notificationCentre.kind.version.text' => ({required Object version}) => '${_root.appName} ${version} is available',
			'notificationCentre.kind.security.title' => 'Security update',
			'notificationCentre.kind.security.text' => ({required Object version}) => '${_root.appName} ${version} fixes a security issue',
			'notificationCentre.kind.refused.text' => 'Couldn\'t update the subscription',
			'notificationCentre.kind.refused.code' => ({required Object code}) => 'HTTP ${code}',
			'notificationCentre.several' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} new notification', other: '${n} new notifications', ), 
			'notificationCentre.private' => 'New notification',
			'subscriptionDetails.title' => 'Subscription details',
			'subscriptionDetails.section.subscription' => 'Subscription',
			'subscriptionDetails.section.updates' => 'Updates',
			'subscriptionDetails.section.routingProfile' => 'Routing profile',
			'subscriptionDetails.section.connection' => 'Connection',
			'subscriptionDetails.row.address' => 'Address',
			'subscriptionDetails.row.updated' => 'Updated',
			'subscriptionDetails.row.interval' => 'Interval',
			'subscriptionDetails.row.throughVpn' => 'Through VPN',
			'subscriptionDetails.row.bypassVpn' => 'Bypass VPN',
			'subscriptionDetails.row.tlsFingerprint' => 'TLS fingerprint',
			'subscriptionDetails.intervalAuto' => 'Auto',
			'subscriptionDetails.fromSettings' => 'From the settings',
			'linkConfirm.section.server' => 'Server',
			'linkConfirm.row.name' => 'Name',
			'linkConfirm.row.sni' => 'SNI',
			'linkConfirm.row.path' => 'Path',
			'hotspot.title' => 'Wi-Fi hotspot',
			'hotspot.state.running' => 'Running',
			'hotspot.state.runningNoInternet' => 'Running without internet',
			'hotspot.state.runningNoVpn' => 'Running without VPN',
			'hotspot.state.starting' => 'Starting…',
			'hotspot.state.failed' => 'Couldn\'t start',
			'hotspot.state.failedWith' => ({required Object reason}) => 'Couldn\'t start: ${reason}',
			'hotspot.reason.wifiOff' => 'Wi-Fi is off',
			'hotspot.reason.busy' => 'Wi-Fi adapter is busy',
			'hotspot.reason.noAdapter' => 'No Wi-Fi adapter',
			'hotspot.reason.noConnection' => 'No internet connection',
			'hotspot.reason.cannotHost' => 'Adapter can\'t host a hotspot',
			'hotspot.reason.bandUnavailable' => 'Band unavailable beside your Wi-Fi',
			'hotspot.reason.sharingBroken' => 'Windows sharing service is broken',
			'hotspot.reason.serviceUnavailable' => 'VPN service isn\'t responding',
			'hotspot.reason.needsAdmin' => 'Administrator rights required',
			'hotspot.unavailable.noAdapter' => 'No Wi-Fi adapter',
			'hotspot.unavailable.hardware' => 'Not supported by the Wi-Fi adapter',
			'hotspot.unavailable.noConnection' => 'No internet connection',
			'hotspot.retry' => 'Retry',
			'hotspot.share' => 'Share Wi-Fi',
			'hotspot.network' => 'Wi-Fi network',
			'hotspot.name' => 'Network name',
			'hotspot.password' => 'Password',
			'hotspot.passwordShort' => ({required Object min}) => 'At least ${min} characters',
			'hotspot.passwordLong' => ({required Object max}) => 'At most ${max} characters',
			'hotspot.passwordChars' => 'Latin letters, digits and symbols only',
			'hotspot.blockLimit' => ({required Object max}) => 'Up to ${max} devices can be blocked',
			'hotspot.band' => 'Band',
			'hotspot.bandAuto' => 'Auto',
			'hotspot.band24' => '2.4 GHz',
			'hotspot.band5' => '5 GHz',
			'hotspot.blockWithoutVpn' => 'Block connections without VPN',
			'hotspot.blockLockedByKillSwitch' => 'Kill switch is on',
			'hotspot.devices' => 'Devices',
			'hotspot.deviceCount' => ({required Object count, required Object max}) => '${count} of ${max}',
			'hotspot.noDevices' => 'No devices connected',
			'hotspot.unnamedDevice' => 'Unnamed device',
			'hotspot.block' => 'Block',
			'hotspot.unblock' => 'Unblock',
			'hotspot.blocked' => 'Blocked',
			'hotspot.showPassword' => 'Show password',
			'hotspot.hidePassword' => 'Hide password',
			'hotspot.newPassword' => 'New password',
			'proxy.mode.title' => 'Connection mode',
			'proxy.mode.vpn' => 'VPN',
			'proxy.mode.proxy' => 'Proxy',
			'proxy.mode.systemProxy' => 'System proxy',
			'proxy.scope' => 'Apps that don\'t use the proxy connect directly',
			'proxy.auth' => 'Auth',
			'proxy.noAuth' => 'No auth',
			'proxy.login' => 'Login',
			'proxy.characters' => 'Latin letters, digits and - . _ ~',
			'proxy.warning.blockWithoutVpn' => 'Block connections without VPN is on',
			'proxy.warning.killSwitch' => 'Kill switch blocks the proxy',
			'proxy.port.inUse' => 'Port in use by another app',
			'proxy.port.range' => 'From 1024 to 65535',
			'proxy.disableAuth.title' => 'Turn off auth?',
			'proxy.disableAuth.body' => 'Any app on this device can use the proxy.',
			'proxy.notRunning' => 'Proxy not running',
			'proxy.systemNotRunning' => 'System proxy not running',
			'proxy.copyAsUrl' => 'Copy as URL',
			'deviceLink.sendToTv' => 'Send to TV',
			'deviceLink.receiveFromTv' => 'Receive from TV',
			'deviceLink.sendToAnotherDevice' => 'Send to another device',
			'deviceLink.chooseSendToTv' => 'In ${_root.appName} on the other device, choose Send to TV and enter the address and code',
			'deviceLink.chooseReceiveFromTv' => 'In ${_root.appName} on the other device, choose Receive from TV and enter the address and code',
			'deviceLink.scanWithCamera' => 'Scan with your phone\'s camera',
			'deviceLink.sameNetwork' => 'Same network on both devices',
			'deviceLink.address' => 'Address',
			'deviceLink.code' => 'Code',
			'deviceLink.closesIn' => ({required Object time}) => 'Closes in ${time}',
			'deviceLink.codeExpired' => 'Code expired',
			'deviceLink.newCode' => 'New code',
			'deviceLink.send' => 'Send',
			'deviceLink.records' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} record', other: '${n} records', ), 
			'deviceLink.sentTo' => ({required Object name}) => 'Sent to ${name}',
			'deviceLink.pressAddOnTv' => 'Press Add on the TV',
			'deviceLink.codeSource' => 'Shown on the TV under the QR code',
			'deviceLink.connect' => 'Connect',
			'deviceLink.wrongCode' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Wrong code, ${n} try left', other: 'Wrong code, ${n} tries left', ), 
			'deviceLink.codeExpiredHint' => 'Code expired. Press New code on the TV',
			'deviceLink.pressNewCode' => 'Press New code on the TV',
			'deviceLink.tvNotReached' => 'TV not reached',
			'deviceLink.scanAgain' => 'Scan again',
			'deviceLink.tooLarge' => 'Too large to transfer',
			'deviceLink.connectionLost' => 'Connection lost. Try again',
			'deviceLink.unreadableData' => 'Data can\'t be read',
			'deviceLink.closed' => 'Connection closed',
			'deviceLink.to' => ({required Object name}) => 'To ${name}',
			'deviceLink.from' => ({required Object name}) => 'From ${name}',
			'deviceLink.receivingFrom' => ({required Object name}) => 'Receiving from ${name}',
			'deviceLink.receivingFromAnotherDevice' => 'Receiving from another device',
			'deviceLink.tvName' => 'TV',
			'deviceLink.noNetwork' => 'No network connection',
			'deviceLink.noNetworkHint' => 'Connect the TV to Wi-Fi or Ethernet',
			'deviceLink.sendingTo' => ({required Object name}) => 'Sending to ${name}',
			'deviceLink.sendingToAnotherDevice' => 'Sending to another device',
			'scanner.title' => 'Scan QR code',
			'scanner.notGlitchCode' => 'Not a ${_root.appName} code',
			'scanner.connecting' => 'Connecting',
			'onboarding.addServers.title' => 'Add servers',
			'onboarding.addServers.pasteLink' => 'Paste link or config',
			'onboarding.addServers.scanDescription' => 'From a provider or another device',
			'onboarding.changeLater' => 'Change it later in Settings',
			'onboarding.homeStyle.captionButton' => 'Large Connect button',
			'onboarding.homeStyle.captionList' => 'Servers on Home',
			'onboarding.homeStyle.captionTable' => 'Servers in a table',
			'onboarding.mode.title' => 'Settings mode',
			'onboarding.mode.standard' => 'Standard',
			'onboarding.mode.standardDescription' => 'Connect and choose servers',
			'onboarding.mode.advanced' => 'Advanced',
			'onboarding.otherWays' => 'Other ways',
			'onboarding.vpnDisclosure.title' => 'VPN connection',
			'onboarding.vpnDisclosure.line' => '${_root.appName} connects through Android\'s VPN service.',
			'onboarding.vpnDisclosure.routeTitle' => 'Traffic goes through the server you chose',
			'onboarding.vpnDisclosure.routeDescription' => 'Your routing rules decide which traffic.',
			'onboarding.vpnDisclosure.telemetryTitle' => 'No telemetry',
			'onboarding.vpnDisclosure.telemetryDescription' => '${_root.appName} reports nothing about you. Whoever runs the server sees the traffic it carries.',
			'onboarding.vpnDisclosure.next' => 'Android asks you to allow the connection next.',
			'onboarding.vpnDisclosure.killSwitchLine' => '${_root.appName} connects through Android\'s VPN service. Kill switch works only for apps allowed to use it.',
			'onboarding.vpnDisclosure.killSwitchNext' => 'Android asks you to allow the connection next, then its VPN settings open.',
			'onboarding.notifications.title' => 'Notifications',
			'onboarding.notifications.line' => 'Connection status, announcements and app updates.',
			'onboarding.notifications.next' => 'Android asks you to allow notifications next.',
			'onboarding.notifications.dontAskAgain' => 'Don\'t ask again',
			'vpnConsent.alwaysOnElsewhere' => 'Another app is set as always-on VPN',
			'vpnConsent.vpnSettings' => 'VPN settings',
			'vpnConsent.taken' => 'Another VPN app took over the connection',
			'batteryRequest.stoppedBySystem' => 'The system stopped the VPN in the background',
			'linkWarning.title' => 'Open this link?',
			'linkWarning.line' => 'Not a ${_root.appName} link. Open at your own risk.',
			'linkWarning.open' => 'Open',
			'appUpdate.title' => ({required Object version}) => '${_root.appName} ${version}',
			'appUpdate.installed' => 'Installed',
			'appUpdate.securityNote' => 'This version fixes a security issue.',
			'appUpdate.later' => 'Later',
			'appUpdate.update' => 'Update',
			'appUpdate.opens.play' => 'Opens Google Play.',
			'appUpdate.opens.release' => 'Opens the release on GitHub.',
			'appUpdate.opens.download' => ({required Object size}) => 'Downloads ${size} MB, then Android asks to install it.',
			'appUpdate.install' => 'Install',
			'appUpdate.disconnects' => 'The VPN pauses during the install and reconnects by itself.',
			'appUpdate.stopsDuringInstall' => 'The VPN stops during the install. Open the app to reconnect.',
			'appUpdate.connectsAfterInstall' => 'The VPN connects by itself after the install.',
			'appUpdate.autostartPath' => 'Settings › Connection › Start automatically',
			'appUpdate.failed.network' => 'No connection. The download stopped.',
			'appUpdate.failed.damaged' => 'The file arrived damaged and was deleted.',
			'appUpdate.failed.refused' => 'Android didn\'t install the update.',
			'appUpdate.tryAgain' => 'Try again',
			'appUpdate.openRelease' => 'Open release',
			'appUpdate.allow.title' => 'Allow installs from ${_root.appName}',
			'appUpdate.allow.line' => 'Android asks once. Turn on Allow from this source, then come back.',
			'appUpdate.openSettings' => 'Open settings',
			'appUpdate.tvAllow.line' => 'Android installs updates only from apps you allow.',
			'appUpdate.tvAllow.steps' => 'Open settings, turn on ${_root.appName}, then press Back.',
			'appUpdate.tvAllow.where' => 'If settings do not open',
			'appUpdate.tvAllow.path' => 'Settings › Device Preferences › Security & restrictions › Unknown sources',
			_ => null,
		};
	}
}
