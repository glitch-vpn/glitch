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
	@override String get appName => 'Glitch';
	@override late final _Translations$navigation$de navigation = _Translations$navigation$de._(_root);
	@override late final _Translations$common$de common = _Translations$common$de._(_root);
	@override late final _Translations$connect$de connect = _Translations$connect$de._(_root);
	@override late final _Translations$connectFailure$de connectFailure = _Translations$connectFailure$de._(_root);
	@override late final _Translations$connectionInfo$de connectionInfo = _Translations$connectionInfo$de._(_root);
	@override late final _Translations$logs$de logs = _Translations$logs$de._(_root);
	@override late final _Translations$inspector$de inspector = _Translations$inspector$de._(_root);
	@override late final _Translations$stream$de stream = _Translations$stream$de._(_root);
	@override late final _Translations$shareSheet$de shareSheet = _Translations$shareSheet$de._(_root);
	@override late final _Translations$record$de record = _Translations$record$de._(_root);
	@override late final _Translations$home$de home = _Translations$home$de._(_root);
	@override late final _Translations$addConfig$de addConfig = _Translations$addConfig$de._(_root);
	@override late final _Translations$editConfig$de editConfig = _Translations$editConfig$de._(_root);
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
	@override late final _Translations$diagnostics$de diagnostics = _Translations$diagnostics$de._(_root);
	@override late final _Translations$accessibility$de accessibility = _Translations$accessibility$de._(_root);
	@override late final _Translations$tray$de tray = _Translations$tray$de._(_root);
	@override late final _Translations$notification$de notification = _Translations$notification$de._(_root);
	@override late final _Translations$notificationCentre$de notificationCentre = _Translations$notificationCentre$de._(_root);
	@override late final _Translations$subscriptionDetails$de subscriptionDetails = _Translations$subscriptionDetails$de._(_root);
	@override late final _Translations$linkConfirm$de linkConfirm = _Translations$linkConfirm$de._(_root);
	@override late final _Translations$hotspot$de hotspot = _Translations$hotspot$de._(_root);
	@override late final _Translations$proxy$de proxy = _Translations$proxy$de._(_root);
	@override late final _Translations$deviceLink$de deviceLink = _Translations$deviceLink$de._(_root);
	@override late final _Translations$scanner$de scanner = _Translations$scanner$de._(_root);
	@override late final _Translations$onboarding$de onboarding = _Translations$onboarding$de._(_root);
	@override late final _Translations$vpnConsent$de vpnConsent = _Translations$vpnConsent$de._(_root);
	@override late final _Translations$batteryRequest$de batteryRequest = _Translations$batteryRequest$de._(_root);
	@override late final _Translations$linkWarning$de linkWarning = _Translations$linkWarning$de._(_root);
	@override late final _Translations$appUpdate$de appUpdate = _Translations$appUpdate$de._(_root);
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
	@override String get add => 'Hinzufügen';
	@override String get edit => 'Bearbeiten';
	@override String get done => 'Fertig';
	@override String get save => 'Speichern';
	@override String get delete => 'Löschen';
	@override String get undo => 'Rückgängig';
	@override String get refresh => 'Aktualisieren';
	@override String get search => 'Suchen';
	@override String get fold => 'Einklappen';
	@override String get unfold => 'Ausklappen';
	@override String get skip => 'Überspringen';
	@override String get next => 'Weiter';
	@override String get back => 'Zurück';
	@override String get kContinue => 'Weiter';
	@override String get notNow => 'Nicht jetzt';
	@override String get scanWithPhone => 'Mit der Handykamera scannen';
	@override String get close => 'Schließen';
	@override String get show => 'Anzeigen';
	@override String get noInternet => 'Kein Internet';
}

// Path: connect
class _Translations$connect$de extends Translations$connect$en {
	_Translations$connect$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get connect => 'VERBINDEN';
	@override String get disconnect => 'TRENNEN';
	@override String get error => 'WIEDERHOLEN';
}

// Path: connectFailure
class _Translations$connectFailure$de extends Translations$connectFailure$en {
	_Translations$connectFailure$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get nothingSelected => 'Nichts zum Verbinden';
	@override String get permissionDenied => 'VPN-Berechtigung abgelehnt';
	@override String get selectionNotSaved => 'Die Auswahl konnte nicht gespeichert werden und geht beim nächsten Start verloren';
	@override String get coreConflict => 'Anderes VPN ist aktiv';
	@override String get tunnelLost => 'VPN vom System beendet';
	@override String get other => 'VPN-Start fehlgeschlagen';
	@override String couldNotSwitch({required Object server}) => 'Wechseln nicht möglich. Weiterhin verbunden mit ${server}.';
	@override String get changeNotApplied => 'Änderung konnte nicht angewendet werden';
	@override String get switchUnconfirmed => 'Serverwechsel konnte nicht bestätigt werden';
	@override String portInUse({required Object port}) => 'Port ${port} belegt';
	@override String get notEnoughStorage => 'Zu wenig Speicher';
	@override String get systemProxyRefused => 'Windows hat den Systemproxy abgelehnt';
	@override String get serverNotSupported => 'Server nicht unterstützt';
	@override String notSupportedInEngine({required Object engine}) => 'Von ${engine} nicht unterstützt';
	@override String get serviceNotRunning => 'VPN-Dienst läuft nicht';
	@override String get alwaysOnElsewhere => 'Dauerhaftes VPN: andere App';
	@override String get alwaysOnBlocksProxy => 'Das dauerhafte VPN blockiert den Proxy';
	@override String get appAlreadyRunning => '${_root.appName} läuft bereits';
	@override String get invalidRule => 'Ungültige Regel';
}

// Path: connectionInfo
class _Translations$connectionInfo$de extends Translations$connectionInfo$en {
	_Translations$connectionInfo$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Verbindungsinfo';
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

// Path: logs
class _Translations$logs$de extends Translations$logs$en {
	_Translations$logs$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Logs';
	@override String get level => 'Log-Level';
	@override String get levelHead => 'Level';
	@override late final _Translations$logs$levels$de levels = _Translations$logs$levels$de._(_root);
	@override String get search => 'Logs durchsuchen';
}

// Path: inspector
class _Translations$inspector$de extends Translations$inspector$en {
	_Translations$inspector$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Routing-Inspektor';
	@override String get search => 'Hosts suchen';
	@override String get networkHead => 'Net';
	@override String get hostHead => 'Host';
	@override String get startRecording => 'Aufzeichnung starten';
	@override String get stopRecording => 'Stopp';
	@override String timeLeft({required Object time}) => 'Noch ${time}';
	@override String get nothingRecorded => 'Nichts aufgezeichnet';
	@override String get noRoutes => 'Keine Routen';
	@override String get routes => 'Routen';
	@override String routeCount({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: '${count} Route',
		other: '${count} Routen',
	);
}

// Path: stream
class _Translations$stream$de extends Translations$stream$en {
	_Translations$stream$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get pause => 'Pause';
	@override String get resume => 'Fortsetzen';
	@override String get clear => 'Leeren';
}

// Path: shareSheet
class _Translations$shareSheet$de extends Translations$shareSheet$en {
	_Translations$shareSheet$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get hideAppNames => 'App-Namen ausblenden';
	@override String get copy => 'Kopieren';
}

// Path: record
class _Translations$record$de extends Translations$record$en {
	_Translations$record$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get time => 'Zeit';
	@override String get level => 'Level';
	@override String get component => 'Komponente';
	@override String get message => 'Meldung';
	@override String get network => 'Netzwerk';
	@override String get source => 'Quelle';
	@override String get inbound => 'Inbound';
	@override String get outbound => 'Outbound';
	@override String get rule => 'Regel';
	@override String get port => 'Port';
	@override String get engine => 'Engine';
	@override String get copyJson => 'JSON kopieren';
	@override String notReported({required Object engine}) => 'Von ${engine} nicht gemeldet';
}

// Path: home
class _Translations$home$de extends Translations$home$en {
	_Translations$home$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override late final _Translations$home$exit$de exit = _Translations$home$exit$de._(_root);
	@override String get balancer => 'Balancer';
	@override String updated({required Object date}) => 'Aktualisiert: ${date}';
	@override late final _Translations$home$empty$de empty = _Translations$home$empty$de._(_root);
	@override String get delete => 'Löschen';
	@override late final _Translations$home$confirmDelete$de confirmDelete = _Translations$home$confirmDelete$de._(_root);
	@override String get rename => 'Umbenennen';
	@override late final _Translations$home$deleteServer$de deleteServer = _Translations$home$deleteServer$de._(_root);
	@override late final _Translations$home$status$de status = _Translations$home$status$de._(_root);
	@override String get killSwitchHolds => 'Kill Switch blockiert das Internet';
	@override late final _Translations$home$action$de action = _Translations$home$action$de._(_root);
}

// Path: addConfig
class _Translations$addConfig$de extends Translations$addConfig$en {
	_Translations$addConfig$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Konfiguration hinzufügen';
	@override String get titleShort => 'Hinzufügen';
	@override String get submit => 'Hinzufügen';
	@override String added({required Object count}) => '${count} hinzugefügt';
	@override String duplicates({required Object count}) => '${count} bereits in der Gruppe';
	@override String rejected({required Object count}) => 'Nicht lesbar: ${count}';
	@override String unstored({required Object count}) => 'Nicht gespeichert: ${count}';
	@override String get unsupportedFormat => 'Format wird nicht unterstützt';
	@override String rejectedEntry({required Object entry, required Object reason}) => '${entry}: ${reason}';
	@override String get addedTitle => 'Abo hinzugefügt';
	@override String get fieldPlaceholder => 'Konfiguration oder Abo-Link einfügen';
	@override String get tvReceiveFromPhone => 'Vom Telefon oder Computer empfangen';
	@override String get tvReceiveTitle => 'Von anderem Gerät empfangen';
	@override String get tvTypeLink => 'Link eingeben';
	@override String get tvImportFromFile => 'Aus Datei importieren';
	@override String get tvFileUnreadable => 'Die Datei konnte nicht gelesen werden';
	@override String get tvFieldPlaceholder => 'Konfiguration oder Abo-Link';
	@override String get insecureLink => 'unsicherer http-Link';
	@override String get localLink => 'Link zu einer lokalen Adresse';
	@override String get fetching => 'Server werden abgerufen…';
	@override String get subscriptionKind => 'Abo';
	@override String get valid => 'gültig';
	@override String get done => 'Fertig';
	@override late final _Translations$addConfig$camera$de camera = _Translations$addConfig$camera$de._(_root);
	@override late final _Translations$addConfig$formats$de formats = _Translations$addConfig$formats$de._(_root);
	@override late final _Translations$addConfig$facts$de facts = _Translations$addConfig$facts$de._(_root);
	@override late final _Translations$addConfig$failure$de failure = _Translations$addConfig$failure$de._(_root);
	@override late final _Translations$addConfig$exit$de exit = _Translations$addConfig$exit$de._(_root);
	@override String appLinks({required Object app}) => '${app}-Links nicht unterstützt';
	@override String get oneLinkOnly => 'Nur ein Link erlaubt';
	@override String get noLinkOrConfig => 'Kein Link und keine Konfiguration';
}

// Path: editConfig
class _Translations$editConfig$de extends Translations$editConfig$en {
	_Translations$editConfig$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Konfiguration bearbeiten';
	@override String severalServers({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: '${n} Server gefunden, einen behalten',
		other: '${n} Server gefunden, einen behalten',
	);
	@override String get duplicate => 'Bereits in „${_root.serverSelection.myOwnServers}“';
	@override late final _Translations$editConfig$discard$de discard = _Translations$editConfig$discard$de._(_root);
}

// Path: configImport
class _Translations$configImport$de extends Translations$configImport$en {
	_Translations$configImport$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get openLosesInput => 'Link öffnen? Ihre Eingaben gehen verloren';
	@override String get openStopsDiagnostics => 'Link öffnen? Die Diagnose wird abgebrochen';
	@override String get openDropsPrevious => 'Link öffnen? Der vorherige wird nicht hinzugefügt';
	@override String get openEndsTvLink => 'Link öffnen? Die Verbindung zum TV wird getrennt';
	@override String get openLosesReport => 'Link öffnen? Der Bericht geht verloren';
	@override String get openLosesReceived => 'Link öffnen? Die empfangene Konfiguration geht verloren';
	@override String get fullAccessAmneziaKey => 'AmneziaVPN-Schlüssel mit Vollzugriff';
	@override String unsupportedScheme({required Object scheme}) => 'Schema „${scheme}“ wird nicht unterstützt';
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
	@override String get keyUnavailable => 'Systemschlüsselbund reagiert nicht';
	@override String get unavailableHere => 'Gespeicherte Daten auf diesem Gerät nicht verfügbar';
	@override String get startOver => 'Neu anfangen';
	@override String get windowsPassword => 'Falls das Windows-Passwort zurückgesetzt wurde, kann das alte Passwort den Zugriff wiederherstellen.';
	@override String get confirm => 'Neu anfangen?';
	@override String get loss => 'Alle Daten von ${_root.appName} auf diesem Gerät werden gelöscht, einschließlich Abos, Servern, Regeln und Einstellungen.';
	@override String get deleteData => 'Daten löschen';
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
	@override String serverManaged({required Object name}) => 'Server werden von „${name}“ verwaltet';
	@override String serverConnected({required Object name}) => 'Verbunden über „${name}“. Zum Löschen zuerst trennen';
	@override String groupConnected({required Object name}) => 'Verbunden über einen Server in „${name}“. Zum Löschen der Gruppe zuerst trennen';
	@override String serverGroupMissing({required Object name}) => '„${name}“ kann nicht wiederhergestellt werden, weil die Gruppe nicht mehr existiert';
	@override String serverAlreadyInGroup({required Object name}) => '„${name}“ kann nicht wiederhergestellt werden, weil derselbe Link wieder in der Gruppe ist';
}

// Path: subscription
class _Translations$subscription$de extends Translations$subscription$en {
	_Translations$subscription$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get updating => 'Wird aktualisiert…';
	@override String get urlInvalid => 'Das ist keine Abo-Adresse';
	@override String limit({required Object value}) => 'Limit: ${value}';
	@override String limitReached({required Object value}) => 'Limit (erreicht): ${value}';
	@override String expires({required Object date}) => 'Läuft ab: ${date}';
	@override String get expired => 'Abgelaufen';
	@override String get insecure => 'Warnung: Anbieter nutzt unsichere Verbindung (http)';
	@override String get paymentRequired => 'Zahlung erforderlich. Anbieter kontaktieren';
	@override String get updateFailed => 'Aktualisierung fehlgeschlagen, wird wiederholt';
	@override String get updateRejected => 'Der Anbieter hat die Aktualisierung abgelehnt';
	@override late final _Translations$subscription$expiresIn$de expiresIn = _Translations$subscription$expiresIn$de._(_root);
	@override String refill({required Object date}) => 'Reset ${date}';
	@override String resetsOn({required Object date}) => 'Reset am: ${date}';
	@override String updatedAt({required Object date}) => 'Aktualisiert am ${date}';
	@override String get geoFilesNotDownloaded => 'Noch nicht heruntergeladen';
	@override late final _Translations$subscription$noServers$de noServers = _Translations$subscription$noServers$de._(_root);
	@override late final _Translations$subscription$bypassKillSwitch$de bypassKillSwitch = _Translations$subscription$bypassKillSwitch$de._(_root);
	@override String triedAtNext({required Object time, required Object next}) => 'Versucht ${time}, erneut ${next}';
	@override String triedAt({required Object time}) => 'Versucht ${time}';
	@override String get pasteLink => 'Link einfügen';
}

// Path: serverSelection
class _Translations$serverSelection$de extends Translations$serverSelection$en {
	_Translations$serverSelection$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get favourites => 'Favoriten';
	@override String get noResults => 'Keine Server gefunden';
	@override late final _Translations$serverSelection$serverMenu$de serverMenu = _Translations$serverSelection$serverMenu$de._(_root);
	@override String get update => 'Aktualisieren';
	@override String get myOwnServers => 'Meine Server';
	@override String get chooseProvider => 'Anbieter wählen';
	@override late final _Translations$serverSelection$search$de search = _Translations$serverSelection$search$de._(_root);
	@override late final _Translations$serverSelection$auto$de auto = _Translations$serverSelection$auto$de._(_root);
	@override late final _Translations$serverSelection$meta$de meta = _Translations$serverSelection$meta$de._(_root);
	@override String serverCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: '${n} Server',
		other: '${n} Server',
	);
	@override String get pingAll => 'Ping für alle messen';
	@override String get stop => 'Stopp';
	@override String stopPing({required Object measured, required Object total}) => 'Ping stoppen, ${measured} von ${total}';
	@override String get updateAll => 'Alle aktualisieren';
	@override String updateAllFailed({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: '${n} Abo konnte nicht aktualisiert werden',
		other: '${n} Abos konnten nicht aktualisiert werden',
	);
	@override late final _Translations$serverSelection$summary$de summary = _Translations$serverSelection$summary$de._(_root);
	@override String get account => 'Konto';
	@override String get renew => 'Verlängern';
	@override String get support => 'Support';
	@override String get details => 'Details';
	@override String get share => 'Teilen';
	@override late final _Translations$serverSelection$shareRows$de shareRows = _Translations$serverSelection$shareRows$de._(_root);
	@override String get change => 'Ändern';
	@override String get unencrypted => 'ungesichert';
	@override String get tlsUnverified => 'TLS ungeprüft';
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
	@override String get subscriptions => 'Abos';
	@override String get none => 'noch keine';
	@override String get manageAll => 'Alle verwalten';
	@override String more({required Object n}) => '${n} weitere';
	@override String get nothingRunningLow => 'nichts wird knapp';
}

// Path: duration
class _Translations$duration$de extends Translations$duration$en {
	_Translations$duration$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get hours => 'h';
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
	@override String get prepFailed => 'Die Geo-Datenbanken konnten nicht vorbereitet werden';
	@override String get filesDamaged => 'Geo-Dateien beschädigt';
	@override String get sitesBypassVpn => 'Teils am VPN vorbei';
	@override String get sitesBypassProxy => 'Teils am Proxy vorbei';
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
	@override String get appCannotReject => 'Eine App-Regel kann den Datenverkehr leiten, aber nicht blockieren';
	@override String entryInvalid({required Object value}) => '„${value}“ ist keine Regel, die diese App anwenden kann';
}

// Path: balancer
class _Translations$balancer$de extends Translations$balancer$en {
	_Translations$balancer$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get xrayTitle => 'Xray-Balancer';
	@override String get mihomoTitle => 'Mihomo-Balancer';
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
	@override String get interfaceSection => 'Oberfläche';
	@override String get connectionSection => 'Verbindung';
	@override String get announcementsSection => 'Ankündigungen';
	@override late final _Translations$settings$reduceMotion$de reduceMotion = _Translations$settings$reduceMotion$de._(_root);
	@override String get minimizeToTrayOnClose => 'Beim Schließen in den Infobereich minimieren';
	@override String get launchAtSignIn => 'Bei Anmeldung starten';
	@override late final _Translations$settings$homeStyle$de homeStyle = _Translations$settings$homeStyle$de._(_root);
	@override late final _Translations$settings$connectButton$de connectButton = _Translations$settings$connectButton$de._(_root);
	@override late final _Translations$settings$advancedSettings$de advancedSettings = _Translations$settings$advancedSettings$de._(_root);
	@override late final _Translations$settings$language$de language = _Translations$settings$language$de._(_root);
	@override late final _Translations$settings$theme$de theme = _Translations$settings$theme$de._(_root);
	@override late final _Translations$settings$scale$de scale = _Translations$settings$scale$de._(_root);
	@override late final _Translations$settings$hwid$de hwid = _Translations$settings$hwid$de._(_root);
	@override late final _Translations$settings$routing$de routing = _Translations$settings$routing$de._(_root);
	@override late final _Translations$settings$dns$de dns = _Translations$settings$dns$de._(_root);
	@override late final _Translations$settings$disableIpv6$de disableIpv6 = _Translations$settings$disableIpv6$de._(_root);
	@override late final _Translations$settings$disableUdp$de disableUdp = _Translations$settings$disableUdp$de._(_root);
	@override late final _Translations$settings$tlsFingerprint$de tlsFingerprint = _Translations$settings$tlsFingerprint$de._(_root);
	@override late final _Translations$settings$pingAddress$de pingAddress = _Translations$settings$pingAddress$de._(_root);
	@override String get connectOnLaunch => 'Beim Start verbinden';
	@override late final _Translations$settings$autostart$de autostart = _Translations$settings$autostart$de._(_root);
	@override late final _Translations$settings$tab$de tab = _Translations$settings$tab$de._(_root);
	@override String get aboutSection => 'Über';
	@override late final _Translations$settings$engine$de engine = _Translations$settings$engine$de._(_root);
	@override late final _Translations$settings$mimic$de mimic = _Translations$settings$mimic$de._(_root);
	@override late final _Translations$settings$updates$de updates = _Translations$settings$updates$de._(_root);
	@override String get backgroundWifiOnly => 'Hintergrund-Downloads nur im WLAN';
	@override late final _Translations$settings$about$de about = _Translations$settings$about$de._(_root);
	@override late final _Translations$settings$killSwitch$de killSwitch = _Translations$settings$killSwitch$de._(_root);
	@override late final _Translations$settings$notifications$de notifications = _Translations$settings$notifications$de._(_root);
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

// Path: diagnostics
class _Translations$diagnostics$de extends Translations$diagnostics$en {
	_Translations$diagnostics$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Diagnose';
	@override String get reportTitle => 'Diagnosebericht';
	@override String get checkAddresses => 'Prüfadressen';
	@override String get addAddress => 'Adresse hinzufügen';
	@override String get addressRemoved => 'Adresse entfernt';
	@override String get run => 'Starten';
	@override String get stop => 'Stopp';
	@override String get waiting => 'Wartet';
	@override String get connect => 'Aufbau';
	@override String get checks => 'Tests';
	@override String progress({required num n, required Object done}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: '${done} von ${n} Server',
		other: '${done} von ${n} Servern',
	);
	@override String serversToCheck({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		other: '${n} Server, ${checked} werden geprüft',
	);
	@override String answering({required num n, required Object answering}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: '${answering} von ${n} Server antwortet',
		other: '${answering} von ${n} Servern antworten',
	);
	@override String stoppedAt({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Gestoppt bei ${checked} von ${n} Server',
		other: 'Gestoppt bei ${checked} von ${n} Servern',
	);
	@override String get openProviderSupport => 'Anbieter-Support öffnen';
	@override String get saveFailed => 'Der Bericht konnte nicht gespeichert werden';
	@override late final _Translations$diagnostics$failure$de failure = _Translations$diagnostics$failure$de._(_root);
	@override late final _Translations$diagnostics$discard$de discard = _Translations$diagnostics$discard$de._(_root);
}

// Path: accessibility
class _Translations$accessibility$de extends Translations$accessibility$en {
	_Translations$accessibility$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get addFavourite => 'Zu Favoriten hinzufügen';
	@override String get removeFavourite => 'Aus Favoriten entfernen';
	@override String get pingServer => 'Ping des Servers messen';
	@override String get add => 'Konfiguration hinzufügen';
	@override String get scanQr => 'QR-Code scannen';
	@override String get notifications => 'Benachrichtigungen';
	@override String get back => 'Zurück';
	@override String get backToTop => 'Nach oben';
	@override String get close => 'Schließen';
	@override String get minimize => 'Minimieren';
	@override String get paste => 'Einfügen';
	@override String get update => 'Aktualisieren';
	@override String get copy => 'Kopieren';
	@override String get share => 'Teilen';
	@override String get showAddress => 'Adresse anzeigen';
	@override String get hideAddress => 'Adresse ausblenden';
	@override String get moreOptions => 'Weitere Optionen';
	@override String get connect => 'Verbinden';
	@override String get disconnect => 'Trennen';
	@override String get cancelConnection => 'Verbindung abbrechen';
	@override String get retry => 'Erneut versuchen';
	@override String get connecting => 'Verbinde';
}

// Path: tray
class _Translations$tray$de extends Translations$tray$en {
	_Translations$tray$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override late final _Translations$tray$status$de status = _Translations$tray$status$de._(_root);
	@override String get connect => 'Verbinden';
	@override String get disconnect => 'Trennen';
	@override String get showWindow => 'Fenster anzeigen';
	@override String get quit => '${_root.appName} beenden';
	@override String tooltip({required Object status}) => '${_root.appName}\n${status}';
	@override late final _Translations$tray$firstClose$de firstClose = _Translations$tray$firstClose$de._(_root);
	@override String proxy({required Object address}) => 'Proxy ${address}';
	@override String systemProxy({required Object address}) => 'Systemproxy ${address}';
	@override String get signInNeedsAdministrator => 'VPN nicht verbunden. Administratorrechte erforderlich';
	@override String get signInKillSwitch => 'Kill Switch blockiert das Internet';
}

// Path: notification
class _Translations$notification$de extends Translations$notification$en {
	_Translations$notification$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => _root.appName;
	@override String get channel => 'VPN-Status';
	@override String get connecting => 'Verbindung wird hergestellt…';
	@override String get connected => 'Verbunden';
	@override String get disconnecting => 'Verbindung wird getrennt…';
	@override String get disconnectAction => 'Trennen';
	@override late final _Translations$notification$units$de units = _Translations$notification$units$de._(_root);
	@override String get channelUpdates => 'App-Updates';
	@override String get channelAnnouncements => 'Ankündigungen';
	@override String proxy({required Object address}) => 'Proxy ${address}';
}

// Path: notificationCentre
class _Translations$notificationCentre$de extends Translations$notificationCentre$en {
	_Translations$notificationCentre$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Benachrichtigungen';
	@override String get empty => 'Keine Benachrichtigungen';
	@override late final _Translations$notificationCentre$time$de time = _Translations$notificationCentre$time$de._(_root);
	@override String get markAllRead => 'Alle als gelesen markieren';
	@override String get settings => 'Benachrichtigungseinstellungen';
	@override String get clearAll => 'Alle löschen';
	@override String get cleared => 'Benachrichtigungen gelöscht';
	@override String get dismiss => 'Entfernen';
	@override String get unread => 'Ungelesen';
	@override late final _Translations$notificationCentre$group$de group = _Translations$notificationCentre$group$de._(_root);
	@override late final _Translations$notificationCentre$kind$de kind = _Translations$notificationCentre$kind$de._(_root);
	@override String several({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: '${n} neue Benachrichtigung',
		other: '${n} neue Benachrichtigungen',
	);
	@override String get private => 'Neue Benachrichtigung';
}

// Path: subscriptionDetails
class _Translations$subscriptionDetails$de extends Translations$subscriptionDetails$en {
	_Translations$subscriptionDetails$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Abo-Details';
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

// Path: hotspot
class _Translations$hotspot$de extends Translations$hotspot$en {
	_Translations$hotspot$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'WLAN-Hotspot';
	@override late final _Translations$hotspot$state$de state = _Translations$hotspot$state$de._(_root);
	@override late final _Translations$hotspot$reason$de reason = _Translations$hotspot$reason$de._(_root);
	@override late final _Translations$hotspot$unavailable$de unavailable = _Translations$hotspot$unavailable$de._(_root);
	@override String get retry => 'Erneut versuchen';
	@override String get share => 'WLAN teilen';
	@override String get network => 'WLAN-Netzwerk';
	@override String get name => 'Netzwerkname';
	@override String get password => 'Passwort';
	@override String passwordShort({required Object min}) => 'Mindestens ${min} Zeichen';
	@override String passwordLong({required Object max}) => 'Höchstens ${max} Zeichen';
	@override String get passwordChars => 'Nur lateinische Buchstaben, Ziffern und Symbole';
	@override String blockLimit({required Object max}) => 'Es können höchstens ${max} Geräte blockiert werden';
	@override String get band => 'Band';
	@override String get bandAuto => 'Auto';
	@override String get band24 => '2,4 GHz';
	@override String get band5 => '5 GHz';
	@override String get blockWithoutVpn => 'Verbindungen ohne VPN blockieren';
	@override String get blockLockedByKillSwitch => 'Kill Switch ist aktiv';
	@override String get devices => 'Geräte';
	@override String deviceCount({required Object count, required Object max}) => '${count} von ${max}';
	@override String get noDevices => 'Keine Geräte verbunden';
	@override String get unnamedDevice => 'Unbenanntes Gerät';
	@override String get block => 'Blockieren';
	@override String get unblock => 'Zulassen';
	@override String get blocked => 'Blockiert';
	@override String get showPassword => 'Passwort anzeigen';
	@override String get hidePassword => 'Passwort ausblenden';
	@override String get newPassword => 'Neues Passwort';
}

// Path: proxy
class _Translations$proxy$de extends Translations$proxy$en {
	_Translations$proxy$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override late final _Translations$proxy$mode$de mode = _Translations$proxy$mode$de._(_root);
	@override String get scope => 'Apps ohne Proxy verbinden sich direkt';
	@override String get auth => 'Authentifizierung';
	@override String get noAuth => 'Keine Authentifizierung';
	@override String get login => 'Benutzername';
	@override String get characters => 'Lateinische Buchstaben, Ziffern und - . _ ~';
	@override late final _Translations$proxy$warning$de warning = _Translations$proxy$warning$de._(_root);
	@override late final _Translations$proxy$port$de port = _Translations$proxy$port$de._(_root);
	@override late final _Translations$proxy$disableAuth$de disableAuth = _Translations$proxy$disableAuth$de._(_root);
	@override String get notRunning => 'Proxy läuft nicht';
	@override String get systemNotRunning => 'Systemproxy läuft nicht';
	@override String get copyAsUrl => 'Als URL kopieren';
}

// Path: deviceLink
class _Translations$deviceLink$de extends Translations$deviceLink$en {
	_Translations$deviceLink$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get sendToTv => 'An TV senden';
	@override String get receiveFromTv => 'Vom TV empfangen';
	@override String get sendToAnotherDevice => 'An anderes Gerät senden';
	@override String get chooseSendToTv => 'In ${_root.appName} auf dem anderen Gerät „An TV senden“ wählen und Adresse und Code eingeben';
	@override String get chooseReceiveFromTv => 'In ${_root.appName} auf dem anderen Gerät „Vom TV empfangen“ wählen und Adresse und Code eingeben';
	@override String get scanWithCamera => 'Mit der Handykamera scannen';
	@override String get sameNetwork => 'Beide Geräte im selben Netzwerk';
	@override String get address => 'Adresse';
	@override String get code => 'Code';
	@override String closesIn({required Object time}) => 'Schließt in ${time}';
	@override String get codeExpired => 'Code abgelaufen';
	@override String get newCode => 'Neuer Code';
	@override String get send => 'Senden';
	@override String records({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: '${n} Eintrag',
		other: '${n} Einträge',
	);
	@override String sentTo({required Object name}) => 'Gesendet an ${name}';
	@override String get pressAddOnTv => 'Auf dem TV „Hinzufügen“ drücken';
	@override String get codeSource => 'Wird auf dem TV unter dem QR-Code angezeigt';
	@override String get connect => 'Verbinden';
	@override String wrongCode({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Falscher Code, noch ${n} Versuch',
		other: 'Falscher Code, noch ${n} Versuche',
	);
	@override String get codeExpiredHint => 'Code abgelaufen. Auf dem TV „Neuer Code“ drücken';
	@override String get pressNewCode => 'Auf dem TV „Neuer Code“ drücken';
	@override String get tvNotReached => 'TV nicht erreicht';
	@override String get scanAgain => 'Erneut scannen';
	@override String get tooLarge => 'Zu groß für die Übertragung';
	@override String get connectionLost => 'Verbindung unterbrochen. Erneut versuchen';
	@override String get unreadableData => 'Daten können nicht gelesen werden';
	@override String get closed => 'Verbindung geschlossen';
	@override String to({required Object name}) => 'An: ${name}';
	@override String from({required Object name}) => 'Von: ${name}';
	@override String receivingFrom({required Object name}) => 'Empfang von ${name}';
	@override String get receivingFromAnotherDevice => 'Empfang von einem anderen Gerät';
	@override String get tvName => 'TV';
	@override String get noNetwork => 'Keine Netzwerkverbindung';
	@override String get noNetworkHint => 'TV mit WLAN oder Ethernet verbinden';
	@override String sendingTo({required Object name}) => 'Senden an ${name}';
	@override String get sendingToAnotherDevice => 'Senden an ein anderes Gerät';
}

// Path: scanner
class _Translations$scanner$de extends Translations$scanner$en {
	_Translations$scanner$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'QR-Code scannen';
	@override String get notGlitchCode => 'Kein ${_root.appName}-Code';
	@override String get connecting => 'Verbinde';
}

// Path: onboarding
class _Translations$onboarding$de extends Translations$onboarding$en {
	_Translations$onboarding$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override late final _Translations$onboarding$addServers$de addServers = _Translations$onboarding$addServers$de._(_root);
	@override String get changeLater => 'Kann später in den Einstellungen geändert werden';
	@override late final _Translations$onboarding$homeStyle$de homeStyle = _Translations$onboarding$homeStyle$de._(_root);
	@override late final _Translations$onboarding$mode$de mode = _Translations$onboarding$mode$de._(_root);
	@override String get otherWays => 'Weitere Möglichkeiten';
	@override late final _Translations$onboarding$vpnDisclosure$de vpnDisclosure = _Translations$onboarding$vpnDisclosure$de._(_root);
	@override late final _Translations$onboarding$notifications$de notifications = _Translations$onboarding$notifications$de._(_root);
}

// Path: vpnConsent
class _Translations$vpnConsent$de extends Translations$vpnConsent$en {
	_Translations$vpnConsent$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get alwaysOnElsewhere => 'Eine andere App ist als durchgehend aktives VPN festgelegt';
	@override String get vpnSettings => 'VPN-Einstellungen';
	@override String get taken => 'Eine andere VPN-App hat die Verbindung übernommen';
}

// Path: batteryRequest
class _Translations$batteryRequest$de extends Translations$batteryRequest$en {
	_Translations$batteryRequest$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get stoppedBySystem => 'Das System hat das VPN im Hintergrund beendet';
}

// Path: linkWarning
class _Translations$linkWarning$de extends Translations$linkWarning$en {
	_Translations$linkWarning$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Link öffnen?';
	@override String get line => 'Das ist kein ${_root.appName}-Link. Öffnen auf eigene Gefahr.';
	@override String get open => 'Öffnen';
}

// Path: appUpdate
class _Translations$appUpdate$de extends Translations$appUpdate$en {
	_Translations$appUpdate$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String title({required Object version}) => '${_root.appName} ${version}';
	@override String get installed => 'Installiert';
	@override String get securityNote => 'Diese Version behebt eine Sicherheitslücke.';
	@override String get later => 'Später';
	@override String get update => 'Aktualisieren';
	@override late final _Translations$appUpdate$opens$de opens = _Translations$appUpdate$opens$de._(_root);
	@override String get install => 'Installieren';
	@override String get disconnects => 'Das VPN trennt sich während der Installation und verbindet sich danach selbst wieder.';
	@override String get stopsDuringInstall => 'Das VPN stoppt während der Installation. Zum Verbinden die App öffnen.';
	@override String get connectsAfterInstall => 'Das VPN verbindet sich nach der Installation selbst.';
	@override String get autostartPath => 'Optionen › Verbindung › Automatisch starten';
	@override late final _Translations$appUpdate$failed$de failed = _Translations$appUpdate$failed$de._(_root);
	@override String get tryAgain => 'Erneut versuchen';
	@override String get openRelease => 'Release öffnen';
	@override late final _Translations$appUpdate$allow$de allow = _Translations$appUpdate$allow$de._(_root);
	@override String get openSettings => 'Einstellungen öffnen';
	@override late final _Translations$appUpdate$tvAllow$de tvAllow = _Translations$appUpdate$tvAllow$de._(_root);
}

// Path: connectionInfo.address
class _Translations$connectionInfo$address$de extends Translations$connectionInfo$address$en {
	_Translations$connectionInfo$address$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get pending => 'Noch nicht gemeldet';
	@override String get disabled => 'Für diese Sitzung deaktiviert';
	@override String get failed => 'Konnte nicht ermittelt werden';
	@override String get absent => 'Nicht verfügbar';
}

// Path: connectionInfo.live
class _Translations$connectionInfo$live$de extends Translations$connectionInfo$live$en {
	_Translations$connectionInfo$live$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String balancing({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Verteilt auf ${n} Server',
		other: 'Verteilt auf ${n} Server',
	);
}

// Path: connectionInfo.state
class _Translations$connectionInfo$state$de extends Translations$connectionInfo$state$en {
	_Translations$connectionInfo$state$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get connected => 'Verbunden';
	@override String get connecting => 'Verbinde';
	@override String get tunnelGone => 'VPN aus, verbinde';
	@override String get reconnecting => 'Verbinde erneut';
	@override String get disconnecting => 'Trenne';
	@override String get disconnected => 'Getrennt';
	@override String get error => 'Fehler';
}

// Path: logs.levels
class _Translations$logs$levels$de extends Translations$logs$levels$en {
	_Translations$logs$levels$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get off => 'Aus';
	@override String get errors => 'Error';
	@override String get info => 'Info';
	@override String get debug => 'Debug';
}

// Path: home.exit
class _Translations$home$exit$de extends Translations$home$exit$en {
	_Translations$home$exit$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => '${_root.appName} beenden?';
	@override String get body => 'Das VPN bleibt aktiv.';
	@override String get verb => 'Beenden';
}

// Path: home.empty
class _Translations$home$empty$de extends Translations$home$empty$en {
	_Translations$home$empty$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Keine Server';
	@override String get description => 'VPN-Abo oder eigene Konfiguration hinzufügen';
	@override String get action => 'Konfiguration hinzufügen';
}

// Path: home.confirmDelete
class _Translations$home$confirmDelete$de extends Translations$home$confirmDelete$en {
	_Translations$home$confirmDelete$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get providerTitle => 'Anbieter löschen?';
	@override String get providerBody => 'Seine Server und die Routing-Gruppe werden ebenfalls gelöscht.';
	@override String get providerInUseBody => 'Das VPN wird getrennt. Server und Regeln des Anbieters werden gelöscht';
	@override String get serverInUseBody => 'Das VPN wird getrennt';
	@override String get providerInUseKillSwitchBody => 'Das VPN wird getrennt, der Kill Switch blockiert das Internet. Server und Regeln des Anbieters werden gelöscht';
	@override String get serverInUseKillSwitchBody => 'Das VPN wird getrennt, der Kill Switch blockiert das Internet';
	@override String get providerInUseProxyBody => 'Der Proxy wird getrennt. Server und Regeln des Anbieters werden gelöscht';
	@override String get serverInUseProxyBody => 'Der Proxy wird getrennt';
	@override String get serverTitle => 'Server löschen?';
}

// Path: home.deleteServer
class _Translations$home$deleteServer$de extends Translations$home$deleteServer$en {
	_Translations$home$deleteServer$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get message => 'Server gelöscht';
	@override String get undo => 'Rückgängig';
}

// Path: home.status
class _Translations$home$status$de extends Translations$home$status$en {
	_Translations$home$status$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get notConnected => 'Nicht verbunden';
	@override String get noServer => 'Kein Server';
	@override String get collecting => 'Informationen werden gesammelt';
	@override String get switching => 'Wechsel';
	@override String switchingTo({required Object server}) => 'Wechsel zu ${server}';
	@override String get waitingForNetwork => 'Warten auf Netzwerk';
}

// Path: home.action
class _Translations$home$action$de extends Translations$home$action$en {
	_Translations$home$action$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get changeServer => 'Server wechseln';
	@override String get changePort => 'Port ändern';
	@override String get vpnMode => 'VPN-Modus';
	@override String get proxyMode => 'Proxy-Modus';
	@override String get connect => 'Verbinden';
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
	@override String serverUnavailable({required Object status}) => 'Server nicht erreichbar (${status})';
	@override String tooManyRequests({required Object status}) => 'Zu viele Anfragen (${status})';
	@override String get timeout => 'Zeitüberschreitung';
	@override String get tls => 'TLS-Handshake fehlgeschlagen';
	@override String notFound({required Object status}) => 'Nicht gefunden (${status})';
	@override String rejected({required Object status}) => 'Vom Anbieter abgelehnt (${status})';
	@override String get other => 'Konnte nicht geladen werden';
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

// Path: editConfig.discard
class _Translations$editConfig$discard$de extends Translations$editConfig$discard$en {
	_Translations$editConfig$discard$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Änderungen verwerfen?';
	@override String get body => 'Der Server behält seine Konfiguration.';
	@override String get verb => 'Verwerfen';
}

// Path: subscription.expiresIn
class _Translations$subscription$expiresIn$de extends Translations$subscription$expiresIn$en {
	_Translations$subscription$expiresIn$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String days({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Läuft in ${n} Tag ab',
		other: 'Läuft in ${n} Tagen ab',
	);
	@override String hours({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Läuft in ${n} Stunde ab',
		other: 'Läuft in ${n} Stunden ab',
	);
	@override String minutes({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Läuft in ${n} Minute ab',
		other: 'Läuft in ${n} Minuten ab',
	);
}

// Path: subscription.noServers
class _Translations$subscription$noServers$de extends Translations$subscription$noServers$en {
	_Translations$subscription$noServers$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get unreachable => 'Adresse nicht erreichbar';
	@override String hostTimedOut({required Object host}) => '${host}, Zeitüberschreitung';
	@override String get deviceLimit => 'Gerätelimit erreicht';
	@override String get expired => 'Abo abgelaufen';
	@override String get trafficUsed => 'Traffic aufgebraucht';
	@override String resets({required Object date}) => 'Reset am ${date}';
	@override String get noSubscription => 'Unter diesem Link gibt es kein Abo';
	@override String get tooLarge => 'Abonnement zu groß';
	@override String get insecureRedirect => 'Link führt zu unsicherem http';
	@override String get unsupportedFormat => 'Falsches Serverformat';
	@override String get killSwitch => 'Kill Switch blockiert Download';
	@override String get connectOrTurnOff => 'Verbinden oder Kill Switch ausschalten';
	@override String get restartComputer => 'Computer neu starten';
	@override late final _Translations$subscription$noServers$letThrough$de letThrough = _Translations$subscription$noServers$letThrough$de._(_root);
}

// Path: subscription.bypassKillSwitch
class _Translations$subscription$bypassKillSwitch$de extends Translations$subscription$bypassKillSwitch$en {
	_Translations$subscription$bypassKillSwitch$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String update({required Object name}) => '„${name}“ am Kill Switch vorbei aktualisieren?';
	@override String get updateAll => 'Alle Abos am Kill Switch vorbei aktualisieren?';
	@override String get add => 'Abo am Kill Switch vorbei hinzufügen?';
	@override String request({required Object host}) => 'Die Anfrage an ${host} läuft ohne VPN.';
	@override String requestUnencrypted({required Object host}) => 'Die Anfrage an ${host} läuft ohne VPN und Verschlüsselung.';
	@override String get requests => 'Die Anfragen an die Anbieter laufen ohne VPN.';
	@override String get requestsPartlyUnencrypted => 'Die Anfragen an die Anbieter laufen ohne VPN, nicht alle verschlüsselt.';
	@override String connectToUpdate({required Object request}) => '${request} Zum Aktualisieren über das VPN zuerst verbinden.';
	@override String connectToLoad({required Object request}) => '${request} Zum Laden über das VPN zuerst verbinden.';
}

// Path: serverSelection.serverMenu
class _Translations$serverSelection$serverMenu$de extends Translations$serverSelection$serverMenu$en {
	_Translations$serverSelection$serverMenu$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get addFavourite => 'Zu Favoriten hinzufügen';
	@override String get removeFavourite => 'Aus Favoriten entfernen';
	@override String get checkPing => 'Ping messen';
	@override String get editConfig => 'Konfiguration bearbeiten';
}

// Path: serverSelection.search
class _Translations$serverSelection$search$de extends Translations$serverSelection$search$en {
	_Translations$serverSelection$search$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get all => 'Nach Name, Protokoll oder Land suchen';
	@override String get allServers => 'Alle Server durchsuchen';
	@override String inProvider({required Object provider}) => 'In ${provider} suchen';
}

// Path: serverSelection.auto
class _Translations$serverSelection$auto$de extends Translations$serverSelection$auto$en {
	_Translations$serverSelection$auto$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Auto';
	@override String get chip => 'Automatisch';
	@override String get allProviders => 'Alle Anbieter';
}

// Path: serverSelection.meta
class _Translations$serverSelection$meta$de extends Translations$serverSelection$meta$en {
	_Translations$serverSelection$meta$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get paymentRequired => 'Zahlung erforderlich';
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
	@override String get config => 'Konfiguration';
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
	@override String get unparseable => 'Die heruntergeladene Datei ist keine gültige Geo-Datenbank';
}

// Path: settings.reduceMotion
class _Translations$settings$reduceMotion$de extends Translations$settings$reduceMotion$en {
	_Translations$settings$reduceMotion$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Bewegung reduzieren';
	@override String get description => 'Logo und Verbindungsschaltfläche statisch';
}

// Path: settings.homeStyle
class _Translations$settings$homeStyle$de extends Translations$settings$homeStyle$en {
	_Translations$settings$homeStyle$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Startseiten-Stil';
	@override String get button => 'Schaltfläche';
	@override String get list => 'Liste';
	@override String get table => 'Tabelle';
}

// Path: settings.connectButton
class _Translations$settings$connectButton$de extends Translations$settings$connectButton$en {
	_Translations$settings$connectButton$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Verbindungsschaltfläche';
	@override String get glitchDog => 'Glitch Dog';
	@override String get powerComet => 'Power Comet';
}

// Path: settings.advancedSettings
class _Translations$settings$advancedSettings$de extends Translations$settings$advancedSettings$en {
	_Translations$settings$advancedSettings$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Erweiterte Einstellungen';
	@override String get description => 'Routing, DNS und Verbindung im Detail';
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
	@override String get dark => 'Dunkel';
	@override String get lightNeutral => 'Hell Neutral';
	@override String get lightRose => 'Hell Rosé';
	@override String get lightCyan => 'Hell Cyan';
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
	@override String get description => 'Lässt Anbieter Gerätelimits durchsetzen';
	@override late final _Translations$settings$hwid$change$de change = _Translations$settings$hwid$change$de._(_root);
	@override late final _Translations$settings$hwid$turnOff$de turnOff = _Translations$settings$hwid$turnOff$de._(_root);
}

// Path: settings.routing
class _Translations$settings$routing$de extends Translations$settings$routing$en {
	_Translations$settings$routing$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Routing';
	@override late final _Translations$settings$routing$catchAll$de catchAll = _Translations$settings$routing$catchAll$de._(_root);
	@override String get userRules => 'Meine Regeln';
	@override String get providerRules => 'Anbieterregeln';
	@override String get rulesLabel => 'Regeln';
	@override String get noRules => 'Keine Regeln';
	@override String get noRulesAllDirect => 'Keine Regeln, alles direkt';
	@override String get addRule => 'Regel hinzufügen';
	@override String get openRule => 'Regel öffnen';
	@override late final _Translations$settings$routing$invalid$de invalid = _Translations$settings$routing$invalid$de._(_root);
	@override late final _Translations$settings$routing$ruleKind$de ruleKind = _Translations$settings$routing$ruleKind$de._(_root);
	@override late final _Translations$settings$routing$ruleOutcome$de ruleOutcome = _Translations$settings$routing$ruleOutcome$de._(_root);
	@override late final _Translations$settings$routing$appPicker$de appPicker = _Translations$settings$routing$appPicker$de._(_root);
	@override String get entityHint => 'Wert';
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
	@override String get chooseApps => 'Apps auswählen';
	@override String get chooseProcesses => 'Prozesse auswählen';
	@override late final _Translations$settings$routing$mode$de mode = _Translations$settings$routing$mode$de._(_root);
	@override late final _Translations$settings$routing$list$de list = _Translations$settings$routing$list$de._(_root);
	@override late final _Translations$settings$routing$outcome$de outcome = _Translations$settings$routing$outcome$de._(_root);
	@override late final _Translations$settings$routing$route$de route = _Translations$settings$routing$route$de._(_root);
	@override late final _Translations$settings$routing$entryKind$de entryKind = _Translations$settings$routing$entryKind$de._(_root);
	@override late final _Translations$settings$routing$entryStatus$de entryStatus = _Translations$settings$routing$entryStatus$de._(_root);
	@override late final _Translations$settings$routing$entryLeftOut$de entryLeftOut = _Translations$settings$routing$entryLeftOut$de._(_root);
	@override String moreRules({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: '${n} weitere Regel im erweiterten Modus',
		other: '${n} weitere Regeln im erweiterten Modus',
	);
	@override String namedInTable({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: '${n} Regel mit Server steht in „Tabelle“',
		other: '${n} Regeln mit Server stehen in „Tabelle“',
	);
	@override String get adsPreset => 'Werbung und Tracker';
	@override String get ownServers => 'Nur seine Server';
	@override late final _Translations$settings$routing$outOfForce$de outOfForce = _Translations$settings$routing$outOfForce$de._(_root);
	@override String get priority => 'Priorität';
	@override String removed({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Regel entfernt',
		other: '${n} Regeln entfernt',
	);
	@override String get splitTunneling => 'Split-Tunneling';
	@override String appCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: '${n} App',
		other: '${n} Apps',
	);
	@override late final _Translations$settings$routing$wizard$de wizard = _Translations$settings$routing$wizard$de._(_root);
	@override late final _Translations$settings$routing$form$de form = _Translations$settings$routing$form$de._(_root);
	@override String selected({required Object count}) => '${count} ausgewählt';
	@override late final _Translations$settings$routing$filter$de filter = _Translations$settings$routing$filter$de._(_root);
}

// Path: settings.dns
class _Translations$settings$dns$de extends Translations$settings$dns$en {
	_Translations$settings$dns$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get serverPlaceholder => '1.1.1.1';
	@override String get serverFormats => 'Unterstützte Formate: ip (Port optional), https://, quic://, tls://, tcp://';
}

// Path: settings.disableIpv6
class _Translations$settings$disableIpv6$de extends Translations$settings$disableIpv6$en {
	_Translations$settings$disableIpv6$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'IPv6 deaktivieren';
	@override String get description => 'Verhindert IPv6-Lecks';
}

// Path: settings.disableUdp
class _Translations$settings$disableUdp$de extends Translations$settings$disableUdp$en {
	_Translations$settings$disableUdp$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'UDP deaktivieren';
	@override String get warning => 'QUIC, DoH und WebRTC funktionieren nicht mehr';
}

// Path: settings.tlsFingerprint
class _Translations$settings$tlsFingerprint$de extends Translations$settings$tlsFingerprint$en {
	_Translations$settings$tlsFingerprint$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'TLS-Fingerabdruck';
	@override String get description => 'Ersetzt den Fingerabdruck des Servers';
	@override String get fromServer => 'Vom Server';
}

// Path: settings.pingAddress
class _Translations$settings$pingAddress$de extends Translations$settings$pingAddress$en {
	_Translations$settings$pingAddress$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ping-Adresse';
	@override String get description => 'Auch für die Verbindungsprüfung';
	@override String get kDefault => 'Standard';
	@override String get custom => 'Benutzerdefiniert';
}

// Path: settings.autostart
class _Translations$settings$autostart$de extends Translations$settings$autostart$en {
	_Translations$settings$autostart$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Automatisch starten';
	@override String get description => 'Startet mit dem Gerät';
	@override late final _Translations$settings$autostart$vpnAccess$de vpnAccess = _Translations$settings$autostart$vpnAccess$de._(_root);
	@override late final _Translations$settings$autostart$batteryUsage$de batteryUsage = _Translations$settings$autostart$batteryUsage$de._(_root);
	@override String get xiaomiAutostart => 'Autostart';
	@override String get unreadable => 'Nicht prüfbar';
	@override String get on => 'An';
	@override String get off => 'Aus';
}

// Path: settings.tab
class _Translations$settings$tab$de extends Translations$settings$tab$en {
	_Translations$settings$tab$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get general => 'Allgemein';
	@override String get connection => 'Verbindung';
	@override String get about => 'Über';
}

// Path: settings.engine
class _Translations$settings$engine$de extends Translations$settings$engine$en {
	_Translations$settings$engine$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Engine';
	@override String get auto => 'AUTO';
	@override String get unavailable => 'Nicht in diesem Build';
}

// Path: settings.mimic
class _Translations$settings$mimic$de extends Translations$settings$mimic$en {
	_Translations$settings$mimic$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Als App tarnen';
	@override String get description => 'Name und Symbol auf dem Startbildschirm';
	@override String get weather => 'Fast Weather';
	@override String get camera => 'Easy Cam';
	@override String get glitch => _root.appName;
	@override late final _Translations$settings$mimic$confirm$de confirm = _Translations$settings$mimic$confirm$de._(_root);
}

// Path: settings.updates
class _Translations$settings$updates$de extends Translations$settings$updates$en {
	_Translations$settings$updates$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Updates herunterladen';
	@override String get description => 'Abos und Geo-Dateien';
	@override String get direct => 'Direkt';
	@override String get proxy => 'Über meinen Proxy';
	@override String get server => 'Über einen Server';
	@override String providerReset({required Object provider}) => 'Updates laufen jetzt über ${provider} Auto';
	@override String get ownReset => 'Updates laufen jetzt direkt';
	@override String get proxyInvalid => 'Keine Proxy-Adresse';
}

// Path: settings.about
class _Translations$settings$about$de extends Translations$settings$about$en {
	_Translations$settings$about$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get core => 'Kern';
	@override String get support => 'Support';
	@override String get collectDiagnostics => 'Diagnose sammeln';
	@override String get telegramGroup => 'Telegram-Gruppe';
	@override late final _Translations$settings$about$licences$de licences = _Translations$settings$about$licences$de._(_root);
	@override late final _Translations$settings$about$update$de update = _Translations$settings$about$update$de._(_root);
}

// Path: settings.killSwitch
class _Translations$settings$killSwitch$de extends Translations$settings$killSwitch$en {
	_Translations$settings$killSwitch$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kill Switch';
	@override String get description => 'In den Android-VPN-Einstellungen festgelegt';
	@override String get on => 'An';
	@override String get off => 'Aus';
	@override String get windowsDescription => 'Kein Internet, solange das VPN aus ist';
	@override String get unavailable => 'Der VPN-Dienst läuft nicht';
	@override String get needsRestart => 'Der VPN-Dienst muss neu gestartet werden';
	@override String get serviceNotAutomatic => 'Der VPN-Dienst startet nicht automatisch';
	@override late final _Translations$settings$killSwitch$confirm$de confirm = _Translations$settings$killSwitch$confirm$de._(_root);
	@override late final _Translations$settings$killSwitch$launchOff$de launchOff = _Translations$settings$killSwitch$launchOff$de._(_root);
	@override String get connectFirst => 'Kill Switch ist aktiv. Zuerst verbinden.';
	@override late final _Translations$settings$killSwitch$keep$de keep = _Translations$settings$killSwitch$keep$de._(_root);
	@override String get notKept => 'Kill Switch ist aus. Nicht beibehalten.';
}

// Path: settings.notifications
class _Translations$settings$notifications$de extends Translations$settings$notifications$en {
	_Translations$settings$notifications$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String announcementsOn({required Object on, required Object total}) => '${on} von ${total} an';
	@override String get off => 'Aus';
	@override String get testVersions => 'Testversionen';
	@override String get systemSection => 'Systembenachrichtigungen';
	@override String get sound => 'Mit Ton';
	@override String get silent => 'Stumm';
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

// Path: diagnostics.failure
class _Translations$diagnostics$failure$de extends Translations$diagnostics$failure$en {
	_Translations$diagnostics$failure$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get refused => 'Verbindung abgelehnt';
	@override String get unreachable => 'Nicht erreichbar';
	@override String get tlsHandshake => 'TLS-Handshake fehlgeschlagen';
	@override String get nameNotResolved => 'DNS-Auflösung fehlgeschlagen';
	@override String get closed => 'Verbindung geschlossen';
	@override String get notCarried => 'Protokoll nicht unterstützt';
	@override String get engineRefused => 'Engine hat abgelehnt';
	@override String get other => 'Verbindung fehlgeschlagen';
}

// Path: diagnostics.discard
class _Translations$diagnostics$discard$de extends Translations$diagnostics$discard$en {
	_Translations$diagnostics$discard$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Bericht verwerfen?';
	@override String get body => 'Er ist noch nicht gespeichert oder geteilt.';
	@override String get verb => 'Verwerfen';
}

// Path: tray.status
class _Translations$tray$status$de extends Translations$tray$status$en {
	_Translations$tray$status$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get notConnected => 'Nicht verbunden';
	@override String connecting({required Object server}) => 'Verbindung mit ${server} wird hergestellt…';
	@override String switching({required Object server}) => 'Wechsel zu ${server}';
	@override String connected({required Object server}) => 'Verbunden mit ${server}';
	@override String get failed => 'Verbindung fehlgeschlagen';
}

// Path: tray.firstClose
class _Translations$tray$firstClose$de extends Translations$tray$firstClose$en {
	_Translations$tray$firstClose$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Läuft weiter im Infobereich';
	@override String get body => 'Zum Beenden das Menü des Infobereichssymbols verwenden.';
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

// Path: notificationCentre.time
class _Translations$notificationCentre$time$de extends Translations$notificationCentre$time$en {
	_Translations$notificationCentre$time$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get now => 'Gerade eben';
	@override String minutes({required Object n}) => 'vor ${n} Min.';
	@override String hours({required Object n}) => 'vor ${n} Std.';
	@override String days({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'vor ${n} Tag',
		other: 'vor ${n} Tagen',
	);
	@override String get yesterday => 'Gestern';
}

// Path: notificationCentre.group
class _Translations$notificationCentre$group$de extends Translations$notificationCentre$group$en {
	_Translations$notificationCentre$group$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get today => 'Heute';
	@override String get thisWeek => 'Diese Woche';
}

// Path: notificationCentre.kind
class _Translations$notificationCentre$kind$de extends Translations$notificationCentre$kind$en {
	_Translations$notificationCentre$kind$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override late final _Translations$notificationCentre$kind$version$de version = _Translations$notificationCentre$kind$version$de._(_root);
	@override late final _Translations$notificationCentre$kind$security$de security = _Translations$notificationCentre$kind$security$de._(_root);
	@override late final _Translations$notificationCentre$kind$refused$de refused = _Translations$notificationCentre$kind$refused$de._(_root);
}

// Path: subscriptionDetails.section
class _Translations$subscriptionDetails$section$de extends Translations$subscriptionDetails$section$en {
	_Translations$subscriptionDetails$section$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get subscription => 'Abo';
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
	@override String get throughVpn => 'Über das VPN';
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
	@override String get sni => 'SNI';
	@override String get path => 'Pfad';
}

// Path: hotspot.state
class _Translations$hotspot$state$de extends Translations$hotspot$state$en {
	_Translations$hotspot$state$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get running => 'Läuft';
	@override String get runningNoInternet => 'Läuft ohne Internet';
	@override String get runningNoVpn => 'Läuft ohne VPN';
	@override String get starting => 'Wird gestartet…';
	@override String get failed => 'Start fehlgeschlagen';
	@override String failedWith({required Object reason}) => 'Start fehlgeschlagen: ${reason}';
}

// Path: hotspot.reason
class _Translations$hotspot$reason$de extends Translations$hotspot$reason$en {
	_Translations$hotspot$reason$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get wifiOff => 'WLAN ist aus';
	@override String get busy => 'WLAN-Adapter ist belegt';
	@override String get noAdapter => 'Kein WLAN-Adapter';
	@override String get noConnection => 'Keine Internetverbindung';
	@override String get cannotHost => 'Adapter kann keinen Hotspot hosten';
	@override String get bandUnavailable => 'Band neben dem aktuellen WLAN nicht verfügbar';
	@override String get sharingBroken => 'Windows-Freigabedienst defekt';
	@override String get serviceUnavailable => 'VPN-Dienst antwortet nicht';
	@override String get needsAdmin => 'Administratorrechte erforderlich';
}

// Path: hotspot.unavailable
class _Translations$hotspot$unavailable$de extends Translations$hotspot$unavailable$en {
	_Translations$hotspot$unavailable$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get noAdapter => 'Kein WLAN-Adapter';
	@override String get hardware => 'Vom WLAN-Adapter nicht unterstützt';
	@override String get noConnection => 'Keine Internetverbindung';
}

// Path: proxy.mode
class _Translations$proxy$mode$de extends Translations$proxy$mode$en {
	_Translations$proxy$mode$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Verbindungsmodus';
	@override String get vpn => 'VPN';
	@override String get proxy => 'Proxy';
	@override String get systemProxy => 'Systemproxy';
}

// Path: proxy.warning
class _Translations$proxy$warning$de extends Translations$proxy$warning$en {
	_Translations$proxy$warning$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get blockWithoutVpn => '„Verbindungen ohne VPN blockieren“ ist aktiv';
	@override String get killSwitch => 'Der Kill Switch blockiert den Proxy';
}

// Path: proxy.port
class _Translations$proxy$port$de extends Translations$proxy$port$en {
	_Translations$proxy$port$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get inUse => 'Port von anderer App belegt';
	@override String get range => '1024 bis 65535';
}

// Path: proxy.disableAuth
class _Translations$proxy$disableAuth$de extends Translations$proxy$disableAuth$en {
	_Translations$proxy$disableAuth$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Authentifizierung deaktivieren?';
	@override String get body => 'Jede App auf diesem Gerät kann den Proxy verwenden.';
}

// Path: onboarding.addServers
class _Translations$onboarding$addServers$de extends Translations$onboarding$addServers$en {
	_Translations$onboarding$addServers$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Server hinzufügen';
	@override String get pasteLink => 'Link oder Konfiguration einfügen';
	@override String get scanDescription => 'Von einem Anbieter oder anderem Gerät';
}

// Path: onboarding.homeStyle
class _Translations$onboarding$homeStyle$de extends Translations$onboarding$homeStyle$en {
	_Translations$onboarding$homeStyle$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get captionButton => 'Große Verbindungsschaltfläche';
	@override String get captionList => 'Server auf der Startseite';
	@override String get captionTable => 'Server in einer Tabelle';
}

// Path: onboarding.mode
class _Translations$onboarding$mode$de extends Translations$onboarding$mode$en {
	_Translations$onboarding$mode$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Einstellungsmodus';
	@override String get standard => 'Standard';
	@override String get standardDescription => 'Verbinden und Server wählen';
	@override String get advanced => 'Erweitert';
}

// Path: onboarding.vpnDisclosure
class _Translations$onboarding$vpnDisclosure$de extends Translations$onboarding$vpnDisclosure$en {
	_Translations$onboarding$vpnDisclosure$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'VPN-Verbindung';
	@override String get line => '${_root.appName} verbindet sich über den VPN-Dienst von Android.';
	@override String get routeTitle => 'Daten laufen über den gewählten Server';
	@override String get routeDescription => 'Welcher Datenverkehr es ist, bestimmen die Routing-Regeln.';
	@override String get telemetryTitle => 'Keine Telemetrie';
	@override String get telemetryDescription => '${_root.appName} sendet keinerlei Nutzerdaten. Wer den Server betreibt, sieht den Datenverkehr, den er überträgt.';
	@override String get next => 'Als Nächstes fragt Android, ob die Verbindung erlaubt werden soll.';
	@override String get killSwitchLine => '${_root.appName} verbindet sich über den VPN-Dienst von Android. Der Kill Switch funktioniert nur für Apps, die diesen Dienst nutzen dürfen.';
	@override String get killSwitchNext => 'Als Nächstes fragt Android, ob die Verbindung erlaubt werden soll, dann öffnen sich die VPN-Einstellungen.';
}

// Path: onboarding.notifications
class _Translations$onboarding$notifications$de extends Translations$onboarding$notifications$en {
	_Translations$onboarding$notifications$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Benachrichtigungen';
	@override String get line => 'Verbindungsstatus, Ankündigungen und App-Updates.';
	@override String get next => 'Als Nächstes fragt Android, ob Benachrichtigungen erlaubt werden sollen.';
	@override String get dontAskAgain => 'Nicht mehr fragen';
}

// Path: appUpdate.opens
class _Translations$appUpdate$opens$de extends Translations$appUpdate$opens$en {
	_Translations$appUpdate$opens$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get play => 'Öffnet Google Play.';
	@override String get release => 'Öffnet das Release auf GitHub.';
	@override String download({required Object size}) => 'Lädt ${size} MB herunter, danach bietet Android die Installation an.';
}

// Path: appUpdate.failed
class _Translations$appUpdate$failed$de extends Translations$appUpdate$failed$en {
	_Translations$appUpdate$failed$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get network => 'Keine Verbindung. Der Download wurde abgebrochen.';
	@override String get damaged => 'Die Datei war beschädigt und wurde gelöscht.';
	@override String get refused => 'Android hat das Update nicht installiert.';
}

// Path: appUpdate.allow
class _Translations$appUpdate$allow$de extends Translations$appUpdate$allow$en {
	_Translations$appUpdate$allow$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Installationen aus ${_root.appName} erlauben';
	@override String get line => 'Android fragt einmal nach. „Dieser Quelle vertrauen“ aktivieren, dann zurückkehren.';
}

// Path: appUpdate.tvAllow
class _Translations$appUpdate$tvAllow$de extends Translations$appUpdate$tvAllow$en {
	_Translations$appUpdate$tvAllow$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get line => 'Android installiert Updates nur aus erlaubten Apps.';
	@override String get steps => 'Einstellungen öffnen, ${_root.appName} aktivieren und Zurück drücken.';
	@override String get where => 'Falls sich die Einstellungen nicht öffnen';
	@override String get path => 'Einstellungen › Geräteeinstellungen › Sicherheit & Einschränkungen › Unbekannte Herkunft';
}

// Path: subscription.noServers.letThrough
class _Translations$subscription$noServers$letThrough$de extends Translations$subscription$noServers$letThrough$en {
	_Translations$subscription$noServers$letThrough$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get notLetThrough => 'Kill Switch hat den Download blockiert';
	@override String get interrupted => 'Download abgebrochen';
}

// Path: settings.hwid.change
class _Translations$settings$hwid$change$de extends Translations$settings$hwid$change$en {
	_Translations$settings$hwid$change$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'HWID ändern';
	@override late final _Translations$settings$hwid$change$confirm$de confirm = _Translations$settings$hwid$change$confirm$de._(_root);
}

// Path: settings.hwid.turnOff
class _Translations$settings$hwid$turnOff$de extends Translations$settings$hwid$turnOff$en {
	_Translations$settings$hwid$turnOff$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'HWID-Übermittlung deaktivieren?';
	@override String get body => 'Anbieter mit Gerätelimit senden dann einen Hinweis statt der Server.';
}

// Path: settings.routing.catchAll
class _Translations$settings$routing$catchAll$de extends Translations$settings$routing$catchAll$en {
	_Translations$settings$routing$catchAll$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Standardregel';
	@override String get description => 'Wohin der Datenverkehr geht, wenn keine Regel passt';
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
	@override String get domain => 'Keine Domain';
	@override String get ipAddress => 'Keine IP-Adresse';
	@override String get dnsServer => 'Keine DNS-Server-Adresse';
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
	@override String get route => 'Server';
}

// Path: settings.routing.appPicker
class _Translations$settings$routing$appPicker$de extends Translations$settings$routing$appPicker$en {
	_Translations$settings$routing$appPicker$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get search => 'Suchen';
	@override String get hideSystemApps => 'Systemapps ausblenden';
	@override String get installed => 'Installiert';
	@override String get running => 'Laufend';
	@override String useName({required Object name}) => '${name} verwenden';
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
	@override String unknownAction({required Object line}) => '„${line}“ ist keine Aktion';
	@override String malformed({required Object line}) => '„${line}“ ist keine gültige Regel';
	@override String appCannotBlock({required Object line}) => '„${line}“ ist eine App-Regel und kann Datenverkehr nicht blockieren';
}

// Path: settings.routing.geo
class _Translations$settings$routing$geo$de extends Translations$settings$routing$geo$en {
	_Translations$settings$routing$geo$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get geoip => 'Geoip.dat';
	@override String get geosite => 'Geosite.dat';
	@override String updated({required Object date}) => 'Aktualisiert ${date}';
	@override String get never => 'Noch nicht heruntergeladen';
	@override String get downloading => 'Wird heruntergeladen…';
	@override String get title => 'Geo-Dateien';
	@override String progress({required Object done, required Object total}) => '${done} MB / ${total} MB';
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
	@override String get selected => 'Ausgewählte Server';
	@override String get none => 'Keine Server';
	@override String get appliesToNone => 'Gilt für keine Server';
}

// Path: settings.routing.fakeIp
class _Translations$settings$routing$fakeIp$de extends Translations$settings$routing$fakeIp$en {
	_Translations$settings$routing$fakeIp$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'FakeIp aktivieren';
	@override String get description => 'Zeigt Domains im Routing-Inspektor';
	@override String get dnsLeak => 'DNS-Leck: Der Internetanbieter sieht, welche Websites die gewählten Apps aufrufen';
}

// Path: settings.routing.dns
class _Translations$settings$routing$dns$de extends Translations$settings$routing$dns$en {
	_Translations$settings$routing$dns$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'DNS';
	@override String get servers => 'DNS über das VPN';
	@override String get directServers => 'DNS am VPN vorbei';
	@override String get dotNote => 'DoT: nur Mihomo';
	@override late final _Translations$settings$routing$dns$hosts$de hosts = _Translations$settings$routing$dns$hosts$de._(_root);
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
	@override late final _Translations$settings$routing$dnsServer$outOfForce$de outOfForce = _Translations$settings$routing$dnsServer$outOfForce$de._(_root);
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
	@override String exportWithout({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Ohne ${n} Regel exportieren?',
		other: 'Ohne ${n} Regeln exportieren?',
	);
	@override String get notInFile => 'Regeln zu Servern, Auto und Ketten werden nicht in der Datei sein';
}

// Path: settings.routing.newGroup
class _Translations$settings$routing$newGroup$de extends Translations$settings$routing$newGroup$en {
	_Translations$settings$routing$newGroup$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name => 'Name';
	@override String get rules => 'Regeln';
	@override String get empty => 'Leer';
	@override String get fromGroup => 'Regeln aus anderer Gruppe kopieren';
	@override String get fromFile => 'Aus Datei importieren';
	@override String get fromLink => 'Über Link importieren';
	@override String get create => 'Erstellen';
	@override String get createdOff => 'Die Gruppe wird ausgeschaltet sein';
}

// Path: settings.routing.profile
class _Translations$settings$routing$profile$de extends Translations$settings$routing$profile$en {
	_Translations$settings$routing$profile$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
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

// Path: settings.routing.mode
class _Translations$settings$routing$mode$de extends Translations$settings$routing$mode$en {
	_Translations$settings$routing$mode$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Routing-Modus';
	@override String get proxy => 'Alles über das VPN';
	@override String get direct => 'Nur Ausgewähltes';
}

// Path: settings.routing.list
class _Translations$settings$routing$list$de extends Translations$settings$routing$list$en {
	_Translations$settings$routing$list$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get bypass => 'Am VPN vorbei';
	@override String get through => 'Über das VPN';
	@override String get block => 'Blockieren';
}

// Path: settings.routing.outcome
class _Translations$settings$routing$outcome$de extends Translations$settings$routing$outcome$en {
	_Translations$settings$routing$outcome$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get direct => 'Direkt';
	@override String get proxy => 'Proxy';
	@override String get block => 'Blockieren';
}

// Path: settings.routing.route
class _Translations$settings$routing$route$de extends Translations$settings$routing$route$en {
	_Translations$settings$routing$route$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Weiterleiten an';
	@override String get server => 'Server';
	@override String get chain => 'Kette';
	@override String get discardChain => 'Die Kette wird nicht gespeichert.';
	@override String get chooseServer => 'Server wählen';
	@override String get choose => 'Wählen';
	@override String get addServer => 'Server hinzufügen';
	@override String get inChain => 'Bereits in der Kette';
	@override String get exitNote => 'Der Datenverkehr läuft der Reihe nach durch die Server und tritt am letzten aus';
	@override String group({required Object provider}) => '${provider} Auto';
	@override late final _Translations$settings$routing$route$missing$de missing = _Translations$settings$routing$route$missing$de._(_root);
}

// Path: settings.routing.entryKind
class _Translations$settings$routing$entryKind$de extends Translations$settings$routing$entryKind$en {
	_Translations$settings$routing$entryKind$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get site => 'Website';
	@override String get app => 'App';
	@override String get country => 'Land';
	@override String get ip => 'IP-Adresse';
}

// Path: settings.routing.entryStatus
class _Translations$settings$routing$entryStatus$de extends Translations$settings$routing$entryStatus$en {
	_Translations$settings$routing$entryStatus$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get ipOnly => 'Nur IP';
	@override String overrides({required Object provider}) => 'Überschreibt die Regel von ${provider}';
	@override String progress({required Object done, required Object total}) => '${done} / ${total} MB';
}

// Path: settings.routing.entryLeftOut
class _Translations$settings$routing$entryLeftOut$de extends Translations$settings$routing$entryLeftOut$en {
	_Translations$settings$routing$entryLeftOut$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get android => 'Auf Android nicht unterstützt';
	@override String get proxy => 'Im Proxy-Modus nicht unterstützt';
	@override String engine({required Object engine}) => 'Von ${engine} nicht unterstützt';
	@override String chainEngine({required Object engine}) => 'Kette von ${engine} nicht unterstützt';
	@override String get geoMissing => 'Geo-Datei fehlt';
}

// Path: settings.routing.outOfForce
class _Translations$settings$routing$outOfForce$de extends Translations$settings$routing$outOfForce$en {
	_Translations$settings$routing$outOfForce$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get everyProviderAuto => 'Unter dem allgemeinen Auto nicht aktiv';
	@override String get chosenServers => 'Für die gewählten Server nicht aktiv';
	@override String get providerAuto => 'Auto dieses Anbieters';
}

// Path: settings.routing.wizard
class _Translations$settings$routing$wizard$de extends Translations$settings$routing$wizard$en {
	_Translations$settings$routing$wizard$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String step({required Object step, required Object steps}) => 'Schritt ${step} von ${steps}';
	@override String get domain => 'Domain';
	@override String get ipRange => 'IP-Adresse oder Bereich';
	@override String get appsNotBlocked => 'Apps können nicht blockiert werden';
	@override String addCount({required Object count}) => '${count} hinzufügen';
	@override String get browse => 'Durchsuchen…';
	@override String get ruleType => 'Regeltyp';
	@override late final _Translations$settings$routing$wizard$movesHere$de movesHere = _Translations$settings$routing$wizard$movesHere$de._(_root);
}

// Path: settings.routing.form
class _Translations$settings$routing$form$de extends Translations$settings$routing$form$en {
	_Translations$settings$routing$form$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get type => 'Typ';
	@override String get value => 'Wert';
	@override String get action => 'Aktion';
	@override String get editTitle => 'Regel bearbeiten';
}

// Path: settings.routing.filter
class _Translations$settings$routing$filter$de extends Translations$settings$routing$filter$en {
	_Translations$settings$routing$filter$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get all => 'Alle';
	@override String get errors => 'Fehler';
	@override String get unsupported => 'Nicht unterstützt';
}

// Path: settings.autostart.vpnAccess
class _Translations$settings$autostart$vpnAccess$de extends Translations$settings$autostart$vpnAccess$en {
	_Translations$settings$autostart$vpnAccess$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'VPN-Zugriff';
	@override String get allowed => 'Erlaubt';
	@override String get notAllowed => 'Nicht erlaubt';
}

// Path: settings.autostart.batteryUsage
class _Translations$settings$autostart$batteryUsage$de extends Translations$settings$autostart$batteryUsage$en {
	_Translations$settings$autostart$batteryUsage$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Akkunutzung';
	@override String get unrestricted => 'Uneingeschränkt';
	@override String get optimized => 'Optimiert';
	@override String get restricted => 'Eingeschränkt';
}

// Path: settings.mimic.confirm
class _Translations$settings$mimic$confirm$de extends Translations$settings$mimic$confirm$en {
	_Translations$settings$mimic$confirm$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String title({required Object identity}) => 'Zu ${identity} wechseln?';
	@override String get body => 'Die App wird geschlossen. Das VPN bleibt aktiv.';
	@override String get action => 'Wechseln';
	@override String get proxyBody => 'Die App wird geschlossen. Der Proxy bleibt aktiv.';
	@override String get offBody => 'Die App wird geschlossen.';
	@override String disclosure({required Object status}) => '${status} Android zeigt ${_root.appName} weiterhin in Benachrichtigungen und in der App-Liste an.';
}

// Path: settings.about.licences
class _Translations$settings$about$licences$de extends Translations$settings$about$licences$en {
	_Translations$settings$about$licences$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Open-Source-Lizenzen';
	@override String get backLabel => 'Lizenzen';
	@override String get note => 'Diese App steht als Ganzes unter der GPL-3.0';
	@override String get sourceCode => 'Quellcode';
	@override String get goModules => 'Go-Module';
	@override late final _Translations$settings$about$licences$groups$de groups = _Translations$settings$about$licences$groups$de._(_root);
}

// Path: settings.about.update
class _Translations$settings$about$update$de extends Translations$settings$about$update$en {
	_Translations$settings$about$update$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get checkNow => 'Prüfen';
	@override String get check => 'Nach Updates suchen';
	@override String get upToDate => 'Aktuell';
	@override String get checking => 'Wird geprüft…';
	@override String available({required Object version}) => '${version} verfügbar';
	@override String securityFix({required Object version}) => '${version} behebt eine Sicherheitslücke';
	@override String get whatsNew => 'Neuerungen';
	@override String get failed => 'GitHub nicht erreichbar';
	@override String get off => 'Automatische Prüfung aus';
}

// Path: settings.killSwitch.confirm
class _Translations$settings$killSwitch$confirm$de extends Translations$settings$killSwitch$confirm$en {
	_Translations$settings$killSwitch$confirm$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kill Switch aktivieren?';
	@override String get body => 'Apps erreichen das Internet nur über das VPN, auch nach dem Trennen oder Neustart. ${_root.appName} startet außerdem bei der Anmeldung. Falls die App sich nicht öffnet, im Startmenü nach Kill Switch suchen.';
	@override String get action => 'Aktivieren';
}

// Path: settings.killSwitch.launchOff
class _Translations$settings$killSwitch$launchOff$de extends Translations$settings$killSwitch$launchOff$en {
	_Translations$settings$killSwitch$launchOff$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kill Switch bleibt nach einem Neustart aktiv';
}

// Path: settings.killSwitch.keep
class _Translations$settings$killSwitch$keep$de extends Translations$settings$killSwitch$keep$en {
	_Translations$settings$killSwitch$keep$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kill Switch beibehalten?';
	@override String body({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Wird in ${n} Sekunde deaktiviert, wenn er nicht beibehalten wird.',
		other: 'Wird in ${n} Sekunden deaktiviert, wenn er nicht beibehalten wird.',
	);
	@override String get turnOff => 'Deaktivieren';
	@override String get keep => 'Beibehalten';
}

// Path: notificationCentre.kind.version
class _Translations$notificationCentre$kind$version$de extends Translations$notificationCentre$kind$version$en {
	_Translations$notificationCentre$kind$version$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Neue Version';
	@override String text({required Object version}) => '${_root.appName} ${version} ist verfügbar';
}

// Path: notificationCentre.kind.security
class _Translations$notificationCentre$kind$security$de extends Translations$notificationCentre$kind$security$en {
	_Translations$notificationCentre$kind$security$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sicherheitsupdate';
	@override String text({required Object version}) => '${_root.appName} ${version} behebt eine Sicherheitslücke';
}

// Path: notificationCentre.kind.refused
class _Translations$notificationCentre$kind$refused$de extends Translations$notificationCentre$kind$refused$en {
	_Translations$notificationCentre$kind$refused$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get text => 'Abo konnte nicht aktualisiert werden';
	@override String code({required Object code}) => 'HTTP ${code}';
}

// Path: settings.hwid.change.confirm
class _Translations$settings$hwid$change$confirm$de extends Translations$settings$hwid$change$confirm$en {
	_Translations$settings$hwid$change$confirm$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'HWID ändern?';
	@override String get body => 'Anbieter zählen ein weiteres Gerät. Ist das Gerätelimit erreicht, das alte im Anbieterkonto entfernen, um weiter Server zu erhalten.';
	@override String get action => 'Ändern';
}

// Path: settings.routing.dns.hosts
class _Translations$settings$routing$dns$hosts$de extends Translations$settings$routing$dns$hosts$en {
	_Translations$settings$routing$dns$hosts$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Eigene DNS-Einträge';
	@override String get add => 'Eintrag hinzufügen';
	@override String get removed => 'Eintrag entfernt';
}

// Path: settings.routing.dnsServer.outOfForce
class _Translations$settings$routing$dnsServer$outOfForce$de extends Translations$settings$routing$dnsServer$outOfForce$en {
	_Translations$settings$routing$dnsServer$outOfForce$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get everyProviderAuto => _root.settings.routing.outOfForce.everyProviderAuto;
	@override String get chosenServers => _root.settings.routing.outOfForce.chosenServers;
	@override String get instead => 'Statt des Anbieters';
}

// Path: settings.routing.route.missing
class _Translations$settings$routing$route$missing$de extends Translations$settings$routing$route$missing$en {
	_Translations$settings$routing$route$missing$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get server => 'Server nicht gefunden, Datenverkehr blockiert';
	@override String get chain => 'Server der Kette nicht gefunden, Datenverkehr blockiert';
}

// Path: settings.routing.wizard.movesHere
class _Translations$settings$routing$wizard$movesHere$de extends Translations$settings$routing$wizard$movesHere$en {
	_Translations$settings$routing$wizard$movesHere$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get bypass => 'Wird aus „Am VPN vorbei“ verschoben';
	@override String get through => 'Wird aus „Über das VPN“ verschoben';
	@override String get block => 'Wird aus „Blockieren“ verschoben';
}

// Path: settings.about.licences.groups
class _Translations$settings$about$licences$groups$de extends Translations$settings$about$licences$groups$en {
	_Translations$settings$about$licences$groups$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get app => 'App';
	@override String get core => 'Kern und Engines';
	@override String get fonts => 'Schriften und Symbole';
	@override String get packages => 'Flutter-Pakete';
}

/// The flat map containing all translations for locale <de>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsDe {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'appName' => 'Glitch',
			'navigation.home' => 'Start',
			'navigation.info' => 'Info',
			'navigation.settings' => 'Optionen',
			'common.cancel' => 'Abbrechen',
			'common.add' => 'Hinzufügen',
			'common.edit' => 'Bearbeiten',
			'common.done' => 'Fertig',
			'common.save' => 'Speichern',
			'common.delete' => 'Löschen',
			'common.undo' => 'Rückgängig',
			'common.refresh' => 'Aktualisieren',
			'common.search' => 'Suchen',
			'common.fold' => 'Einklappen',
			'common.unfold' => 'Ausklappen',
			'common.skip' => 'Überspringen',
			'common.next' => 'Weiter',
			'common.back' => 'Zurück',
			'common.kContinue' => 'Weiter',
			'common.notNow' => 'Nicht jetzt',
			'common.scanWithPhone' => 'Mit der Handykamera scannen',
			'common.close' => 'Schließen',
			'common.show' => 'Anzeigen',
			'common.noInternet' => 'Kein Internet',
			'connect.connect' => 'VERBINDEN',
			'connect.disconnect' => 'TRENNEN',
			'connect.error' => 'WIEDERHOLEN',
			'connectFailure.nothingSelected' => 'Nichts zum Verbinden',
			'connectFailure.permissionDenied' => 'VPN-Berechtigung abgelehnt',
			'connectFailure.selectionNotSaved' => 'Die Auswahl konnte nicht gespeichert werden und geht beim nächsten Start verloren',
			'connectFailure.coreConflict' => 'Anderes VPN ist aktiv',
			'connectFailure.tunnelLost' => 'VPN vom System beendet',
			'connectFailure.other' => 'VPN-Start fehlgeschlagen',
			'connectFailure.couldNotSwitch' => ({required Object server}) => 'Wechseln nicht möglich. Weiterhin verbunden mit ${server}.',
			'connectFailure.changeNotApplied' => 'Änderung konnte nicht angewendet werden',
			'connectFailure.switchUnconfirmed' => 'Serverwechsel konnte nicht bestätigt werden',
			'connectFailure.portInUse' => ({required Object port}) => 'Port ${port} belegt',
			'connectFailure.notEnoughStorage' => 'Zu wenig Speicher',
			'connectFailure.systemProxyRefused' => 'Windows hat den Systemproxy abgelehnt',
			'connectFailure.serverNotSupported' => 'Server nicht unterstützt',
			'connectFailure.notSupportedInEngine' => ({required Object engine}) => 'Von ${engine} nicht unterstützt',
			'connectFailure.serviceNotRunning' => 'VPN-Dienst läuft nicht',
			'connectFailure.alwaysOnElsewhere' => 'Dauerhaftes VPN: andere App',
			'connectFailure.alwaysOnBlocksProxy' => 'Das dauerhafte VPN blockiert den Proxy',
			'connectFailure.appAlreadyRunning' => '${_root.appName} läuft bereits',
			'connectFailure.invalidRule' => 'Ungültige Regel',
			'connectionInfo.title' => 'Verbindungsinfo',
			'connectionInfo.provider' => 'Anbieter',
			'connectionInfo.serverName' => 'Servername',
			'connectionInfo.country' => 'Land',
			'connectionInfo.protocol' => 'Protokoll',
			'connectionInfo.ipv4' => 'IPv4',
			'connectionInfo.ipv6' => 'IPv6',
			'connectionInfo.address.pending' => 'Noch nicht gemeldet',
			'connectionInfo.address.disabled' => 'Für diese Sitzung deaktiviert',
			'connectionInfo.address.failed' => 'Konnte nicht ermittelt werden',
			'connectionInfo.address.absent' => 'Nicht verfügbar',
			'connectionInfo.downloaded' => 'Heruntergeladen',
			'connectionInfo.uploaded' => 'Hochgeladen',
			'connectionInfo.duration' => 'Dauer',
			'connectionInfo.notSelected' => 'Kein Server ausgewählt',
			'connectionInfo.live.balancing' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Verteilt auf ${n} Server', other: 'Verteilt auf ${n} Server', ), 
			'connectionInfo.state.connected' => 'Verbunden',
			'connectionInfo.state.connecting' => 'Verbinde',
			'connectionInfo.state.tunnelGone' => 'VPN aus, verbinde',
			'connectionInfo.state.reconnecting' => 'Verbinde erneut',
			'connectionInfo.state.disconnecting' => 'Trenne',
			'connectionInfo.state.disconnected' => 'Getrennt',
			'connectionInfo.state.error' => 'Fehler',
			'logs.title' => 'Logs',
			'logs.level' => 'Log-Level',
			'logs.levelHead' => 'Level',
			'logs.levels.off' => 'Aus',
			'logs.levels.errors' => 'Error',
			'logs.levels.info' => 'Info',
			'logs.levels.debug' => 'Debug',
			'logs.search' => 'Logs durchsuchen',
			'inspector.title' => 'Routing-Inspektor',
			'inspector.search' => 'Hosts suchen',
			'inspector.networkHead' => 'Net',
			'inspector.hostHead' => 'Host',
			'inspector.startRecording' => 'Aufzeichnung starten',
			'inspector.stopRecording' => 'Stopp',
			'inspector.timeLeft' => ({required Object time}) => 'Noch ${time}',
			'inspector.nothingRecorded' => 'Nichts aufgezeichnet',
			'inspector.noRoutes' => 'Keine Routen',
			'inspector.routes' => 'Routen',
			'inspector.routeCount' => ({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: '${count} Route', other: '${count} Routen', ), 
			'stream.pause' => 'Pause',
			'stream.resume' => 'Fortsetzen',
			'stream.clear' => 'Leeren',
			'shareSheet.hideAppNames' => 'App-Namen ausblenden',
			'shareSheet.copy' => 'Kopieren',
			'record.time' => 'Zeit',
			'record.level' => 'Level',
			'record.component' => 'Komponente',
			'record.message' => 'Meldung',
			'record.network' => 'Netzwerk',
			'record.source' => 'Quelle',
			'record.inbound' => 'Inbound',
			'record.outbound' => 'Outbound',
			'record.rule' => 'Regel',
			'record.port' => 'Port',
			'record.engine' => 'Engine',
			'record.copyJson' => 'JSON kopieren',
			'record.notReported' => ({required Object engine}) => 'Von ${engine} nicht gemeldet',
			'home.exit.title' => '${_root.appName} beenden?',
			'home.exit.body' => 'Das VPN bleibt aktiv.',
			'home.exit.verb' => 'Beenden',
			'home.balancer' => 'Balancer',
			'home.updated' => ({required Object date}) => 'Aktualisiert: ${date}',
			'home.empty.title' => 'Keine Server',
			'home.empty.description' => 'VPN-Abo oder eigene Konfiguration hinzufügen',
			'home.empty.action' => 'Konfiguration hinzufügen',
			'home.delete' => 'Löschen',
			'home.confirmDelete.providerTitle' => 'Anbieter löschen?',
			'home.confirmDelete.providerBody' => 'Seine Server und die Routing-Gruppe werden ebenfalls gelöscht.',
			'home.confirmDelete.providerInUseBody' => 'Das VPN wird getrennt. Server und Regeln des Anbieters werden gelöscht',
			'home.confirmDelete.serverInUseBody' => 'Das VPN wird getrennt',
			'home.confirmDelete.providerInUseKillSwitchBody' => 'Das VPN wird getrennt, der Kill Switch blockiert das Internet. Server und Regeln des Anbieters werden gelöscht',
			'home.confirmDelete.serverInUseKillSwitchBody' => 'Das VPN wird getrennt, der Kill Switch blockiert das Internet',
			'home.confirmDelete.providerInUseProxyBody' => 'Der Proxy wird getrennt. Server und Regeln des Anbieters werden gelöscht',
			'home.confirmDelete.serverInUseProxyBody' => 'Der Proxy wird getrennt',
			'home.confirmDelete.serverTitle' => 'Server löschen?',
			'home.rename' => 'Umbenennen',
			'home.deleteServer.message' => 'Server gelöscht',
			'home.deleteServer.undo' => 'Rückgängig',
			'home.status.notConnected' => 'Nicht verbunden',
			'home.status.noServer' => 'Kein Server',
			'home.status.collecting' => 'Informationen werden gesammelt',
			'home.status.switching' => 'Wechsel',
			'home.status.switchingTo' => ({required Object server}) => 'Wechsel zu ${server}',
			'home.status.waitingForNetwork' => 'Warten auf Netzwerk',
			'home.killSwitchHolds' => 'Kill Switch blockiert das Internet',
			'home.action.changeServer' => 'Server wechseln',
			'home.action.changePort' => 'Port ändern',
			'home.action.vpnMode' => 'VPN-Modus',
			'home.action.proxyMode' => 'Proxy-Modus',
			'home.action.connect' => 'Verbinden',
			'addConfig.title' => 'Konfiguration hinzufügen',
			'addConfig.titleShort' => 'Hinzufügen',
			'addConfig.submit' => 'Hinzufügen',
			'addConfig.added' => ({required Object count}) => '${count} hinzugefügt',
			'addConfig.duplicates' => ({required Object count}) => '${count} bereits in der Gruppe',
			'addConfig.rejected' => ({required Object count}) => 'Nicht lesbar: ${count}',
			'addConfig.unstored' => ({required Object count}) => 'Nicht gespeichert: ${count}',
			'addConfig.unsupportedFormat' => 'Format wird nicht unterstützt',
			'addConfig.rejectedEntry' => ({required Object entry, required Object reason}) => '${entry}: ${reason}',
			'addConfig.addedTitle' => 'Abo hinzugefügt',
			'addConfig.fieldPlaceholder' => 'Konfiguration oder Abo-Link einfügen',
			'addConfig.tvReceiveFromPhone' => 'Vom Telefon oder Computer empfangen',
			'addConfig.tvReceiveTitle' => 'Von anderem Gerät empfangen',
			'addConfig.tvTypeLink' => 'Link eingeben',
			'addConfig.tvImportFromFile' => 'Aus Datei importieren',
			'addConfig.tvFileUnreadable' => 'Die Datei konnte nicht gelesen werden',
			'addConfig.tvFieldPlaceholder' => 'Konfiguration oder Abo-Link',
			'addConfig.insecureLink' => 'unsicherer http-Link',
			'addConfig.localLink' => 'Link zu einer lokalen Adresse',
			'addConfig.fetching' => 'Server werden abgerufen…',
			'addConfig.subscriptionKind' => 'Abo',
			'addConfig.valid' => 'gültig',
			'addConfig.done' => 'Fertig',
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
			'addConfig.failure.serverUnavailable' => ({required Object status}) => 'Server nicht erreichbar (${status})',
			'addConfig.failure.tooManyRequests' => ({required Object status}) => 'Zu viele Anfragen (${status})',
			'addConfig.failure.timeout' => 'Zeitüberschreitung',
			'addConfig.failure.tls' => 'TLS-Handshake fehlgeschlagen',
			'addConfig.failure.notFound' => ({required Object status}) => 'Nicht gefunden (${status})',
			'addConfig.failure.rejected' => ({required Object status}) => 'Vom Anbieter abgelehnt (${status})',
			'addConfig.failure.other' => 'Konnte nicht geladen werden',
			'addConfig.exit.title' => 'Hinzufügen abbrechen?',
			'addConfig.exit.body' => 'Es wird nichts gespeichert.',
			'addConfig.exit.verb' => 'Abbrechen',
			'addConfig.appLinks' => ({required Object app}) => '${app}-Links nicht unterstützt',
			'addConfig.oneLinkOnly' => 'Nur ein Link erlaubt',
			'addConfig.noLinkOrConfig' => 'Kein Link und keine Konfiguration',
			'editConfig.title' => 'Konfiguration bearbeiten',
			'editConfig.severalServers' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: '${n} Server gefunden, einen behalten', other: '${n} Server gefunden, einen behalten', ), 
			'editConfig.duplicate' => 'Bereits in „${_root.serverSelection.myOwnServers}“',
			'editConfig.discard.title' => 'Änderungen verwerfen?',
			'editConfig.discard.body' => 'Der Server behält seine Konfiguration.',
			'editConfig.discard.verb' => 'Verwerfen',
			'configImport.openLosesInput' => 'Link öffnen? Ihre Eingaben gehen verloren',
			'configImport.openStopsDiagnostics' => 'Link öffnen? Die Diagnose wird abgebrochen',
			'configImport.openDropsPrevious' => 'Link öffnen? Der vorherige wird nicht hinzugefügt',
			'configImport.openEndsTvLink' => 'Link öffnen? Die Verbindung zum TV wird getrennt',
			'configImport.openLosesReport' => 'Link öffnen? Der Bericht geht verloren',
			'configImport.openLosesReceived' => 'Link öffnen? Die empfangene Konfiguration geht verloren',
			'configImport.fullAccessAmneziaKey' => 'AmneziaVPN-Schlüssel mit Vollzugriff',
			'configImport.unsupportedScheme' => ({required Object scheme}) => 'Schema „${scheme}“ wird nicht unterstützt',
			'configImport.notAConfigLink' => 'Das ist kein Konfigurationslink',
			'configImport.malformedLink' => 'Der Link konnte nicht gelesen werden',
			'configImport.missingEndpoint' => 'Der Link enthält keine Serveradresse',
			'storeFailure.title' => 'Gespeicherte Server konnten nicht geladen werden',
			'storeFailure.keyUnavailable' => 'Systemschlüsselbund reagiert nicht',
			'storeFailure.unavailableHere' => 'Gespeicherte Daten auf diesem Gerät nicht verfügbar',
			'storeFailure.startOver' => 'Neu anfangen',
			'storeFailure.windowsPassword' => 'Falls das Windows-Passwort zurückgesetzt wurde, kann das alte Passwort den Zugriff wiederherstellen.',
			'storeFailure.confirm' => 'Neu anfangen?',
			'storeFailure.loss' => 'Alle Daten von ${_root.appName} auf diesem Gerät werden gelöscht, einschließlich Abos, Servern, Regeln und Einstellungen.',
			'storeFailure.deleteData' => 'Daten löschen',
			'storeFailure.unreadable' => 'Die lokale Datenbank konnte nicht geöffnet werden.',
			'storeFailure.notSaved' => 'Die lokale Datenbank konnte nicht beschrieben werden, daher wurde diese Änderung nicht gespeichert.',
			'storeFailure.retry' => 'Erneut versuchen',
			'providerGroup.permanent' => ({required Object name}) => '„${name}“ kann nicht gelöscht werden',
			'providerGroup.nameEmpty' => 'Der Name darf nicht leer sein',
			'providerGroup.missing' => 'Diese Gruppe existiert nicht mehr',
			'providerGroup.serverNameEmpty' => 'Name darf nicht leer sein',
			'providerGroup.serverMissing' => 'Diesen Server gibt es nicht mehr',
			'providerGroup.serverManaged' => ({required Object name}) => 'Server werden von „${name}“ verwaltet',
			'providerGroup.serverConnected' => ({required Object name}) => 'Verbunden über „${name}“. Zum Löschen zuerst trennen',
			'providerGroup.groupConnected' => ({required Object name}) => 'Verbunden über einen Server in „${name}“. Zum Löschen der Gruppe zuerst trennen',
			'providerGroup.serverGroupMissing' => ({required Object name}) => '„${name}“ kann nicht wiederhergestellt werden, weil die Gruppe nicht mehr existiert',
			'providerGroup.serverAlreadyInGroup' => ({required Object name}) => '„${name}“ kann nicht wiederhergestellt werden, weil derselbe Link wieder in der Gruppe ist',
			'subscription.updating' => 'Wird aktualisiert…',
			'subscription.urlInvalid' => 'Das ist keine Abo-Adresse',
			'subscription.limit' => ({required Object value}) => 'Limit: ${value}',
			'subscription.limitReached' => ({required Object value}) => 'Limit (erreicht): ${value}',
			'subscription.expires' => ({required Object date}) => 'Läuft ab: ${date}',
			'subscription.expired' => 'Abgelaufen',
			'subscription.insecure' => 'Warnung: Anbieter nutzt unsichere Verbindung (http)',
			'subscription.paymentRequired' => 'Zahlung erforderlich. Anbieter kontaktieren',
			'subscription.updateFailed' => 'Aktualisierung fehlgeschlagen, wird wiederholt',
			'subscription.updateRejected' => 'Der Anbieter hat die Aktualisierung abgelehnt',
			'subscription.expiresIn.days' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Läuft in ${n} Tag ab', other: 'Läuft in ${n} Tagen ab', ), 
			'subscription.expiresIn.hours' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Läuft in ${n} Stunde ab', other: 'Läuft in ${n} Stunden ab', ), 
			'subscription.expiresIn.minutes' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Läuft in ${n} Minute ab', other: 'Läuft in ${n} Minuten ab', ), 
			'subscription.refill' => ({required Object date}) => 'Reset ${date}',
			'subscription.resetsOn' => ({required Object date}) => 'Reset am: ${date}',
			'subscription.updatedAt' => ({required Object date}) => 'Aktualisiert am ${date}',
			'subscription.geoFilesNotDownloaded' => 'Noch nicht heruntergeladen',
			'subscription.noServers.unreachable' => 'Adresse nicht erreichbar',
			'subscription.noServers.hostTimedOut' => ({required Object host}) => '${host}, Zeitüberschreitung',
			'subscription.noServers.deviceLimit' => 'Gerätelimit erreicht',
			'subscription.noServers.expired' => 'Abo abgelaufen',
			'subscription.noServers.trafficUsed' => 'Traffic aufgebraucht',
			'subscription.noServers.resets' => ({required Object date}) => 'Reset am ${date}',
			'subscription.noServers.noSubscription' => 'Unter diesem Link gibt es kein Abo',
			'subscription.noServers.tooLarge' => 'Abonnement zu groß',
			'subscription.noServers.insecureRedirect' => 'Link führt zu unsicherem http',
			'subscription.noServers.unsupportedFormat' => 'Falsches Serverformat',
			'subscription.noServers.killSwitch' => 'Kill Switch blockiert Download',
			'subscription.noServers.connectOrTurnOff' => 'Verbinden oder Kill Switch ausschalten',
			'subscription.noServers.restartComputer' => 'Computer neu starten',
			'subscription.noServers.letThrough.notLetThrough' => 'Kill Switch hat den Download blockiert',
			'subscription.noServers.letThrough.interrupted' => 'Download abgebrochen',
			'subscription.bypassKillSwitch.update' => ({required Object name}) => '„${name}“ am Kill Switch vorbei aktualisieren?',
			'subscription.bypassKillSwitch.updateAll' => 'Alle Abos am Kill Switch vorbei aktualisieren?',
			'subscription.bypassKillSwitch.add' => 'Abo am Kill Switch vorbei hinzufügen?',
			'subscription.bypassKillSwitch.request' => ({required Object host}) => 'Die Anfrage an ${host} läuft ohne VPN.',
			'subscription.bypassKillSwitch.requestUnencrypted' => ({required Object host}) => 'Die Anfrage an ${host} läuft ohne VPN und Verschlüsselung.',
			'subscription.bypassKillSwitch.requests' => 'Die Anfragen an die Anbieter laufen ohne VPN.',
			'subscription.bypassKillSwitch.requestsPartlyUnencrypted' => 'Die Anfragen an die Anbieter laufen ohne VPN, nicht alle verschlüsselt.',
			'subscription.bypassKillSwitch.connectToUpdate' => ({required Object request}) => '${request} Zum Aktualisieren über das VPN zuerst verbinden.',
			'subscription.bypassKillSwitch.connectToLoad' => ({required Object request}) => '${request} Zum Laden über das VPN zuerst verbinden.',
			'subscription.triedAtNext' => ({required Object time, required Object next}) => 'Versucht ${time}, erneut ${next}',
			'subscription.triedAt' => ({required Object time}) => 'Versucht ${time}',
			'subscription.pasteLink' => 'Link einfügen',
			'serverSelection.favourites' => 'Favoriten',
			'serverSelection.noResults' => 'Keine Server gefunden',
			'serverSelection.serverMenu.addFavourite' => 'Zu Favoriten hinzufügen',
			'serverSelection.serverMenu.removeFavourite' => 'Aus Favoriten entfernen',
			'serverSelection.serverMenu.checkPing' => 'Ping messen',
			'serverSelection.serverMenu.editConfig' => 'Konfiguration bearbeiten',
			'serverSelection.update' => 'Aktualisieren',
			'serverSelection.myOwnServers' => 'Meine Server',
			'serverSelection.chooseProvider' => 'Anbieter wählen',
			'serverSelection.search.all' => 'Nach Name, Protokoll oder Land suchen',
			'serverSelection.search.allServers' => 'Alle Server durchsuchen',
			'serverSelection.search.inProvider' => ({required Object provider}) => 'In ${provider} suchen',
			'serverSelection.auto.title' => 'Auto',
			'serverSelection.auto.chip' => 'Automatisch',
			'serverSelection.auto.allProviders' => 'Alle Anbieter',
			'serverSelection.meta.paymentRequired' => 'Zahlung erforderlich',
			'serverSelection.meta.trafficEnded' => 'Traffic aufgebraucht',
			'serverSelection.meta.traffic' => ({required Object used, required Object limit, required Object unit}) => '${used} von ${limit} ${unit}',
			'serverSelection.serverCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: '${n} Server', other: '${n} Server', ), 
			'serverSelection.pingAll' => 'Ping für alle messen',
			'serverSelection.stop' => 'Stopp',
			'serverSelection.stopPing' => ({required Object measured, required Object total}) => 'Ping stoppen, ${measured} von ${total}',
			'serverSelection.updateAll' => 'Alle aktualisieren',
			'serverSelection.updateAllFailed' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: '${n} Abo konnte nicht aktualisiert werden', other: '${n} Abos konnten nicht aktualisiert werden', ), 
			'serverSelection.summary.limitReached' => 'Limit (erreicht)',
			'serverSelection.summary.checkPing' => 'Ping messen',
			'serverSelection.account' => 'Konto',
			'serverSelection.renew' => 'Verlängern',
			'serverSelection.support' => 'Support',
			'serverSelection.details' => 'Details',
			'serverSelection.share' => 'Teilen',
			'serverSelection.shareRows.server' => 'Server',
			'serverSelection.shareRows.link' => 'Link',
			'serverSelection.shareRows.config' => 'Konfiguration',
			'serverSelection.change' => 'Ändern',
			'serverSelection.unencrypted' => 'ungesichert',
			'serverSelection.tlsUnverified' => 'TLS ungeprüft',
			'serverSelection.table.server' => 'Server',
			'serverSelection.table.ping' => 'Ping',
			'serverSelection.table.updated' => 'Stand',
			'ping.unit' => 'ms',
			'ping.unavailable' => 'k. A.',
			'statusBar.subscriptions' => 'Abos',
			'statusBar.none' => 'noch keine',
			'statusBar.manageAll' => 'Alle verwalten',
			'statusBar.more' => ({required Object n}) => '${n} weitere',
			'statusBar.nothingRunningLow' => 'nichts wird knapp',
			'duration.hours' => 'h',
			'url.schemeUnsupported' => 'Nur http- und https-Adressen werden unterstützt',
			'geo.sourceMissing' => 'Diese Geo-Datenbank existiert nicht mehr',
			'geo.prepFailed' => 'Die Geo-Datenbanken konnten nicht vorbereitet werden',
			'geo.filesDamaged' => 'Geo-Dateien beschädigt',
			'geo.sitesBypassVpn' => 'Teils am VPN vorbei',
			'geo.sitesBypassProxy' => 'Teils am Proxy vorbei',
			'geo.refresh.tooLarge' => 'Die Geo-Datenbank ist zu groß zum Herunterladen',
			'geo.refresh.unreachable' => 'Die Geo-Datenbank konnte nicht heruntergeladen werden',
			'geo.refresh.unparseable' => 'Die heruntergeladene Datei ist keine gültige Geo-Datenbank',
			'routingRules.groupMissing' => 'Diese Regelgruppe existiert nicht mehr',
			'routingRules.groupManaged' => ({required Object name}) => 'Regeln aus „${name}“ werden bei jeder Aktualisierung ersetzt',
			'routingRules.ruleMissing' => 'Diese Regel existiert nicht mehr',
			'routingRules.valueEmpty' => 'Der Wert darf nicht leer sein',
			'routingRules.appCannotReject' => 'Eine App-Regel kann den Datenverkehr leiten, aber nicht blockieren',
			'routingRules.entryInvalid' => ({required Object value}) => '„${value}“ ist keine Regel, die diese App anwenden kann',
			'balancer.xrayTitle' => 'Xray-Balancer',
			'balancer.mihomoTitle' => 'Mihomo-Balancer',
			'balancer.kDefault' => 'Standard',
			'balancer.leastping' => 'Geringste Latenz',
			'balancer.random' => 'Zufällig',
			'balancer.roundrobin' => 'Reihum',
			'balancer.urlTest' => 'URL-Test',
			'balancer.fallback' => 'Fallback',
			'balancer.loadBalance' => 'Lastverteilung',
			'balancer.loadBalanceHash' => 'Lastverteilung (Hash)',
			'settings.title' => 'Einstellungen',
			'settings.interfaceSection' => 'Oberfläche',
			'settings.connectionSection' => 'Verbindung',
			'settings.announcementsSection' => 'Ankündigungen',
			'settings.reduceMotion.title' => 'Bewegung reduzieren',
			'settings.reduceMotion.description' => 'Logo und Verbindungsschaltfläche statisch',
			'settings.minimizeToTrayOnClose' => 'Beim Schließen in den Infobereich minimieren',
			'settings.launchAtSignIn' => 'Bei Anmeldung starten',
			'settings.homeStyle.title' => 'Startseiten-Stil',
			'settings.homeStyle.button' => 'Schaltfläche',
			'settings.homeStyle.list' => 'Liste',
			'settings.homeStyle.table' => 'Tabelle',
			'settings.connectButton.title' => 'Verbindungsschaltfläche',
			'settings.connectButton.glitchDog' => 'Glitch Dog',
			'settings.connectButton.powerComet' => 'Power Comet',
			'settings.advancedSettings.title' => 'Erweiterte Einstellungen',
			'settings.advancedSettings.description' => 'Routing, DNS und Verbindung im Detail',
			'settings.language.title' => 'Sprache',
			'settings.language.en' => 'English',
			'settings.language.ru' => 'Русский',
			'settings.language.de' => 'Deutsch',
			'settings.language.es' => 'Español',
			'settings.language.tr' => 'Türkçe',
			'settings.language.zh' => '中文',
			'settings.theme.title' => 'App-Design',
			'settings.theme.dark' => 'Dunkel',
			'settings.theme.lightNeutral' => 'Hell Neutral',
			'settings.theme.lightRose' => 'Hell Rosé',
			'settings.theme.lightCyan' => 'Hell Cyan',
			'settings.scale.title' => 'Oberflächenskalierung',
			'settings.hwid.title' => 'HWID an Anbieter senden',
			'settings.hwid.description' => 'Lässt Anbieter Gerätelimits durchsetzen',
			'settings.hwid.change.title' => 'HWID ändern',
			'settings.hwid.change.confirm.title' => 'HWID ändern?',
			'settings.hwid.change.confirm.body' => 'Anbieter zählen ein weiteres Gerät. Ist das Gerätelimit erreicht, das alte im Anbieterkonto entfernen, um weiter Server zu erhalten.',
			'settings.hwid.change.confirm.action' => 'Ändern',
			'settings.hwid.turnOff.title' => 'HWID-Übermittlung deaktivieren?',
			'settings.hwid.turnOff.body' => 'Anbieter mit Gerätelimit senden dann einen Hinweis statt der Server.',
			'settings.routing.title' => 'Routing',
			'settings.routing.catchAll.title' => 'Standardregel',
			'settings.routing.catchAll.description' => 'Wohin der Datenverkehr geht, wenn keine Regel passt',
			'settings.routing.userRules' => 'Meine Regeln',
			'settings.routing.providerRules' => 'Anbieterregeln',
			'settings.routing.rulesLabel' => 'Regeln',
			'settings.routing.noRules' => 'Keine Regeln',
			'settings.routing.noRulesAllDirect' => 'Keine Regeln, alles direkt',
			'settings.routing.addRule' => 'Regel hinzufügen',
			'settings.routing.openRule' => 'Regel öffnen',
			'settings.routing.invalid.geosite' => 'Kategorie nicht in der geosite-Datei gefunden',
			'settings.routing.invalid.geoip' => 'Land nicht in der geoip-Datei gefunden',
			'settings.routing.invalid.comma' => 'Darf diese Zeichen nicht enthalten: ,',
			'settings.routing.invalid.regexpSpace' => 'Neben einem Komma ist kein Leerzeichen erlaubt',
			'settings.routing.invalid.other' => 'Diese Regel kann nicht angewendet werden',
			'settings.routing.invalid.domain' => 'Keine Domain',
			'settings.routing.invalid.ipAddress' => 'Keine IP-Adresse',
			'settings.routing.invalid.dnsServer' => 'Keine DNS-Server-Adresse',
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
			'settings.routing.appPicker.search' => 'Suchen',
			'settings.routing.appPicker.hideSystemApps' => 'Systemapps ausblenden',
			'settings.routing.appPicker.installed' => 'Installiert',
			'settings.routing.appPicker.running' => 'Laufend',
			'settings.routing.appPicker.useName' => ({required Object name}) => '${name} verwenden',
			'settings.routing.appPicker.empty' => 'Keine Apps gefunden',
			'settings.routing.appPicker.unsupported' => 'Das Auswählen von Apps ist auf diesem Gerät nicht verfügbar',
			'settings.routing.appPicker.loadFailed' => 'Die installierten Apps konnten nicht geladen werden',
			'settings.routing.entityHint' => 'Wert',
			'settings.routing.textView.block' => 'block',
			'settings.routing.textView.unknownType' => ({required Object line}) => '„${line}“ ist kein Regeltyp',
			'settings.routing.textView.unknownAction' => ({required Object line}) => '„${line}“ ist keine Aktion',
			'settings.routing.textView.malformed' => ({required Object line}) => '„${line}“ ist keine gültige Regel',
			'settings.routing.textView.appCannotBlock' => ({required Object line}) => '„${line}“ ist eine App-Regel und kann Datenverkehr nicht blockieren',
			'settings.routing.geo.geoip' => 'Geoip.dat',
			'settings.routing.geo.geosite' => 'Geosite.dat',
			'settings.routing.geo.updated' => ({required Object date}) => 'Aktualisiert ${date}',
			'settings.routing.geo.never' => 'Noch nicht heruntergeladen',
			'settings.routing.geo.downloading' => 'Wird heruntergeladen…',
			'settings.routing.geo.title' => 'Geo-Dateien',
			'settings.routing.geo.progress' => ({required Object done, required Object total}) => '${done} MB / ${total} MB',
			'settings.routing.viewMode.table' => 'Tabelle',
			'settings.routing.viewMode.text' => 'Text',
			'settings.routing.scope.provider' => ({required Object provider}) => '${provider}-Server',
			'settings.routing.scope.all' => 'Alle Server',
			'settings.routing.scope.selected' => 'Ausgewählte Server',
			'settings.routing.scope.none' => 'Keine Server',
			'settings.routing.scope.appliesToNone' => 'Gilt für keine Server',
			'settings.routing.appliesTo' => 'Gilt für',
			'settings.routing.orderNote' => 'Die erste zutreffende Gruppe gilt',
			'settings.routing.fakeIp.title' => 'FakeIp aktivieren',
			'settings.routing.fakeIp.description' => 'Zeigt Domains im Routing-Inspektor',
			'settings.routing.fakeIp.dnsLeak' => 'DNS-Leck: Der Internetanbieter sieht, welche Websites die gewählten Apps aufrufen',
			'settings.routing.dns.title' => 'DNS',
			'settings.routing.dns.servers' => 'DNS über das VPN',
			'settings.routing.dns.directServers' => 'DNS am VPN vorbei',
			'settings.routing.dns.dotNote' => 'DoT: nur Mihomo',
			'settings.routing.dns.hosts.title' => 'Eigene DNS-Einträge',
			'settings.routing.dns.hosts.add' => 'Eintrag hinzufügen',
			'settings.routing.dns.hosts.removed' => 'Eintrag entfernt',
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
			'settings.routing.dnsServer.outOfForce.everyProviderAuto' => _root.settings.routing.outOfForce.everyProviderAuto,
			'settings.routing.dnsServer.outOfForce.chosenServers' => _root.settings.routing.outOfForce.chosenServers,
			'settings.routing.dnsServer.outOfForce.instead' => 'Statt des Anbieters',
			'settings.routing.group.kNew' => 'Neue Gruppe',
			'settings.routing.group.rename' => 'Umbenennen',
			'settings.routing.group.export' => 'Exportieren',
			'settings.routing.group.delete' => 'Löschen',
			'settings.routing.group.deleteTitle' => ({required Object name}) => '„${name}“ löschen?',
			'settings.routing.group.deleteBody' => 'Ihre Regeln werden mit gelöscht.',
			'settings.routing.group.providerReset' => 'Änderungen werden beim Aktualisieren des Abos zurückgesetzt',
			'settings.routing.group.exportWithout' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Ohne ${n} Regel exportieren?', other: 'Ohne ${n} Regeln exportieren?', ), 
			'settings.routing.group.notInFile' => 'Regeln zu Servern, Auto und Ketten werden nicht in der Datei sein',
			'settings.routing.newGroup.name' => 'Name',
			'settings.routing.newGroup.rules' => 'Regeln',
			'settings.routing.newGroup.empty' => 'Leer',
			'settings.routing.newGroup.fromGroup' => 'Regeln aus anderer Gruppe kopieren',
			'settings.routing.newGroup.fromFile' => 'Aus Datei importieren',
			'settings.routing.newGroup.fromLink' => 'Über Link importieren',
			'settings.routing.newGroup.create' => 'Erstellen',
			'settings.routing.newGroup.createdOff' => 'Die Gruppe wird ausgeschaltet sein',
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
			'settings.routing.chooseApps' => 'Apps auswählen',
			'settings.routing.chooseProcesses' => 'Prozesse auswählen',
			'settings.routing.mode.title' => 'Routing-Modus',
			'settings.routing.mode.proxy' => 'Alles über das VPN',
			'settings.routing.mode.direct' => 'Nur Ausgewähltes',
			'settings.routing.list.bypass' => 'Am VPN vorbei',
			'settings.routing.list.through' => 'Über das VPN',
			'settings.routing.list.block' => 'Blockieren',
			'settings.routing.outcome.direct' => 'Direkt',
			'settings.routing.outcome.proxy' => 'Proxy',
			'settings.routing.outcome.block' => 'Blockieren',
			'settings.routing.route.title' => 'Weiterleiten an',
			'settings.routing.route.server' => 'Server',
			'settings.routing.route.chain' => 'Kette',
			'settings.routing.route.discardChain' => 'Die Kette wird nicht gespeichert.',
			'settings.routing.route.chooseServer' => 'Server wählen',
			'settings.routing.route.choose' => 'Wählen',
			'settings.routing.route.addServer' => 'Server hinzufügen',
			'settings.routing.route.inChain' => 'Bereits in der Kette',
			_ => null,
		} ?? switch (path) {
			'settings.routing.route.exitNote' => 'Der Datenverkehr läuft der Reihe nach durch die Server und tritt am letzten aus',
			'settings.routing.route.group' => ({required Object provider}) => '${provider} Auto',
			'settings.routing.route.missing.server' => 'Server nicht gefunden, Datenverkehr blockiert',
			'settings.routing.route.missing.chain' => 'Server der Kette nicht gefunden, Datenverkehr blockiert',
			'settings.routing.entryKind.site' => 'Website',
			'settings.routing.entryKind.app' => 'App',
			'settings.routing.entryKind.country' => 'Land',
			'settings.routing.entryKind.ip' => 'IP-Adresse',
			'settings.routing.entryStatus.ipOnly' => 'Nur IP',
			'settings.routing.entryStatus.overrides' => ({required Object provider}) => 'Überschreibt die Regel von ${provider}',
			'settings.routing.entryStatus.progress' => ({required Object done, required Object total}) => '${done} / ${total} MB',
			'settings.routing.entryLeftOut.android' => 'Auf Android nicht unterstützt',
			'settings.routing.entryLeftOut.proxy' => 'Im Proxy-Modus nicht unterstützt',
			'settings.routing.entryLeftOut.engine' => ({required Object engine}) => 'Von ${engine} nicht unterstützt',
			'settings.routing.entryLeftOut.chainEngine' => ({required Object engine}) => 'Kette von ${engine} nicht unterstützt',
			'settings.routing.entryLeftOut.geoMissing' => 'Geo-Datei fehlt',
			'settings.routing.moreRules' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: '${n} weitere Regel im erweiterten Modus', other: '${n} weitere Regeln im erweiterten Modus', ), 
			'settings.routing.namedInTable' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: '${n} Regel mit Server steht in „Tabelle“', other: '${n} Regeln mit Server stehen in „Tabelle“', ), 
			'settings.routing.adsPreset' => 'Werbung und Tracker',
			'settings.routing.ownServers' => 'Nur seine Server',
			'settings.routing.outOfForce.everyProviderAuto' => 'Unter dem allgemeinen Auto nicht aktiv',
			'settings.routing.outOfForce.chosenServers' => 'Für die gewählten Server nicht aktiv',
			'settings.routing.outOfForce.providerAuto' => 'Auto dieses Anbieters',
			'settings.routing.priority' => 'Priorität',
			'settings.routing.removed' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Regel entfernt', other: '${n} Regeln entfernt', ), 
			'settings.routing.splitTunneling' => 'Split-Tunneling',
			'settings.routing.appCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: '${n} App', other: '${n} Apps', ), 
			'settings.routing.wizard.step' => ({required Object step, required Object steps}) => 'Schritt ${step} von ${steps}',
			'settings.routing.wizard.domain' => 'Domain',
			'settings.routing.wizard.ipRange' => 'IP-Adresse oder Bereich',
			'settings.routing.wizard.appsNotBlocked' => 'Apps können nicht blockiert werden',
			'settings.routing.wizard.addCount' => ({required Object count}) => '${count} hinzufügen',
			'settings.routing.wizard.browse' => 'Durchsuchen…',
			'settings.routing.wizard.ruleType' => 'Regeltyp',
			'settings.routing.wizard.movesHere.bypass' => 'Wird aus „Am VPN vorbei“ verschoben',
			'settings.routing.wizard.movesHere.through' => 'Wird aus „Über das VPN“ verschoben',
			'settings.routing.wizard.movesHere.block' => 'Wird aus „Blockieren“ verschoben',
			'settings.routing.form.type' => 'Typ',
			'settings.routing.form.value' => 'Wert',
			'settings.routing.form.action' => 'Aktion',
			'settings.routing.form.editTitle' => 'Regel bearbeiten',
			'settings.routing.selected' => ({required Object count}) => '${count} ausgewählt',
			'settings.routing.filter.all' => 'Alle',
			'settings.routing.filter.errors' => 'Fehler',
			'settings.routing.filter.unsupported' => 'Nicht unterstützt',
			'settings.dns.serverPlaceholder' => '1.1.1.1',
			'settings.dns.serverFormats' => 'Unterstützte Formate: ip (Port optional), https://, quic://, tls://, tcp://',
			'settings.disableIpv6.title' => 'IPv6 deaktivieren',
			'settings.disableIpv6.description' => 'Verhindert IPv6-Lecks',
			'settings.disableUdp.title' => 'UDP deaktivieren',
			'settings.disableUdp.warning' => 'QUIC, DoH und WebRTC funktionieren nicht mehr',
			'settings.tlsFingerprint.title' => 'TLS-Fingerabdruck',
			'settings.tlsFingerprint.description' => 'Ersetzt den Fingerabdruck des Servers',
			'settings.tlsFingerprint.fromServer' => 'Vom Server',
			'settings.pingAddress.title' => 'Ping-Adresse',
			'settings.pingAddress.description' => 'Auch für die Verbindungsprüfung',
			'settings.pingAddress.kDefault' => 'Standard',
			'settings.pingAddress.custom' => 'Benutzerdefiniert',
			'settings.connectOnLaunch' => 'Beim Start verbinden',
			'settings.autostart.title' => 'Automatisch starten',
			'settings.autostart.description' => 'Startet mit dem Gerät',
			'settings.autostart.vpnAccess.title' => 'VPN-Zugriff',
			'settings.autostart.vpnAccess.allowed' => 'Erlaubt',
			'settings.autostart.vpnAccess.notAllowed' => 'Nicht erlaubt',
			'settings.autostart.batteryUsage.title' => 'Akkunutzung',
			'settings.autostart.batteryUsage.unrestricted' => 'Uneingeschränkt',
			'settings.autostart.batteryUsage.optimized' => 'Optimiert',
			'settings.autostart.batteryUsage.restricted' => 'Eingeschränkt',
			'settings.autostart.xiaomiAutostart' => 'Autostart',
			'settings.autostart.unreadable' => 'Nicht prüfbar',
			'settings.autostart.on' => 'An',
			'settings.autostart.off' => 'Aus',
			'settings.tab.general' => 'Allgemein',
			'settings.tab.connection' => 'Verbindung',
			'settings.tab.about' => 'Über',
			'settings.aboutSection' => 'Über',
			'settings.engine.title' => 'Engine',
			'settings.engine.auto' => 'AUTO',
			'settings.engine.unavailable' => 'Nicht in diesem Build',
			'settings.mimic.title' => 'Als App tarnen',
			'settings.mimic.description' => 'Name und Symbol auf dem Startbildschirm',
			'settings.mimic.weather' => 'Fast Weather',
			'settings.mimic.camera' => 'Easy Cam',
			'settings.mimic.glitch' => _root.appName,
			'settings.mimic.confirm.title' => ({required Object identity}) => 'Zu ${identity} wechseln?',
			'settings.mimic.confirm.body' => 'Die App wird geschlossen. Das VPN bleibt aktiv.',
			'settings.mimic.confirm.action' => 'Wechseln',
			'settings.mimic.confirm.proxyBody' => 'Die App wird geschlossen. Der Proxy bleibt aktiv.',
			'settings.mimic.confirm.offBody' => 'Die App wird geschlossen.',
			'settings.mimic.confirm.disclosure' => ({required Object status}) => '${status} Android zeigt ${_root.appName} weiterhin in Benachrichtigungen und in der App-Liste an.',
			'settings.updates.title' => 'Updates herunterladen',
			'settings.updates.description' => 'Abos und Geo-Dateien',
			'settings.updates.direct' => 'Direkt',
			'settings.updates.proxy' => 'Über meinen Proxy',
			'settings.updates.server' => 'Über einen Server',
			'settings.updates.providerReset' => ({required Object provider}) => 'Updates laufen jetzt über ${provider} Auto',
			'settings.updates.ownReset' => 'Updates laufen jetzt direkt',
			'settings.updates.proxyInvalid' => 'Keine Proxy-Adresse',
			'settings.backgroundWifiOnly' => 'Hintergrund-Downloads nur im WLAN',
			'settings.about.core' => 'Kern',
			'settings.about.support' => 'Support',
			'settings.about.collectDiagnostics' => 'Diagnose sammeln',
			'settings.about.telegramGroup' => 'Telegram-Gruppe',
			'settings.about.licences.title' => 'Open-Source-Lizenzen',
			'settings.about.licences.backLabel' => 'Lizenzen',
			'settings.about.licences.note' => 'Diese App steht als Ganzes unter der GPL-3.0',
			'settings.about.licences.sourceCode' => 'Quellcode',
			'settings.about.licences.goModules' => 'Go-Module',
			'settings.about.licences.groups.app' => 'App',
			'settings.about.licences.groups.core' => 'Kern und Engines',
			'settings.about.licences.groups.fonts' => 'Schriften und Symbole',
			'settings.about.licences.groups.packages' => 'Flutter-Pakete',
			'settings.about.update.checkNow' => 'Prüfen',
			'settings.about.update.check' => 'Nach Updates suchen',
			'settings.about.update.upToDate' => 'Aktuell',
			'settings.about.update.checking' => 'Wird geprüft…',
			'settings.about.update.available' => ({required Object version}) => '${version} verfügbar',
			'settings.about.update.securityFix' => ({required Object version}) => '${version} behebt eine Sicherheitslücke',
			'settings.about.update.whatsNew' => 'Neuerungen',
			'settings.about.update.failed' => 'GitHub nicht erreichbar',
			'settings.about.update.off' => 'Automatische Prüfung aus',
			'settings.killSwitch.title' => 'Kill Switch',
			'settings.killSwitch.description' => 'In den Android-VPN-Einstellungen festgelegt',
			'settings.killSwitch.on' => 'An',
			'settings.killSwitch.off' => 'Aus',
			'settings.killSwitch.windowsDescription' => 'Kein Internet, solange das VPN aus ist',
			'settings.killSwitch.unavailable' => 'Der VPN-Dienst läuft nicht',
			'settings.killSwitch.needsRestart' => 'Der VPN-Dienst muss neu gestartet werden',
			'settings.killSwitch.serviceNotAutomatic' => 'Der VPN-Dienst startet nicht automatisch',
			'settings.killSwitch.confirm.title' => 'Kill Switch aktivieren?',
			'settings.killSwitch.confirm.body' => 'Apps erreichen das Internet nur über das VPN, auch nach dem Trennen oder Neustart. ${_root.appName} startet außerdem bei der Anmeldung. Falls die App sich nicht öffnet, im Startmenü nach Kill Switch suchen.',
			'settings.killSwitch.confirm.action' => 'Aktivieren',
			'settings.killSwitch.launchOff.title' => 'Kill Switch bleibt nach einem Neustart aktiv',
			'settings.killSwitch.connectFirst' => 'Kill Switch ist aktiv. Zuerst verbinden.',
			'settings.killSwitch.keep.title' => 'Kill Switch beibehalten?',
			'settings.killSwitch.keep.body' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Wird in ${n} Sekunde deaktiviert, wenn er nicht beibehalten wird.', other: 'Wird in ${n} Sekunden deaktiviert, wenn er nicht beibehalten wird.', ), 
			'settings.killSwitch.keep.turnOff' => 'Deaktivieren',
			'settings.killSwitch.keep.keep' => 'Beibehalten',
			'settings.killSwitch.notKept' => 'Kill Switch ist aus. Nicht beibehalten.',
			'settings.notifications.announcementsOn' => ({required Object on, required Object total}) => '${on} von ${total} an',
			'settings.notifications.off' => 'Aus',
			'settings.notifications.testVersions' => 'Testversionen',
			'settings.notifications.systemSection' => 'Systembenachrichtigungen',
			'settings.notifications.sound' => 'Mit Ton',
			'settings.notifications.silent' => 'Stumm',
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
			'diagnostics.title' => 'Diagnose',
			'diagnostics.reportTitle' => 'Diagnosebericht',
			'diagnostics.checkAddresses' => 'Prüfadressen',
			'diagnostics.addAddress' => 'Adresse hinzufügen',
			'diagnostics.addressRemoved' => 'Adresse entfernt',
			'diagnostics.run' => 'Starten',
			'diagnostics.stop' => 'Stopp',
			'diagnostics.waiting' => 'Wartet',
			'diagnostics.connect' => 'Aufbau',
			'diagnostics.checks' => 'Tests',
			'diagnostics.progress' => ({required num n, required Object done}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: '${done} von ${n} Server', other: '${done} von ${n} Servern', ), 
			'diagnostics.serversToCheck' => ({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, other: '${n} Server, ${checked} werden geprüft', ), 
			'diagnostics.answering' => ({required num n, required Object answering}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: '${answering} von ${n} Server antwortet', other: '${answering} von ${n} Servern antworten', ), 
			'diagnostics.stoppedAt' => ({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Gestoppt bei ${checked} von ${n} Server', other: 'Gestoppt bei ${checked} von ${n} Servern', ), 
			'diagnostics.openProviderSupport' => 'Anbieter-Support öffnen',
			'diagnostics.saveFailed' => 'Der Bericht konnte nicht gespeichert werden',
			'diagnostics.failure.refused' => 'Verbindung abgelehnt',
			'diagnostics.failure.unreachable' => 'Nicht erreichbar',
			'diagnostics.failure.tlsHandshake' => 'TLS-Handshake fehlgeschlagen',
			'diagnostics.failure.nameNotResolved' => 'DNS-Auflösung fehlgeschlagen',
			'diagnostics.failure.closed' => 'Verbindung geschlossen',
			'diagnostics.failure.notCarried' => 'Protokoll nicht unterstützt',
			'diagnostics.failure.engineRefused' => 'Engine hat abgelehnt',
			'diagnostics.failure.other' => 'Verbindung fehlgeschlagen',
			'diagnostics.discard.title' => 'Bericht verwerfen?',
			'diagnostics.discard.body' => 'Er ist noch nicht gespeichert oder geteilt.',
			'diagnostics.discard.verb' => 'Verwerfen',
			'accessibility.addFavourite' => 'Zu Favoriten hinzufügen',
			'accessibility.removeFavourite' => 'Aus Favoriten entfernen',
			'accessibility.pingServer' => 'Ping des Servers messen',
			'accessibility.add' => 'Konfiguration hinzufügen',
			'accessibility.scanQr' => 'QR-Code scannen',
			'accessibility.notifications' => 'Benachrichtigungen',
			'accessibility.back' => 'Zurück',
			'accessibility.backToTop' => 'Nach oben',
			'accessibility.close' => 'Schließen',
			'accessibility.minimize' => 'Minimieren',
			'accessibility.paste' => 'Einfügen',
			'accessibility.update' => 'Aktualisieren',
			'accessibility.copy' => 'Kopieren',
			'accessibility.share' => 'Teilen',
			'accessibility.showAddress' => 'Adresse anzeigen',
			'accessibility.hideAddress' => 'Adresse ausblenden',
			'accessibility.moreOptions' => 'Weitere Optionen',
			'accessibility.connect' => 'Verbinden',
			'accessibility.disconnect' => 'Trennen',
			'accessibility.cancelConnection' => 'Verbindung abbrechen',
			'accessibility.retry' => 'Erneut versuchen',
			'accessibility.connecting' => 'Verbinde',
			'tray.status.notConnected' => 'Nicht verbunden',
			'tray.status.connecting' => ({required Object server}) => 'Verbindung mit ${server} wird hergestellt…',
			'tray.status.switching' => ({required Object server}) => 'Wechsel zu ${server}',
			'tray.status.connected' => ({required Object server}) => 'Verbunden mit ${server}',
			'tray.status.failed' => 'Verbindung fehlgeschlagen',
			'tray.connect' => 'Verbinden',
			'tray.disconnect' => 'Trennen',
			'tray.showWindow' => 'Fenster anzeigen',
			'tray.quit' => '${_root.appName} beenden',
			'tray.tooltip' => ({required Object status}) => '${_root.appName}\n${status}',
			'tray.firstClose.title' => 'Läuft weiter im Infobereich',
			'tray.firstClose.body' => 'Zum Beenden das Menü des Infobereichssymbols verwenden.',
			'tray.proxy' => ({required Object address}) => 'Proxy ${address}',
			'tray.systemProxy' => ({required Object address}) => 'Systemproxy ${address}',
			'tray.signInNeedsAdministrator' => 'VPN nicht verbunden. Administratorrechte erforderlich',
			'tray.signInKillSwitch' => 'Kill Switch blockiert das Internet',
			'notification.title' => _root.appName,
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
			'notification.channelUpdates' => 'App-Updates',
			'notification.channelAnnouncements' => 'Ankündigungen',
			'notification.proxy' => ({required Object address}) => 'Proxy ${address}',
			'notificationCentre.title' => 'Benachrichtigungen',
			'notificationCentre.empty' => 'Keine Benachrichtigungen',
			'notificationCentre.time.now' => 'Gerade eben',
			'notificationCentre.time.minutes' => ({required Object n}) => 'vor ${n} Min.',
			'notificationCentre.time.hours' => ({required Object n}) => 'vor ${n} Std.',
			'notificationCentre.time.days' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'vor ${n} Tag', other: 'vor ${n} Tagen', ), 
			'notificationCentre.time.yesterday' => 'Gestern',
			'notificationCentre.markAllRead' => 'Alle als gelesen markieren',
			'notificationCentre.settings' => 'Benachrichtigungseinstellungen',
			'notificationCentre.clearAll' => 'Alle löschen',
			'notificationCentre.cleared' => 'Benachrichtigungen gelöscht',
			'notificationCentre.dismiss' => 'Entfernen',
			'notificationCentre.unread' => 'Ungelesen',
			'notificationCentre.group.today' => 'Heute',
			'notificationCentre.group.thisWeek' => 'Diese Woche',
			'notificationCentre.kind.version.title' => 'Neue Version',
			'notificationCentre.kind.version.text' => ({required Object version}) => '${_root.appName} ${version} ist verfügbar',
			'notificationCentre.kind.security.title' => 'Sicherheitsupdate',
			'notificationCentre.kind.security.text' => ({required Object version}) => '${_root.appName} ${version} behebt eine Sicherheitslücke',
			'notificationCentre.kind.refused.text' => 'Abo konnte nicht aktualisiert werden',
			'notificationCentre.kind.refused.code' => ({required Object code}) => 'HTTP ${code}',
			'notificationCentre.several' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: '${n} neue Benachrichtigung', other: '${n} neue Benachrichtigungen', ), 
			'notificationCentre.private' => 'Neue Benachrichtigung',
			'subscriptionDetails.title' => 'Abo-Details',
			'subscriptionDetails.section.subscription' => 'Abo',
			'subscriptionDetails.section.updates' => 'Aktualisierungen',
			'subscriptionDetails.section.routingProfile' => 'Routingprofil',
			'subscriptionDetails.section.connection' => 'Verbindung',
			'subscriptionDetails.row.address' => 'Adresse',
			'subscriptionDetails.row.updated' => 'Aktualisiert',
			'subscriptionDetails.row.interval' => 'Intervall',
			'subscriptionDetails.row.throughVpn' => 'Über das VPN',
			'subscriptionDetails.row.bypassVpn' => 'Am VPN vorbei',
			'subscriptionDetails.row.tlsFingerprint' => 'TLS-Fingerabdruck',
			'subscriptionDetails.intervalAuto' => 'Auto',
			'subscriptionDetails.fromSettings' => 'Aus den Einstellungen',
			'linkConfirm.section.server' => 'Server',
			'linkConfirm.row.name' => 'Name',
			'linkConfirm.row.sni' => 'SNI',
			'linkConfirm.row.path' => 'Pfad',
			'hotspot.title' => 'WLAN-Hotspot',
			'hotspot.state.running' => 'Läuft',
			'hotspot.state.runningNoInternet' => 'Läuft ohne Internet',
			'hotspot.state.runningNoVpn' => 'Läuft ohne VPN',
			'hotspot.state.starting' => 'Wird gestartet…',
			'hotspot.state.failed' => 'Start fehlgeschlagen',
			'hotspot.state.failedWith' => ({required Object reason}) => 'Start fehlgeschlagen: ${reason}',
			'hotspot.reason.wifiOff' => 'WLAN ist aus',
			'hotspot.reason.busy' => 'WLAN-Adapter ist belegt',
			'hotspot.reason.noAdapter' => 'Kein WLAN-Adapter',
			'hotspot.reason.noConnection' => 'Keine Internetverbindung',
			'hotspot.reason.cannotHost' => 'Adapter kann keinen Hotspot hosten',
			'hotspot.reason.bandUnavailable' => 'Band neben dem aktuellen WLAN nicht verfügbar',
			'hotspot.reason.sharingBroken' => 'Windows-Freigabedienst defekt',
			'hotspot.reason.serviceUnavailable' => 'VPN-Dienst antwortet nicht',
			'hotspot.reason.needsAdmin' => 'Administratorrechte erforderlich',
			'hotspot.unavailable.noAdapter' => 'Kein WLAN-Adapter',
			'hotspot.unavailable.hardware' => 'Vom WLAN-Adapter nicht unterstützt',
			'hotspot.unavailable.noConnection' => 'Keine Internetverbindung',
			'hotspot.retry' => 'Erneut versuchen',
			'hotspot.share' => 'WLAN teilen',
			'hotspot.network' => 'WLAN-Netzwerk',
			'hotspot.name' => 'Netzwerkname',
			'hotspot.password' => 'Passwort',
			'hotspot.passwordShort' => ({required Object min}) => 'Mindestens ${min} Zeichen',
			'hotspot.passwordLong' => ({required Object max}) => 'Höchstens ${max} Zeichen',
			'hotspot.passwordChars' => 'Nur lateinische Buchstaben, Ziffern und Symbole',
			'hotspot.blockLimit' => ({required Object max}) => 'Es können höchstens ${max} Geräte blockiert werden',
			'hotspot.band' => 'Band',
			'hotspot.bandAuto' => 'Auto',
			'hotspot.band24' => '2,4 GHz',
			'hotspot.band5' => '5 GHz',
			'hotspot.blockWithoutVpn' => 'Verbindungen ohne VPN blockieren',
			'hotspot.blockLockedByKillSwitch' => 'Kill Switch ist aktiv',
			'hotspot.devices' => 'Geräte',
			'hotspot.deviceCount' => ({required Object count, required Object max}) => '${count} von ${max}',
			'hotspot.noDevices' => 'Keine Geräte verbunden',
			'hotspot.unnamedDevice' => 'Unbenanntes Gerät',
			'hotspot.block' => 'Blockieren',
			'hotspot.unblock' => 'Zulassen',
			'hotspot.blocked' => 'Blockiert',
			'hotspot.showPassword' => 'Passwort anzeigen',
			'hotspot.hidePassword' => 'Passwort ausblenden',
			'hotspot.newPassword' => 'Neues Passwort',
			'proxy.mode.title' => 'Verbindungsmodus',
			'proxy.mode.vpn' => 'VPN',
			'proxy.mode.proxy' => 'Proxy',
			'proxy.mode.systemProxy' => 'Systemproxy',
			'proxy.scope' => 'Apps ohne Proxy verbinden sich direkt',
			'proxy.auth' => 'Authentifizierung',
			'proxy.noAuth' => 'Keine Authentifizierung',
			'proxy.login' => 'Benutzername',
			'proxy.characters' => 'Lateinische Buchstaben, Ziffern und - . _ ~',
			'proxy.warning.blockWithoutVpn' => '„Verbindungen ohne VPN blockieren“ ist aktiv',
			'proxy.warning.killSwitch' => 'Der Kill Switch blockiert den Proxy',
			'proxy.port.inUse' => 'Port von anderer App belegt',
			'proxy.port.range' => '1024 bis 65535',
			'proxy.disableAuth.title' => 'Authentifizierung deaktivieren?',
			'proxy.disableAuth.body' => 'Jede App auf diesem Gerät kann den Proxy verwenden.',
			'proxy.notRunning' => 'Proxy läuft nicht',
			'proxy.systemNotRunning' => 'Systemproxy läuft nicht',
			'proxy.copyAsUrl' => 'Als URL kopieren',
			'deviceLink.sendToTv' => 'An TV senden',
			'deviceLink.receiveFromTv' => 'Vom TV empfangen',
			'deviceLink.sendToAnotherDevice' => 'An anderes Gerät senden',
			'deviceLink.chooseSendToTv' => 'In ${_root.appName} auf dem anderen Gerät „An TV senden“ wählen und Adresse und Code eingeben',
			'deviceLink.chooseReceiveFromTv' => 'In ${_root.appName} auf dem anderen Gerät „Vom TV empfangen“ wählen und Adresse und Code eingeben',
			'deviceLink.scanWithCamera' => 'Mit der Handykamera scannen',
			'deviceLink.sameNetwork' => 'Beide Geräte im selben Netzwerk',
			'deviceLink.address' => 'Adresse',
			'deviceLink.code' => 'Code',
			'deviceLink.closesIn' => ({required Object time}) => 'Schließt in ${time}',
			'deviceLink.codeExpired' => 'Code abgelaufen',
			'deviceLink.newCode' => 'Neuer Code',
			'deviceLink.send' => 'Senden',
			'deviceLink.records' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: '${n} Eintrag', other: '${n} Einträge', ), 
			'deviceLink.sentTo' => ({required Object name}) => 'Gesendet an ${name}',
			'deviceLink.pressAddOnTv' => 'Auf dem TV „Hinzufügen“ drücken',
			'deviceLink.codeSource' => 'Wird auf dem TV unter dem QR-Code angezeigt',
			'deviceLink.connect' => 'Verbinden',
			'deviceLink.wrongCode' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Falscher Code, noch ${n} Versuch', other: 'Falscher Code, noch ${n} Versuche', ), 
			'deviceLink.codeExpiredHint' => 'Code abgelaufen. Auf dem TV „Neuer Code“ drücken',
			'deviceLink.pressNewCode' => 'Auf dem TV „Neuer Code“ drücken',
			'deviceLink.tvNotReached' => 'TV nicht erreicht',
			'deviceLink.scanAgain' => 'Erneut scannen',
			'deviceLink.tooLarge' => 'Zu groß für die Übertragung',
			'deviceLink.connectionLost' => 'Verbindung unterbrochen. Erneut versuchen',
			'deviceLink.unreadableData' => 'Daten können nicht gelesen werden',
			'deviceLink.closed' => 'Verbindung geschlossen',
			'deviceLink.to' => ({required Object name}) => 'An: ${name}',
			'deviceLink.from' => ({required Object name}) => 'Von: ${name}',
			'deviceLink.receivingFrom' => ({required Object name}) => 'Empfang von ${name}',
			'deviceLink.receivingFromAnotherDevice' => 'Empfang von einem anderen Gerät',
			'deviceLink.tvName' => 'TV',
			'deviceLink.noNetwork' => 'Keine Netzwerkverbindung',
			'deviceLink.noNetworkHint' => 'TV mit WLAN oder Ethernet verbinden',
			'deviceLink.sendingTo' => ({required Object name}) => 'Senden an ${name}',
			'deviceLink.sendingToAnotherDevice' => 'Senden an ein anderes Gerät',
			'scanner.title' => 'QR-Code scannen',
			'scanner.notGlitchCode' => 'Kein ${_root.appName}-Code',
			'scanner.connecting' => 'Verbinde',
			'onboarding.addServers.title' => 'Server hinzufügen',
			'onboarding.addServers.pasteLink' => 'Link oder Konfiguration einfügen',
			'onboarding.addServers.scanDescription' => 'Von einem Anbieter oder anderem Gerät',
			'onboarding.changeLater' => 'Kann später in den Einstellungen geändert werden',
			'onboarding.homeStyle.captionButton' => 'Große Verbindungsschaltfläche',
			'onboarding.homeStyle.captionList' => 'Server auf der Startseite',
			'onboarding.homeStyle.captionTable' => 'Server in einer Tabelle',
			'onboarding.mode.title' => 'Einstellungsmodus',
			'onboarding.mode.standard' => 'Standard',
			'onboarding.mode.standardDescription' => 'Verbinden und Server wählen',
			'onboarding.mode.advanced' => 'Erweitert',
			'onboarding.otherWays' => 'Weitere Möglichkeiten',
			'onboarding.vpnDisclosure.title' => 'VPN-Verbindung',
			'onboarding.vpnDisclosure.line' => '${_root.appName} verbindet sich über den VPN-Dienst von Android.',
			'onboarding.vpnDisclosure.routeTitle' => 'Daten laufen über den gewählten Server',
			'onboarding.vpnDisclosure.routeDescription' => 'Welcher Datenverkehr es ist, bestimmen die Routing-Regeln.',
			'onboarding.vpnDisclosure.telemetryTitle' => 'Keine Telemetrie',
			'onboarding.vpnDisclosure.telemetryDescription' => '${_root.appName} sendet keinerlei Nutzerdaten. Wer den Server betreibt, sieht den Datenverkehr, den er überträgt.',
			'onboarding.vpnDisclosure.next' => 'Als Nächstes fragt Android, ob die Verbindung erlaubt werden soll.',
			'onboarding.vpnDisclosure.killSwitchLine' => '${_root.appName} verbindet sich über den VPN-Dienst von Android. Der Kill Switch funktioniert nur für Apps, die diesen Dienst nutzen dürfen.',
			'onboarding.vpnDisclosure.killSwitchNext' => 'Als Nächstes fragt Android, ob die Verbindung erlaubt werden soll, dann öffnen sich die VPN-Einstellungen.',
			'onboarding.notifications.title' => 'Benachrichtigungen',
			'onboarding.notifications.line' => 'Verbindungsstatus, Ankündigungen und App-Updates.',
			'onboarding.notifications.next' => 'Als Nächstes fragt Android, ob Benachrichtigungen erlaubt werden sollen.',
			'onboarding.notifications.dontAskAgain' => 'Nicht mehr fragen',
			'vpnConsent.alwaysOnElsewhere' => 'Eine andere App ist als durchgehend aktives VPN festgelegt',
			'vpnConsent.vpnSettings' => 'VPN-Einstellungen',
			'vpnConsent.taken' => 'Eine andere VPN-App hat die Verbindung übernommen',
			'batteryRequest.stoppedBySystem' => 'Das System hat das VPN im Hintergrund beendet',
			'linkWarning.title' => 'Link öffnen?',
			'linkWarning.line' => 'Das ist kein ${_root.appName}-Link. Öffnen auf eigene Gefahr.',
			'linkWarning.open' => 'Öffnen',
			'appUpdate.title' => ({required Object version}) => '${_root.appName} ${version}',
			'appUpdate.installed' => 'Installiert',
			'appUpdate.securityNote' => 'Diese Version behebt eine Sicherheitslücke.',
			'appUpdate.later' => 'Später',
			'appUpdate.update' => 'Aktualisieren',
			'appUpdate.opens.play' => 'Öffnet Google Play.',
			'appUpdate.opens.release' => 'Öffnet das Release auf GitHub.',
			'appUpdate.opens.download' => ({required Object size}) => 'Lädt ${size} MB herunter, danach bietet Android die Installation an.',
			'appUpdate.install' => 'Installieren',
			'appUpdate.disconnects' => 'Das VPN trennt sich während der Installation und verbindet sich danach selbst wieder.',
			'appUpdate.stopsDuringInstall' => 'Das VPN stoppt während der Installation. Zum Verbinden die App öffnen.',
			'appUpdate.connectsAfterInstall' => 'Das VPN verbindet sich nach der Installation selbst.',
			'appUpdate.autostartPath' => 'Optionen › Verbindung › Automatisch starten',
			'appUpdate.failed.network' => 'Keine Verbindung. Der Download wurde abgebrochen.',
			'appUpdate.failed.damaged' => 'Die Datei war beschädigt und wurde gelöscht.',
			'appUpdate.failed.refused' => 'Android hat das Update nicht installiert.',
			'appUpdate.tryAgain' => 'Erneut versuchen',
			'appUpdate.openRelease' => 'Release öffnen',
			'appUpdate.allow.title' => 'Installationen aus ${_root.appName} erlauben',
			'appUpdate.allow.line' => 'Android fragt einmal nach. „Dieser Quelle vertrauen“ aktivieren, dann zurückkehren.',
			'appUpdate.openSettings' => 'Einstellungen öffnen',
			'appUpdate.tvAllow.line' => 'Android installiert Updates nur aus erlaubten Apps.',
			'appUpdate.tvAllow.steps' => 'Einstellungen öffnen, ${_root.appName} aktivieren und Zurück drücken.',
			'appUpdate.tvAllow.where' => 'Falls sich die Einstellungen nicht öffnen',
			'appUpdate.tvAllow.path' => 'Einstellungen › Geräteeinstellungen › Sicherheit & Einschränkungen › Unbekannte Herkunft',
			_ => null,
		};
	}
}
