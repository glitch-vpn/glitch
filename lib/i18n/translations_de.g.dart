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
	@override late final _Translations$common$de common = _Translations$common$de._(_root);
	@override late final _Translations$connect$de connect = _Translations$connect$de._(_root);
	@override late final _Translations$connectFailure$de connectFailure = _Translations$connectFailure$de._(_root);
	@override late final _Translations$connectionInfo$de connectionInfo = _Translations$connectionInfo$de._(_root);
	@override late final _Translations$home$de home = _Translations$home$de._(_root);
	@override late final _Translations$addConfig$de addConfig = _Translations$addConfig$de._(_root);
	@override late final _Translations$configImport$de configImport = _Translations$configImport$de._(_root);
	@override late final _Translations$storeFailure$de storeFailure = _Translations$storeFailure$de._(_root);
	@override late final _Translations$providerGroup$de providerGroup = _Translations$providerGroup$de._(_root);
	@override late final _Translations$subscription$de subscription = _Translations$subscription$de._(_root);
	@override late final _Translations$serverSelection$de serverSelection = _Translations$serverSelection$de._(_root);
	@override late final _Translations$ping$de ping = _Translations$ping$de._(_root);
	@override late final _Translations$statusBar$de statusBar = _Translations$statusBar$de._(_root);
	@override late final _Translations$duration$de duration = _Translations$duration$de._(_root);
	@override late final _Translations$url$de url = _Translations$url$de._(_root);
	@override late final _Translations$geo$de geo = _Translations$geo$de._(_root);
	@override late final _Translations$routingRules$de routingRules = _Translations$routingRules$de._(_root);
	@override late final _Translations$balancer$de balancer = _Translations$balancer$de._(_root);
	@override late final _Translations$settings$de settings = _Translations$settings$de._(_root);
	@override late final _Translations$routingImport$de routingImport = _Translations$routingImport$de._(_root);
	@override late final _Translations$routingLink$de routingLink = _Translations$routingLink$de._(_root);
	@override late final _Translations$accessibility$de accessibility = _Translations$accessibility$de._(_root);
	@override late final _Translations$notification$de notification = _Translations$notification$de._(_root);
	@override late final _Translations$subscriptionDetails$de subscriptionDetails = _Translations$subscriptionDetails$de._(_root);
	@override late final _Translations$linkConfirm$de linkConfirm = _Translations$linkConfirm$de._(_root);
	@override late final _Translations$subscriptionMove$de subscriptionMove = _Translations$subscriptionMove$de._(_root);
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

// Path: common
class _Translations$common$de extends Translations$common$en {
	_Translations$common$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get cancel => 'Abbrechen';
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
	@override String get ipv4 => 'IPv4';
	@override String get ipv6 => 'IPv6';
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
	@override late final _Translations$home$empty$de empty = _Translations$home$empty$de._(_root);
	@override String get delete => 'Löschen';
	@override late final _Translations$home$confirmDelete$de confirmDelete = _Translations$home$confirmDelete$de._(_root);
	@override String get rename => 'Umbenennen';
	@override late final _Translations$home$deleteServer$de deleteServer = _Translations$home$deleteServer$de._(_root);
	@override late final _Translations$home$status$de status = _Translations$home$status$de._(_root);
}

// Path: addConfig
class _Translations$addConfig$de extends Translations$addConfig$en {
	_Translations$addConfig$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Konfiguration hinzufügen';
	@override String get submit => 'Hinzufügen';
	@override String added({required Object count}) => '${count} hinzugefügt';
	@override String duplicates({required Object count}) => '${count} bereits in der Gruppe';
	@override String rejected({required Object count}) => '${count} konnten nicht gelesen werden';
	@override String unstored({required Object count}) => '${count} konnten nicht gespeichert werden';
	@override String get cryptUnsupported => 'crypt-Links werden nicht unterstützt';
	@override String rejectedEntry({required Object entry, required Object reason}) => '${entry}: ${reason}';
	@override String get addedTitle => 'Abo hinzugefügt';
	@override String get fieldPlaceholder => 'Konfiguration oder Abo-Link einfügen';
	@override String get insecureLink => 'unsicherer http-Link';
	@override String get localLink => 'Link zu einer lokalen Adresse';
	@override String get fetching => 'Server werden abgerufen…';
	@override String get subscriptionKind => 'Abo';
	@override String get valid => 'gültig';
	@override String get done => 'Fertig';
	@override String get enterManually => 'Manuell eingeben';
	@override late final _Translations$addConfig$camera$de camera = _Translations$addConfig$camera$de._(_root);
	@override late final _Translations$addConfig$formats$de formats = _Translations$addConfig$formats$de._(_root);
	@override late final _Translations$addConfig$facts$de facts = _Translations$addConfig$facts$de._(_root);
	@override late final _Translations$addConfig$failure$de failure = _Translations$addConfig$failure$de._(_root);
	@override late final _Translations$addConfig$exitFailed$de exitFailed = _Translations$addConfig$exitFailed$de._(_root);
	@override late final _Translations$addConfig$exit$de exit = _Translations$addConfig$exit$de._(_root);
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
	@override String get nameManaged => 'Du kannst den Namen des Anbieters nicht ändern';
}

// Path: subscription
class _Translations$subscription$de extends Translations$subscription$en {
	_Translations$subscription$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get urlInvalid => 'Das ist keine Abo-Adresse';
	@override String limit({required Object value}) => 'Limit: ${value}';
	@override String limitReached({required Object value}) => 'Limit (erreicht): ${value}';
	@override String limitResets({required Object date}) => 'Limit wird zurückgesetzt: ${date}';
	@override String get unlimited => '∞';
	@override String expires({required Object date}) => 'Läuft ab: ${date}';
	@override String get expired => 'Abgelaufen';
	@override String get insecure => 'Warnung: Anbieter nutzt unsichere Verbindung (http)';
	@override String get paymentRequired => 'Zahlung erforderlich. Anbieter kontaktieren';
	@override String get updateFailed => 'Aktualisierung fehlgeschlagen — wird wiederholt';
	@override String get updateRejected => 'Der Anbieter hat die Aktualisierung abgelehnt';
	@override String get ended => 'Dieses Abo ist beendet';
	@override String expiresIn({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'noch ${n} Tag',
		other: 'noch ${n} Tage',
	);
	@override String expiresOn({required Object date}) => 'läuft am ${date} ab';
	@override String refill({required Object date}) => 'Reset ${date}';
	@override String resetsOn({required Object date}) => 'Reset am: ${date}';
	@override String updatedAt({required Object date}) => 'Aktualisiert am ${date}';
}

// Path: serverSelection
class _Translations$serverSelection$de extends Translations$serverSelection$en {
	_Translations$serverSelection$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get myOwnServers => 'Meine Server';
	@override String get chooseProvider => 'Anbieter wählen';
	@override late final _Translations$serverSelection$search$de search = _Translations$serverSelection$search$de._(_root);
	@override late final _Translations$serverSelection$auto$de auto = _Translations$serverSelection$auto$de._(_root);
	@override late final _Translations$serverSelection$meta$de meta = _Translations$serverSelection$meta$de._(_root);
	@override String serverCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: '${n} Server',
		other: '${n} Server',
	);
	@override late final _Translations$serverSelection$summary$de summary = _Translations$serverSelection$summary$de._(_root);
	@override String get account => 'Konto';
	@override String get support => 'Support';
	@override String get details => 'Details';
	@override String get share => 'Teilen';
	@override late final _Translations$serverSelection$shareRows$de shareRows = _Translations$serverSelection$shareRows$de._(_root);
	@override String get change => 'Ändern';
	@override late final _Translations$serverSelection$table$de table = _Translations$serverSelection$table$de._(_root);
}

// Path: ping
class _Translations$ping$de extends Translations$ping$en {
	_Translations$ping$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get unit => 'ms';
	@override String get unavailable => 'k. A.';
}

// Path: statusBar
class _Translations$statusBar$de extends Translations$statusBar$en {
	_Translations$statusBar$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get subscriptions => 'Abonnements';
	@override String get none => 'noch keine';
	@override String get manageAll => 'Alle verwalten';
	@override String more({required Object n}) => '${n} weitere';
}

// Path: duration
class _Translations$duration$de extends Translations$duration$en {
	_Translations$duration$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get hours => 'h';
	@override String get minutes => 'min';
	@override String get seconds => 's';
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
	@override String get prepFailed => 'Die Geo-Datenbanken konnten nicht vorbereitet werden — überprüfe deine Einstellungen';
	@override late final _Translations$geo$refresh$de refresh = _Translations$geo$refresh$de._(_root);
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
	@override String get xrayTitle => 'Balancer-Strategie für Xray';
	@override String get mihomoTitle => 'Balancer-Strategie für Mihomo';
	@override String get kDefault => 'Standard';
	@override String get leastping => 'Geringste Latenz';
	@override String get random => 'Zufällig';
	@override String get roundrobin => 'Reihum';
	@override String get urlTest => 'URL-Test';
	@override String get fallback => 'Fallback';
	@override String get loadBalance => 'Lastverteilung';
	@override String get loadBalanceHash => 'Lastverteilung (Hash)';
}

// Path: settings
class _Translations$settings$de extends Translations$settings$en {
	_Translations$settings$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Einstellungen';
	@override String get interfaceSection => 'OBERFLÄCHENEINSTELLUNGEN';
	@override String get connectionSection => 'VERBINDUNGSEINSTELLUNGEN';
	@override late final _Translations$settings$language$de language = _Translations$settings$language$de._(_root);
	@override late final _Translations$settings$theme$de theme = _Translations$settings$theme$de._(_root);
	@override late final _Translations$settings$scale$de scale = _Translations$settings$scale$de._(_root);
	@override late final _Translations$settings$hwid$de hwid = _Translations$settings$hwid$de._(_root);
	@override late final _Translations$settings$routing$de routing = _Translations$settings$routing$de._(_root);
	@override late final _Translations$settings$dns$de dns = _Translations$settings$dns$de._(_root);
	@override late final _Translations$settings$disableIpv6$de disableIpv6 = _Translations$settings$disableIpv6$de._(_root);
	@override late final _Translations$settings$disableUdp$de disableUdp = _Translations$settings$disableUdp$de._(_root);
	@override String get comingSoon => 'Noch nicht verfügbar';
}

// Path: routingImport
class _Translations$routingImport$de extends Translations$routingImport$en {
	_Translations$routingImport$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Routingprofil importieren';
	@override String get name => 'Name';
	@override String get rules => 'Regeln';
	@override String get dnsThroughVpn => 'DNS über das VPN';
	@override String get dnsBypassVpn => 'DNS am VPN vorbei';
	@override String get nameTaken => 'Eine Gruppe mit diesem Namen existiert bereits';
	@override String outsideVpn({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: '${n} Regel leitet Datenverkehr am VPN vorbei',
		other: '${n} Regeln leiten Datenverkehr am VPN vorbei',
	);
}

// Path: routingLink
class _Translations$routingLink$de extends Translations$routingLink$en {
	_Translations$routingLink$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override late final _Translations$routingLink$refused$de refused = _Translations$routingLink$refused$de._(_root);
}

// Path: accessibility
class _Translations$accessibility$de extends Translations$accessibility$en {
	_Translations$accessibility$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get add => 'Konfiguration hinzufügen';
	@override String get scanQr => 'QR-Code scannen';
	@override String get notifications => 'Benachrichtigungen';
	@override String get back => 'Zurück';
	@override String get close => 'Schließen';
	@override String get paste => 'Einfügen';
	@override String get update => 'Aktualisieren';
	@override String get copy => 'Kopieren';
	@override String get share => 'Teilen';
	@override String get showAddress => 'Adresse anzeigen';
	@override String get hideAddress => 'Adresse ausblenden';
	@override String get moreOptions => 'Weitere Optionen';
}

// Path: notification
class _Translations$notification$de extends Translations$notification$en {
	_Translations$notification$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Glitch VPN';
	@override String get channel => 'VPN-Status';
	@override String get connecting => 'Verbindung wird hergestellt…';
	@override String get connected => 'Verbunden';
	@override String get disconnecting => 'Verbindung wird getrennt…';
	@override String get disconnectAction => 'Trennen';
	@override late final _Translations$notification$units$de units = _Translations$notification$units$de._(_root);
}

// Path: subscriptionDetails
class _Translations$subscriptionDetails$de extends Translations$subscriptionDetails$en {
	_Translations$subscriptionDetails$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Abonnement-Details';
	@override late final _Translations$subscriptionDetails$section$de section = _Translations$subscriptionDetails$section$de._(_root);
	@override late final _Translations$subscriptionDetails$row$de row = _Translations$subscriptionDetails$row$de._(_root);
	@override String get intervalAuto => 'Auto';
	@override String get fromSettings => 'Aus den Einstellungen';
}

// Path: linkConfirm
class _Translations$linkConfirm$de extends Translations$linkConfirm$en {
	_Translations$linkConfirm$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override late final _Translations$linkConfirm$section$de section = _Translations$linkConfirm$section$de._(_root);
	@override late final _Translations$linkConfirm$row$de row = _Translations$linkConfirm$row$de._(_root);
}

// Path: subscriptionMove
class _Translations$subscriptionMove$de extends Translations$subscriptionMove$en {
	_Translations$subscriptionMove$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Neue Abonnementadresse';
	@override late final _Translations$subscriptionMove$row$de row = _Translations$subscriptionMove$row$de._(_root);
	@override String get move => 'Verschieben';
	@override String get keep => 'Aktuelle Adresse behalten';
	@override String get refused => 'Verschieben auf eine lokale Adresse nicht möglich';
	@override String get insecureOffer => 'über einen unsicheren http-Link angeboten';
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

// Path: home.empty
class _Translations$home$empty$de extends Translations$home$empty$en {
	_Translations$home$empty$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Keine Server';
	@override String get description => 'Füge dein VPN-Abo oder deine eigene Konfiguration hinzu';
	@override String get action => 'Konfiguration hinzufügen';
}

// Path: home.confirmDelete
class _Translations$home$confirmDelete$de extends Translations$home$confirmDelete$en {
	_Translations$home$confirmDelete$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get providerTitle => 'Anbieter löschen?';
	@override String get providerBody => 'Seine Server und die Routing-Gruppe werden ebenfalls gelöscht.';
	@override String get serverTitle => 'Server löschen?';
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

// Path: home.status
class _Translations$home$status$de extends Translations$home$status$en {
	_Translations$home$status$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get notConnected => 'Nicht verbunden';
}

// Path: addConfig.camera
class _Translations$addConfig$camera$de extends Translations$addConfig$camera$en {
	_Translations$addConfig$camera$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get off => 'Kamerazugriff ist aus';
	@override String get allow => 'Zugriff erlauben';
	@override String get unavailable => 'Kamera nicht verfügbar';
}

// Path: addConfig.formats
class _Translations$addConfig$formats$de extends Translations$addConfig$formats$en {
	_Translations$addConfig$formats$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get toggle => 'Unterstützte Formate';
	@override String get deepLinks => 'Deep links';
	@override String get serverLinks => 'Server-Links';
	@override String get configFiles => 'Konfigurationsdateien';
	@override String docs({required Object host}) => 'Mehr unter ${host}';
}

// Path: addConfig.facts
class _Translations$addConfig$facts$de extends Translations$addConfig$facts$en {
	_Translations$addConfig$facts$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get servers => 'Server';
	@override String get trafficLimit => 'Traffic-Limit';
	@override String get trafficReset => 'Limit wird zurückgesetzt';
	@override String get expires => 'Läuft ab';
}

// Path: addConfig.failure
class _Translations$addConfig$failure$de extends Translations$addConfig$failure$en {
	_Translations$addConfig$failure$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Abo konnte nicht geladen werden';
	@override String serverUnavailable({required Object status}) => 'Server nicht erreichbar (${status})';
	@override String tooManyRequests({required Object status}) => 'Zu viele Anfragen (${status})';
	@override String get timeout => 'Zeitüberschreitung';
	@override String get tls => 'TLS-Handshake fehlgeschlagen';
	@override String notFound({required Object status}) => 'Nicht gefunden (${status})';
	@override String rejected({required Object status}) => 'Vom Anbieter abgelehnt (${status})';
	@override String get other => 'Konnte nicht geladen werden';
	@override String get retriedHourly => 'Wird beim Behalten stündlich erneut versucht';
	@override String get keep => 'Behalten';
}

// Path: addConfig.exitFailed
class _Translations$addConfig$exitFailed$de extends Translations$addConfig$exitFailed$en {
	_Translations$addConfig$exitFailed$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Abo löschen?';
	@override String get body => 'Es konnte nicht geladen werden.';
}

// Path: addConfig.exit
class _Translations$addConfig$exit$de extends Translations$addConfig$exit$en {
	_Translations$addConfig$exit$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Hinzufügen abbrechen?';
	@override String get body => 'Es wird nichts gespeichert.';
	@override String get verb => 'Abbrechen';
}

// Path: serverSelection.search
class _Translations$serverSelection$search$de extends Translations$serverSelection$search$en {
	_Translations$serverSelection$search$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get all => 'Nach Name, Protokoll oder Land suchen';
	@override String inProvider({required Object provider}) => 'In ${provider} suchen';
}

// Path: serverSelection.auto
class _Translations$serverSelection$auto$de extends Translations$serverSelection$auto$en {
	_Translations$serverSelection$auto$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Auto';
	@override String get chip => 'Automatisch';
	@override String strategyAllProviders({required Object strategy}) => '${strategy} über alle Anbieter';
	@override String strategyInProvider({required Object strategy, required Object provider}) => '${strategy} bei ${provider}';
	@override String leftOut({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: '${n} Server ausgeschlossen',
		other: '${n} Server ausgeschlossen',
	);
}

// Path: serverSelection.meta
class _Translations$serverSelection$meta$de extends Translations$serverSelection$meta$en {
	_Translations$serverSelection$meta$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get trafficEnded => 'Traffic aufgebraucht';
	@override String traffic({required Object used, required Object limit, required Object unit}) => '${used} von ${limit} ${unit}';
}

// Path: serverSelection.summary
class _Translations$serverSelection$summary$de extends Translations$serverSelection$summary$en {
	_Translations$serverSelection$summary$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get limitReached => 'Limit (erreicht)';
	@override String get checkPing => 'Ping messen';
}

// Path: serverSelection.shareRows
class _Translations$serverSelection$shareRows$de extends Translations$serverSelection$shareRows$en {
	_Translations$serverSelection$shareRows$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get server => 'Server';
	@override String get link => 'Link';
}

// Path: serverSelection.table
class _Translations$serverSelection$table$de extends Translations$serverSelection$table$en {
	_Translations$serverSelection$table$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get server => 'Server';
	@override String get ping => 'Ping';
	@override String get updated => 'Stand';
}

// Path: geo.refresh
class _Translations$geo$refresh$de extends Translations$geo$refresh$en {
	_Translations$geo$refresh$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get tooLarge => 'Die Geo-Datenbank ist zu groß zum Herunterladen';
	@override String get unreachable => 'Die Geo-Datenbank konnte nicht heruntergeladen werden';
	@override String get notFetched => 'Die Geo-Datenbank wurde noch nicht heruntergeladen';
	@override String get blobMissing => 'Die heruntergeladene Geo-Datenbank fehlt — lade sie erneut herunter';
	@override String get unparseable => 'Die heruntergeladene Datei ist keine gültige Geo-Datenbank';
	@override String get sliceUnsound => 'Die Geo-Datenbank konnte für diese Verbindung nicht vorbereitet werden';
	@override String get unwritable => 'Die Geo-Datenbank konnte nicht gespeichert werden';
}

// Path: settings.language
class _Translations$settings$language$de extends Translations$settings$language$en {
	_Translations$settings$language$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sprache';
	@override String get en => 'English';
	@override String get ru => 'Русский';
	@override String get de => 'Deutsch';
	@override String get es => 'Español';
	@override String get tr => 'Türkçe';
	@override String get zh => '中文';
}

// Path: settings.theme
class _Translations$settings$theme$de extends Translations$settings$theme$en {
	_Translations$settings$theme$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'App-Design';
}

// Path: settings.scale
class _Translations$settings$scale$de extends Translations$settings$scale$en {
	_Translations$settings$scale$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Oberflächenskalierung';
}

// Path: settings.hwid
class _Translations$settings$hwid$de extends Translations$settings$hwid$en {
	_Translations$settings$hwid$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'HWID an Anbieter senden';
	@override String get description => 'Eine eindeutige Kennung, die einmalig bei der Installation erzeugt wird. Sie gibt Ihre Identität nicht preis, erlaubt dem Anbieter aber, sein Gerätelimit durchzusetzen.';
}

// Path: settings.routing
class _Translations$settings$routing$de extends Translations$settings$routing$en {
	_Translations$settings$routing$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Routing';
	@override late final _Translations$settings$routing$catchAll$de catchAll = _Translations$settings$routing$catchAll$de._(_root);
	@override late final _Translations$settings$routing$overrideGroup$de overrideGroup = _Translations$settings$routing$overrideGroup$de._(_root);
	@override String get userRules => 'Meine Regeln';
	@override String get providerRules => 'Anbieterregeln';
	@override String get rulesLabel => 'Regeln';
	@override String get noRules => 'Noch keine Regeln';
	@override String get deleteGroupTitle => 'Regelgruppe löschen?';
	@override String get addRule => 'Regel hinzufügen';
	@override late final _Translations$settings$routing$invalid$de invalid = _Translations$settings$routing$invalid$de._(_root);
	@override late final _Translations$settings$routing$ruleKind$de ruleKind = _Translations$settings$routing$ruleKind$de._(_root);
	@override late final _Translations$settings$routing$ruleOutcome$de ruleOutcome = _Translations$settings$routing$ruleOutcome$de._(_root);
	@override String get selectApp => 'App auswählen';
	@override String get selectProcess => 'Prozess auswählen';
	@override late final _Translations$settings$routing$appPicker$de appPicker = _Translations$settings$routing$appPicker$de._(_root);
	@override String get entityHint => 'Wert';
	@override String get applyOnConnect => 'Routing-Änderungen gelten ab der nächsten Verbindung.';
	@override late final _Translations$settings$routing$textView$de textView = _Translations$settings$routing$textView$de._(_root);
	@override late final _Translations$settings$routing$geo$de geo = _Translations$settings$routing$geo$de._(_root);
	@override late final _Translations$settings$routing$viewMode$de viewMode = _Translations$settings$routing$viewMode$de._(_root);
	@override late final _Translations$settings$routing$scope$de scope = _Translations$settings$routing$scope$de._(_root);
	@override String get appliesTo => 'Gilt für';
	@override String get orderNote => 'Die erste zutreffende Gruppe gilt';
	@override late final _Translations$settings$routing$fakeIp$de fakeIp = _Translations$settings$routing$fakeIp$de._(_root);
	@override late final _Translations$settings$routing$dns$de dns = _Translations$settings$routing$dns$de._(_root);
	@override late final _Translations$settings$routing$domainStrategy$de domainStrategy = _Translations$settings$routing$domainStrategy$de._(_root);
	@override late final _Translations$settings$routing$dnsServer$de dnsServer = _Translations$settings$routing$dnsServer$de._(_root);
	@override late final _Translations$settings$routing$group$de group = _Translations$settings$routing$group$de._(_root);
	@override late final _Translations$settings$routing$newGroup$de newGroup = _Translations$settings$routing$newGroup$de._(_root);
	@override late final _Translations$settings$routing$profile$de profile = _Translations$settings$routing$profile$de._(_root);
	@override late final _Translations$settings$routing$preview$de preview = _Translations$settings$routing$preview$de._(_root);
}

// Path: settings.dns
class _Translations$settings$dns$de extends Translations$settings$dns$en {
	_Translations$settings$dns$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'DNS';
	@override late final _Translations$settings$dns$allowProviders$de allowProviders = _Translations$settings$dns$allowProviders$de._(_root);
	@override String get userRules => 'Benutzerregeln';
	@override late final _Translations$settings$dns$fakeIp$de fakeIp = _Translations$settings$dns$fakeIp$de._(_root);
	@override late final _Translations$settings$dns$domainStrategy$de domainStrategy = _Translations$settings$dns$domainStrategy$de._(_root);
	@override late final _Translations$settings$dns$servers$de servers = _Translations$settings$dns$servers$de._(_root);
	@override late final _Translations$settings$dns$directServers$de directServers = _Translations$settings$dns$directServers$de._(_root);
	@override late final _Translations$settings$dns$hosts$de hosts = _Translations$settings$dns$hosts$de._(_root);
	@override String get serverPlaceholder => '1.1.1.1';
	@override String get serverFormats => 'Unterstützte Formate: ip (Port optional), https://, quic://, tls://, tcp://';
	@override String get dotNote => 'DoT (tls://) - funktioniert nur mit der mihomo-Engine';
	@override String get providerRules => 'Anbieterregeln';
	@override String get providerRule => 'Anbieterregel';
	@override String get notSet => 'Nicht festgelegt';
}

// Path: settings.disableIpv6
class _Translations$settings$disableIpv6$de extends Translations$settings$disableIpv6$en {
	_Translations$settings$disableIpv6$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'IPv6 deaktivieren';
}

// Path: settings.disableUdp
class _Translations$settings$disableUdp$de extends Translations$settings$disableUdp$en {
	_Translations$settings$disableUdp$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'UDP deaktivieren';
	@override String get warning => 'Führt zu Problemen mit QUIC, DoH und WebRTC';
}

// Path: routingLink.refused
class _Translations$routingLink$refused$de extends Translations$routingLink$refused$en {
	_Translations$routingLink$refused$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get geoAddress => 'Adresse der Geo-Datei abgelehnt';
	@override String get resolvers => 'DNS-Serverliste abgelehnt';
	@override String get domainStrategy => 'Domain-Strategie abgelehnt';
	@override String get profile => 'Profil abgelehnt';
}

// Path: notification.units
class _Translations$notification$units$de extends Translations$notification$units$en {
	_Translations$notification$units$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get bytes => 'B';
	@override String get kilobytes => 'KB';
	@override String get megabytes => 'MB';
	@override String get gigabytes => 'GB';
	@override String get terabytes => 'TB';
}

// Path: subscriptionDetails.section
class _Translations$subscriptionDetails$section$de extends Translations$subscriptionDetails$section$en {
	_Translations$subscriptionDetails$section$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get subscription => 'Abonnement';
	@override String get updates => 'Aktualisierungen';
	@override String get routingProfile => 'Routingprofil';
	@override String get connection => 'Verbindung';
}

// Path: subscriptionDetails.row
class _Translations$subscriptionDetails$row$de extends Translations$subscriptionDetails$row$en {
	_Translations$subscriptionDetails$row$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get address => 'Adresse';
	@override String get updated => 'Aktualisiert';
	@override String get interval => 'Intervall';
	@override String get throughVpn => 'Über VPN';
	@override String get bypassVpn => 'Am VPN vorbei';
	@override String get tlsFingerprint => 'TLS-Fingerabdruck';
}

// Path: linkConfirm.section
class _Translations$linkConfirm$section$de extends Translations$linkConfirm$section$en {
	_Translations$linkConfirm$section$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get server => 'Server';
}

// Path: linkConfirm.row
class _Translations$linkConfirm$row$de extends Translations$linkConfirm$row$en {
	_Translations$linkConfirm$row$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name => 'Name';
	@override String get security => 'Sicherheit';
	@override String get sni => 'SNI';
	@override String get path => 'Pfad';
}

// Path: subscriptionMove.row
class _Translations$subscriptionMove$row$de extends Translations$subscriptionMove$row$en {
	_Translations$subscriptionMove$row$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get current => 'Aktuell';
	@override String get proposed => 'Neu';
}

// Path: settings.routing.catchAll
class _Translations$settings$routing$catchAll$de extends Translations$settings$routing$catchAll$en {
	_Translations$settings$routing$catchAll$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Standardregel';
	@override String get description => 'Wohin der Verkehr geht, wenn keine Regel passt';
}

// Path: settings.routing.overrideGroup
class _Translations$settings$routing$overrideGroup$de extends Translations$settings$routing$overrideGroup$en {
	_Translations$settings$routing$overrideGroup$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Meinen Regeln Vorrang geben';
	@override String get description => 'Beide Regelsätze gelten immer. Dies entscheidet, welcher einen Konflikt gewinnt.';
	@override String get exception => 'Ausnahme: Der Vorrang gilt nicht für Prozessregeln eines Anbieters.';
}

// Path: settings.routing.invalid
class _Translations$settings$routing$invalid$de extends Translations$settings$routing$invalid$en {
	_Translations$settings$routing$invalid$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get geosite => 'Kategorie nicht in der geosite-Datei gefunden';
	@override String get geoip => 'Land nicht in der geoip-Datei gefunden';
	@override String get comma => 'Darf diese Zeichen nicht enthalten: ,';
	@override String get regexpSpace => 'Neben einem Komma ist kein Leerzeichen erlaubt';
	@override String get other => 'Diese Regel kann nicht angewendet werden';
}

// Path: settings.routing.ruleKind
class _Translations$settings$routing$ruleKind$de extends Translations$settings$routing$ruleKind$en {
	_Translations$settings$routing$ruleKind$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get domain => 'domain';
	@override String get full => 'full';
	@override String get keyword => 'keyword';
	@override String get regexp => 'regexp';
	@override String get geosite => 'geosite';
	@override String get geoip => 'geoip';
	@override String get app => 'app';
	@override String get process => 'process';
	@override String get ip => 'ip/cidr';
}

// Path: settings.routing.ruleOutcome
class _Translations$settings$routing$ruleOutcome$de extends Translations$settings$routing$ruleOutcome$en {
	_Translations$settings$routing$ruleOutcome$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get proxy => 'proxy';
	@override String get direct => 'direct';
	@override String get reject => 'reject';
}

// Path: settings.routing.appPicker
class _Translations$settings$routing$appPicker$de extends Translations$settings$routing$appPicker$en {
	_Translations$settings$routing$appPicker$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get search => 'Suchen';
	@override String get empty => 'Keine Apps gefunden';
	@override String get unsupported => 'Das Auswählen von Apps ist auf diesem Gerät nicht verfügbar';
	@override String get loadFailed => 'Die installierten Apps konnten nicht geladen werden';
}

// Path: settings.routing.textView
class _Translations$settings$routing$textView$de extends Translations$settings$routing$textView$en {
	_Translations$settings$routing$textView$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get block => 'block';
	@override String unknownType({required Object line}) => '„${line}“ ist kein Regeltyp';
	@override String malformed({required Object line}) => '„${line}“ ist keine gültige Regel';
	@override String appCannotBlock({required Object line}) => '„${line}“ — eine App-Regel kann Datenverkehr nicht blockieren';
}

// Path: settings.routing.geo
class _Translations$settings$routing$geo$de extends Translations$settings$routing$geo$en {
	_Translations$settings$routing$geo$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get geoip => 'Geoip.dat';
	@override String get geosite => 'Geosite.dat';
	@override String updated({required Object date}) => 'aktualisiert ${date}';
	@override String get never => 'noch nicht heruntergeladen';
	@override String get downloading => 'wird heruntergeladen…';
}

// Path: settings.routing.viewMode
class _Translations$settings$routing$viewMode$de extends Translations$settings$routing$viewMode$en {
	_Translations$settings$routing$viewMode$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get table => 'Tabelle';
	@override String get text => 'Text';
}

// Path: settings.routing.scope
class _Translations$settings$routing$scope$de extends Translations$settings$routing$scope$en {
	_Translations$settings$routing$scope$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String provider({required Object provider}) => '${provider}-Server';
	@override String get all => 'Alle Server';
	@override String providerOnly({required Object provider}) => 'Nur ${provider}-Server';
}

// Path: settings.routing.fakeIp
class _Translations$settings$routing$fakeIp$de extends Translations$settings$routing$fakeIp$en {
	_Translations$settings$routing$fakeIp$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'FakeIp aktivieren';
	@override String get description => 'Zeigt Domains im Routing-Inspektor';
}

// Path: settings.routing.dns
class _Translations$settings$routing$dns$de extends Translations$settings$routing$dns$en {
	_Translations$settings$routing$dns$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'DNS';
}

// Path: settings.routing.domainStrategy
class _Translations$settings$routing$domainStrategy$de extends Translations$settings$routing$domainStrategy$en {
	_Translations$settings$routing$domainStrategy$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get label => 'Domain-Strategie';
	@override String get engineNote => 'Nur Xray-Core';
	@override String get warning => 'IpIfNonMatch und IpOnDemand können DNS-Lecks verursachen';
	@override String get asis => 'AsIs';
	@override String get ifNonMatch => 'IpIfNonMatch';
	@override String get onDemand => 'IpOnDemand';
}

// Path: settings.routing.dnsServer
class _Translations$settings$routing$dnsServer$de extends Translations$settings$routing$dnsServer$en {
	_Translations$settings$routing$dnsServer$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'DNS-Server';
	@override String get automatic => 'Automatisch';
	@override String get provider => 'Anbieter';
	@override String get custom => 'Benutzerdefiniert';
	@override String get notSetByProvider => 'Vom Anbieter nicht festgelegt';
}

// Path: settings.routing.group
class _Translations$settings$routing$group$de extends Translations$settings$routing$group$en {
	_Translations$settings$routing$group$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get kNew => 'Neue Gruppe';
	@override String get rename => 'Umbenennen';
	@override String get export => 'Exportieren';
	@override String get delete => 'Löschen';
	@override String deleteTitle({required Object name}) => '„${name}“ löschen?';
	@override String get deleteBody => 'Ihre Regeln werden mit gelöscht.';
	@override String get providerReset => 'Änderungen werden beim Aktualisieren des Abos zurückgesetzt';
}

// Path: settings.routing.newGroup
class _Translations$settings$routing$newGroup$de extends Translations$settings$routing$newGroup$en {
	_Translations$settings$routing$newGroup$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name => 'Name';
	@override String get rules => 'Regeln';
	@override String get empty => 'Leer';
	@override String get fromFile => 'Aus Datei importieren';
	@override String get fromLink => 'Über Link importieren';
	@override String get create => 'Erstellen';
}

// Path: settings.routing.profile
class _Translations$settings$routing$profile$de extends Translations$settings$routing$profile$en {
	_Translations$settings$routing$profile$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get pending => 'Routingprofil nicht angewendet';
	@override String get apply => 'Anwenden';
	@override String leftOut({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: '${n} Eintrag ausgeschlossen',
		other: '${n} Einträge ausgeschlossen',
	);
}

// Path: settings.routing.preview
class _Translations$settings$routing$preview$de extends Translations$settings$routing$preview$en {
	_Translations$settings$routing$preview$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get action => 'Was für einen Server gilt';
	@override String get title => 'Was gilt';
	@override String get groups => 'Gruppen';
	@override String from({required Object group}) => 'Aus ${group}';
	@override String get throughVpn => 'Über das VPN';
	@override String get bypassVpn => 'Am VPN vorbei';
	@override String get block => 'Blockieren';
	@override String get direct => 'Direkt';
	@override String get proxy => 'Proxy';
	@override String get everythingElse => 'Alles andere';
}

// Path: settings.dns.allowProviders
class _Translations$settings$dns$allowProviders$de extends Translations$settings$dns$allowProviders$en {
	_Translations$settings$dns$allowProviders$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Anbietern erlauben, eigene Einstellungen zu verwenden';
	@override String get description => 'Stelle sicher, dass der Anbieter seine Regeln richtig eingerichtet hat. Falsche Einstellungen können zu DNS-Lecks führen.';
}

// Path: settings.dns.fakeIp
class _Translations$settings$dns$fakeIp$de extends Translations$settings$dns$fakeIp$en {
	_Translations$settings$dns$fakeIp$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'FakeIp aktivieren';
	@override String get description => 'Wenn deaktiviert, kann der Routing-Inspektor keine Domains anzeigen';
}

// Path: settings.dns.domainStrategy
class _Translations$settings$dns$domainStrategy$de extends Translations$settings$dns$domainStrategy$en {
	_Translations$settings$dns$domainStrategy$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get label => 'Domain-Strategie';
	@override String get engineNote => 'Nur Xray-Core-Engine';
	@override String get warning => 'IpIfNonMatch und IpOnDemand können zu DNS-Lecks führen';
	@override String get asis => 'AsIs';
	@override String get ifNonMatch => 'IpIfNonMatch';
	@override String get onDemand => 'IpOnDemand';
}

// Path: settings.dns.servers
class _Translations$settings$dns$servers$de extends Translations$settings$dns$servers$en {
	_Translations$settings$dns$servers$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get label => 'DNS für Datenverkehr über das VPN';
}

// Path: settings.dns.directServers
class _Translations$settings$dns$directServers$de extends Translations$settings$dns$directServers$en {
	_Translations$settings$dns$directServers$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get label => 'DNS für Datenverkehr am VPN vorbei';
}

// Path: settings.dns.hosts
class _Translations$settings$dns$hosts$de extends Translations$settings$dns$hosts$en {
	_Translations$settings$dns$hosts$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get label => 'Eigene DNS-Einträge';
	@override String get invalid => 'Eigene DNS-Einträge müssen ein gültiges JSON-Objekt sein, das jede Domain einer oder mehreren IP-Adressen zuordnet';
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
			'common.cancel' => 'Abbrechen',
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
			'connectionInfo.ipv4' => 'IPv4',
			'connectionInfo.ipv6' => 'IPv6',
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
			'home.empty.title' => 'Keine Server',
			'home.empty.description' => 'Füge dein VPN-Abo oder deine eigene Konfiguration hinzu',
			'home.empty.action' => 'Konfiguration hinzufügen',
			'home.delete' => 'Löschen',
			'home.confirmDelete.providerTitle' => 'Anbieter löschen?',
			'home.confirmDelete.providerBody' => 'Seine Server und die Routing-Gruppe werden ebenfalls gelöscht.',
			'home.confirmDelete.serverTitle' => 'Server löschen?',
			'home.rename' => 'Umbenennen',
			'home.deleteServer.title' => 'Server wird gelöscht',
			'home.deleteServer.countdown' => ({required num n, required Object name}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Server ${name} wird in ${n} Sekunde gelöscht', other: 'Server ${name} wird in ${n} Sekunden gelöscht', ), 
			'home.deleteServer.undo' => 'Rückgängig',
			'home.status.notConnected' => 'Nicht verbunden',
			'addConfig.title' => 'Konfiguration hinzufügen',
			'addConfig.submit' => 'Hinzufügen',
			'addConfig.added' => ({required Object count}) => '${count} hinzugefügt',
			'addConfig.duplicates' => ({required Object count}) => '${count} bereits in der Gruppe',
			'addConfig.rejected' => ({required Object count}) => '${count} konnten nicht gelesen werden',
			'addConfig.unstored' => ({required Object count}) => '${count} konnten nicht gespeichert werden',
			'addConfig.cryptUnsupported' => 'crypt-Links werden nicht unterstützt',
			'addConfig.rejectedEntry' => ({required Object entry, required Object reason}) => '${entry}: ${reason}',
			'addConfig.addedTitle' => 'Abo hinzugefügt',
			'addConfig.fieldPlaceholder' => 'Konfiguration oder Abo-Link einfügen',
			'addConfig.insecureLink' => 'unsicherer http-Link',
			'addConfig.localLink' => 'Link zu einer lokalen Adresse',
			'addConfig.fetching' => 'Server werden abgerufen…',
			'addConfig.subscriptionKind' => 'Abo',
			'addConfig.valid' => 'gültig',
			'addConfig.done' => 'Fertig',
			'addConfig.enterManually' => 'Manuell eingeben',
			'addConfig.camera.off' => 'Kamerazugriff ist aus',
			'addConfig.camera.allow' => 'Zugriff erlauben',
			'addConfig.camera.unavailable' => 'Kamera nicht verfügbar',
			'addConfig.formats.toggle' => 'Unterstützte Formate',
			'addConfig.formats.deepLinks' => 'Deep links',
			'addConfig.formats.serverLinks' => 'Server-Links',
			'addConfig.formats.configFiles' => 'Konfigurationsdateien',
			'addConfig.formats.docs' => ({required Object host}) => 'Mehr unter ${host}',
			'addConfig.facts.servers' => 'Server',
			'addConfig.facts.trafficLimit' => 'Traffic-Limit',
			'addConfig.facts.trafficReset' => 'Limit wird zurückgesetzt',
			'addConfig.facts.expires' => 'Läuft ab',
			'addConfig.failure.title' => 'Abo konnte nicht geladen werden',
			'addConfig.failure.serverUnavailable' => ({required Object status}) => 'Server nicht erreichbar (${status})',
			'addConfig.failure.tooManyRequests' => ({required Object status}) => 'Zu viele Anfragen (${status})',
			'addConfig.failure.timeout' => 'Zeitüberschreitung',
			'addConfig.failure.tls' => 'TLS-Handshake fehlgeschlagen',
			'addConfig.failure.notFound' => ({required Object status}) => 'Nicht gefunden (${status})',
			'addConfig.failure.rejected' => ({required Object status}) => 'Vom Anbieter abgelehnt (${status})',
			'addConfig.failure.other' => 'Konnte nicht geladen werden',
			'addConfig.failure.retriedHourly' => 'Wird beim Behalten stündlich erneut versucht',
			'addConfig.failure.keep' => 'Behalten',
			'addConfig.exitFailed.title' => 'Abo löschen?',
			'addConfig.exitFailed.body' => 'Es konnte nicht geladen werden.',
			'addConfig.exit.title' => 'Hinzufügen abbrechen?',
			'addConfig.exit.body' => 'Es wird nichts gespeichert.',
			'addConfig.exit.verb' => 'Abbrechen',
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
			'providerGroup.nameManaged' => 'Du kannst den Namen des Anbieters nicht ändern',
			'subscription.urlInvalid' => 'Das ist keine Abo-Adresse',
			'subscription.limit' => ({required Object value}) => 'Limit: ${value}',
			'subscription.limitReached' => ({required Object value}) => 'Limit (erreicht): ${value}',
			'subscription.limitResets' => ({required Object date}) => 'Limit wird zurückgesetzt: ${date}',
			'subscription.unlimited' => '∞',
			'subscription.expires' => ({required Object date}) => 'Läuft ab: ${date}',
			'subscription.expired' => 'Abgelaufen',
			'subscription.insecure' => 'Warnung: Anbieter nutzt unsichere Verbindung (http)',
			'subscription.paymentRequired' => 'Zahlung erforderlich. Anbieter kontaktieren',
			'subscription.updateFailed' => 'Aktualisierung fehlgeschlagen — wird wiederholt',
			'subscription.updateRejected' => 'Der Anbieter hat die Aktualisierung abgelehnt',
			'subscription.ended' => 'Dieses Abo ist beendet',
			'subscription.expiresIn' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'noch ${n} Tag', other: 'noch ${n} Tage', ), 
			'subscription.expiresOn' => ({required Object date}) => 'läuft am ${date} ab',
			'subscription.refill' => ({required Object date}) => 'Reset ${date}',
			'subscription.resetsOn' => ({required Object date}) => 'Reset am: ${date}',
			'subscription.updatedAt' => ({required Object date}) => 'Aktualisiert am ${date}',
			'serverSelection.myOwnServers' => 'Meine Server',
			'serverSelection.chooseProvider' => 'Anbieter wählen',
			'serverSelection.search.all' => 'Nach Name, Protokoll oder Land suchen',
			'serverSelection.search.inProvider' => ({required Object provider}) => 'In ${provider} suchen',
			'serverSelection.auto.title' => 'Auto',
			'serverSelection.auto.chip' => 'Automatisch',
			'serverSelection.auto.strategyAllProviders' => ({required Object strategy}) => '${strategy} über alle Anbieter',
			'serverSelection.auto.strategyInProvider' => ({required Object strategy, required Object provider}) => '${strategy} bei ${provider}',
			'serverSelection.auto.leftOut' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: '${n} Server ausgeschlossen', other: '${n} Server ausgeschlossen', ), 
			'serverSelection.meta.trafficEnded' => 'Traffic aufgebraucht',
			'serverSelection.meta.traffic' => ({required Object used, required Object limit, required Object unit}) => '${used} von ${limit} ${unit}',
			'serverSelection.serverCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: '${n} Server', other: '${n} Server', ), 
			'serverSelection.summary.limitReached' => 'Limit (erreicht)',
			'serverSelection.summary.checkPing' => 'Ping messen',
			'serverSelection.account' => 'Konto',
			'serverSelection.support' => 'Support',
			'serverSelection.details' => 'Details',
			'serverSelection.share' => 'Teilen',
			'serverSelection.shareRows.server' => 'Server',
			'serverSelection.shareRows.link' => 'Link',
			'serverSelection.change' => 'Ändern',
			'serverSelection.table.server' => 'Server',
			'serverSelection.table.ping' => 'Ping',
			'serverSelection.table.updated' => 'Stand',
			'ping.unit' => 'ms',
			'ping.unavailable' => 'k. A.',
			'statusBar.subscriptions' => 'Abonnements',
			'statusBar.none' => 'noch keine',
			'statusBar.manageAll' => 'Alle verwalten',
			'statusBar.more' => ({required Object n}) => '${n} weitere',
			'duration.hours' => 'h',
			'duration.minutes' => 'min',
			'duration.seconds' => 's',
			'url.schemeUnsupported' => 'Nur http- und https-Adressen werden unterstützt',
			'geo.sourceMissing' => 'Diese Geo-Datenbank existiert nicht mehr',
			'geo.prepFailed' => 'Die Geo-Datenbanken konnten nicht vorbereitet werden — überprüfe deine Einstellungen',
			'geo.refresh.tooLarge' => 'Die Geo-Datenbank ist zu groß zum Herunterladen',
			'geo.refresh.unreachable' => 'Die Geo-Datenbank konnte nicht heruntergeladen werden',
			'geo.refresh.notFetched' => 'Die Geo-Datenbank wurde noch nicht heruntergeladen',
			'geo.refresh.blobMissing' => 'Die heruntergeladene Geo-Datenbank fehlt — lade sie erneut herunter',
			'geo.refresh.unparseable' => 'Die heruntergeladene Datei ist keine gültige Geo-Datenbank',
			'geo.refresh.sliceUnsound' => 'Die Geo-Datenbank konnte für diese Verbindung nicht vorbereitet werden',
			'geo.refresh.unwritable' => 'Die Geo-Datenbank konnte nicht gespeichert werden',
			'routingRules.groupMissing' => 'Diese Regelgruppe existiert nicht mehr',
			'routingRules.groupManaged' => ({required Object name}) => 'Regeln aus „${name}“ werden bei jeder Aktualisierung ersetzt',
			'routingRules.ruleMissing' => 'Diese Regel existiert nicht mehr',
			'routingRules.valueEmpty' => 'Der Wert darf nicht leer sein',
			'routingRules.appCannotReject' => 'Eine App-Regel kann den Verkehr leiten, aber nicht blockieren',
			'routingRules.entryInvalid' => ({required Object value}) => '„${value}“ ist keine Regel, die diese App anwenden kann',
			'balancer.xrayTitle' => 'Balancer-Strategie für Xray',
			'balancer.mihomoTitle' => 'Balancer-Strategie für Mihomo',
			'balancer.kDefault' => 'Standard',
			'balancer.leastping' => 'Geringste Latenz',
			'balancer.random' => 'Zufällig',
			'balancer.roundrobin' => 'Reihum',
			'balancer.urlTest' => 'URL-Test',
			'balancer.fallback' => 'Fallback',
			'balancer.loadBalance' => 'Lastverteilung',
			'balancer.loadBalanceHash' => 'Lastverteilung (Hash)',
			'settings.title' => 'Einstellungen',
			'settings.interfaceSection' => 'OBERFLÄCHENEINSTELLUNGEN',
			'settings.connectionSection' => 'VERBINDUNGSEINSTELLUNGEN',
			'settings.language.title' => 'Sprache',
			'settings.language.en' => 'English',
			'settings.language.ru' => 'Русский',
			'settings.language.de' => 'Deutsch',
			'settings.language.es' => 'Español',
			'settings.language.tr' => 'Türkçe',
			'settings.language.zh' => '中文',
			'settings.theme.title' => 'App-Design',
			'settings.scale.title' => 'Oberflächenskalierung',
			'settings.hwid.title' => 'HWID an Anbieter senden',
			'settings.hwid.description' => 'Eine eindeutige Kennung, die einmalig bei der Installation erzeugt wird. Sie gibt Ihre Identität nicht preis, erlaubt dem Anbieter aber, sein Gerätelimit durchzusetzen.',
			'settings.routing.title' => 'Routing',
			'settings.routing.catchAll.title' => 'Standardregel',
			'settings.routing.catchAll.description' => 'Wohin der Verkehr geht, wenn keine Regel passt',
			'settings.routing.overrideGroup.title' => 'Meinen Regeln Vorrang geben',
			'settings.routing.overrideGroup.description' => 'Beide Regelsätze gelten immer. Dies entscheidet, welcher einen Konflikt gewinnt.',
			'settings.routing.overrideGroup.exception' => 'Ausnahme: Der Vorrang gilt nicht für Prozessregeln eines Anbieters.',
			'settings.routing.userRules' => 'Meine Regeln',
			'settings.routing.providerRules' => 'Anbieterregeln',
			'settings.routing.rulesLabel' => 'Regeln',
			'settings.routing.noRules' => 'Noch keine Regeln',
			'settings.routing.deleteGroupTitle' => 'Regelgruppe löschen?',
			'settings.routing.addRule' => 'Regel hinzufügen',
			'settings.routing.invalid.geosite' => 'Kategorie nicht in der geosite-Datei gefunden',
			'settings.routing.invalid.geoip' => 'Land nicht in der geoip-Datei gefunden',
			'settings.routing.invalid.comma' => 'Darf diese Zeichen nicht enthalten: ,',
			'settings.routing.invalid.regexpSpace' => 'Neben einem Komma ist kein Leerzeichen erlaubt',
			'settings.routing.invalid.other' => 'Diese Regel kann nicht angewendet werden',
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
			'settings.routing.selectApp' => 'App auswählen',
			'settings.routing.selectProcess' => 'Prozess auswählen',
			'settings.routing.appPicker.search' => 'Suchen',
			'settings.routing.appPicker.empty' => 'Keine Apps gefunden',
			'settings.routing.appPicker.unsupported' => 'Das Auswählen von Apps ist auf diesem Gerät nicht verfügbar',
			'settings.routing.appPicker.loadFailed' => 'Die installierten Apps konnten nicht geladen werden',
			'settings.routing.entityHint' => 'Wert',
			'settings.routing.applyOnConnect' => 'Routing-Änderungen gelten ab der nächsten Verbindung.',
			'settings.routing.textView.block' => 'block',
			'settings.routing.textView.unknownType' => ({required Object line}) => '„${line}“ ist kein Regeltyp',
			'settings.routing.textView.malformed' => ({required Object line}) => '„${line}“ ist keine gültige Regel',
			'settings.routing.textView.appCannotBlock' => ({required Object line}) => '„${line}“ — eine App-Regel kann Datenverkehr nicht blockieren',
			'settings.routing.geo.geoip' => 'Geoip.dat',
			'settings.routing.geo.geosite' => 'Geosite.dat',
			'settings.routing.geo.updated' => ({required Object date}) => 'aktualisiert ${date}',
			'settings.routing.geo.never' => 'noch nicht heruntergeladen',
			'settings.routing.geo.downloading' => 'wird heruntergeladen…',
			'settings.routing.viewMode.table' => 'Tabelle',
			'settings.routing.viewMode.text' => 'Text',
			'settings.routing.scope.provider' => ({required Object provider}) => '${provider}-Server',
			'settings.routing.scope.all' => 'Alle Server',
			'settings.routing.scope.providerOnly' => ({required Object provider}) => 'Nur ${provider}-Server',
			'settings.routing.appliesTo' => 'Gilt für',
			'settings.routing.orderNote' => 'Die erste zutreffende Gruppe gilt',
			'settings.routing.fakeIp.title' => 'FakeIp aktivieren',
			'settings.routing.fakeIp.description' => 'Zeigt Domains im Routing-Inspektor',
			'settings.routing.dns.title' => 'DNS',
			'settings.routing.domainStrategy.label' => 'Domain-Strategie',
			'settings.routing.domainStrategy.engineNote' => 'Nur Xray-Core',
			'settings.routing.domainStrategy.warning' => 'IpIfNonMatch und IpOnDemand können DNS-Lecks verursachen',
			'settings.routing.domainStrategy.asis' => 'AsIs',
			'settings.routing.domainStrategy.ifNonMatch' => 'IpIfNonMatch',
			'settings.routing.domainStrategy.onDemand' => 'IpOnDemand',
			'settings.routing.dnsServer.title' => 'DNS-Server',
			'settings.routing.dnsServer.automatic' => 'Automatisch',
			'settings.routing.dnsServer.provider' => 'Anbieter',
			'settings.routing.dnsServer.custom' => 'Benutzerdefiniert',
			'settings.routing.dnsServer.notSetByProvider' => 'Vom Anbieter nicht festgelegt',
			'settings.routing.group.kNew' => 'Neue Gruppe',
			'settings.routing.group.rename' => 'Umbenennen',
			'settings.routing.group.export' => 'Exportieren',
			'settings.routing.group.delete' => 'Löschen',
			'settings.routing.group.deleteTitle' => ({required Object name}) => '„${name}“ löschen?',
			'settings.routing.group.deleteBody' => 'Ihre Regeln werden mit gelöscht.',
			'settings.routing.group.providerReset' => 'Änderungen werden beim Aktualisieren des Abos zurückgesetzt',
			'settings.routing.newGroup.name' => 'Name',
			'settings.routing.newGroup.rules' => 'Regeln',
			'settings.routing.newGroup.empty' => 'Leer',
			'settings.routing.newGroup.fromFile' => 'Aus Datei importieren',
			'settings.routing.newGroup.fromLink' => 'Über Link importieren',
			'settings.routing.newGroup.create' => 'Erstellen',
			'settings.routing.profile.pending' => 'Routingprofil nicht angewendet',
			'settings.routing.profile.apply' => 'Anwenden',
			'settings.routing.profile.leftOut' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: '${n} Eintrag ausgeschlossen', other: '${n} Einträge ausgeschlossen', ), 
			'settings.routing.preview.action' => 'Was für einen Server gilt',
			'settings.routing.preview.title' => 'Was gilt',
			'settings.routing.preview.groups' => 'Gruppen',
			'settings.routing.preview.from' => ({required Object group}) => 'Aus ${group}',
			'settings.routing.preview.throughVpn' => 'Über das VPN',
			'settings.routing.preview.bypassVpn' => 'Am VPN vorbei',
			'settings.routing.preview.block' => 'Blockieren',
			'settings.routing.preview.direct' => 'Direkt',
			'settings.routing.preview.proxy' => 'Proxy',
			'settings.routing.preview.everythingElse' => 'Alles andere',
			'settings.dns.title' => 'DNS',
			'settings.dns.allowProviders.title' => 'Anbietern erlauben, eigene Einstellungen zu verwenden',
			'settings.dns.allowProviders.description' => 'Stelle sicher, dass der Anbieter seine Regeln richtig eingerichtet hat. Falsche Einstellungen können zu DNS-Lecks führen.',
			'settings.dns.userRules' => 'Benutzerregeln',
			'settings.dns.fakeIp.title' => 'FakeIp aktivieren',
			'settings.dns.fakeIp.description' => 'Wenn deaktiviert, kann der Routing-Inspektor keine Domains anzeigen',
			'settings.dns.domainStrategy.label' => 'Domain-Strategie',
			'settings.dns.domainStrategy.engineNote' => 'Nur Xray-Core-Engine',
			'settings.dns.domainStrategy.warning' => 'IpIfNonMatch und IpOnDemand können zu DNS-Lecks führen',
			'settings.dns.domainStrategy.asis' => 'AsIs',
			'settings.dns.domainStrategy.ifNonMatch' => 'IpIfNonMatch',
			'settings.dns.domainStrategy.onDemand' => 'IpOnDemand',
			'settings.dns.servers.label' => 'DNS für Datenverkehr über das VPN',
			'settings.dns.directServers.label' => 'DNS für Datenverkehr am VPN vorbei',
			'settings.dns.hosts.label' => 'Eigene DNS-Einträge',
			'settings.dns.hosts.invalid' => 'Eigene DNS-Einträge müssen ein gültiges JSON-Objekt sein, das jede Domain einer oder mehreren IP-Adressen zuordnet',
			'settings.dns.serverPlaceholder' => '1.1.1.1',
			'settings.dns.serverFormats' => 'Unterstützte Formate: ip (Port optional), https://, quic://, tls://, tcp://',
			'settings.dns.dotNote' => 'DoT (tls://) - funktioniert nur mit der mihomo-Engine',
			'settings.dns.providerRules' => 'Anbieterregeln',
			'settings.dns.providerRule' => 'Anbieterregel',
			'settings.dns.notSet' => 'Nicht festgelegt',
			'settings.disableIpv6.title' => 'IPv6 deaktivieren',
			'settings.disableUdp.title' => 'UDP deaktivieren',
			'settings.disableUdp.warning' => 'Führt zu Problemen mit QUIC, DoH und WebRTC',
			'settings.comingSoon' => 'Noch nicht verfügbar',
			'routingImport.title' => 'Routingprofil importieren',
			'routingImport.name' => 'Name',
			'routingImport.rules' => 'Regeln',
			'routingImport.dnsThroughVpn' => 'DNS über das VPN',
			'routingImport.dnsBypassVpn' => 'DNS am VPN vorbei',
			'routingImport.nameTaken' => 'Eine Gruppe mit diesem Namen existiert bereits',
			'routingImport.outsideVpn' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: '${n} Regel leitet Datenverkehr am VPN vorbei', other: '${n} Regeln leiten Datenverkehr am VPN vorbei', ), 
			'routingLink.refused.geoAddress' => 'Adresse der Geo-Datei abgelehnt',
			'routingLink.refused.resolvers' => 'DNS-Serverliste abgelehnt',
			'routingLink.refused.domainStrategy' => 'Domain-Strategie abgelehnt',
			'routingLink.refused.profile' => 'Profil abgelehnt',
			'accessibility.add' => 'Konfiguration hinzufügen',
			'accessibility.scanQr' => 'QR-Code scannen',
			'accessibility.notifications' => 'Benachrichtigungen',
			'accessibility.back' => 'Zurück',
			'accessibility.close' => 'Schließen',
			'accessibility.paste' => 'Einfügen',
			'accessibility.update' => 'Aktualisieren',
			'accessibility.copy' => 'Kopieren',
			'accessibility.share' => 'Teilen',
			'accessibility.showAddress' => 'Adresse anzeigen',
			'accessibility.hideAddress' => 'Adresse ausblenden',
			'accessibility.moreOptions' => 'Weitere Optionen',
			'notification.title' => 'Glitch VPN',
			'notification.channel' => 'VPN-Status',
			'notification.connecting' => 'Verbindung wird hergestellt…',
			'notification.connected' => 'Verbunden',
			'notification.disconnecting' => 'Verbindung wird getrennt…',
			'notification.disconnectAction' => 'Trennen',
			'notification.units.bytes' => 'B',
			'notification.units.kilobytes' => 'KB',
			'notification.units.megabytes' => 'MB',
			'notification.units.gigabytes' => 'GB',
			'notification.units.terabytes' => 'TB',
			'subscriptionDetails.title' => 'Abonnement-Details',
			'subscriptionDetails.section.subscription' => 'Abonnement',
			'subscriptionDetails.section.updates' => 'Aktualisierungen',
			'subscriptionDetails.section.routingProfile' => 'Routingprofil',
			'subscriptionDetails.section.connection' => 'Verbindung',
			'subscriptionDetails.row.address' => 'Adresse',
			'subscriptionDetails.row.updated' => 'Aktualisiert',
			'subscriptionDetails.row.interval' => 'Intervall',
			'subscriptionDetails.row.throughVpn' => 'Über VPN',
			'subscriptionDetails.row.bypassVpn' => 'Am VPN vorbei',
			'subscriptionDetails.row.tlsFingerprint' => 'TLS-Fingerabdruck',
			'subscriptionDetails.intervalAuto' => 'Auto',
			'subscriptionDetails.fromSettings' => 'Aus den Einstellungen',
			'linkConfirm.section.server' => 'Server',
			'linkConfirm.row.name' => 'Name',
			'linkConfirm.row.security' => 'Sicherheit',
			'linkConfirm.row.sni' => 'SNI',
			'linkConfirm.row.path' => 'Pfad',
			'subscriptionMove.title' => 'Neue Abonnementadresse',
			'subscriptionMove.row.current' => 'Aktuell',
			'subscriptionMove.row.proposed' => 'Neu',
			'subscriptionMove.move' => 'Verschieben',
			'subscriptionMove.keep' => 'Aktuelle Adresse behalten',
			'subscriptionMove.refused' => 'Verschieben auf eine lokale Adresse nicht möglich',
			'subscriptionMove.insecureOffer' => 'über einen unsicheren http-Link angeboten',
			_ => null,
		};
	}
}
