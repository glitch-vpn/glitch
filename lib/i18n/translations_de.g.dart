///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'translations.g.dart';

// Path: <root>
class TranslationsDe extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsDe({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.de,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <de>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final TranslationsDe _root = this; // ignore: unused_field

	@override 
	TranslationsDe $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsDe(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$navigation$de navigation = _Translations$navigation$de._(_root);
	@override late final _Translations$connect$de connect = _Translations$connect$de._(_root);
	@override late final _Translations$connectFailure$de connectFailure = _Translations$connectFailure$de._(_root);
	@override late final _Translations$connectionInfo$de connectionInfo = _Translations$connectionInfo$de._(_root);
	@override late final _Translations$home$de home = _Translations$home$de._(_root);
	@override late final _Translations$addConfig$de addConfig = _Translations$addConfig$de._(_root);
	@override late final _Translations$configImport$de configImport = _Translations$configImport$de._(_root);
	@override late final _Translations$storeFailure$de storeFailure = _Translations$storeFailure$de._(_root);
	@override late final _Translations$providerGroup$de providerGroup = _Translations$providerGroup$de._(_root);
	@override late final _Translations$subscription$de subscription = _Translations$subscription$de._(_root);
	@override late final _Translations$url$de url = _Translations$url$de._(_root);
	@override late final _Translations$geo$de geo = _Translations$geo$de._(_root);
	@override late final _Translations$routingRules$de routingRules = _Translations$routingRules$de._(_root);
	@override late final _Translations$balancer$de balancer = _Translations$balancer$de._(_root);
}

// Path: navigation
class _Translations$navigation$de extends Translations$navigation$en {
	_Translations$navigation$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get home => 'Start';
	@override String get info => 'Info';
	@override String get settings => 'Optionen';
}

// Path: connect
class _Translations$connect$de extends Translations$connect$en {
	_Translations$connect$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get connect => 'VERBINDEN';
	@override String get disconnect => 'TRENNEN';
	@override String get error => 'FEHLER';
}

// Path: connectFailure
class _Translations$connectFailure$de extends Translations$connectFailure$en {
	_Translations$connectFailure$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get nothingSelected => 'Nichts zum Verbinden';
	@override String noEngineCarriesGroup({required Object protocols, required Object engines}) => 'Keine einzelne Engine trägt ${protocols} zusammen — dieser Build enthält nur ${engines}';
	@override String get permissionDenied => 'Die VPN-Berechtigung wurde abgelehnt — erlauben Sie sie, um zu verbinden';
	@override String get notificationPermissionDenied => 'Die Benachrichtigungsberechtigung wurde abgelehnt — erlauben Sie sie, um zu verbinden';
	@override String get tunnelSetupFailed => 'Die Tunnel-Schnittstelle konnte nicht erstellt werden';
	@override String engineStartFailed({required Object engine}) => 'Die Engine ${engine} ist nicht gestartet';
	@override String get coreUnavailable => 'Der VPN-Kern konnte nicht geladen werden';
	@override String get configsUnreadable => 'Gespeicherte Server konnten nicht gelesen werden, die Verbindung wurde nicht gestartet';
	@override String get selectionNotSaved => 'Die Auswahl konnte nicht gespeichert werden und geht beim nächsten Start verloren';
}

// Path: connectionInfo
class _Translations$connectionInfo$de extends Translations$connectionInfo$en {
	_Translations$connectionInfo$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get provider => 'Anbieter';
	@override String get serverName => 'Servername';
	@override String get country => 'Land';
	@override String get protocol => 'Protokoll';
	@override String get ipv4 => 'IPv4:';
	@override String get ipv6 => 'IPv6:';
	@override late final _Translations$connectionInfo$address$de address = _Translations$connectionInfo$address$de._(_root);
	@override String get downloaded => 'Heruntergeladen';
	@override String get uploaded => 'Hochgeladen';
	@override String get duration => 'Dauer';
	@override String get notSelected => 'Kein Server ausgewählt';
	@override late final _Translations$connectionInfo$live$de live = _Translations$connectionInfo$live$de._(_root);
	@override late final _Translations$connectionInfo$state$de state = _Translations$connectionInfo$state$de._(_root);
}

// Path: home
class _Translations$home$de extends Translations$home$en {
	_Translations$home$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get balancer => 'Balancer';
	@override String updated({required Object date}) => 'Aktualisiert: ${date}';
	@override String get noServers => 'Keine gespeicherten Server';
	@override String get addConfiguration => 'Konfiguration hinzufügen';
	@override String get delete => 'Löschen';
	@override String get rename => 'Umbenennen';
	@override late final _Translations$home$deleteServer$de deleteServer = _Translations$home$deleteServer$de._(_root);
}

// Path: addConfig
class _Translations$addConfig$de extends Translations$addConfig$en {
	_Translations$addConfig$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Konfiguration hinzufügen';
	@override String get subtitle => 'Eine VPN-Serverkonfiguration oder ein Abonnement:';
	@override String get hint => 'Unterstützte Links und ihre Formate stehen in der Dokumentation';
	@override String get placeholder => 'vless:// ...\nhysteria2:// ...\nawg:// ...\n\noder eine AmneziaWG-INI\n\n[Interface]\n...';
	@override String get submit => 'Hinzufügen';
	@override String get qrPrompt => 'Richte die Kamera auf einen QR-Code';
	@override String added({required Object count}) => '${count} hinzugefügt';
	@override String duplicates({required Object count}) => '${count} bereits in der Gruppe';
	@override String rejected({required Object count}) => '${count} konnten nicht gelesen werden';
	@override String unstored({required Object count}) => '${count} konnten nicht gespeichert werden';
}

// Path: configImport
class _Translations$configImport$de extends Translations$configImport$en {
	_Translations$configImport$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String unsupportedScheme({required Object scheme}) => 'Schema "${scheme}" wird nicht unterstützt';
	@override String get notAConfigLink => 'Das ist kein Konfigurationslink';
	@override String get malformedLink => 'Der Link konnte nicht gelesen werden';
	@override String get missingEndpoint => 'Der Link enthält keine Serveradresse';
}

// Path: storeFailure
class _Translations$storeFailure$de extends Translations$storeFailure$en {
	_Translations$storeFailure$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Gespeicherte Server konnten nicht geladen werden';
	@override String get keyUnavailable => 'Der Schlüsselbund des Systems hat nicht geantwortet, daher blieb die verschlüsselte Datenbank gesperrt.';
	@override String get unreadable => 'Die lokale Datenbank konnte nicht geöffnet werden.';
	@override String get notSaved => 'Die lokale Datenbank konnte nicht beschrieben werden, daher wurde diese Änderung nicht gespeichert.';
	@override String get retry => 'Erneut versuchen';
}

// Path: providerGroup
class _Translations$providerGroup$de extends Translations$providerGroup$en {
	_Translations$providerGroup$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String permanent({required Object name}) => '„${name}“ kann nicht gelöscht werden';
	@override String get nameEmpty => 'Der Name darf nicht leer sein';
	@override String get missing => 'Diese Gruppe existiert nicht mehr';
	@override String get serverNameEmpty => 'Name darf nicht leer sein';
	@override String get serverMissing => 'Diesen Server gibt es nicht mehr';
	@override String serverManaged({required Object name}) => 'Server in „${name}“ werden bei jeder Aktualisierung überschrieben';
	@override String serverConnected({required Object name}) => 'Sie sind über „${name}“ verbunden — trennen Sie die Verbindung, um ihn zu löschen';
	@override String groupConnected({required Object name}) => 'Sie sind über einen Server in „${name}“ verbunden — trennen Sie die Verbindung, um die Gruppe zu löschen';
	@override String serverGroupMissing({required Object name}) => '„${name}“ kann nicht wiederhergestellt werden — die Gruppe existiert nicht mehr';
	@override String serverAlreadyInGroup({required Object name}) => '„${name}“ kann nicht wiederhergestellt werden — derselbe Link ist wieder in der Gruppe';
}

// Path: subscription
class _Translations$subscription$de extends Translations$subscription$en {
	_Translations$subscription$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get urlInvalid => 'Das ist keine Abo-Adresse';
}

// Path: url
class _Translations$url$de extends Translations$url$en {
	_Translations$url$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get schemeUnsupported => 'Nur http- und https-Adressen werden unterstützt';
}

// Path: geo
class _Translations$geo$de extends Translations$geo$en {
	_Translations$geo$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get sourceMissing => 'Diese Geo-Datenbank existiert nicht mehr';
}

// Path: routingRules
class _Translations$routingRules$de extends Translations$routingRules$en {
	_Translations$routingRules$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get groupMissing => 'Diese Regelgruppe existiert nicht mehr';
	@override String groupManaged({required Object name}) => 'Regeln aus „${name}“ werden bei jeder Aktualisierung ersetzt';
	@override String get ruleMissing => 'Diese Regel existiert nicht mehr';
	@override String get valueEmpty => 'Der Wert darf nicht leer sein';
	@override String get appCannotReject => 'Eine App-Regel kann den Verkehr leiten, aber nicht blockieren';
	@override String entryInvalid({required Object value}) => '„${value}“ ist keine Regel, die diese App anwenden kann';
}

// Path: balancer
class _Translations$balancer$de extends Translations$balancer$en {
	_Translations$balancer$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Balancer-Strategie';
	@override String get kDefault => 'Standard';
	@override String get leastping => 'Geringste Latenz';
	@override String get random => 'Zufällig';
	@override String get roundrobin => 'Reihum';
	@override String get urlTest => 'URL-Test';
	@override String get fallback => 'Fallback';
	@override String get loadBalance => 'Lastverteilung';
	@override String get loadBalanceHash => 'Lastverteilung (Hash)';
}

// Path: connectionInfo.address
class _Translations$connectionInfo$address$de extends Translations$connectionInfo$address$en {
	_Translations$connectionInfo$address$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get pending => 'Noch nicht gemeldet';
	@override String get unsupported => 'Auf dieser Engine nicht verfügbar';
	@override String get disabled => 'Für diese Sitzung deaktiviert';
	@override String get failed => 'Konnte nicht ermittelt werden';
}

// Path: connectionInfo.live
class _Translations$connectionInfo$live$de extends Translations$connectionInfo$live$en {
	_Translations$connectionInfo$live$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String balancing({required Object count}) => 'Verteilt auf ${count} Server';
}

// Path: connectionInfo.state
class _Translations$connectionInfo$state$de extends Translations$connectionInfo$state$en {
	_Translations$connectionInfo$state$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get connected => 'Verbunden';
	@override String get connecting => 'Verbinde';
	@override String get disconnecting => 'Trenne';
	@override String get disconnected => 'Getrennt';
	@override String get error => 'Fehler';
}

// Path: home.deleteServer
class _Translations$home$deleteServer$de extends Translations$home$deleteServer$en {
	_Translations$home$deleteServer$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Server wird gelöscht';
	@override String countdown({required num n, required Object name}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Server ${name} wird in ${n} Sekunde gelöscht',
		other: 'Server ${name} wird in ${n} Sekunden gelöscht',
	);
	@override String get undo => 'Rückgängig';
}

/// The flat map containing all translations for locale <de>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsDe {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'navigation.home' => 'Start',
			'navigation.info' => 'Info',
			'navigation.settings' => 'Optionen',
			'connect.connect' => 'VERBINDEN',
			'connect.disconnect' => 'TRENNEN',
			'connect.error' => 'FEHLER',
			'connectFailure.nothingSelected' => 'Nichts zum Verbinden',
			'connectFailure.noEngineCarriesGroup' => ({required Object protocols, required Object engines}) => 'Keine einzelne Engine trägt ${protocols} zusammen — dieser Build enthält nur ${engines}',
			'connectFailure.permissionDenied' => 'Die VPN-Berechtigung wurde abgelehnt — erlauben Sie sie, um zu verbinden',
			'connectFailure.notificationPermissionDenied' => 'Die Benachrichtigungsberechtigung wurde abgelehnt — erlauben Sie sie, um zu verbinden',
			'connectFailure.tunnelSetupFailed' => 'Die Tunnel-Schnittstelle konnte nicht erstellt werden',
			'connectFailure.engineStartFailed' => ({required Object engine}) => 'Die Engine ${engine} ist nicht gestartet',
			'connectFailure.coreUnavailable' => 'Der VPN-Kern konnte nicht geladen werden',
			'connectFailure.configsUnreadable' => 'Gespeicherte Server konnten nicht gelesen werden, die Verbindung wurde nicht gestartet',
			'connectFailure.selectionNotSaved' => 'Die Auswahl konnte nicht gespeichert werden und geht beim nächsten Start verloren',
			'connectionInfo.provider' => 'Anbieter',
			'connectionInfo.serverName' => 'Servername',
			'connectionInfo.country' => 'Land',
			'connectionInfo.protocol' => 'Protokoll',
			'connectionInfo.ipv4' => 'IPv4:',
			'connectionInfo.ipv6' => 'IPv6:',
			'connectionInfo.address.pending' => 'Noch nicht gemeldet',
			'connectionInfo.address.unsupported' => 'Auf dieser Engine nicht verfügbar',
			'connectionInfo.address.disabled' => 'Für diese Sitzung deaktiviert',
			'connectionInfo.address.failed' => 'Konnte nicht ermittelt werden',
			'connectionInfo.downloaded' => 'Heruntergeladen',
			'connectionInfo.uploaded' => 'Hochgeladen',
			'connectionInfo.duration' => 'Dauer',
			'connectionInfo.notSelected' => 'Kein Server ausgewählt',
			'connectionInfo.live.balancing' => ({required Object count}) => 'Verteilt auf ${count} Server',
			'connectionInfo.state.connected' => 'Verbunden',
			'connectionInfo.state.connecting' => 'Verbinde',
			'connectionInfo.state.disconnecting' => 'Trenne',
			'connectionInfo.state.disconnected' => 'Getrennt',
			'connectionInfo.state.error' => 'Fehler',
			'home.balancer' => 'Balancer',
			'home.updated' => ({required Object date}) => 'Aktualisiert: ${date}',
			'home.noServers' => 'Keine gespeicherten Server',
			'home.addConfiguration' => 'Konfiguration hinzufügen',
			'home.delete' => 'Löschen',
			'home.rename' => 'Umbenennen',
			'home.deleteServer.title' => 'Server wird gelöscht',
			'home.deleteServer.countdown' => ({required num n, required Object name}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Server ${name} wird in ${n} Sekunde gelöscht', other: 'Server ${name} wird in ${n} Sekunden gelöscht', ), 
			'home.deleteServer.undo' => 'Rückgängig',
			'addConfig.title' => 'Konfiguration hinzufügen',
			'addConfig.subtitle' => 'Eine VPN-Serverkonfiguration oder ein Abonnement:',
			'addConfig.hint' => 'Unterstützte Links und ihre Formate stehen in der Dokumentation',
			'addConfig.placeholder' => 'vless:// ...\nhysteria2:// ...\nawg:// ...\n\noder eine AmneziaWG-INI\n\n[Interface]\n...',
			'addConfig.submit' => 'Hinzufügen',
			'addConfig.qrPrompt' => 'Richte die Kamera auf einen QR-Code',
			'addConfig.added' => ({required Object count}) => '${count} hinzugefügt',
			'addConfig.duplicates' => ({required Object count}) => '${count} bereits in der Gruppe',
			'addConfig.rejected' => ({required Object count}) => '${count} konnten nicht gelesen werden',
			'addConfig.unstored' => ({required Object count}) => '${count} konnten nicht gespeichert werden',
			'configImport.unsupportedScheme' => ({required Object scheme}) => 'Schema "${scheme}" wird nicht unterstützt',
			'configImport.notAConfigLink' => 'Das ist kein Konfigurationslink',
			'configImport.malformedLink' => 'Der Link konnte nicht gelesen werden',
			'configImport.missingEndpoint' => 'Der Link enthält keine Serveradresse',
			'storeFailure.title' => 'Gespeicherte Server konnten nicht geladen werden',
			'storeFailure.keyUnavailable' => 'Der Schlüsselbund des Systems hat nicht geantwortet, daher blieb die verschlüsselte Datenbank gesperrt.',
			'storeFailure.unreadable' => 'Die lokale Datenbank konnte nicht geöffnet werden.',
			'storeFailure.notSaved' => 'Die lokale Datenbank konnte nicht beschrieben werden, daher wurde diese Änderung nicht gespeichert.',
			'storeFailure.retry' => 'Erneut versuchen',
			'providerGroup.permanent' => ({required Object name}) => '„${name}“ kann nicht gelöscht werden',
			'providerGroup.nameEmpty' => 'Der Name darf nicht leer sein',
			'providerGroup.missing' => 'Diese Gruppe existiert nicht mehr',
			'providerGroup.serverNameEmpty' => 'Name darf nicht leer sein',
			'providerGroup.serverMissing' => 'Diesen Server gibt es nicht mehr',
			'providerGroup.serverManaged' => ({required Object name}) => 'Server in „${name}“ werden bei jeder Aktualisierung überschrieben',
			'providerGroup.serverConnected' => ({required Object name}) => 'Sie sind über „${name}“ verbunden — trennen Sie die Verbindung, um ihn zu löschen',
			'providerGroup.groupConnected' => ({required Object name}) => 'Sie sind über einen Server in „${name}“ verbunden — trennen Sie die Verbindung, um die Gruppe zu löschen',
			'providerGroup.serverGroupMissing' => ({required Object name}) => '„${name}“ kann nicht wiederhergestellt werden — die Gruppe existiert nicht mehr',
			'providerGroup.serverAlreadyInGroup' => ({required Object name}) => '„${name}“ kann nicht wiederhergestellt werden — derselbe Link ist wieder in der Gruppe',
			'subscription.urlInvalid' => 'Das ist keine Abo-Adresse',
			'url.schemeUnsupported' => 'Nur http- und https-Adressen werden unterstützt',
			'geo.sourceMissing' => 'Diese Geo-Datenbank existiert nicht mehr',
			'routingRules.groupMissing' => 'Diese Regelgruppe existiert nicht mehr',
			'routingRules.groupManaged' => ({required Object name}) => 'Regeln aus „${name}“ werden bei jeder Aktualisierung ersetzt',
			'routingRules.ruleMissing' => 'Diese Regel existiert nicht mehr',
			'routingRules.valueEmpty' => 'Der Wert darf nicht leer sein',
			'routingRules.appCannotReject' => 'Eine App-Regel kann den Verkehr leiten, aber nicht blockieren',
			'routingRules.entryInvalid' => ({required Object value}) => '„${value}“ ist keine Regel, die diese App anwenden kann',
			'balancer.title' => 'Balancer-Strategie',
			'balancer.kDefault' => 'Standard',
			'balancer.leastping' => 'Geringste Latenz',
			'balancer.random' => 'Zufällig',
			'balancer.roundrobin' => 'Reihum',
			'balancer.urlTest' => 'URL-Test',
			'balancer.fallback' => 'Fallback',
			'balancer.loadBalance' => 'Lastverteilung',
			'balancer.loadBalanceHash' => 'Lastverteilung (Hash)',
			_ => null,
		};
	}
}
