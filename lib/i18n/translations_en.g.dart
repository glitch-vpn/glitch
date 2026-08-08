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
	late final Translations$navigation$en navigation = Translations$navigation$en.internal(_root);
	late final Translations$connect$en connect = Translations$connect$en.internal(_root);
	late final Translations$connectFailure$en connectFailure = Translations$connectFailure$en.internal(_root);
	late final Translations$connectionInfo$en connectionInfo = Translations$connectionInfo$en.internal(_root);
	late final Translations$home$en home = Translations$home$en.internal(_root);
	late final Translations$addConfig$en addConfig = Translations$addConfig$en.internal(_root);
	late final Translations$configImport$en configImport = Translations$configImport$en.internal(_root);
	late final Translations$storeFailure$en storeFailure = Translations$storeFailure$en.internal(_root);
	late final Translations$providerGroup$en providerGroup = Translations$providerGroup$en.internal(_root);
	late final Translations$subscription$en subscription = Translations$subscription$en.internal(_root);
	late final Translations$url$en url = Translations$url$en.internal(_root);
	late final Translations$geo$en geo = Translations$geo$en.internal(_root);
	late final Translations$routingRules$en routingRules = Translations$routingRules$en.internal(_root);
	late final Translations$balancer$en balancer = Translations$balancer$en.internal(_root);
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

// Path: connect
class Translations$connect$en {
	Translations$connect$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'CONNECT'
	String get connect => 'CONNECT';

	/// en: 'DISCONNECT'
	String get disconnect => 'DISCONNECT';

	/// en: 'ERROR'
	String get error => 'ERROR';
}

// Path: connectFailure
class Translations$connectFailure$en {
	Translations$connectFailure$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Nothing to connect to'
	String get nothingSelected => 'Nothing to connect to';

	/// en: 'No single engine carries $protocols together — this build ships $engines'
	String noEngineCarriesGroup({required Object protocols, required Object engines}) => 'No single engine carries ${protocols} together — this build ships ${engines}';

	/// en: 'VPN permission was declined — allow it to connect'
	String get permissionDenied => 'VPN permission was declined — allow it to connect';

	/// en: 'Notification permission was declined — allow it to connect'
	String get notificationPermissionDenied => 'Notification permission was declined — allow it to connect';

	/// en: 'The tunnel interface could not be created'
	String get tunnelSetupFailed => 'The tunnel interface could not be created';

	/// en: 'The $engine engine did not start'
	String engineStartFailed({required Object engine}) => 'The ${engine} engine did not start';

	/// en: 'The VPN core could not be loaded'
	String get coreUnavailable => 'The VPN core could not be loaded';

	/// en: 'Saved servers could not be read, so the connection was not started'
	String get configsUnreadable => 'Saved servers could not be read, so the connection was not started';

	/// en: 'The choice could not be saved and will be gone at the next launch'
	String get selectionNotSaved => 'The choice could not be saved and will be gone at the next launch';
}

// Path: connectionInfo
class Translations$connectionInfo$en {
	Translations$connectionInfo$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Provider'
	String get provider => 'Provider';

	/// en: 'Server Name'
	String get serverName => 'Server Name';

	/// en: 'Country'
	String get country => 'Country';

	/// en: 'Protocol'
	String get protocol => 'Protocol';

	/// en: 'IPv4:'
	String get ipv4 => 'IPv4:';

	/// en: 'IPv6:'
	String get ipv6 => 'IPv6:';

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

// Path: home
class Translations$home$en {
	Translations$home$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Balancer'
	String get balancer => 'Balancer';

	/// en: 'Updated: $date'
	String updated({required Object date}) => 'Updated: ${date}';

	/// en: 'No saved servers'
	String get noServers => 'No saved servers';

	/// en: 'Add a configuration'
	String get addConfiguration => 'Add a configuration';

	/// en: 'Delete'
	String get delete => 'Delete';

	/// en: 'Rename'
	String get rename => 'Rename';

	late final Translations$home$deleteServer$en deleteServer = Translations$home$deleteServer$en.internal(_root);
}

// Path: addConfig
class Translations$addConfig$en {
	Translations$addConfig$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Add configuration'
	String get title => 'Add configuration';

	/// en: 'A VPN server config or a subscription:'
	String get subtitle => 'A VPN server config or a subscription:';

	/// en: 'Supported links and their formats are in the documentation'
	String get hint => 'Supported links and their formats are in the documentation';

	/// en: 'vless:// ... hysteria2:// ... awg:// ... or an AmneziaWG INI [Interface] ...'
	String get placeholder => 'vless:// ...\nhysteria2:// ...\nawg:// ...\n\nor an AmneziaWG INI\n\n[Interface]\n...';

	/// en: 'Add'
	String get submit => 'Add';

	/// en: 'Point the camera at a QR code'
	String get qrPrompt => 'Point the camera at a QR code';

	/// en: '$count added'
	String added({required Object count}) => '${count} added';

	/// en: '$count already in the group'
	String duplicates({required Object count}) => '${count} already in the group';

	/// en: '$count could not be read'
	String rejected({required Object count}) => '${count} could not be read';

	/// en: '$count could not be saved'
	String unstored({required Object count}) => '${count} could not be saved';
}

// Path: configImport
class Translations$configImport$en {
	Translations$configImport$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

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

	/// en: 'The system keychain did not answer, so the encrypted database stayed locked.'
	String get keyUnavailable => 'The system keychain did not answer, so the encrypted database stayed locked.';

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

	/// en: 'Servers in "$name" are rewritten on every update'
	String serverManaged({required Object name}) => 'Servers in "${name}" are rewritten on every update';

	/// en: 'You're connected through "$name" — disconnect to delete it'
	String serverConnected({required Object name}) => 'You\'re connected through "${name}" — disconnect to delete it';

	/// en: 'You're connected through a server in "$name" — disconnect to delete the group'
	String groupConnected({required Object name}) => 'You\'re connected through a server in "${name}" — disconnect to delete the group';

	/// en: '"$name" cannot be brought back — its group is gone'
	String serverGroupMissing({required Object name}) => '"${name}" cannot be brought back — its group is gone';

	/// en: '"$name" cannot be brought back — the same link is in the group again'
	String serverAlreadyInGroup({required Object name}) => '"${name}" cannot be brought back — the same link is in the group again';
}

// Path: subscription
class Translations$subscription$en {
	Translations$subscription$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'This is not a subscription address'
	String get urlInvalid => 'This is not a subscription address';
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

	/// en: 'Balancer strategy'
	String get title => 'Balancer strategy';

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

// Path: connectionInfo.address
class Translations$connectionInfo$address$en {
	Translations$connectionInfo$address$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Not reported yet'
	String get pending => 'Not reported yet';

	/// en: 'Not available on this engine'
	String get unsupported => 'Not available on this engine';

	/// en: 'Off for this session'
	String get disabled => 'Off for this session';

	/// en: 'Could not be checked'
	String get failed => 'Could not be checked';
}

// Path: connectionInfo.live
class Translations$connectionInfo$live$en {
	Translations$connectionInfo$live$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Balancing across $count servers'
	String balancing({required Object count}) => 'Balancing across ${count} servers';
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

	/// en: 'Disconnecting'
	String get disconnecting => 'Disconnecting';

	/// en: 'Disconnected'
	String get disconnected => 'Disconnected';

	/// en: 'Error'
	String get error => 'Error';
}

// Path: home.deleteServer
class Translations$home$deleteServer$en {
	Translations$home$deleteServer$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Deleting server'
	String get title => 'Deleting server';

	/// en: '(one) {Server $name will be deleted in $n second} (other) {Server $name will be deleted in $n seconds}'
	String countdown({required num n, required Object name}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Server ${name} will be deleted in ${n} second',
		other: 'Server ${name} will be deleted in ${n} seconds',
	);

	/// en: 'Undo'
	String get undo => 'Undo';
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'navigation.home' => 'Home',
			'navigation.info' => 'Info',
			'navigation.settings' => 'Settings',
			'connect.connect' => 'CONNECT',
			'connect.disconnect' => 'DISCONNECT',
			'connect.error' => 'ERROR',
			'connectFailure.nothingSelected' => 'Nothing to connect to',
			'connectFailure.noEngineCarriesGroup' => ({required Object protocols, required Object engines}) => 'No single engine carries ${protocols} together — this build ships ${engines}',
			'connectFailure.permissionDenied' => 'VPN permission was declined — allow it to connect',
			'connectFailure.notificationPermissionDenied' => 'Notification permission was declined — allow it to connect',
			'connectFailure.tunnelSetupFailed' => 'The tunnel interface could not be created',
			'connectFailure.engineStartFailed' => ({required Object engine}) => 'The ${engine} engine did not start',
			'connectFailure.coreUnavailable' => 'The VPN core could not be loaded',
			'connectFailure.configsUnreadable' => 'Saved servers could not be read, so the connection was not started',
			'connectFailure.selectionNotSaved' => 'The choice could not be saved and will be gone at the next launch',
			'connectionInfo.provider' => 'Provider',
			'connectionInfo.serverName' => 'Server Name',
			'connectionInfo.country' => 'Country',
			'connectionInfo.protocol' => 'Protocol',
			'connectionInfo.ipv4' => 'IPv4:',
			'connectionInfo.ipv6' => 'IPv6:',
			'connectionInfo.address.pending' => 'Not reported yet',
			'connectionInfo.address.unsupported' => 'Not available on this engine',
			'connectionInfo.address.disabled' => 'Off for this session',
			'connectionInfo.address.failed' => 'Could not be checked',
			'connectionInfo.downloaded' => 'Downloaded',
			'connectionInfo.uploaded' => 'Uploaded',
			'connectionInfo.duration' => 'Duration',
			'connectionInfo.notSelected' => 'Server not selected',
			'connectionInfo.live.balancing' => ({required Object count}) => 'Balancing across ${count} servers',
			'connectionInfo.state.connected' => 'Connected',
			'connectionInfo.state.connecting' => 'Connecting',
			'connectionInfo.state.disconnecting' => 'Disconnecting',
			'connectionInfo.state.disconnected' => 'Disconnected',
			'connectionInfo.state.error' => 'Error',
			'home.balancer' => 'Balancer',
			'home.updated' => ({required Object date}) => 'Updated: ${date}',
			'home.noServers' => 'No saved servers',
			'home.addConfiguration' => 'Add a configuration',
			'home.delete' => 'Delete',
			'home.rename' => 'Rename',
			'home.deleteServer.title' => 'Deleting server',
			'home.deleteServer.countdown' => ({required num n, required Object name}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Server ${name} will be deleted in ${n} second', other: 'Server ${name} will be deleted in ${n} seconds', ), 
			'home.deleteServer.undo' => 'Undo',
			'addConfig.title' => 'Add configuration',
			'addConfig.subtitle' => 'A VPN server config or a subscription:',
			'addConfig.hint' => 'Supported links and their formats are in the documentation',
			'addConfig.placeholder' => 'vless:// ...\nhysteria2:// ...\nawg:// ...\n\nor an AmneziaWG INI\n\n[Interface]\n...',
			'addConfig.submit' => 'Add',
			'addConfig.qrPrompt' => 'Point the camera at a QR code',
			'addConfig.added' => ({required Object count}) => '${count} added',
			'addConfig.duplicates' => ({required Object count}) => '${count} already in the group',
			'addConfig.rejected' => ({required Object count}) => '${count} could not be read',
			'addConfig.unstored' => ({required Object count}) => '${count} could not be saved',
			'configImport.unsupportedScheme' => ({required Object scheme}) => 'Unsupported scheme "${scheme}"',
			'configImport.notAConfigLink' => 'Not a config link',
			'configImport.malformedLink' => 'This link could not be read',
			'configImport.missingEndpoint' => 'This link has no server address',
			'storeFailure.title' => 'Saved servers could not be loaded',
			'storeFailure.keyUnavailable' => 'The system keychain did not answer, so the encrypted database stayed locked.',
			'storeFailure.unreadable' => 'The local database could not be opened.',
			'storeFailure.notSaved' => 'The local database could not be written, so this change was not saved.',
			'storeFailure.retry' => 'Try again',
			'providerGroup.permanent' => ({required Object name}) => '"${name}" cannot be deleted',
			'providerGroup.nameEmpty' => 'Name cannot be empty',
			'providerGroup.missing' => 'This group no longer exists',
			'providerGroup.serverNameEmpty' => 'Name cannot be empty',
			'providerGroup.serverMissing' => 'This server no longer exists',
			'providerGroup.serverManaged' => ({required Object name}) => 'Servers in "${name}" are rewritten on every update',
			'providerGroup.serverConnected' => ({required Object name}) => 'You\'re connected through "${name}" — disconnect to delete it',
			'providerGroup.groupConnected' => ({required Object name}) => 'You\'re connected through a server in "${name}" — disconnect to delete the group',
			'providerGroup.serverGroupMissing' => ({required Object name}) => '"${name}" cannot be brought back — its group is gone',
			'providerGroup.serverAlreadyInGroup' => ({required Object name}) => '"${name}" cannot be brought back — the same link is in the group again',
			'subscription.urlInvalid' => 'This is not a subscription address',
			'url.schemeUnsupported' => 'Only http and https addresses are supported',
			'geo.sourceMissing' => 'This geo database is no longer set up',
			'routingRules.groupMissing' => 'This rule group no longer exists',
			'routingRules.groupManaged' => ({required Object name}) => 'Rules from "${name}" are replaced on every update',
			'routingRules.ruleMissing' => 'This rule no longer exists',
			'routingRules.valueEmpty' => 'Value cannot be empty',
			'routingRules.appCannotReject' => 'An app rule can route traffic but not block it',
			'routingRules.entryInvalid' => ({required Object value}) => '"${value}" is not a rule this app can apply',
			'balancer.title' => 'Balancer strategy',
			'balancer.kDefault' => 'Default',
			'balancer.leastping' => 'Least ping',
			'balancer.random' => 'Random',
			'balancer.roundrobin' => 'Round robin',
			'balancer.urlTest' => 'URL test',
			'balancer.fallback' => 'Fallback',
			'balancer.loadBalance' => 'Load balance',
			'balancer.loadBalanceHash' => 'Load balance (hash)',
			_ => null,
		};
	}
}
