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
class TranslationsEs extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsEs({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.es,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <es>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final TranslationsEs _root = this; // ignore: unused_field

	@override 
	TranslationsEs $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsEs(meta: meta ?? this.$meta);

	// Translations
	@override String get appName => 'Glitch';
	@override late final _Translations$navigation$es navigation = _Translations$navigation$es._(_root);
	@override late final _Translations$common$es common = _Translations$common$es._(_root);
	@override late final _Translations$connect$es connect = _Translations$connect$es._(_root);
	@override late final _Translations$connectFailure$es connectFailure = _Translations$connectFailure$es._(_root);
	@override late final _Translations$connectionInfo$es connectionInfo = _Translations$connectionInfo$es._(_root);
	@override late final _Translations$logs$es logs = _Translations$logs$es._(_root);
	@override late final _Translations$inspector$es inspector = _Translations$inspector$es._(_root);
	@override late final _Translations$stream$es stream = _Translations$stream$es._(_root);
	@override late final _Translations$shareSheet$es shareSheet = _Translations$shareSheet$es._(_root);
	@override late final _Translations$record$es record = _Translations$record$es._(_root);
	@override late final _Translations$home$es home = _Translations$home$es._(_root);
	@override late final _Translations$addConfig$es addConfig = _Translations$addConfig$es._(_root);
	@override late final _Translations$editConfig$es editConfig = _Translations$editConfig$es._(_root);
	@override late final _Translations$configImport$es configImport = _Translations$configImport$es._(_root);
	@override late final _Translations$storeFailure$es storeFailure = _Translations$storeFailure$es._(_root);
	@override late final _Translations$providerGroup$es providerGroup = _Translations$providerGroup$es._(_root);
	@override late final _Translations$subscription$es subscription = _Translations$subscription$es._(_root);
	@override late final _Translations$serverSelection$es serverSelection = _Translations$serverSelection$es._(_root);
	@override late final _Translations$ping$es ping = _Translations$ping$es._(_root);
	@override late final _Translations$statusBar$es statusBar = _Translations$statusBar$es._(_root);
	@override late final _Translations$duration$es duration = _Translations$duration$es._(_root);
	@override late final _Translations$url$es url = _Translations$url$es._(_root);
	@override late final _Translations$geo$es geo = _Translations$geo$es._(_root);
	@override late final _Translations$routingRules$es routingRules = _Translations$routingRules$es._(_root);
	@override late final _Translations$balancer$es balancer = _Translations$balancer$es._(_root);
	@override late final _Translations$settings$es settings = _Translations$settings$es._(_root);
	@override late final _Translations$routingImport$es routingImport = _Translations$routingImport$es._(_root);
	@override late final _Translations$routingLink$es routingLink = _Translations$routingLink$es._(_root);
	@override late final _Translations$diagnostics$es diagnostics = _Translations$diagnostics$es._(_root);
	@override late final _Translations$accessibility$es accessibility = _Translations$accessibility$es._(_root);
	@override late final _Translations$tray$es tray = _Translations$tray$es._(_root);
	@override late final _Translations$notification$es notification = _Translations$notification$es._(_root);
	@override late final _Translations$notificationCentre$es notificationCentre = _Translations$notificationCentre$es._(_root);
	@override late final _Translations$subscriptionDetails$es subscriptionDetails = _Translations$subscriptionDetails$es._(_root);
	@override late final _Translations$linkConfirm$es linkConfirm = _Translations$linkConfirm$es._(_root);
	@override late final _Translations$hotspot$es hotspot = _Translations$hotspot$es._(_root);
	@override late final _Translations$proxy$es proxy = _Translations$proxy$es._(_root);
	@override late final _Translations$deviceLink$es deviceLink = _Translations$deviceLink$es._(_root);
	@override late final _Translations$scanner$es scanner = _Translations$scanner$es._(_root);
	@override late final _Translations$onboarding$es onboarding = _Translations$onboarding$es._(_root);
	@override late final _Translations$vpnConsent$es vpnConsent = _Translations$vpnConsent$es._(_root);
	@override late final _Translations$batteryRequest$es batteryRequest = _Translations$batteryRequest$es._(_root);
	@override late final _Translations$linkWarning$es linkWarning = _Translations$linkWarning$es._(_root);
	@override late final _Translations$appUpdate$es appUpdate = _Translations$appUpdate$es._(_root);
}

// Path: navigation
class _Translations$navigation$es extends Translations$navigation$en {
	_Translations$navigation$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get home => 'Inicio';
	@override String get info => 'Info';
	@override String get settings => 'Ajustes';
}

// Path: common
class _Translations$common$es extends Translations$common$en {
	_Translations$common$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get cancel => 'Cancelar';
	@override String get add => 'Añadir';
	@override String get edit => 'Editar';
	@override String get done => 'Listo';
	@override String get save => 'Guardar';
	@override String get delete => 'Eliminar';
	@override String get undo => 'Deshacer';
	@override String get refresh => 'Actualizar';
	@override String get search => 'Buscar';
	@override String get fold => 'Plegar';
	@override String get unfold => 'Desplegar';
	@override String get skip => 'Omitir';
	@override String get next => 'Siguiente';
	@override String get back => 'Atrás';
	@override String get kContinue => 'Continuar';
	@override String get notNow => 'Ahora no';
	@override String get scanWithPhone => 'Escanear con la cámara del teléfono';
	@override String get close => 'Cerrar';
	@override String get show => 'Mostrar';
	@override String get noInternet => 'Sin internet';
}

// Path: connect
class _Translations$connect$es extends Translations$connect$en {
	_Translations$connect$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get connect => 'CONECTAR';
	@override String get disconnect => 'DESCONECTAR';
	@override String get error => 'REINTENTAR';
}

// Path: connectFailure
class _Translations$connectFailure$es extends Translations$connectFailure$en {
	_Translations$connectFailure$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get nothingSelected => 'No hay nada a lo que conectarse';
	@override String get permissionDenied => 'Permiso de VPN denegado';
	@override String get selectionNotSaved => 'No se pudo guardar la elección y se perderá en el próximo inicio';
	@override String get coreConflict => 'Hay otra VPN activa';
	@override String get tunnelLost => 'VPN detenida por el sistema';
	@override String get other => 'No se pudo iniciar la VPN';
	@override String couldNotSwitch({required Object server}) => 'No se pudo cambiar. Sigue en ${server}.';
	@override String get changeNotApplied => 'No se pudo aplicar el cambio';
	@override String get switchUnconfirmed => 'No se pudo confirmar el cambio de servidor';
	@override String portInUse({required Object port}) => 'Puerto ${port} en uso';
	@override String get notEnoughStorage => 'Espacio insuficiente';
	@override String get systemProxyRefused => 'Windows rechazó el proxy del sistema';
	@override String get serverNotSupported => 'Servidor no compatible';
	@override String notSupportedInEngine({required Object engine}) => 'No compatible con ${engine}';
	@override String get serviceNotRunning => 'Servicio VPN no iniciado';
	@override String get alwaysOnElsewhere => 'VPN permanente: otra app';
	@override String get alwaysOnBlocksProxy => 'La VPN permanente bloquea el proxy';
	@override String get appAlreadyRunning => '${_root.appName} ya está en ejecución';
	@override String get invalidRule => 'Regla no válida';
}

// Path: connectionInfo
class _Translations$connectionInfo$es extends Translations$connectionInfo$en {
	_Translations$connectionInfo$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Información de conexión';
	@override String get provider => 'Proveedor';
	@override String get serverName => 'Nombre del servidor';
	@override String get country => 'País';
	@override String get protocol => 'Protocolo';
	@override String get ipv4 => 'IPv4';
	@override String get ipv6 => 'IPv6';
	@override late final _Translations$connectionInfo$address$es address = _Translations$connectionInfo$address$es._(_root);
	@override String get downloaded => 'Descargado';
	@override String get uploaded => 'Subido';
	@override String get duration => 'Duración';
	@override String get notSelected => 'Servidor no seleccionado';
	@override late final _Translations$connectionInfo$live$es live = _Translations$connectionInfo$live$es._(_root);
	@override late final _Translations$connectionInfo$state$es state = _Translations$connectionInfo$state$es._(_root);
}

// Path: logs
class _Translations$logs$es extends Translations$logs$en {
	_Translations$logs$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Registros';
	@override String get level => 'Nivel de registro';
	@override String get levelHead => 'Nivel';
	@override late final _Translations$logs$levels$es levels = _Translations$logs$levels$es._(_root);
	@override String get search => 'Buscar en registros';
}

// Path: inspector
class _Translations$inspector$es extends Translations$inspector$en {
	_Translations$inspector$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Inspector de rutas';
	@override String get search => 'Buscar hosts';
	@override String get networkHead => 'Red';
	@override String get hostHead => 'Host';
	@override String get startRecording => 'Iniciar grabación';
	@override String get stopRecording => 'Detener';
	@override String timeLeft({required Object time}) => 'Quedan ${time}';
	@override String get nothingRecorded => 'Nada grabado';
	@override String get noRoutes => 'Sin rutas';
	@override String get routes => 'Rutas';
	@override String routeCount({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${count} ruta',
		other: '${count} rutas',
	);
}

// Path: stream
class _Translations$stream$es extends Translations$stream$en {
	_Translations$stream$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get pause => 'Pausar';
	@override String get resume => 'Reanudar';
	@override String get clear => 'Borrar';
}

// Path: shareSheet
class _Translations$shareSheet$es extends Translations$shareSheet$en {
	_Translations$shareSheet$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get hideAppNames => 'Ocultar nombres de apps';
	@override String get copy => 'Copiar';
}

// Path: record
class _Translations$record$es extends Translations$record$en {
	_Translations$record$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get time => 'Hora';
	@override String get level => 'Nivel';
	@override String get component => 'Componente';
	@override String get message => 'Mensaje';
	@override String get network => 'Red';
	@override String get source => 'Origen';
	@override String get inbound => 'Inbound';
	@override String get outbound => 'Outbound';
	@override String get rule => 'Regla';
	@override String get port => 'Puerto';
	@override String get engine => 'Motor';
	@override String get copyJson => 'Copiar JSON';
	@override String notReported({required Object engine}) => '${engine} no lo informa';
}

// Path: home
class _Translations$home$es extends Translations$home$en {
	_Translations$home$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override late final _Translations$home$exit$es exit = _Translations$home$exit$es._(_root);
	@override String get balancer => 'Balanceador';
	@override String updated({required Object date}) => 'Actualizado: ${date}';
	@override late final _Translations$home$empty$es empty = _Translations$home$empty$es._(_root);
	@override String get delete => 'Eliminar';
	@override late final _Translations$home$confirmDelete$es confirmDelete = _Translations$home$confirmDelete$es._(_root);
	@override String get rename => 'Renombrar';
	@override late final _Translations$home$deleteServer$es deleteServer = _Translations$home$deleteServer$es._(_root);
	@override late final _Translations$home$status$es status = _Translations$home$status$es._(_root);
	@override String get killSwitchHolds => 'El kill switch bloquea internet';
	@override late final _Translations$home$action$es action = _Translations$home$action$es._(_root);
}

// Path: addConfig
class _Translations$addConfig$es extends Translations$addConfig$en {
	_Translations$addConfig$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Añadir configuración';
	@override String get titleShort => 'Añadir configuración';
	@override String get submit => 'Añadir';
	@override String added({required Object count}) => 'Añadidos: ${count}';
	@override String duplicates({required Object count}) => '${count} ya en el grupo';
	@override String rejected({required Object count}) => 'No se pudieron leer: ${count}';
	@override String unstored({required Object count}) => 'No se pudieron guardar: ${count}';
	@override String get unsupportedFormat => 'Formato no compatible';
	@override String rejectedEntry({required Object entry, required Object reason}) => '${entry}: ${reason}';
	@override String get addedTitle => 'Suscripción añadida';
	@override String get fieldPlaceholder => 'Pega una configuración o un enlace de suscripción';
	@override String get tvReceiveFromPhone => 'Recibir desde teléfono u ordenador';
	@override String get tvReceiveTitle => 'Recibir desde otro dispositivo';
	@override String get tvTypeLink => 'Escribir un enlace';
	@override String get tvImportFromFile => 'Importar desde archivo';
	@override String get tvFileUnreadable => 'No se pudo leer el archivo';
	@override String get tvFieldPlaceholder => 'Configuración o enlace de suscripción';
	@override String get insecureLink => 'enlace http inseguro';
	@override String get localLink => 'enlace a una dirección local';
	@override String get fetching => 'Obteniendo servidores…';
	@override String get subscriptionKind => 'Suscripción';
	@override String get valid => 'válida';
	@override String get done => 'Listo';
	@override late final _Translations$addConfig$camera$es camera = _Translations$addConfig$camera$es._(_root);
	@override late final _Translations$addConfig$formats$es formats = _Translations$addConfig$formats$es._(_root);
	@override late final _Translations$addConfig$facts$es facts = _Translations$addConfig$facts$es._(_root);
	@override late final _Translations$addConfig$failure$es failure = _Translations$addConfig$failure$es._(_root);
	@override late final _Translations$addConfig$exit$es exit = _Translations$addConfig$exit$es._(_root);
	@override String appLinks({required Object app}) => 'Enlaces de ${app} no compatibles';
	@override String get oneLinkOnly => 'Solo se admite un enlace';
	@override String get noLinkOrConfig => 'No hay enlace ni configuración';
}

// Path: editConfig
class _Translations$editConfig$es extends Translations$editConfig$en {
	_Translations$editConfig$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Editar configuración';
	@override String severalServers({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} servidor encontrado, deja uno',
		other: '${n} servidores encontrados, deja uno',
	);
	@override String get duplicate => 'Ya está en ${_root.serverSelection.myOwnServers}';
	@override late final _Translations$editConfig$discard$es discard = _Translations$editConfig$discard$es._(_root);
}

// Path: configImport
class _Translations$configImport$es extends Translations$configImport$en {
	_Translations$configImport$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get openLosesInput => '¿Abrir el enlace? Se perderá lo introducido';
	@override String get openStopsDiagnostics => '¿Abrir el enlace? El diagnóstico se detendrá';
	@override String get openDropsPrevious => '¿Abrir el enlace? El anterior no se añadirá';
	@override String get openEndsTvLink => '¿Abrir el enlace? Se cortará la conexión con la TV';
	@override String get openLosesReport => '¿Abrir el enlace? Se perderá el informe';
	@override String get openLosesReceived => '¿Abrir el enlace? Se perderá la configuración recibida';
	@override String get fullAccessAmneziaKey => 'Clave de AmneziaVPN con acceso completo';
	@override String unsupportedScheme({required Object scheme}) => 'Esquema «${scheme}» no admitido';
	@override String get notAConfigLink => 'Esto no es un enlace de configuración';
	@override String get malformedLink => 'No se pudo leer el enlace';
	@override String get missingEndpoint => 'El enlace no tiene dirección de servidor';
}

// Path: storeFailure
class _Translations$storeFailure$es extends Translations$storeFailure$en {
	_Translations$storeFailure$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'No se pudieron cargar los servidores guardados';
	@override String get keyUnavailable => 'El llavero del sistema no responde';
	@override String get unavailableHere => 'Los datos guardados no están disponibles en este dispositivo';
	@override String get startOver => 'Empezar de nuevo';
	@override String get windowsPassword => 'Si se restableció la contraseña de Windows, volver a usar la anterior podría restaurar el acceso.';
	@override String get confirm => '¿Empezar de nuevo?';
	@override String get loss => 'Se eliminarán todos los datos de ${_root.appName} de este dispositivo, incluidas las suscripciones, los servidores, las reglas y los ajustes.';
	@override String get deleteData => 'Eliminar datos';
	@override String get unreadable => 'No se pudo abrir la base de datos local.';
	@override String get notSaved => 'No se pudo escribir en la base de datos local, por lo que este cambio no se guardó.';
	@override String get retry => 'Reintentar';
}

// Path: providerGroup
class _Translations$providerGroup$es extends Translations$providerGroup$en {
	_Translations$providerGroup$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String permanent({required Object name}) => 'No se puede eliminar «${name}»';
	@override String get nameEmpty => 'El nombre no puede estar vacío';
	@override String get missing => 'Este grupo ya no existe';
	@override String get serverNameEmpty => 'El nombre no puede estar vacío';
	@override String get serverMissing => 'Este servidor ya no existe';
	@override String serverManaged({required Object name}) => 'Servidores gestionados por «${name}»';
	@override String serverConnected({required Object name}) => 'Estás conectado a través de «${name}»: desconéctate para eliminarlo';
	@override String groupConnected({required Object name}) => 'Estás conectado a través de un servidor de «${name}»: desconéctate para eliminar el grupo';
	@override String serverGroupMissing({required Object name}) => '«${name}» no se puede recuperar: su grupo ya no existe';
	@override String serverAlreadyInGroup({required Object name}) => '«${name}» no se puede recuperar: el mismo enlace está de nuevo en el grupo';
}

// Path: subscription
class _Translations$subscription$es extends Translations$subscription$en {
	_Translations$subscription$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get updating => 'Actualizando…';
	@override String get urlInvalid => 'Esta no es una dirección de suscripción';
	@override String limit({required Object value}) => 'Límite: ${value}';
	@override String limitReached({required Object value}) => 'Límite (alcanzado): ${value}';
	@override String expires({required Object date}) => 'Vence: ${date}';
	@override String get expired => 'Vencida';
	@override String get insecure => 'Aviso: el proveedor usa una conexión insegura (http)';
	@override String get paymentRequired => 'Pago requerido. Contacta con el proveedor';
	@override String get updateFailed => 'No se pudo actualizar, se reintentará';
	@override String get updateRejected => 'El proveedor rechazó la actualización';
	@override late final _Translations$subscription$expiresIn$es expiresIn = _Translations$subscription$expiresIn$es._(_root);
	@override String refill({required Object date}) => 'recarga ${date}';
	@override String resetsOn({required Object date}) => 'se restablece: ${date}';
	@override String updatedAt({required Object date}) => 'Actualizado el ${date}';
	@override String get geoFilesNotDownloaded => 'Aún no descargados';
	@override late final _Translations$subscription$noServers$es noServers = _Translations$subscription$noServers$es._(_root);
	@override late final _Translations$subscription$bypassKillSwitch$es bypassKillSwitch = _Translations$subscription$bypassKillSwitch$es._(_root);
	@override String triedAtNext({required Object time, required Object next}) => 'Último intento ${time}, próximo ${next}';
	@override String triedAt({required Object time}) => 'Último intento ${time}';
	@override String get pasteLink => 'Pegar enlace';
}

// Path: serverSelection
class _Translations$serverSelection$es extends Translations$serverSelection$en {
	_Translations$serverSelection$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get favourites => 'Favoritos';
	@override String get noResults => 'No se encontraron servidores';
	@override late final _Translations$serverSelection$serverMenu$es serverMenu = _Translations$serverSelection$serverMenu$es._(_root);
	@override String get update => 'Actualizar';
	@override String get myOwnServers => 'Mis servidores';
	@override String get chooseProvider => 'Elegir proveedor';
	@override late final _Translations$serverSelection$search$es search = _Translations$serverSelection$search$es._(_root);
	@override late final _Translations$serverSelection$auto$es auto = _Translations$serverSelection$auto$es._(_root);
	@override late final _Translations$serverSelection$meta$es meta = _Translations$serverSelection$meta$es._(_root);
	@override String serverCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} servidor',
		other: '${n} servidores',
	);
	@override String get pingAll => 'Medir ping de todos';
	@override String get stop => 'Detener';
	@override String stopPing({required Object measured, required Object total}) => 'Detener ping, ${measured} de ${total}';
	@override String get updateAll => 'Actualizar todo';
	@override String updateAllFailed({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'No se pudo actualizar ${n} suscripción',
		other: 'No se pudieron actualizar ${n} suscripciones',
	);
	@override late final _Translations$serverSelection$summary$es summary = _Translations$serverSelection$summary$es._(_root);
	@override String get account => 'Cuenta';
	@override String get renew => 'Renovar';
	@override String get support => 'Soporte';
	@override String get details => 'Detalles';
	@override String get share => 'Compartir';
	@override late final _Translations$serverSelection$shareRows$es shareRows = _Translations$serverSelection$shareRows$es._(_root);
	@override String get change => 'Cambiar';
	@override String get unencrypted => 'sin cifrar';
	@override String get tlsUnverified => 'TLS sin verificar';
	@override late final _Translations$serverSelection$table$es table = _Translations$serverSelection$table$es._(_root);
}

// Path: ping
class _Translations$ping$es extends Translations$ping$en {
	_Translations$ping$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get unit => 'ms';
	@override String get unavailable => 'n/d';
}

// Path: statusBar
class _Translations$statusBar$es extends Translations$statusBar$en {
	_Translations$statusBar$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get subscriptions => 'Suscripciones';
	@override String get none => 'ninguna aún';
	@override String get manageAll => 'Gestionar todo';
	@override String more({required Object n}) => '${n} más';
	@override String get nothingRunningLow => 'nada por agotarse';
}

// Path: duration
class _Translations$duration$es extends Translations$duration$en {
	_Translations$duration$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get hours => 'h';
}

// Path: url
class _Translations$url$es extends Translations$url$en {
	_Translations$url$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get schemeUnsupported => 'Solo se admiten direcciones http y https';
}

// Path: geo
class _Translations$geo$es extends Translations$geo$en {
	_Translations$geo$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get sourceMissing => 'Esta base de datos geo ya no existe';
	@override String get prepFailed => 'No se pudieron preparar las bases de datos geo';
	@override String get filesDamaged => 'Archivos geo dañados';
	@override String get sitesBypassVpn => 'Parte del tráfico omite la VPN';
	@override String get sitesBypassProxy => 'Parte del tráfico omite el proxy';
	@override late final _Translations$geo$refresh$es refresh = _Translations$geo$refresh$es._(_root);
}

// Path: routingRules
class _Translations$routingRules$es extends Translations$routingRules$en {
	_Translations$routingRules$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get groupMissing => 'Este grupo de reglas ya no existe';
	@override String groupManaged({required Object name}) => 'Las reglas de «${name}» se reemplazan en cada actualización';
	@override String get ruleMissing => 'Esta regla ya no existe';
	@override String get valueEmpty => 'El valor no puede estar vacío';
	@override String get appCannotReject => 'Una regla de app puede enrutar el tráfico, pero no bloquearlo';
	@override String entryInvalid({required Object value}) => '«${value}» no es una regla que esta app pueda aplicar';
}

// Path: balancer
class _Translations$balancer$es extends Translations$balancer$en {
	_Translations$balancer$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get xrayTitle => 'Balanceador de Xray';
	@override String get mihomoTitle => 'Balanceador de Mihomo';
	@override String get kDefault => 'Predeterminada';
	@override String get leastping => 'Menor latencia';
	@override String get random => 'Aleatoria';
	@override String get roundrobin => 'Turno rotatorio';
	@override String get urlTest => 'Prueba de URL';
	@override String get fallback => 'Reserva';
	@override String get loadBalance => 'Balanceo de carga';
	@override String get loadBalanceHash => 'Balanceo de carga (hash)';
}

// Path: settings
class _Translations$settings$es extends Translations$settings$en {
	_Translations$settings$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ajustes';
	@override String get interfaceSection => 'Interfaz';
	@override String get connectionSection => 'Conexión';
	@override String get announcementsSection => 'Anuncios';
	@override late final _Translations$settings$reduceMotion$es reduceMotion = _Translations$settings$reduceMotion$es._(_root);
	@override String get minimizeToTrayOnClose => 'Minimizar a la bandeja al cerrar';
	@override String get launchAtSignIn => 'Abrir al iniciar sesión';
	@override late final _Translations$settings$homeStyle$es homeStyle = _Translations$settings$homeStyle$es._(_root);
	@override late final _Translations$settings$connectButton$es connectButton = _Translations$settings$connectButton$es._(_root);
	@override late final _Translations$settings$advancedSettings$es advancedSettings = _Translations$settings$advancedSettings$es._(_root);
	@override late final _Translations$settings$language$es language = _Translations$settings$language$es._(_root);
	@override late final _Translations$settings$theme$es theme = _Translations$settings$theme$es._(_root);
	@override late final _Translations$settings$scale$es scale = _Translations$settings$scale$es._(_root);
	@override late final _Translations$settings$hwid$es hwid = _Translations$settings$hwid$es._(_root);
	@override late final _Translations$settings$routing$es routing = _Translations$settings$routing$es._(_root);
	@override late final _Translations$settings$dns$es dns = _Translations$settings$dns$es._(_root);
	@override late final _Translations$settings$disableIpv6$es disableIpv6 = _Translations$settings$disableIpv6$es._(_root);
	@override late final _Translations$settings$disableUdp$es disableUdp = _Translations$settings$disableUdp$es._(_root);
	@override late final _Translations$settings$tlsFingerprint$es tlsFingerprint = _Translations$settings$tlsFingerprint$es._(_root);
	@override late final _Translations$settings$pingAddress$es pingAddress = _Translations$settings$pingAddress$es._(_root);
	@override String get connectOnLaunch => 'Conectar al abrir';
	@override late final _Translations$settings$autostart$es autostart = _Translations$settings$autostart$es._(_root);
	@override late final _Translations$settings$tab$es tab = _Translations$settings$tab$es._(_root);
	@override String get aboutSection => 'Acerca de';
	@override late final _Translations$settings$engine$es engine = _Translations$settings$engine$es._(_root);
	@override late final _Translations$settings$mimic$es mimic = _Translations$settings$mimic$es._(_root);
	@override late final _Translations$settings$updates$es updates = _Translations$settings$updates$es._(_root);
	@override String get backgroundWifiOnly => 'Descargas automáticas solo con Wi-Fi';
	@override late final _Translations$settings$about$es about = _Translations$settings$about$es._(_root);
	@override late final _Translations$settings$killSwitch$es killSwitch = _Translations$settings$killSwitch$es._(_root);
	@override late final _Translations$settings$notifications$es notifications = _Translations$settings$notifications$es._(_root);
}

// Path: routingImport
class _Translations$routingImport$es extends Translations$routingImport$en {
	_Translations$routingImport$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Importar perfil de enrutamiento';
	@override String get name => 'Nombre';
	@override String get rules => 'Reglas';
	@override String get dnsThroughVpn => 'DNS a través de la VPN';
	@override String get dnsBypassVpn => 'DNS que omite la VPN';
	@override String get nameTaken => 'Ya existe un grupo con este nombre';
	@override String outsideVpn({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} regla envía tráfico fuera de la VPN',
		other: '${n} reglas envían tráfico fuera de la VPN',
	);
}

// Path: routingLink
class _Translations$routingLink$es extends Translations$routingLink$en {
	_Translations$routingLink$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override late final _Translations$routingLink$refused$es refused = _Translations$routingLink$refused$es._(_root);
}

// Path: diagnostics
class _Translations$diagnostics$es extends Translations$diagnostics$en {
	_Translations$diagnostics$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Diagnóstico';
	@override String get reportTitle => 'Informe de diagnóstico';
	@override String get checkAddresses => 'Direcciones de prueba';
	@override String get addAddress => 'Añadir dirección';
	@override String get addressRemoved => 'Dirección eliminada';
	@override String get run => 'Ejecutar';
	@override String get stop => 'Detener';
	@override String get waiting => 'En espera';
	@override String get connect => 'Conexión';
	@override String get checks => 'Test';
	@override String progress({required num n, required Object done}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${done} de ${n} servidor',
		other: '${done} de ${n} servidores',
	);
	@override String serversToCheck({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		other: '${n} servidores, ${checked} por comprobar',
	);
	@override String answering({required num n, required Object answering}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${answering} de ${n} servidor responde',
		other: '${answering} de ${n} servidores responden',
	);
	@override String stoppedAt({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Detenido en ${checked} de ${n} servidor',
		other: 'Detenido en ${checked} de ${n} servidores',
	);
	@override String get openProviderSupport => 'Abrir soporte del proveedor';
	@override String get saveFailed => 'No se pudo guardar el informe';
	@override late final _Translations$diagnostics$failure$es failure = _Translations$diagnostics$failure$es._(_root);
	@override late final _Translations$diagnostics$discard$es discard = _Translations$diagnostics$discard$es._(_root);
}

// Path: accessibility
class _Translations$accessibility$es extends Translations$accessibility$en {
	_Translations$accessibility$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get addFavourite => 'Añadir a favoritos';
	@override String get removeFavourite => 'Quitar de favoritos';
	@override String get pingServer => 'Medir ping del servidor';
	@override String get add => 'Añadir configuración';
	@override String get scanQr => 'Escanear código QR';
	@override String get notifications => 'Notificaciones';
	@override String get back => 'Atrás';
	@override String get backToTop => 'Volver arriba';
	@override String get close => 'Cerrar';
	@override String get minimize => 'Minimizar';
	@override String get paste => 'Pegar';
	@override String get update => 'Actualizar';
	@override String get copy => 'Copiar';
	@override String get share => 'Compartir';
	@override String get showAddress => 'Mostrar dirección';
	@override String get hideAddress => 'Ocultar dirección';
	@override String get moreOptions => 'Más opciones';
	@override String get connect => 'Conectar';
	@override String get disconnect => 'Desconectar';
	@override String get cancelConnection => 'Cancelar conexión';
	@override String get retry => 'Reintentar';
	@override String get connecting => 'Conectando';
}

// Path: tray
class _Translations$tray$es extends Translations$tray$en {
	_Translations$tray$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override late final _Translations$tray$status$es status = _Translations$tray$status$es._(_root);
	@override String get connect => 'Conectar';
	@override String get disconnect => 'Desconectar';
	@override String get showWindow => 'Mostrar ventana';
	@override String get quit => 'Salir de ${_root.appName}';
	@override String tooltip({required Object status}) => '${_root.appName}\n${status}';
	@override late final _Translations$tray$firstClose$es firstClose = _Translations$tray$firstClose$es._(_root);
	@override String proxy({required Object address}) => 'Proxy ${address}';
	@override String systemProxy({required Object address}) => 'Proxy del sistema ${address}';
	@override String get signInNeedsAdministrator => 'VPN no conectada. Se requieren permisos de administrador';
	@override String get signInKillSwitch => 'El kill switch bloquea internet';
}

// Path: notification
class _Translations$notification$es extends Translations$notification$en {
	_Translations$notification$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => _root.appName;
	@override String get channel => 'Estado de la VPN';
	@override String get connecting => 'Conectando…';
	@override String get connected => 'Conectado';
	@override String get disconnecting => 'Desconectando…';
	@override String get disconnectAction => 'Desconectar';
	@override late final _Translations$notification$units$es units = _Translations$notification$units$es._(_root);
	@override String get channelUpdates => 'Actualizaciones de la app';
	@override String get channelAnnouncements => 'Anuncios';
	@override String proxy({required Object address}) => 'Proxy ${address}';
}

// Path: notificationCentre
class _Translations$notificationCentre$es extends Translations$notificationCentre$en {
	_Translations$notificationCentre$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Notificaciones';
	@override String get empty => 'Sin notificaciones';
	@override late final _Translations$notificationCentre$time$es time = _Translations$notificationCentre$time$es._(_root);
	@override String get markAllRead => 'Marcar todo como leído';
	@override String get settings => 'Ajustes de notificaciones';
	@override String get clearAll => 'Borrar todo';
	@override String get cleared => 'Notificaciones borradas';
	@override String get dismiss => 'Descartar';
	@override String get unread => 'No leída';
	@override late final _Translations$notificationCentre$group$es group = _Translations$notificationCentre$group$es._(_root);
	@override late final _Translations$notificationCentre$kind$es kind = _Translations$notificationCentre$kind$es._(_root);
	@override String several({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} notificación nueva',
		other: '${n} notificaciones nuevas',
	);
	@override String get private => 'Nueva notificación';
}

// Path: subscriptionDetails
class _Translations$subscriptionDetails$es extends Translations$subscriptionDetails$en {
	_Translations$subscriptionDetails$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Detalles de la suscripción';
	@override late final _Translations$subscriptionDetails$section$es section = _Translations$subscriptionDetails$section$es._(_root);
	@override late final _Translations$subscriptionDetails$row$es row = _Translations$subscriptionDetails$row$es._(_root);
	@override String get intervalAuto => 'Auto';
	@override String get fromSettings => 'De los ajustes';
}

// Path: linkConfirm
class _Translations$linkConfirm$es extends Translations$linkConfirm$en {
	_Translations$linkConfirm$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override late final _Translations$linkConfirm$section$es section = _Translations$linkConfirm$section$es._(_root);
	@override late final _Translations$linkConfirm$row$es row = _Translations$linkConfirm$row$es._(_root);
}

// Path: hotspot
class _Translations$hotspot$es extends Translations$hotspot$en {
	_Translations$hotspot$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Punto de acceso Wi-Fi';
	@override late final _Translations$hotspot$state$es state = _Translations$hotspot$state$es._(_root);
	@override late final _Translations$hotspot$reason$es reason = _Translations$hotspot$reason$es._(_root);
	@override late final _Translations$hotspot$unavailable$es unavailable = _Translations$hotspot$unavailable$es._(_root);
	@override String get retry => 'Reintentar';
	@override String get share => 'Compartir Wi-Fi';
	@override String get network => 'Red Wi-Fi';
	@override String get name => 'Nombre de red';
	@override String get password => 'Contraseña';
	@override String passwordShort({required Object min}) => 'Al menos ${min} caracteres';
	@override String passwordLong({required Object max}) => 'Como máximo ${max} caracteres';
	@override String get passwordChars => 'Solo letras latinas, números y símbolos';
	@override String blockLimit({required Object max}) => 'Se pueden bloquear hasta ${max} dispositivos';
	@override String get band => 'Banda';
	@override String get bandAuto => 'Auto';
	@override String get band24 => '2,4 GHz';
	@override String get band5 => '5 GHz';
	@override String get blockWithoutVpn => 'Bloquear conexiones sin VPN';
	@override String get blockLockedByKillSwitch => 'El kill switch está activado';
	@override String get devices => 'Dispositivos';
	@override String deviceCount({required Object count, required Object max}) => '${count} de ${max}';
	@override String get noDevices => 'Ningún dispositivo conectado';
	@override String get unnamedDevice => 'Dispositivo sin nombre';
	@override String get block => 'Bloquear';
	@override String get unblock => 'Desbloquear';
	@override String get blocked => 'Bloqueado';
	@override String get showPassword => 'Mostrar contraseña';
	@override String get hidePassword => 'Ocultar contraseña';
	@override String get newPassword => 'Nueva contraseña';
}

// Path: proxy
class _Translations$proxy$es extends Translations$proxy$en {
	_Translations$proxy$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override late final _Translations$proxy$mode$es mode = _Translations$proxy$mode$es._(_root);
	@override String get scope => 'Las apps sin proxy se conectan directamente';
	@override String get auth => 'Autenticación';
	@override String get noAuth => 'Sin autenticación';
	@override String get login => 'Usuario';
	@override String get characters => 'Letras latinas, números y - . _ ~';
	@override late final _Translations$proxy$warning$es warning = _Translations$proxy$warning$es._(_root);
	@override late final _Translations$proxy$port$es port = _Translations$proxy$port$es._(_root);
	@override late final _Translations$proxy$disableAuth$es disableAuth = _Translations$proxy$disableAuth$es._(_root);
	@override String get notRunning => 'Proxy detenido';
	@override String get systemNotRunning => 'Proxy del sistema detenido';
	@override String get copyAsUrl => 'Copiar como URL';
}

// Path: deviceLink
class _Translations$deviceLink$es extends Translations$deviceLink$en {
	_Translations$deviceLink$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get sendToTv => 'Enviar a la TV';
	@override String get receiveFromTv => 'Recibir desde la TV';
	@override String get sendToAnotherDevice => 'Enviar a otro dispositivo';
	@override String get chooseSendToTv => 'En ${_root.appName} del otro dispositivo, elige «Enviar a la TV» e introduce la dirección y el código';
	@override String get chooseReceiveFromTv => 'En ${_root.appName} del otro dispositivo, elige «Recibir desde la TV» e introduce la dirección y el código';
	@override String get scanWithCamera => 'Escanea con la cámara del teléfono';
	@override String get sameNetwork => 'Ambos dispositivos en la misma red';
	@override String get address => 'Dirección';
	@override String get code => 'Código';
	@override String closesIn({required Object time}) => 'Se cierra en ${time}';
	@override String get codeExpired => 'Código caducado';
	@override String get newCode => 'Código nuevo';
	@override String get send => 'Enviar';
	@override String records({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} registro',
		other: '${n} registros',
	);
	@override String sentTo({required Object name}) => 'Enviado a ${name}';
	@override String get pressAddOnTv => 'Pulsa Añadir en la TV';
	@override String get codeSource => 'Se muestran en la TV bajo el código QR';
	@override String get connect => 'Conectar';
	@override String wrongCode({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Código incorrecto, queda ${n} intento',
		other: 'Código incorrecto, quedan ${n} intentos',
	);
	@override String get codeExpiredHint => 'Código caducado. Pulsa Código nuevo en la TV';
	@override String get pressNewCode => 'Pulsa Código nuevo en la TV';
	@override String get tvNotReached => 'No se encontró la TV';
	@override String get scanAgain => 'Escanear de nuevo';
	@override String get tooLarge => 'Demasiado grande para transferir';
	@override String get connectionLost => 'Conexión perdida. Inténtalo de nuevo';
	@override String get unreadableData => 'No se pueden leer los datos';
	@override String get closed => 'Conexión cerrada';
	@override String to({required Object name}) => 'Para: ${name}';
	@override String from({required Object name}) => 'De: ${name}';
	@override String receivingFrom({required Object name}) => 'Recibiendo desde ${name}';
	@override String get receivingFromAnotherDevice => 'Recibiendo desde otro dispositivo';
	@override String get tvName => 'TV';
	@override String get noNetwork => 'Sin conexión de red';
	@override String get noNetworkHint => 'Conecta la TV a Wi-Fi o Ethernet';
	@override String sendingTo({required Object name}) => 'Enviando a ${name}';
	@override String get sendingToAnotherDevice => 'Enviando a otro dispositivo';
}

// Path: scanner
class _Translations$scanner$es extends Translations$scanner$en {
	_Translations$scanner$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Escanear código QR';
	@override String get notGlitchCode => 'No es un código de ${_root.appName}';
	@override String get connecting => 'Conectando';
}

// Path: onboarding
class _Translations$onboarding$es extends Translations$onboarding$en {
	_Translations$onboarding$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override late final _Translations$onboarding$addServers$es addServers = _Translations$onboarding$addServers$es._(_root);
	@override String get changeLater => 'Se puede cambiar más tarde en Ajustes';
	@override late final _Translations$onboarding$homeStyle$es homeStyle = _Translations$onboarding$homeStyle$es._(_root);
	@override late final _Translations$onboarding$mode$es mode = _Translations$onboarding$mode$es._(_root);
	@override String get otherWays => 'Otras formas';
	@override late final _Translations$onboarding$vpnDisclosure$es vpnDisclosure = _Translations$onboarding$vpnDisclosure$es._(_root);
	@override late final _Translations$onboarding$notifications$es notifications = _Translations$onboarding$notifications$es._(_root);
}

// Path: vpnConsent
class _Translations$vpnConsent$es extends Translations$vpnConsent$en {
	_Translations$vpnConsent$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get alwaysOnElsewhere => 'Otra app está configurada como VPN siempre activada';
	@override String get vpnSettings => 'Ajustes de VPN';
	@override String get taken => 'Otra app de VPN tomó el control de la conexión';
}

// Path: batteryRequest
class _Translations$batteryRequest$es extends Translations$batteryRequest$en {
	_Translations$batteryRequest$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get stoppedBySystem => 'El sistema detuvo la VPN en segundo plano';
}

// Path: linkWarning
class _Translations$linkWarning$es extends Translations$linkWarning$en {
	_Translations$linkWarning$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => '¿Abrir este enlace?';
	@override String get line => 'No es un enlace de ${_root.appName}. Ábrelo bajo tu responsabilidad.';
	@override String get open => 'Abrir';
}

// Path: appUpdate
class _Translations$appUpdate$es extends Translations$appUpdate$en {
	_Translations$appUpdate$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String title({required Object version}) => '${_root.appName} ${version}';
	@override String get installed => 'Instalada';
	@override String get securityNote => 'Esta versión corrige una vulnerabilidad.';
	@override String get later => 'Más tarde';
	@override String get update => 'Actualizar';
	@override late final _Translations$appUpdate$opens$es opens = _Translations$appUpdate$opens$es._(_root);
	@override String get install => 'Instalar';
	@override String get disconnects => 'La VPN se desconecta durante la instalación y se reconecta sola.';
	@override String get stopsDuringInstall => 'La VPN se detiene durante la instalación. Abre la app para reconectar.';
	@override String get connectsAfterInstall => 'La VPN se conecta sola tras la instalación.';
	@override String get autostartPath => 'Ajustes › Conexión › Iniciar automáticamente';
	@override late final _Translations$appUpdate$failed$es failed = _Translations$appUpdate$failed$es._(_root);
	@override String get tryAgain => 'Reintentar';
	@override String get openRelease => 'Abrir versión';
	@override late final _Translations$appUpdate$allow$es allow = _Translations$appUpdate$allow$es._(_root);
	@override String get openSettings => 'Abrir ajustes';
	@override late final _Translations$appUpdate$tvAllow$es tvAllow = _Translations$appUpdate$tvAllow$es._(_root);
}

// Path: connectionInfo.address
class _Translations$connectionInfo$address$es extends Translations$connectionInfo$address$en {
	_Translations$connectionInfo$address$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get pending => 'Aún sin informar';
	@override String get disabled => 'Desactivado en esta sesión';
	@override String get failed => 'No se pudo determinar';
	@override String get absent => 'No disponible';
}

// Path: connectionInfo.live
class _Translations$connectionInfo$live$es extends Translations$connectionInfo$live$en {
	_Translations$connectionInfo$live$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String balancing({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Balanceando en ${n} servidor',
		other: 'Balanceando entre ${n} servidores',
	);
}

// Path: connectionInfo.state
class _Translations$connectionInfo$state$es extends Translations$connectionInfo$state$en {
	_Translations$connectionInfo$state$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get connected => 'Conectado';
	@override String get connecting => 'Conectando';
	@override String get tunnelGone => 'VPN desactivada, conectando';
	@override String get reconnecting => 'Reconectando';
	@override String get disconnecting => 'Desconectando';
	@override String get disconnected => 'Desconectado';
	@override String get error => 'Error';
}

// Path: logs.levels
class _Translations$logs$levels$es extends Translations$logs$levels$en {
	_Translations$logs$levels$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get off => 'Desactivado';
	@override String get errors => 'Error';
	@override String get info => 'Info';
	@override String get debug => 'Debug';
}

// Path: home.exit
class _Translations$home$exit$es extends Translations$home$exit$en {
	_Translations$home$exit$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => '¿Salir de ${_root.appName}?';
	@override String get body => 'La VPN sigue activa.';
	@override String get verb => 'Salir';
}

// Path: home.empty
class _Translations$home$empty$es extends Translations$home$empty$en {
	_Translations$home$empty$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sin servidores';
	@override String get description => 'Añade tu suscripción de VPN o tu propia configuración';
	@override String get action => 'Añadir configuración';
}

// Path: home.confirmDelete
class _Translations$home$confirmDelete$es extends Translations$home$confirmDelete$en {
	_Translations$home$confirmDelete$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get providerTitle => '¿Eliminar proveedor?';
	@override String get providerBody => 'Sus servidores y su grupo de enrutamiento también se eliminan.';
	@override String get providerInUseBody => 'La VPN se desconectará. Se eliminarán los servidores y las reglas del proveedor';
	@override String get serverInUseBody => 'La VPN se desconectará';
	@override String get providerInUseKillSwitchBody => 'La VPN se desconectará y el kill switch bloqueará internet. Se eliminarán los servidores y las reglas del proveedor';
	@override String get serverInUseKillSwitchBody => 'La VPN se desconectará y el kill switch bloqueará internet';
	@override String get providerInUseProxyBody => 'El proxy se desconectará. Se eliminarán los servidores y las reglas del proveedor';
	@override String get serverInUseProxyBody => 'El proxy se desconectará';
	@override String get serverTitle => '¿Eliminar servidor?';
}

// Path: home.deleteServer
class _Translations$home$deleteServer$es extends Translations$home$deleteServer$en {
	_Translations$home$deleteServer$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get message => 'Servidor eliminado';
	@override String get undo => 'Deshacer';
}

// Path: home.status
class _Translations$home$status$es extends Translations$home$status$en {
	_Translations$home$status$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get notConnected => 'No conectado';
	@override String get noServer => 'Sin servidor';
	@override String get collecting => 'Recopilando información';
	@override String get switching => 'Cambiando';
	@override String switchingTo({required Object server}) => 'Cambiando a ${server}';
	@override String get waitingForNetwork => 'Esperando la red';
}

// Path: home.action
class _Translations$home$action$es extends Translations$home$action$en {
	_Translations$home$action$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get changeServer => 'Cambiar servidor';
	@override String get changePort => 'Cambiar puerto';
	@override String get vpnMode => 'Modo VPN';
	@override String get proxyMode => 'Modo Proxy';
	@override String get connect => 'Conectar';
}

// Path: addConfig.camera
class _Translations$addConfig$camera$es extends Translations$addConfig$camera$en {
	_Translations$addConfig$camera$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get off => 'El acceso a la cámara está desactivado';
	@override String get allow => 'Permitir acceso';
	@override String get unavailable => 'La cámara no está disponible';
}

// Path: addConfig.formats
class _Translations$addConfig$formats$es extends Translations$addConfig$formats$en {
	_Translations$addConfig$formats$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get toggle => 'Formatos admitidos';
	@override String get deepLinks => 'Deep links';
	@override String get serverLinks => 'Enlaces de servidor';
	@override String get configFiles => 'Archivos de configuración';
	@override String docs({required Object host}) => 'Más información en ${host}';
}

// Path: addConfig.facts
class _Translations$addConfig$facts$es extends Translations$addConfig$facts$en {
	_Translations$addConfig$facts$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get servers => 'Servidores';
	@override String get trafficLimit => 'Límite de tráfico';
	@override String get trafficReset => 'El límite se restablece';
	@override String get expires => 'Vence';
}

// Path: addConfig.failure
class _Translations$addConfig$failure$es extends Translations$addConfig$failure$en {
	_Translations$addConfig$failure$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String serverUnavailable({required Object status}) => 'Servidor no disponible (${status})';
	@override String tooManyRequests({required Object status}) => 'Demasiadas solicitudes (${status})';
	@override String get timeout => 'Tiempo de espera agotado';
	@override String get tls => 'Error en el handshake TLS';
	@override String notFound({required Object status}) => 'No encontrado (${status})';
	@override String rejected({required Object status}) => 'Rechazado por el proveedor (${status})';
	@override String get other => 'No se pudo obtener';
}

// Path: addConfig.exit
class _Translations$addConfig$exit$es extends Translations$addConfig$exit$en {
	_Translations$addConfig$exit$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => '¿Dejar de añadir?';
	@override String get body => 'No se guardará nada.';
	@override String get verb => 'Detener';
}

// Path: editConfig.discard
class _Translations$editConfig$discard$es extends Translations$editConfig$discard$en {
	_Translations$editConfig$discard$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => '¿Descartar los cambios?';
	@override String get body => 'El servidor conserva su configuración.';
	@override String get verb => 'Descartar';
}

// Path: subscription.expiresIn
class _Translations$subscription$expiresIn$es extends Translations$subscription$expiresIn$en {
	_Translations$subscription$expiresIn$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String days({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Vence en ${n} día',
		other: 'Vence en ${n} días',
	);
	@override String hours({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Vence en ${n} hora',
		other: 'Vence en ${n} horas',
	);
	@override String minutes({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Vence en ${n} minuto',
		other: 'Vence en ${n} minutos',
	);
}

// Path: subscription.noServers
class _Translations$subscription$noServers$es extends Translations$subscription$noServers$en {
	_Translations$subscription$noServers$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get unreachable => 'Dirección inaccesible';
	@override String hostTimedOut({required Object host}) => '${host}, tiempo de espera agotado';
	@override String get deviceLimit => 'Límite de dispositivos';
	@override String get expired => 'Suscripción vencida';
	@override String get trafficUsed => 'Tráfico agotado';
	@override String resets({required Object date}) => 'Se restablece ${date}';
	@override String get noSubscription => 'No hay ninguna suscripción en este enlace';
	@override String get tooLarge => 'Suscripción demasiado grande';
	@override String get insecureRedirect => 'El enlace lleva a http inseguro';
	@override String get unsupportedFormat => 'Formato no admitido';
	@override String get killSwitch => 'Descarga bloqueada por Kill switch';
	@override String get connectOrTurnOff => 'Conéctate o desactiva Kill switch';
	@override String get restartComputer => 'Reinicia el ordenador';
	@override late final _Translations$subscription$noServers$letThrough$es letThrough = _Translations$subscription$noServers$letThrough$es._(_root);
}

// Path: subscription.bypassKillSwitch
class _Translations$subscription$bypassKillSwitch$es extends Translations$subscription$bypassKillSwitch$en {
	_Translations$subscription$bypassKillSwitch$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String update({required Object name}) => '¿Actualizar «${name}» omitiendo el kill switch?';
	@override String get updateAll => '¿Actualizar todas las suscripciones omitiendo el kill switch?';
	@override String get add => '¿Añadir la suscripción omitiendo el kill switch?';
	@override String request({required Object host}) => 'La solicitud a ${host} se envía sin VPN.';
	@override String requestUnencrypted({required Object host}) => 'La solicitud a ${host} se envía sin VPN ni cifrado.';
	@override String get requests => 'Las solicitudes a los proveedores se envían sin VPN.';
	@override String get requestsPartlyUnencrypted => 'Las solicitudes a los proveedores se envían sin VPN, no todas cifradas.';
	@override String connectToUpdate({required Object request}) => '${request} Para actualizar a través de la VPN, conéctate primero.';
	@override String connectToLoad({required Object request}) => '${request} Para cargar la suscripción a través de la VPN, conéctate primero.';
}

// Path: serverSelection.serverMenu
class _Translations$serverSelection$serverMenu$es extends Translations$serverSelection$serverMenu$en {
	_Translations$serverSelection$serverMenu$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get addFavourite => 'Añadir a favoritos';
	@override String get removeFavourite => 'Quitar de favoritos';
	@override String get checkPing => 'Medir ping';
	@override String get editConfig => 'Editar configuración';
}

// Path: serverSelection.search
class _Translations$serverSelection$search$es extends Translations$serverSelection$search$en {
	_Translations$serverSelection$search$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get all => 'Buscar por nombre, protocolo o país';
	@override String get allServers => 'Buscar en todos los servidores';
	@override String inProvider({required Object provider}) => 'Buscar en ${provider}';
}

// Path: serverSelection.auto
class _Translations$serverSelection$auto$es extends Translations$serverSelection$auto$en {
	_Translations$serverSelection$auto$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Auto';
	@override String get chip => 'Automático';
	@override String get allProviders => 'Todos los proveedores';
}

// Path: serverSelection.meta
class _Translations$serverSelection$meta$es extends Translations$serverSelection$meta$en {
	_Translations$serverSelection$meta$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get paymentRequired => 'Pago requerido';
	@override String get trafficEnded => 'tráfico agotado';
	@override String traffic({required Object used, required Object limit, required Object unit}) => '${used} de ${limit} ${unit}';
}

// Path: serverSelection.summary
class _Translations$serverSelection$summary$es extends Translations$serverSelection$summary$en {
	_Translations$serverSelection$summary$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get limitReached => 'Límite (alcanzado)';
	@override String get checkPing => 'Medir ping';
}

// Path: serverSelection.shareRows
class _Translations$serverSelection$shareRows$es extends Translations$serverSelection$shareRows$en {
	_Translations$serverSelection$shareRows$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get server => 'Servidor';
	@override String get link => 'Enlace';
	@override String get config => 'Configuración';
}

// Path: serverSelection.table
class _Translations$serverSelection$table$es extends Translations$serverSelection$table$en {
	_Translations$serverSelection$table$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get server => 'Servidor';
	@override String get ping => 'Ping';
	@override String get updated => 'Fecha';
}

// Path: geo.refresh
class _Translations$geo$refresh$es extends Translations$geo$refresh$en {
	_Translations$geo$refresh$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get tooLarge => 'La base de datos geo es demasiado grande para descargarla';
	@override String get unreachable => 'No se pudo descargar la base de datos geo';
	@override String get unparseable => 'El archivo descargado no es una base de datos geo válida';
}

// Path: settings.reduceMotion
class _Translations$settings$reduceMotion$es extends Translations$settings$reduceMotion$en {
	_Translations$settings$reduceMotion$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Reducir movimiento';
	@override String get description => 'Logotipo y botón de conexión fijos';
}

// Path: settings.homeStyle
class _Translations$settings$homeStyle$es extends Translations$settings$homeStyle$en {
	_Translations$settings$homeStyle$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Estilo de Inicio';
	@override String get button => 'Botón';
	@override String get list => 'Lista';
	@override String get table => 'Tabla';
}

// Path: settings.connectButton
class _Translations$settings$connectButton$es extends Translations$settings$connectButton$en {
	_Translations$settings$connectButton$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Botón de conexión';
	@override String get glitchDog => 'Glitch Dog';
	@override String get powerComet => 'Power Comet';
}

// Path: settings.advancedSettings
class _Translations$settings$advancedSettings$es extends Translations$settings$advancedSettings$en {
	_Translations$settings$advancedSettings$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ajustes avanzados';
	@override String get description => 'Enrutamiento, DNS y conexión al completo';
}

// Path: settings.language
class _Translations$settings$language$es extends Translations$settings$language$en {
	_Translations$settings$language$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Idioma';
	@override String get en => 'English';
	@override String get ru => 'Русский';
	@override String get de => 'Deutsch';
	@override String get es => 'Español';
	@override String get tr => 'Türkçe';
	@override String get zh => '中文';
}

// Path: settings.theme
class _Translations$settings$theme$es extends Translations$settings$theme$en {
	_Translations$settings$theme$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Tema de la app';
	@override String get dark => 'Oscuro';
	@override String get lightNeutral => 'Claro neutro';
	@override String get lightRose => 'Claro rosa';
	@override String get lightCyan => 'Claro cian';
}

// Path: settings.scale
class _Translations$settings$scale$es extends Translations$settings$scale$en {
	_Translations$settings$scale$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Escala de la interfaz';
}

// Path: settings.hwid
class _Translations$settings$hwid$es extends Translations$settings$hwid$en {
	_Translations$settings$hwid$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Compartir HWID con proveedores';
	@override String get description => 'Para el límite de dispositivos';
	@override late final _Translations$settings$hwid$change$es change = _Translations$settings$hwid$change$es._(_root);
	@override late final _Translations$settings$hwid$turnOff$es turnOff = _Translations$settings$hwid$turnOff$es._(_root);
}

// Path: settings.routing
class _Translations$settings$routing$es extends Translations$settings$routing$en {
	_Translations$settings$routing$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Enrutamiento';
	@override late final _Translations$settings$routing$catchAll$es catchAll = _Translations$settings$routing$catchAll$es._(_root);
	@override String get userRules => 'Mis reglas';
	@override String get providerRules => 'Reglas de proveedores';
	@override String get rulesLabel => 'Reglas';
	@override String get noRules => 'Sin reglas';
	@override String get noRulesAllDirect => 'Sin reglas, todo el tráfico va directo';
	@override String get addRule => 'Añadir regla';
	@override String get openRule => 'Abrir regla';
	@override late final _Translations$settings$routing$invalid$es invalid = _Translations$settings$routing$invalid$es._(_root);
	@override late final _Translations$settings$routing$ruleKind$es ruleKind = _Translations$settings$routing$ruleKind$es._(_root);
	@override late final _Translations$settings$routing$ruleOutcome$es ruleOutcome = _Translations$settings$routing$ruleOutcome$es._(_root);
	@override late final _Translations$settings$routing$appPicker$es appPicker = _Translations$settings$routing$appPicker$es._(_root);
	@override String get entityHint => 'valor';
	@override late final _Translations$settings$routing$textView$es textView = _Translations$settings$routing$textView$es._(_root);
	@override late final _Translations$settings$routing$geo$es geo = _Translations$settings$routing$geo$es._(_root);
	@override late final _Translations$settings$routing$viewMode$es viewMode = _Translations$settings$routing$viewMode$es._(_root);
	@override late final _Translations$settings$routing$scope$es scope = _Translations$settings$routing$scope$es._(_root);
	@override String get appliesTo => 'Se aplica a';
	@override String get orderNote => 'Gana el primer grupo que se aplica';
	@override late final _Translations$settings$routing$fakeIp$es fakeIp = _Translations$settings$routing$fakeIp$es._(_root);
	@override late final _Translations$settings$routing$dns$es dns = _Translations$settings$routing$dns$es._(_root);
	@override late final _Translations$settings$routing$domainStrategy$es domainStrategy = _Translations$settings$routing$domainStrategy$es._(_root);
	@override late final _Translations$settings$routing$dnsServer$es dnsServer = _Translations$settings$routing$dnsServer$es._(_root);
	@override late final _Translations$settings$routing$group$es group = _Translations$settings$routing$group$es._(_root);
	@override late final _Translations$settings$routing$newGroup$es newGroup = _Translations$settings$routing$newGroup$es._(_root);
	@override late final _Translations$settings$routing$profile$es profile = _Translations$settings$routing$profile$es._(_root);
	@override late final _Translations$settings$routing$preview$es preview = _Translations$settings$routing$preview$es._(_root);
	@override String get chooseApps => 'Elegir apps';
	@override String get chooseProcesses => 'Elegir procesos';
	@override late final _Translations$settings$routing$mode$es mode = _Translations$settings$routing$mode$es._(_root);
	@override late final _Translations$settings$routing$list$es list = _Translations$settings$routing$list$es._(_root);
	@override late final _Translations$settings$routing$outcome$es outcome = _Translations$settings$routing$outcome$es._(_root);
	@override late final _Translations$settings$routing$route$es route = _Translations$settings$routing$route$es._(_root);
	@override late final _Translations$settings$routing$entryKind$es entryKind = _Translations$settings$routing$entryKind$es._(_root);
	@override late final _Translations$settings$routing$entryStatus$es entryStatus = _Translations$settings$routing$entryStatus$es._(_root);
	@override late final _Translations$settings$routing$entryLeftOut$es entryLeftOut = _Translations$settings$routing$entryLeftOut$es._(_root);
	@override String moreRules({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} regla más en modo Avanzado',
		other: '${n} reglas más en modo Avanzado',
	);
	@override String namedInTable({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} regla con servidor está en «Tabla»',
		other: '${n} reglas con servidor están en «Tabla»',
	);
	@override String get adsPreset => 'Anuncios y rastreadores';
	@override String get ownServers => 'Solo sus servidores';
	@override late final _Translations$settings$routing$outOfForce$es outOfForce = _Translations$settings$routing$outOfForce$es._(_root);
	@override String get priority => 'Prioridad';
	@override String removed({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Regla eliminada',
		other: '${n} reglas eliminadas',
	);
	@override String get splitTunneling => 'Túnel dividido';
	@override String appCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} app',
		other: '${n} apps',
	);
	@override late final _Translations$settings$routing$wizard$es wizard = _Translations$settings$routing$wizard$es._(_root);
	@override late final _Translations$settings$routing$form$es form = _Translations$settings$routing$form$es._(_root);
	@override String selected({required Object count}) => 'Seleccionados: ${count}';
	@override late final _Translations$settings$routing$filter$es filter = _Translations$settings$routing$filter$es._(_root);
}

// Path: settings.dns
class _Translations$settings$dns$es extends Translations$settings$dns$en {
	_Translations$settings$dns$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get serverPlaceholder => '1.1.1.1';
	@override String get serverFormats => 'Formatos admitidos: ip (puerto opcional), https://, quic://, tls://, tcp://';
}

// Path: settings.disableIpv6
class _Translations$settings$disableIpv6$es extends Translations$settings$disableIpv6$en {
	_Translations$settings$disableIpv6$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Desactivar IPv6';
	@override String get description => 'Evita fugas de IPv6';
}

// Path: settings.disableUdp
class _Translations$settings$disableUdp$es extends Translations$settings$disableUdp$en {
	_Translations$settings$disableUdp$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Desactivar UDP';
	@override String get warning => 'QUIC, DoH y WebRTC dejan de funcionar';
}

// Path: settings.tlsFingerprint
class _Translations$settings$tlsFingerprint$es extends Translations$settings$tlsFingerprint$en {
	_Translations$settings$tlsFingerprint$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Huella TLS';
	@override String get description => 'Sustituye la huella del servidor';
	@override String get fromServer => 'Del servidor';
}

// Path: settings.pingAddress
class _Translations$settings$pingAddress$es extends Translations$settings$pingAddress$en {
	_Translations$settings$pingAddress$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Dirección de ping';
	@override String get description => 'También comprueba la conexión';
	@override String get kDefault => 'Predeterminada';
	@override String get custom => 'Personalizada';
}

// Path: settings.autostart
class _Translations$settings$autostart$es extends Translations$settings$autostart$en {
	_Translations$settings$autostart$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Iniciar automáticamente';
	@override String get description => 'Se inicia con el dispositivo';
	@override late final _Translations$settings$autostart$vpnAccess$es vpnAccess = _Translations$settings$autostart$vpnAccess$es._(_root);
	@override late final _Translations$settings$autostart$batteryUsage$es batteryUsage = _Translations$settings$autostart$batteryUsage$es._(_root);
	@override String get xiaomiAutostart => 'Inicio automático';
	@override String get unreadable => 'No se puede comprobar';
	@override String get on => 'Activado';
	@override String get off => 'Desactivado';
}

// Path: settings.tab
class _Translations$settings$tab$es extends Translations$settings$tab$en {
	_Translations$settings$tab$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get general => 'General';
	@override String get connection => 'Conexión';
	@override String get about => 'Acerca de';
}

// Path: settings.engine
class _Translations$settings$engine$es extends Translations$settings$engine$en {
	_Translations$settings$engine$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Motor';
	@override String get auto => 'AUTO';
	@override String get unavailable => 'No está en esta compilación';
}

// Path: settings.mimic
class _Translations$settings$mimic$es extends Translations$settings$mimic$en {
	_Translations$settings$mimic$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Disfrazar como app';
	@override String get description => 'Nombre e icono en la pantalla de inicio';
	@override String get weather => 'Fast Weather';
	@override String get camera => 'Easy Cam';
	@override String get glitch => _root.appName;
	@override late final _Translations$settings$mimic$confirm$es confirm = _Translations$settings$mimic$confirm$es._(_root);
}

// Path: settings.updates
class _Translations$settings$updates$es extends Translations$settings$updates$en {
	_Translations$settings$updates$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Descargar actualizaciones';
	@override String get description => 'Suscripciones y archivos geo';
	@override String get direct => 'Directo';
	@override String get proxy => 'A través de mi proxy';
	@override String get server => 'A través de un servidor';
	@override String providerReset({required Object provider}) => 'Las actualizaciones ahora van por ${provider} Auto';
	@override String get ownReset => 'Las actualizaciones ahora van directamente';
	@override String get proxyInvalid => 'No es una dirección de proxy';
}

// Path: settings.about
class _Translations$settings$about$es extends Translations$settings$about$en {
	_Translations$settings$about$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get core => 'Núcleo';
	@override String get support => 'Soporte';
	@override String get collectDiagnostics => 'Recopilar diagnóstico';
	@override String get telegramGroup => 'Grupo de Telegram';
	@override late final _Translations$settings$about$licences$es licences = _Translations$settings$about$licences$es._(_root);
	@override late final _Translations$settings$about$update$es update = _Translations$settings$about$update$es._(_root);
}

// Path: settings.killSwitch
class _Translations$settings$killSwitch$es extends Translations$settings$killSwitch$en {
	_Translations$settings$killSwitch$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kill switch';
	@override String get description => 'Se configura en los ajustes de VPN de Android';
	@override String get on => 'Activado';
	@override String get off => 'Desactivado';
	@override String get windowsDescription => 'Sin internet si la VPN está desactivada';
	@override String get unavailable => 'El servicio VPN no se está ejecutando';
	@override String get needsRestart => 'El servicio VPN necesita reiniciarse';
	@override String get serviceNotAutomatic => 'El servicio VPN no se inicia automáticamente';
	@override late final _Translations$settings$killSwitch$confirm$es confirm = _Translations$settings$killSwitch$confirm$es._(_root);
	@override late final _Translations$settings$killSwitch$launchOff$es launchOff = _Translations$settings$killSwitch$launchOff$es._(_root);
	@override String get connectFirst => 'El kill switch está activado. Conéctate primero.';
	@override late final _Translations$settings$killSwitch$keep$es keep = _Translations$settings$killSwitch$keep$es._(_root);
	@override String get notKept => 'El kill switch está desactivado. No se mantuvo.';
}

// Path: settings.notifications
class _Translations$settings$notifications$es extends Translations$settings$notifications$en {
	_Translations$settings$notifications$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String announcementsOn({required Object on, required Object total}) => '${on} de ${total} activados';
	@override String get off => 'Desactivado';
	@override String get testVersions => 'Versiones de prueba';
	@override String get systemSection => 'Notificaciones del sistema';
	@override String get sound => 'Con sonido';
	@override String get silent => 'Silencioso';
}

// Path: routingLink.refused
class _Translations$routingLink$refused$es extends Translations$routingLink$refused$en {
	_Translations$routingLink$refused$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get geoAddress => 'Dirección del archivo geo rechazada';
	@override String get resolvers => 'Lista de servidores DNS rechazada';
	@override String get domainStrategy => 'Estrategia de dominio rechazada';
	@override String get profile => 'Perfil rechazado';
}

// Path: diagnostics.failure
class _Translations$diagnostics$failure$es extends Translations$diagnostics$failure$en {
	_Translations$diagnostics$failure$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get refused => 'Conexión rechazada';
	@override String get unreachable => 'Inaccesible';
	@override String get tlsHandshake => 'Error en el handshake TLS';
	@override String get nameNotResolved => 'Error de resolución DNS';
	@override String get closed => 'Conexión cerrada';
	@override String get notCarried => 'Protocolo no compatible';
	@override String get engineRefused => 'El motor lo rechazó';
	@override String get other => 'Error de conexión';
}

// Path: diagnostics.discard
class _Translations$diagnostics$discard$es extends Translations$diagnostics$discard$en {
	_Translations$diagnostics$discard$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => '¿Descartar el informe?';
	@override String get body => 'Aún no se ha guardado ni compartido.';
	@override String get verb => 'Descartar';
}

// Path: tray.status
class _Translations$tray$status$es extends Translations$tray$status$en {
	_Translations$tray$status$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get notConnected => 'No conectado';
	@override String connecting({required Object server}) => 'Conectando a ${server}…';
	@override String switching({required Object server}) => 'Cambiando a ${server}';
	@override String connected({required Object server}) => 'Conectado a ${server}';
	@override String get failed => 'Error de conexión';
}

// Path: tray.firstClose
class _Translations$tray$firstClose$es extends Translations$tray$firstClose$en {
	_Translations$tray$firstClose$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sigue activo en la bandeja';
	@override String get body => 'Para salir, usa el menú del icono de la bandeja.';
}

// Path: notification.units
class _Translations$notification$units$es extends Translations$notification$units$en {
	_Translations$notification$units$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get bytes => 'B';
	@override String get kilobytes => 'KB';
	@override String get megabytes => 'MB';
	@override String get gigabytes => 'GB';
	@override String get terabytes => 'TB';
}

// Path: notificationCentre.time
class _Translations$notificationCentre$time$es extends Translations$notificationCentre$time$en {
	_Translations$notificationCentre$time$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get now => 'Ahora mismo';
	@override String minutes({required Object n}) => 'hace ${n} min';
	@override String hours({required Object n}) => 'hace ${n} h';
	@override String days({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'hace ${n} día',
		other: 'hace ${n} días',
	);
	@override String get yesterday => 'Ayer';
}

// Path: notificationCentre.group
class _Translations$notificationCentre$group$es extends Translations$notificationCentre$group$en {
	_Translations$notificationCentre$group$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get today => 'Hoy';
	@override String get thisWeek => 'Esta semana';
}

// Path: notificationCentre.kind
class _Translations$notificationCentre$kind$es extends Translations$notificationCentre$kind$en {
	_Translations$notificationCentre$kind$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override late final _Translations$notificationCentre$kind$version$es version = _Translations$notificationCentre$kind$version$es._(_root);
	@override late final _Translations$notificationCentre$kind$security$es security = _Translations$notificationCentre$kind$security$es._(_root);
	@override late final _Translations$notificationCentre$kind$refused$es refused = _Translations$notificationCentre$kind$refused$es._(_root);
}

// Path: subscriptionDetails.section
class _Translations$subscriptionDetails$section$es extends Translations$subscriptionDetails$section$en {
	_Translations$subscriptionDetails$section$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get subscription => 'Suscripción';
	@override String get updates => 'Actualizaciones';
	@override String get routingProfile => 'Perfil de enrutamiento';
	@override String get connection => 'Conexión';
}

// Path: subscriptionDetails.row
class _Translations$subscriptionDetails$row$es extends Translations$subscriptionDetails$row$en {
	_Translations$subscriptionDetails$row$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get address => 'Dirección';
	@override String get updated => 'Actualizado';
	@override String get interval => 'Intervalo';
	@override String get throughVpn => 'Por la VPN';
	@override String get bypassVpn => 'Omite la VPN';
	@override String get tlsFingerprint => 'Huella TLS';
}

// Path: linkConfirm.section
class _Translations$linkConfirm$section$es extends Translations$linkConfirm$section$en {
	_Translations$linkConfirm$section$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get server => 'Servidor';
}

// Path: linkConfirm.row
class _Translations$linkConfirm$row$es extends Translations$linkConfirm$row$en {
	_Translations$linkConfirm$row$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get name => 'Nombre';
	@override String get sni => 'SNI';
	@override String get path => 'Ruta';
}

// Path: hotspot.state
class _Translations$hotspot$state$es extends Translations$hotspot$state$en {
	_Translations$hotspot$state$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get running => 'Activo';
	@override String get runningNoInternet => 'Activo sin internet';
	@override String get runningNoVpn => 'Activo sin VPN';
	@override String get starting => 'Iniciando…';
	@override String get failed => 'No se pudo iniciar';
	@override String failedWith({required Object reason}) => 'No se pudo iniciar: ${reason}';
}

// Path: hotspot.reason
class _Translations$hotspot$reason$es extends Translations$hotspot$reason$en {
	_Translations$hotspot$reason$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get wifiOff => 'Wi-Fi desactivado';
	@override String get busy => 'Adaptador Wi-Fi ocupado';
	@override String get noAdapter => 'Sin adaptador Wi-Fi';
	@override String get noConnection => 'Sin conexión a internet';
	@override String get cannotHost => 'El adaptador no admite punto de acceso';
	@override String get bandUnavailable => 'Banda no disponible junto a tu Wi-Fi';
	@override String get sharingBroken => 'El servicio de uso compartido de Windows falla';
	@override String get serviceUnavailable => 'El servicio de VPN no responde';
	@override String get needsAdmin => 'Se requieren permisos de administrador';
}

// Path: hotspot.unavailable
class _Translations$hotspot$unavailable$es extends Translations$hotspot$unavailable$en {
	_Translations$hotspot$unavailable$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get noAdapter => 'Sin adaptador Wi-Fi';
	@override String get hardware => 'No compatible con el adaptador Wi-Fi';
	@override String get noConnection => 'Sin conexión a internet';
}

// Path: proxy.mode
class _Translations$proxy$mode$es extends Translations$proxy$mode$en {
	_Translations$proxy$mode$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Modo de conexión';
	@override String get vpn => 'VPN';
	@override String get proxy => 'Proxy';
	@override String get systemProxy => 'Proxy del sistema';
}

// Path: proxy.warning
class _Translations$proxy$warning$es extends Translations$proxy$warning$en {
	_Translations$proxy$warning$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get blockWithoutVpn => '«Bloquear conexiones sin VPN» activado';
	@override String get killSwitch => 'El kill switch bloquea el proxy';
}

// Path: proxy.port
class _Translations$proxy$port$es extends Translations$proxy$port$en {
	_Translations$proxy$port$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get inUse => 'Puerto en uso por otra app';
	@override String get range => 'De 1024 a 65535';
}

// Path: proxy.disableAuth
class _Translations$proxy$disableAuth$es extends Translations$proxy$disableAuth$en {
	_Translations$proxy$disableAuth$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => '¿Desactivar la autenticación?';
	@override String get body => 'Cualquier app de este dispositivo podrá usar el proxy.';
}

// Path: onboarding.addServers
class _Translations$onboarding$addServers$es extends Translations$onboarding$addServers$en {
	_Translations$onboarding$addServers$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Añadir servidores';
	@override String get pasteLink => 'Pegar enlace o configuración';
	@override String get scanDescription => 'De un proveedor o de otro dispositivo';
}

// Path: onboarding.homeStyle
class _Translations$onboarding$homeStyle$es extends Translations$onboarding$homeStyle$en {
	_Translations$onboarding$homeStyle$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get captionButton => 'Botón de conexión grande';
	@override String get captionList => 'Servidores en Inicio';
	@override String get captionTable => 'Servidores en una tabla';
}

// Path: onboarding.mode
class _Translations$onboarding$mode$es extends Translations$onboarding$mode$en {
	_Translations$onboarding$mode$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Modo de ajustes';
	@override String get standard => 'Estándar';
	@override String get standardDescription => 'Conexión y elección de servidores';
	@override String get advanced => 'Avanzado';
}

// Path: onboarding.vpnDisclosure
class _Translations$onboarding$vpnDisclosure$es extends Translations$onboarding$vpnDisclosure$en {
	_Translations$onboarding$vpnDisclosure$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Conexión VPN';
	@override String get line => '${_root.appName} se conecta mediante el servicio VPN de Android.';
	@override String get routeTitle => 'El tráfico pasa por el servidor elegido';
	@override String get routeDescription => 'Qué tráfico, lo deciden las reglas de enrutamiento.';
	@override String get telemetryTitle => 'Sin telemetría';
	@override String get telemetryDescription => '${_root.appName} no envía nada sobre ti. Quien gestiona el servidor ve el tráfico que pasa por él.';
	@override String get next => 'A continuación, Android pedirá permiso para la conexión.';
	@override String get killSwitchLine => '${_root.appName} se conecta mediante el servicio VPN de Android. El kill switch solo funciona con las apps que pueden usar ese servicio.';
	@override String get killSwitchNext => 'A continuación, Android pedirá permiso para la conexión y después se abrirán los ajustes de VPN.';
}

// Path: onboarding.notifications
class _Translations$onboarding$notifications$es extends Translations$onboarding$notifications$en {
	_Translations$onboarding$notifications$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Notificaciones';
	@override String get line => 'Estado de la conexión, anuncios y actualizaciones de la app.';
	@override String get next => 'A continuación, Android pedirá permiso para las notificaciones.';
	@override String get dontAskAgain => 'No volver a preguntar';
}

// Path: appUpdate.opens
class _Translations$appUpdate$opens$es extends Translations$appUpdate$opens$en {
	_Translations$appUpdate$opens$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get play => 'Se abre Google Play.';
	@override String get release => 'Se abre la versión en GitHub.';
	@override String download({required Object size}) => 'Descarga ${size} MB y después Android ofrece instalarla.';
}

// Path: appUpdate.failed
class _Translations$appUpdate$failed$es extends Translations$appUpdate$failed$en {
	_Translations$appUpdate$failed$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get network => 'Sin conexión. La descarga se interrumpió.';
	@override String get damaged => 'El archivo llegó dañado y se eliminó.';
	@override String get refused => 'Android no instaló la actualización.';
}

// Path: appUpdate.allow
class _Translations$appUpdate$allow$es extends Translations$appUpdate$allow$en {
	_Translations$appUpdate$allow$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Permitir instalaciones desde ${_root.appName}';
	@override String get line => 'Android lo pregunta una sola vez. Activa «Autorizar de esta fuente» y vuelve.';
}

// Path: appUpdate.tvAllow
class _Translations$appUpdate$tvAllow$es extends Translations$appUpdate$tvAllow$en {
	_Translations$appUpdate$tvAllow$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get line => 'Android solo instala actualizaciones de las apps permitidas.';
	@override String get steps => 'Abre los ajustes, activa ${_root.appName} y pulsa Atrás.';
	@override String get where => 'Si no se abren los ajustes';
	@override String get path => 'Ajustes › Preferencias del dispositivo › Seguridad y restricciones › Fuentes desconocidas';
}

// Path: subscription.noServers.letThrough
class _Translations$subscription$noServers$letThrough$es extends Translations$subscription$noServers$letThrough$en {
	_Translations$subscription$noServers$letThrough$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get notLetThrough => 'El kill switch bloqueó la descarga';
	@override String get interrupted => 'Descarga interrumpida';
}

// Path: settings.hwid.change
class _Translations$settings$hwid$change$es extends Translations$settings$hwid$change$en {
	_Translations$settings$hwid$change$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Cambiar HWID';
	@override late final _Translations$settings$hwid$change$confirm$es confirm = _Translations$settings$hwid$change$confirm$es._(_root);
}

// Path: settings.hwid.turnOff
class _Translations$settings$hwid$turnOff$es extends Translations$settings$hwid$turnOff$en {
	_Translations$settings$hwid$turnOff$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => '¿Desactivar el envío del HWID?';
	@override String get body => 'Los proveedores con límite de dispositivos enviarán un aviso en lugar de los servidores.';
}

// Path: settings.routing.catchAll
class _Translations$settings$routing$catchAll$es extends Translations$settings$routing$catchAll$en {
	_Translations$settings$routing$catchAll$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Por defecto';
	@override String get description => 'A dónde va el tráfico cuando ninguna regla coincide';
}

// Path: settings.routing.invalid
class _Translations$settings$routing$invalid$es extends Translations$settings$routing$invalid$en {
	_Translations$settings$routing$invalid$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get geosite => 'Categoría no encontrada en el archivo geosite';
	@override String get geoip => 'País no encontrado en el archivo geoip';
	@override String get comma => 'No debe contener los caracteres: ,';
	@override String get regexpSpace => 'No se permite un espacio junto a una coma';
	@override String get other => 'Esta regla no se puede aplicar';
	@override String get domain => 'No es un dominio';
	@override String get ipAddress => 'No es una dirección IP';
	@override String get dnsServer => 'No es una dirección de servidor DNS';
}

// Path: settings.routing.ruleKind
class _Translations$settings$routing$ruleKind$es extends Translations$settings$routing$ruleKind$en {
	_Translations$settings$routing$ruleKind$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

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
class _Translations$settings$routing$ruleOutcome$es extends Translations$settings$routing$ruleOutcome$en {
	_Translations$settings$routing$ruleOutcome$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get proxy => 'proxy';
	@override String get direct => 'direct';
	@override String get reject => 'reject';
	@override String get route => 'Servidor';
}

// Path: settings.routing.appPicker
class _Translations$settings$routing$appPicker$es extends Translations$settings$routing$appPicker$en {
	_Translations$settings$routing$appPicker$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get search => 'Buscar';
	@override String get hideSystemApps => 'Ocultar apps del sistema';
	@override String get installed => 'Instaladas';
	@override String get running => 'En ejecución';
	@override String useName({required Object name}) => 'Usar ${name}';
	@override String get empty => 'No se encontraron apps';
	@override String get unsupported => 'La selección de apps no está disponible en este dispositivo';
	@override String get loadFailed => 'No se pudieron cargar las apps instaladas';
}

// Path: settings.routing.textView
class _Translations$settings$routing$textView$es extends Translations$settings$routing$textView$en {
	_Translations$settings$routing$textView$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get block => 'block';
	@override String unknownType({required Object line}) => '«${line}» no es un tipo de regla';
	@override String unknownAction({required Object line}) => '«${line}» no es una acción';
	@override String malformed({required Object line}) => '«${line}» no es una regla válida';
	@override String appCannotBlock({required Object line}) => '«${line}» es una regla de app y no puede bloquear el tráfico';
}

// Path: settings.routing.geo
class _Translations$settings$routing$geo$es extends Translations$settings$routing$geo$en {
	_Translations$settings$routing$geo$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get geoip => 'Geoip.dat';
	@override String get geosite => 'Geosite.dat';
	@override String updated({required Object date}) => 'Actualizado ${date}';
	@override String get never => 'Aún no descargado';
	@override String get downloading => 'Descargando…';
	@override String get title => 'Archivos geo';
	@override String progress({required Object done, required Object total}) => '${done} MB / ${total} MB';
}

// Path: settings.routing.viewMode
class _Translations$settings$routing$viewMode$es extends Translations$settings$routing$viewMode$en {
	_Translations$settings$routing$viewMode$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get table => 'Tabla';
	@override String get text => 'Texto';
}

// Path: settings.routing.scope
class _Translations$settings$routing$scope$es extends Translations$settings$routing$scope$en {
	_Translations$settings$routing$scope$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String provider({required Object provider}) => 'Servidores de ${provider}';
	@override String get all => 'Todos los servidores';
	@override String get selected => 'Servidores seleccionados';
	@override String get none => 'Ningún servidor';
	@override String get appliesToNone => 'No se aplica a ningún servidor';
}

// Path: settings.routing.fakeIp
class _Translations$settings$routing$fakeIp$es extends Translations$settings$routing$fakeIp$en {
	_Translations$settings$routing$fakeIp$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Activar FakeIp';
	@override String get description => 'Muestra los dominios en el Inspector de rutas';
	@override String get dnsLeak => 'Fuga de DNS: tu proveedor de internet verá los sitios que visitan las apps elegidas';
}

// Path: settings.routing.dns
class _Translations$settings$routing$dns$es extends Translations$settings$routing$dns$en {
	_Translations$settings$routing$dns$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'DNS';
	@override String get servers => 'DNS a través de la VPN';
	@override String get directServers => 'DNS que omite la VPN';
	@override String get dotNote => 'DoT: solo Mihomo';
	@override late final _Translations$settings$routing$dns$hosts$es hosts = _Translations$settings$routing$dns$hosts$es._(_root);
}

// Path: settings.routing.domainStrategy
class _Translations$settings$routing$domainStrategy$es extends Translations$settings$routing$domainStrategy$en {
	_Translations$settings$routing$domainStrategy$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get label => 'Estrategia de dominio';
	@override String get engineNote => 'Solo Xray-Core';
	@override String get warning => 'IpIfNonMatch e IpOnDemand pueden provocar fugas de DNS';
	@override String get asis => 'AsIs';
	@override String get ifNonMatch => 'IpIfNonMatch';
	@override String get onDemand => 'IpOnDemand';
}

// Path: settings.routing.dnsServer
class _Translations$settings$routing$dnsServer$es extends Translations$settings$routing$dnsServer$en {
	_Translations$settings$routing$dnsServer$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Servidor DNS';
	@override String get automatic => 'Automático';
	@override String get provider => 'Proveedor';
	@override String get custom => 'Personalizado';
	@override String get notSetByProvider => 'No definido por el proveedor';
	@override late final _Translations$settings$routing$dnsServer$outOfForce$es outOfForce = _Translations$settings$routing$dnsServer$outOfForce$es._(_root);
}

// Path: settings.routing.group
class _Translations$settings$routing$group$es extends Translations$settings$routing$group$en {
	_Translations$settings$routing$group$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get kNew => 'Nuevo grupo';
	@override String get rename => 'Renombrar';
	@override String get export => 'Exportar';
	@override String get delete => 'Eliminar';
	@override String deleteTitle({required Object name}) => '¿Eliminar «${name}»?';
	@override String get deleteBody => 'Sus reglas se eliminan con él.';
	@override String get providerReset => 'Los cambios se restablecen cuando se actualiza la suscripción';
	@override String exportWithout({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '¿Exportar sin ${n} regla?',
		other: '¿Exportar sin ${n} reglas?',
	);
	@override String get notInFile => 'El archivo no incluirá las reglas hacia servidores, Auto y cadenas';
}

// Path: settings.routing.newGroup
class _Translations$settings$routing$newGroup$es extends Translations$settings$routing$newGroup$en {
	_Translations$settings$routing$newGroup$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get name => 'Nombre';
	@override String get rules => 'Reglas';
	@override String get empty => 'Vacío';
	@override String get fromGroup => 'Copiar reglas de otro grupo';
	@override String get fromFile => 'Importar desde archivo';
	@override String get fromLink => 'Importar desde enlace';
	@override String get create => 'Crear';
	@override String get createdOff => 'El grupo estará desactivado';
}

// Path: settings.routing.profile
class _Translations$settings$routing$profile$es extends Translations$settings$routing$profile$en {
	_Translations$settings$routing$profile$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String leftOut({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} entrada excluida',
		other: '${n} entradas excluidas',
	);
}

// Path: settings.routing.preview
class _Translations$settings$routing$preview$es extends Translations$settings$routing$preview$en {
	_Translations$settings$routing$preview$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get action => 'Ver qué se aplica a un servidor';
	@override String get title => 'Qué se aplica';
	@override String get groups => 'Grupos';
	@override String from({required Object group}) => 'De ${group}';
	@override String get throughVpn => 'Por la VPN';
	@override String get bypassVpn => 'Omite la VPN';
	@override String get block => 'Bloquear';
	@override String get direct => 'Directo';
	@override String get proxy => 'Proxy';
	@override String get everythingElse => 'Todo lo demás';
}

// Path: settings.routing.mode
class _Translations$settings$routing$mode$es extends Translations$settings$routing$mode$en {
	_Translations$settings$routing$mode$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Modo de enrutamiento';
	@override String get proxy => 'Todo por la VPN';
	@override String get direct => 'Solo lo seleccionado';
}

// Path: settings.routing.list
class _Translations$settings$routing$list$es extends Translations$settings$routing$list$en {
	_Translations$settings$routing$list$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get bypass => 'Omite la VPN';
	@override String get through => 'Por la VPN';
	@override String get block => 'Bloquear';
}

// Path: settings.routing.outcome
class _Translations$settings$routing$outcome$es extends Translations$settings$routing$outcome$en {
	_Translations$settings$routing$outcome$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get direct => 'Directo';
	@override String get proxy => 'Proxy';
	@override String get block => 'Bloquear';
}

// Path: settings.routing.route
class _Translations$settings$routing$route$es extends Translations$settings$routing$route$en {
	_Translations$settings$routing$route$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Enrutar a';
	@override String get server => 'Servidor';
	@override String get chain => 'Cadena';
	@override String get discardChain => 'La cadena no se guardará.';
	@override String get chooseServer => 'Elegir servidor';
	@override String get choose => 'Elegir';
	@override String get addServer => 'Añadir servidor';
	@override String get inChain => 'Ya está en la cadena';
	@override String get exitNote => 'El tráfico pasa por cada servidor en orden y sale por el último';
	@override String group({required Object provider}) => '${provider} Auto';
	@override late final _Translations$settings$routing$route$missing$es missing = _Translations$settings$routing$route$missing$es._(_root);
}

// Path: settings.routing.entryKind
class _Translations$settings$routing$entryKind$es extends Translations$settings$routing$entryKind$en {
	_Translations$settings$routing$entryKind$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get site => 'Sitio';
	@override String get app => 'App';
	@override String get country => 'País';
	@override String get ip => 'Dirección IP';
}

// Path: settings.routing.entryStatus
class _Translations$settings$routing$entryStatus$es extends Translations$settings$routing$entryStatus$en {
	_Translations$settings$routing$entryStatus$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get ipOnly => 'Solo IP';
	@override String overrides({required Object provider}) => 'Anula la regla de ${provider}';
	@override String progress({required Object done, required Object total}) => '${done} / ${total} MB';
}

// Path: settings.routing.entryLeftOut
class _Translations$settings$routing$entryLeftOut$es extends Translations$settings$routing$entryLeftOut$en {
	_Translations$settings$routing$entryLeftOut$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get android => 'No compatible con Android';
	@override String get proxy => 'No compatible con el modo Proxy';
	@override String engine({required Object engine}) => 'No compatible con ${engine}';
	@override String chainEngine({required Object engine}) => 'Cadena no compatible con ${engine}';
	@override String get geoMissing => 'Falta el archivo geo';
}

// Path: settings.routing.outOfForce
class _Translations$settings$routing$outOfForce$es extends Translations$settings$routing$outOfForce$en {
	_Translations$settings$routing$outOfForce$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get everyProviderAuto => 'Sin efecto con el Auto general';
	@override String get chosenServers => 'Sin efecto en los servidores elegidos';
	@override String get providerAuto => 'Auto de este proveedor';
}

// Path: settings.routing.wizard
class _Translations$settings$routing$wizard$es extends Translations$settings$routing$wizard$en {
	_Translations$settings$routing$wizard$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String step({required Object step, required Object steps}) => 'Paso ${step} de ${steps}';
	@override String get domain => 'Dominio';
	@override String get ipRange => 'Dirección IP o rango';
	@override String get appsNotBlocked => 'Las apps no se pueden bloquear';
	@override String addCount({required Object count}) => 'Añadir ${count}';
	@override String get browse => 'Examinar…';
	@override String get ruleType => 'Tipo de regla';
	@override late final _Translations$settings$routing$wizard$movesHere$es movesHere = _Translations$settings$routing$wizard$movesHere$es._(_root);
}

// Path: settings.routing.form
class _Translations$settings$routing$form$es extends Translations$settings$routing$form$en {
	_Translations$settings$routing$form$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get type => 'Tipo';
	@override String get value => 'Valor';
	@override String get action => 'Acción';
	@override String get editTitle => 'Editar regla';
}

// Path: settings.routing.filter
class _Translations$settings$routing$filter$es extends Translations$settings$routing$filter$en {
	_Translations$settings$routing$filter$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get all => 'Todas';
	@override String get errors => 'Errores';
	@override String get unsupported => 'No compatibles';
}

// Path: settings.autostart.vpnAccess
class _Translations$settings$autostart$vpnAccess$es extends Translations$settings$autostart$vpnAccess$en {
	_Translations$settings$autostart$vpnAccess$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Acceso a VPN';
	@override String get allowed => 'Permitido';
	@override String get notAllowed => 'No permitido';
}

// Path: settings.autostart.batteryUsage
class _Translations$settings$autostart$batteryUsage$es extends Translations$settings$autostart$batteryUsage$en {
	_Translations$settings$autostart$batteryUsage$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Uso de batería';
	@override String get unrestricted => 'Sin restricciones';
	@override String get optimized => 'Optimizado';
	@override String get restricted => 'Restringido';
}

// Path: settings.mimic.confirm
class _Translations$settings$mimic$confirm$es extends Translations$settings$mimic$confirm$en {
	_Translations$settings$mimic$confirm$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String title({required Object identity}) => '¿Cambiar a ${identity}?';
	@override String get body => 'La app se cierra. La VPN sigue activa.';
	@override String get action => 'Cambiar';
	@override String get proxyBody => 'La app se cierra. El proxy sigue activo.';
	@override String get offBody => 'La app se cierra.';
	@override String disclosure({required Object status}) => '${status} Android sigue mostrando ${_root.appName} en las notificaciones y en la lista de apps.';
}

// Path: settings.about.licences
class _Translations$settings$about$licences$es extends Translations$settings$about$licences$en {
	_Translations$settings$about$licences$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Licencias de código abierto';
	@override String get backLabel => 'Licencias';
	@override String get note => 'Esta app, en su conjunto, se distribuye bajo GPL-3.0';
	@override String get sourceCode => 'Código fuente';
	@override String get goModules => 'Módulos de Go';
	@override late final _Translations$settings$about$licences$groups$es groups = _Translations$settings$about$licences$groups$es._(_root);
}

// Path: settings.about.update
class _Translations$settings$about$update$es extends Translations$settings$about$update$en {
	_Translations$settings$about$update$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get checkNow => 'Comprobar';
	@override String get check => 'Buscar actualizaciones';
	@override String get upToDate => 'Al día';
	@override String get checking => 'Comprobando…';
	@override String available({required Object version}) => '${version} disponible';
	@override String securityFix({required Object version}) => '${version} corrige una vulnerabilidad';
	@override String get whatsNew => 'Novedades';
	@override String get failed => 'No se pudo conectar con GitHub';
	@override String get off => 'Sin comprobación automática';
}

// Path: settings.killSwitch.confirm
class _Translations$settings$killSwitch$confirm$es extends Translations$settings$killSwitch$confirm$en {
	_Translations$settings$killSwitch$confirm$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => '¿Activar el kill switch?';
	@override String get body => 'Las apps solo acceden a internet a través de la VPN, incluso después de desconectar o reiniciar. ${_root.appName} también se abre al iniciar sesión. Si la app no se abre, busca Kill switch en el menú Inicio.';
	@override String get action => 'Activar';
}

// Path: settings.killSwitch.launchOff
class _Translations$settings$killSwitch$launchOff$es extends Translations$settings$killSwitch$launchOff$en {
	_Translations$settings$killSwitch$launchOff$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'El kill switch sigue activado tras reiniciar';
}

// Path: settings.killSwitch.keep
class _Translations$settings$killSwitch$keep$es extends Translations$settings$killSwitch$keep$en {
	_Translations$settings$killSwitch$keep$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => '¿Mantener el kill switch activado?';
	@override String body({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Se desactiva en ${n} segundo si no lo mantienes.',
		other: 'Se desactiva en ${n} segundos si no lo mantienes.',
	);
	@override String get turnOff => 'Desactivar';
	@override String get keep => 'Mantener';
}

// Path: notificationCentre.kind.version
class _Translations$notificationCentre$kind$version$es extends Translations$notificationCentre$kind$version$en {
	_Translations$notificationCentre$kind$version$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Nueva versión';
	@override String text({required Object version}) => '${_root.appName} ${version} ya está disponible';
}

// Path: notificationCentre.kind.security
class _Translations$notificationCentre$kind$security$es extends Translations$notificationCentre$kind$security$en {
	_Translations$notificationCentre$kind$security$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Actualización de seguridad';
	@override String text({required Object version}) => '${_root.appName} ${version} corrige una vulnerabilidad';
}

// Path: notificationCentre.kind.refused
class _Translations$notificationCentre$kind$refused$es extends Translations$notificationCentre$kind$refused$en {
	_Translations$notificationCentre$kind$refused$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get text => 'No se pudo actualizar la suscripción';
	@override String code({required Object code}) => 'HTTP ${code}';
}

// Path: settings.hwid.change.confirm
class _Translations$settings$hwid$change$confirm$es extends Translations$settings$hwid$change$confirm$en {
	_Translations$settings$hwid$change$confirm$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => '¿Cambiar HWID?';
	@override String get body => 'Los proveedores contarán un dispositivo más; si se alcanzó el límite, elimina el anterior de tu cuenta para seguir recibiendo servidores.';
	@override String get action => 'Cambiar';
}

// Path: settings.routing.dns.hosts
class _Translations$settings$routing$dns$hosts$es extends Translations$settings$routing$dns$hosts$en {
	_Translations$settings$routing$dns$hosts$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Registros DNS personalizados';
	@override String get add => 'Añadir registro';
	@override String get removed => 'Registro eliminado';
}

// Path: settings.routing.dnsServer.outOfForce
class _Translations$settings$routing$dnsServer$outOfForce$es extends Translations$settings$routing$dnsServer$outOfForce$en {
	_Translations$settings$routing$dnsServer$outOfForce$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get everyProviderAuto => _root.settings.routing.outOfForce.everyProviderAuto;
	@override String get chosenServers => _root.settings.routing.outOfForce.chosenServers;
	@override String get instead => 'En lugar del proveedor';
}

// Path: settings.routing.route.missing
class _Translations$settings$routing$route$missing$es extends Translations$settings$routing$route$missing$en {
	_Translations$settings$routing$route$missing$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get server => 'Servidor no encontrado, tráfico bloqueado';
	@override String get chain => 'Servidor de la cadena no encontrado, tráfico bloqueado';
}

// Path: settings.routing.wizard.movesHere
class _Translations$settings$routing$wizard$movesHere$es extends Translations$settings$routing$wizard$movesHere$en {
	_Translations$settings$routing$wizard$movesHere$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get bypass => 'Se moverá desde «Omite la VPN»';
	@override String get through => 'Se moverá desde «Por la VPN»';
	@override String get block => 'Se moverá desde «Bloquear»';
}

// Path: settings.about.licences.groups
class _Translations$settings$about$licences$groups$es extends Translations$settings$about$licences$groups$en {
	_Translations$settings$about$licences$groups$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get app => 'App';
	@override String get core => 'Núcleo y motores';
	@override String get fonts => 'Fuentes e iconos';
	@override String get packages => 'Paquetes de Flutter';
}

/// The flat map containing all translations for locale <es>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsEs {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'appName' => 'Glitch',
			'navigation.home' => 'Inicio',
			'navigation.info' => 'Info',
			'navigation.settings' => 'Ajustes',
			'common.cancel' => 'Cancelar',
			'common.add' => 'Añadir',
			'common.edit' => 'Editar',
			'common.done' => 'Listo',
			'common.save' => 'Guardar',
			'common.delete' => 'Eliminar',
			'common.undo' => 'Deshacer',
			'common.refresh' => 'Actualizar',
			'common.search' => 'Buscar',
			'common.fold' => 'Plegar',
			'common.unfold' => 'Desplegar',
			'common.skip' => 'Omitir',
			'common.next' => 'Siguiente',
			'common.back' => 'Atrás',
			'common.kContinue' => 'Continuar',
			'common.notNow' => 'Ahora no',
			'common.scanWithPhone' => 'Escanear con la cámara del teléfono',
			'common.close' => 'Cerrar',
			'common.show' => 'Mostrar',
			'common.noInternet' => 'Sin internet',
			'connect.connect' => 'CONECTAR',
			'connect.disconnect' => 'DESCONECTAR',
			'connect.error' => 'REINTENTAR',
			'connectFailure.nothingSelected' => 'No hay nada a lo que conectarse',
			'connectFailure.permissionDenied' => 'Permiso de VPN denegado',
			'connectFailure.selectionNotSaved' => 'No se pudo guardar la elección y se perderá en el próximo inicio',
			'connectFailure.coreConflict' => 'Hay otra VPN activa',
			'connectFailure.tunnelLost' => 'VPN detenida por el sistema',
			'connectFailure.other' => 'No se pudo iniciar la VPN',
			'connectFailure.couldNotSwitch' => ({required Object server}) => 'No se pudo cambiar. Sigue en ${server}.',
			'connectFailure.changeNotApplied' => 'No se pudo aplicar el cambio',
			'connectFailure.switchUnconfirmed' => 'No se pudo confirmar el cambio de servidor',
			'connectFailure.portInUse' => ({required Object port}) => 'Puerto ${port} en uso',
			'connectFailure.notEnoughStorage' => 'Espacio insuficiente',
			'connectFailure.systemProxyRefused' => 'Windows rechazó el proxy del sistema',
			'connectFailure.serverNotSupported' => 'Servidor no compatible',
			'connectFailure.notSupportedInEngine' => ({required Object engine}) => 'No compatible con ${engine}',
			'connectFailure.serviceNotRunning' => 'Servicio VPN no iniciado',
			'connectFailure.alwaysOnElsewhere' => 'VPN permanente: otra app',
			'connectFailure.alwaysOnBlocksProxy' => 'La VPN permanente bloquea el proxy',
			'connectFailure.appAlreadyRunning' => '${_root.appName} ya está en ejecución',
			'connectFailure.invalidRule' => 'Regla no válida',
			'connectionInfo.title' => 'Información de conexión',
			'connectionInfo.provider' => 'Proveedor',
			'connectionInfo.serverName' => 'Nombre del servidor',
			'connectionInfo.country' => 'País',
			'connectionInfo.protocol' => 'Protocolo',
			'connectionInfo.ipv4' => 'IPv4',
			'connectionInfo.ipv6' => 'IPv6',
			'connectionInfo.address.pending' => 'Aún sin informar',
			'connectionInfo.address.disabled' => 'Desactivado en esta sesión',
			'connectionInfo.address.failed' => 'No se pudo determinar',
			'connectionInfo.address.absent' => 'No disponible',
			'connectionInfo.downloaded' => 'Descargado',
			'connectionInfo.uploaded' => 'Subido',
			'connectionInfo.duration' => 'Duración',
			'connectionInfo.notSelected' => 'Servidor no seleccionado',
			'connectionInfo.live.balancing' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Balanceando en ${n} servidor', other: 'Balanceando entre ${n} servidores', ), 
			'connectionInfo.state.connected' => 'Conectado',
			'connectionInfo.state.connecting' => 'Conectando',
			'connectionInfo.state.tunnelGone' => 'VPN desactivada, conectando',
			'connectionInfo.state.reconnecting' => 'Reconectando',
			'connectionInfo.state.disconnecting' => 'Desconectando',
			'connectionInfo.state.disconnected' => 'Desconectado',
			'connectionInfo.state.error' => 'Error',
			'logs.title' => 'Registros',
			'logs.level' => 'Nivel de registro',
			'logs.levelHead' => 'Nivel',
			'logs.levels.off' => 'Desactivado',
			'logs.levels.errors' => 'Error',
			'logs.levels.info' => 'Info',
			'logs.levels.debug' => 'Debug',
			'logs.search' => 'Buscar en registros',
			'inspector.title' => 'Inspector de rutas',
			'inspector.search' => 'Buscar hosts',
			'inspector.networkHead' => 'Red',
			'inspector.hostHead' => 'Host',
			'inspector.startRecording' => 'Iniciar grabación',
			'inspector.stopRecording' => 'Detener',
			'inspector.timeLeft' => ({required Object time}) => 'Quedan ${time}',
			'inspector.nothingRecorded' => 'Nada grabado',
			'inspector.noRoutes' => 'Sin rutas',
			'inspector.routes' => 'Rutas',
			'inspector.routeCount' => ({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${count} ruta', other: '${count} rutas', ), 
			'stream.pause' => 'Pausar',
			'stream.resume' => 'Reanudar',
			'stream.clear' => 'Borrar',
			'shareSheet.hideAppNames' => 'Ocultar nombres de apps',
			'shareSheet.copy' => 'Copiar',
			'record.time' => 'Hora',
			'record.level' => 'Nivel',
			'record.component' => 'Componente',
			'record.message' => 'Mensaje',
			'record.network' => 'Red',
			'record.source' => 'Origen',
			'record.inbound' => 'Inbound',
			'record.outbound' => 'Outbound',
			'record.rule' => 'Regla',
			'record.port' => 'Puerto',
			'record.engine' => 'Motor',
			'record.copyJson' => 'Copiar JSON',
			'record.notReported' => ({required Object engine}) => '${engine} no lo informa',
			'home.exit.title' => '¿Salir de ${_root.appName}?',
			'home.exit.body' => 'La VPN sigue activa.',
			'home.exit.verb' => 'Salir',
			'home.balancer' => 'Balanceador',
			'home.updated' => ({required Object date}) => 'Actualizado: ${date}',
			'home.empty.title' => 'Sin servidores',
			'home.empty.description' => 'Añade tu suscripción de VPN o tu propia configuración',
			'home.empty.action' => 'Añadir configuración',
			'home.delete' => 'Eliminar',
			'home.confirmDelete.providerTitle' => '¿Eliminar proveedor?',
			'home.confirmDelete.providerBody' => 'Sus servidores y su grupo de enrutamiento también se eliminan.',
			'home.confirmDelete.providerInUseBody' => 'La VPN se desconectará. Se eliminarán los servidores y las reglas del proveedor',
			'home.confirmDelete.serverInUseBody' => 'La VPN se desconectará',
			'home.confirmDelete.providerInUseKillSwitchBody' => 'La VPN se desconectará y el kill switch bloqueará internet. Se eliminarán los servidores y las reglas del proveedor',
			'home.confirmDelete.serverInUseKillSwitchBody' => 'La VPN se desconectará y el kill switch bloqueará internet',
			'home.confirmDelete.providerInUseProxyBody' => 'El proxy se desconectará. Se eliminarán los servidores y las reglas del proveedor',
			'home.confirmDelete.serverInUseProxyBody' => 'El proxy se desconectará',
			'home.confirmDelete.serverTitle' => '¿Eliminar servidor?',
			'home.rename' => 'Renombrar',
			'home.deleteServer.message' => 'Servidor eliminado',
			'home.deleteServer.undo' => 'Deshacer',
			'home.status.notConnected' => 'No conectado',
			'home.status.noServer' => 'Sin servidor',
			'home.status.collecting' => 'Recopilando información',
			'home.status.switching' => 'Cambiando',
			'home.status.switchingTo' => ({required Object server}) => 'Cambiando a ${server}',
			'home.status.waitingForNetwork' => 'Esperando la red',
			'home.killSwitchHolds' => 'El kill switch bloquea internet',
			'home.action.changeServer' => 'Cambiar servidor',
			'home.action.changePort' => 'Cambiar puerto',
			'home.action.vpnMode' => 'Modo VPN',
			'home.action.proxyMode' => 'Modo Proxy',
			'home.action.connect' => 'Conectar',
			'addConfig.title' => 'Añadir configuración',
			'addConfig.titleShort' => 'Añadir configuración',
			'addConfig.submit' => 'Añadir',
			'addConfig.added' => ({required Object count}) => 'Añadidos: ${count}',
			'addConfig.duplicates' => ({required Object count}) => '${count} ya en el grupo',
			'addConfig.rejected' => ({required Object count}) => 'No se pudieron leer: ${count}',
			'addConfig.unstored' => ({required Object count}) => 'No se pudieron guardar: ${count}',
			'addConfig.unsupportedFormat' => 'Formato no compatible',
			'addConfig.rejectedEntry' => ({required Object entry, required Object reason}) => '${entry}: ${reason}',
			'addConfig.addedTitle' => 'Suscripción añadida',
			'addConfig.fieldPlaceholder' => 'Pega una configuración o un enlace de suscripción',
			'addConfig.tvReceiveFromPhone' => 'Recibir desde teléfono u ordenador',
			'addConfig.tvReceiveTitle' => 'Recibir desde otro dispositivo',
			'addConfig.tvTypeLink' => 'Escribir un enlace',
			'addConfig.tvImportFromFile' => 'Importar desde archivo',
			'addConfig.tvFileUnreadable' => 'No se pudo leer el archivo',
			'addConfig.tvFieldPlaceholder' => 'Configuración o enlace de suscripción',
			'addConfig.insecureLink' => 'enlace http inseguro',
			'addConfig.localLink' => 'enlace a una dirección local',
			'addConfig.fetching' => 'Obteniendo servidores…',
			'addConfig.subscriptionKind' => 'Suscripción',
			'addConfig.valid' => 'válida',
			'addConfig.done' => 'Listo',
			'addConfig.camera.off' => 'El acceso a la cámara está desactivado',
			'addConfig.camera.allow' => 'Permitir acceso',
			'addConfig.camera.unavailable' => 'La cámara no está disponible',
			'addConfig.formats.toggle' => 'Formatos admitidos',
			'addConfig.formats.deepLinks' => 'Deep links',
			'addConfig.formats.serverLinks' => 'Enlaces de servidor',
			'addConfig.formats.configFiles' => 'Archivos de configuración',
			'addConfig.formats.docs' => ({required Object host}) => 'Más información en ${host}',
			'addConfig.facts.servers' => 'Servidores',
			'addConfig.facts.trafficLimit' => 'Límite de tráfico',
			'addConfig.facts.trafficReset' => 'El límite se restablece',
			'addConfig.facts.expires' => 'Vence',
			'addConfig.failure.serverUnavailable' => ({required Object status}) => 'Servidor no disponible (${status})',
			'addConfig.failure.tooManyRequests' => ({required Object status}) => 'Demasiadas solicitudes (${status})',
			'addConfig.failure.timeout' => 'Tiempo de espera agotado',
			'addConfig.failure.tls' => 'Error en el handshake TLS',
			'addConfig.failure.notFound' => ({required Object status}) => 'No encontrado (${status})',
			'addConfig.failure.rejected' => ({required Object status}) => 'Rechazado por el proveedor (${status})',
			'addConfig.failure.other' => 'No se pudo obtener',
			'addConfig.exit.title' => '¿Dejar de añadir?',
			'addConfig.exit.body' => 'No se guardará nada.',
			'addConfig.exit.verb' => 'Detener',
			'addConfig.appLinks' => ({required Object app}) => 'Enlaces de ${app} no compatibles',
			'addConfig.oneLinkOnly' => 'Solo se admite un enlace',
			'addConfig.noLinkOrConfig' => 'No hay enlace ni configuración',
			'editConfig.title' => 'Editar configuración',
			'editConfig.severalServers' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} servidor encontrado, deja uno', other: '${n} servidores encontrados, deja uno', ), 
			'editConfig.duplicate' => 'Ya está en ${_root.serverSelection.myOwnServers}',
			'editConfig.discard.title' => '¿Descartar los cambios?',
			'editConfig.discard.body' => 'El servidor conserva su configuración.',
			'editConfig.discard.verb' => 'Descartar',
			'configImport.openLosesInput' => '¿Abrir el enlace? Se perderá lo introducido',
			'configImport.openStopsDiagnostics' => '¿Abrir el enlace? El diagnóstico se detendrá',
			'configImport.openDropsPrevious' => '¿Abrir el enlace? El anterior no se añadirá',
			'configImport.openEndsTvLink' => '¿Abrir el enlace? Se cortará la conexión con la TV',
			'configImport.openLosesReport' => '¿Abrir el enlace? Se perderá el informe',
			'configImport.openLosesReceived' => '¿Abrir el enlace? Se perderá la configuración recibida',
			'configImport.fullAccessAmneziaKey' => 'Clave de AmneziaVPN con acceso completo',
			'configImport.unsupportedScheme' => ({required Object scheme}) => 'Esquema «${scheme}» no admitido',
			'configImport.notAConfigLink' => 'Esto no es un enlace de configuración',
			'configImport.malformedLink' => 'No se pudo leer el enlace',
			'configImport.missingEndpoint' => 'El enlace no tiene dirección de servidor',
			'storeFailure.title' => 'No se pudieron cargar los servidores guardados',
			'storeFailure.keyUnavailable' => 'El llavero del sistema no responde',
			'storeFailure.unavailableHere' => 'Los datos guardados no están disponibles en este dispositivo',
			'storeFailure.startOver' => 'Empezar de nuevo',
			'storeFailure.windowsPassword' => 'Si se restableció la contraseña de Windows, volver a usar la anterior podría restaurar el acceso.',
			'storeFailure.confirm' => '¿Empezar de nuevo?',
			'storeFailure.loss' => 'Se eliminarán todos los datos de ${_root.appName} de este dispositivo, incluidas las suscripciones, los servidores, las reglas y los ajustes.',
			'storeFailure.deleteData' => 'Eliminar datos',
			'storeFailure.unreadable' => 'No se pudo abrir la base de datos local.',
			'storeFailure.notSaved' => 'No se pudo escribir en la base de datos local, por lo que este cambio no se guardó.',
			'storeFailure.retry' => 'Reintentar',
			'providerGroup.permanent' => ({required Object name}) => 'No se puede eliminar «${name}»',
			'providerGroup.nameEmpty' => 'El nombre no puede estar vacío',
			'providerGroup.missing' => 'Este grupo ya no existe',
			'providerGroup.serverNameEmpty' => 'El nombre no puede estar vacío',
			'providerGroup.serverMissing' => 'Este servidor ya no existe',
			'providerGroup.serverManaged' => ({required Object name}) => 'Servidores gestionados por «${name}»',
			'providerGroup.serverConnected' => ({required Object name}) => 'Estás conectado a través de «${name}»: desconéctate para eliminarlo',
			'providerGroup.groupConnected' => ({required Object name}) => 'Estás conectado a través de un servidor de «${name}»: desconéctate para eliminar el grupo',
			'providerGroup.serverGroupMissing' => ({required Object name}) => '«${name}» no se puede recuperar: su grupo ya no existe',
			'providerGroup.serverAlreadyInGroup' => ({required Object name}) => '«${name}» no se puede recuperar: el mismo enlace está de nuevo en el grupo',
			'subscription.updating' => 'Actualizando…',
			'subscription.urlInvalid' => 'Esta no es una dirección de suscripción',
			'subscription.limit' => ({required Object value}) => 'Límite: ${value}',
			'subscription.limitReached' => ({required Object value}) => 'Límite (alcanzado): ${value}',
			'subscription.expires' => ({required Object date}) => 'Vence: ${date}',
			'subscription.expired' => 'Vencida',
			'subscription.insecure' => 'Aviso: el proveedor usa una conexión insegura (http)',
			'subscription.paymentRequired' => 'Pago requerido. Contacta con el proveedor',
			'subscription.updateFailed' => 'No se pudo actualizar, se reintentará',
			'subscription.updateRejected' => 'El proveedor rechazó la actualización',
			'subscription.expiresIn.days' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Vence en ${n} día', other: 'Vence en ${n} días', ), 
			'subscription.expiresIn.hours' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Vence en ${n} hora', other: 'Vence en ${n} horas', ), 
			'subscription.expiresIn.minutes' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Vence en ${n} minuto', other: 'Vence en ${n} minutos', ), 
			'subscription.refill' => ({required Object date}) => 'recarga ${date}',
			'subscription.resetsOn' => ({required Object date}) => 'se restablece: ${date}',
			'subscription.updatedAt' => ({required Object date}) => 'Actualizado el ${date}',
			'subscription.geoFilesNotDownloaded' => 'Aún no descargados',
			'subscription.noServers.unreachable' => 'Dirección inaccesible',
			'subscription.noServers.hostTimedOut' => ({required Object host}) => '${host}, tiempo de espera agotado',
			'subscription.noServers.deviceLimit' => 'Límite de dispositivos',
			'subscription.noServers.expired' => 'Suscripción vencida',
			'subscription.noServers.trafficUsed' => 'Tráfico agotado',
			'subscription.noServers.resets' => ({required Object date}) => 'Se restablece ${date}',
			'subscription.noServers.noSubscription' => 'No hay ninguna suscripción en este enlace',
			'subscription.noServers.tooLarge' => 'Suscripción demasiado grande',
			'subscription.noServers.insecureRedirect' => 'El enlace lleva a http inseguro',
			'subscription.noServers.unsupportedFormat' => 'Formato no admitido',
			'subscription.noServers.killSwitch' => 'Descarga bloqueada por Kill switch',
			'subscription.noServers.connectOrTurnOff' => 'Conéctate o desactiva Kill switch',
			'subscription.noServers.restartComputer' => 'Reinicia el ordenador',
			'subscription.noServers.letThrough.notLetThrough' => 'El kill switch bloqueó la descarga',
			'subscription.noServers.letThrough.interrupted' => 'Descarga interrumpida',
			'subscription.bypassKillSwitch.update' => ({required Object name}) => '¿Actualizar «${name}» omitiendo el kill switch?',
			'subscription.bypassKillSwitch.updateAll' => '¿Actualizar todas las suscripciones omitiendo el kill switch?',
			'subscription.bypassKillSwitch.add' => '¿Añadir la suscripción omitiendo el kill switch?',
			'subscription.bypassKillSwitch.request' => ({required Object host}) => 'La solicitud a ${host} se envía sin VPN.',
			'subscription.bypassKillSwitch.requestUnencrypted' => ({required Object host}) => 'La solicitud a ${host} se envía sin VPN ni cifrado.',
			'subscription.bypassKillSwitch.requests' => 'Las solicitudes a los proveedores se envían sin VPN.',
			'subscription.bypassKillSwitch.requestsPartlyUnencrypted' => 'Las solicitudes a los proveedores se envían sin VPN, no todas cifradas.',
			'subscription.bypassKillSwitch.connectToUpdate' => ({required Object request}) => '${request} Para actualizar a través de la VPN, conéctate primero.',
			'subscription.bypassKillSwitch.connectToLoad' => ({required Object request}) => '${request} Para cargar la suscripción a través de la VPN, conéctate primero.',
			'subscription.triedAtNext' => ({required Object time, required Object next}) => 'Último intento ${time}, próximo ${next}',
			'subscription.triedAt' => ({required Object time}) => 'Último intento ${time}',
			'subscription.pasteLink' => 'Pegar enlace',
			'serverSelection.favourites' => 'Favoritos',
			'serverSelection.noResults' => 'No se encontraron servidores',
			'serverSelection.serverMenu.addFavourite' => 'Añadir a favoritos',
			'serverSelection.serverMenu.removeFavourite' => 'Quitar de favoritos',
			'serverSelection.serverMenu.checkPing' => 'Medir ping',
			'serverSelection.serverMenu.editConfig' => 'Editar configuración',
			'serverSelection.update' => 'Actualizar',
			'serverSelection.myOwnServers' => 'Mis servidores',
			'serverSelection.chooseProvider' => 'Elegir proveedor',
			'serverSelection.search.all' => 'Buscar por nombre, protocolo o país',
			'serverSelection.search.allServers' => 'Buscar en todos los servidores',
			'serverSelection.search.inProvider' => ({required Object provider}) => 'Buscar en ${provider}',
			'serverSelection.auto.title' => 'Auto',
			'serverSelection.auto.chip' => 'Automático',
			'serverSelection.auto.allProviders' => 'Todos los proveedores',
			'serverSelection.meta.paymentRequired' => 'Pago requerido',
			'serverSelection.meta.trafficEnded' => 'tráfico agotado',
			'serverSelection.meta.traffic' => ({required Object used, required Object limit, required Object unit}) => '${used} de ${limit} ${unit}',
			'serverSelection.serverCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} servidor', other: '${n} servidores', ), 
			'serverSelection.pingAll' => 'Medir ping de todos',
			'serverSelection.stop' => 'Detener',
			'serverSelection.stopPing' => ({required Object measured, required Object total}) => 'Detener ping, ${measured} de ${total}',
			'serverSelection.updateAll' => 'Actualizar todo',
			'serverSelection.updateAllFailed' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'No se pudo actualizar ${n} suscripción', other: 'No se pudieron actualizar ${n} suscripciones', ), 
			'serverSelection.summary.limitReached' => 'Límite (alcanzado)',
			'serverSelection.summary.checkPing' => 'Medir ping',
			'serverSelection.account' => 'Cuenta',
			'serverSelection.renew' => 'Renovar',
			'serverSelection.support' => 'Soporte',
			'serverSelection.details' => 'Detalles',
			'serverSelection.share' => 'Compartir',
			'serverSelection.shareRows.server' => 'Servidor',
			'serverSelection.shareRows.link' => 'Enlace',
			'serverSelection.shareRows.config' => 'Configuración',
			'serverSelection.change' => 'Cambiar',
			'serverSelection.unencrypted' => 'sin cifrar',
			'serverSelection.tlsUnverified' => 'TLS sin verificar',
			'serverSelection.table.server' => 'Servidor',
			'serverSelection.table.ping' => 'Ping',
			'serverSelection.table.updated' => 'Fecha',
			'ping.unit' => 'ms',
			'ping.unavailable' => 'n/d',
			'statusBar.subscriptions' => 'Suscripciones',
			'statusBar.none' => 'ninguna aún',
			'statusBar.manageAll' => 'Gestionar todo',
			'statusBar.more' => ({required Object n}) => '${n} más',
			'statusBar.nothingRunningLow' => 'nada por agotarse',
			'duration.hours' => 'h',
			'url.schemeUnsupported' => 'Solo se admiten direcciones http y https',
			'geo.sourceMissing' => 'Esta base de datos geo ya no existe',
			'geo.prepFailed' => 'No se pudieron preparar las bases de datos geo',
			'geo.filesDamaged' => 'Archivos geo dañados',
			'geo.sitesBypassVpn' => 'Parte del tráfico omite la VPN',
			'geo.sitesBypassProxy' => 'Parte del tráfico omite el proxy',
			'geo.refresh.tooLarge' => 'La base de datos geo es demasiado grande para descargarla',
			'geo.refresh.unreachable' => 'No se pudo descargar la base de datos geo',
			'geo.refresh.unparseable' => 'El archivo descargado no es una base de datos geo válida',
			'routingRules.groupMissing' => 'Este grupo de reglas ya no existe',
			'routingRules.groupManaged' => ({required Object name}) => 'Las reglas de «${name}» se reemplazan en cada actualización',
			'routingRules.ruleMissing' => 'Esta regla ya no existe',
			'routingRules.valueEmpty' => 'El valor no puede estar vacío',
			'routingRules.appCannotReject' => 'Una regla de app puede enrutar el tráfico, pero no bloquearlo',
			'routingRules.entryInvalid' => ({required Object value}) => '«${value}» no es una regla que esta app pueda aplicar',
			'balancer.xrayTitle' => 'Balanceador de Xray',
			'balancer.mihomoTitle' => 'Balanceador de Mihomo',
			'balancer.kDefault' => 'Predeterminada',
			'balancer.leastping' => 'Menor latencia',
			'balancer.random' => 'Aleatoria',
			'balancer.roundrobin' => 'Turno rotatorio',
			'balancer.urlTest' => 'Prueba de URL',
			'balancer.fallback' => 'Reserva',
			'balancer.loadBalance' => 'Balanceo de carga',
			'balancer.loadBalanceHash' => 'Balanceo de carga (hash)',
			'settings.title' => 'Ajustes',
			'settings.interfaceSection' => 'Interfaz',
			'settings.connectionSection' => 'Conexión',
			'settings.announcementsSection' => 'Anuncios',
			'settings.reduceMotion.title' => 'Reducir movimiento',
			'settings.reduceMotion.description' => 'Logotipo y botón de conexión fijos',
			'settings.minimizeToTrayOnClose' => 'Minimizar a la bandeja al cerrar',
			'settings.launchAtSignIn' => 'Abrir al iniciar sesión',
			'settings.homeStyle.title' => 'Estilo de Inicio',
			'settings.homeStyle.button' => 'Botón',
			'settings.homeStyle.list' => 'Lista',
			'settings.homeStyle.table' => 'Tabla',
			'settings.connectButton.title' => 'Botón de conexión',
			'settings.connectButton.glitchDog' => 'Glitch Dog',
			'settings.connectButton.powerComet' => 'Power Comet',
			'settings.advancedSettings.title' => 'Ajustes avanzados',
			'settings.advancedSettings.description' => 'Enrutamiento, DNS y conexión al completo',
			'settings.language.title' => 'Idioma',
			'settings.language.en' => 'English',
			'settings.language.ru' => 'Русский',
			'settings.language.de' => 'Deutsch',
			'settings.language.es' => 'Español',
			'settings.language.tr' => 'Türkçe',
			'settings.language.zh' => '中文',
			'settings.theme.title' => 'Tema de la app',
			'settings.theme.dark' => 'Oscuro',
			'settings.theme.lightNeutral' => 'Claro neutro',
			'settings.theme.lightRose' => 'Claro rosa',
			'settings.theme.lightCyan' => 'Claro cian',
			'settings.scale.title' => 'Escala de la interfaz',
			'settings.hwid.title' => 'Compartir HWID con proveedores',
			'settings.hwid.description' => 'Para el límite de dispositivos',
			'settings.hwid.change.title' => 'Cambiar HWID',
			'settings.hwid.change.confirm.title' => '¿Cambiar HWID?',
			'settings.hwid.change.confirm.body' => 'Los proveedores contarán un dispositivo más; si se alcanzó el límite, elimina el anterior de tu cuenta para seguir recibiendo servidores.',
			'settings.hwid.change.confirm.action' => 'Cambiar',
			'settings.hwid.turnOff.title' => '¿Desactivar el envío del HWID?',
			'settings.hwid.turnOff.body' => 'Los proveedores con límite de dispositivos enviarán un aviso en lugar de los servidores.',
			'settings.routing.title' => 'Enrutamiento',
			'settings.routing.catchAll.title' => 'Por defecto',
			'settings.routing.catchAll.description' => 'A dónde va el tráfico cuando ninguna regla coincide',
			'settings.routing.userRules' => 'Mis reglas',
			'settings.routing.providerRules' => 'Reglas de proveedores',
			'settings.routing.rulesLabel' => 'Reglas',
			'settings.routing.noRules' => 'Sin reglas',
			'settings.routing.noRulesAllDirect' => 'Sin reglas, todo el tráfico va directo',
			'settings.routing.addRule' => 'Añadir regla',
			'settings.routing.openRule' => 'Abrir regla',
			'settings.routing.invalid.geosite' => 'Categoría no encontrada en el archivo geosite',
			'settings.routing.invalid.geoip' => 'País no encontrado en el archivo geoip',
			'settings.routing.invalid.comma' => 'No debe contener los caracteres: ,',
			'settings.routing.invalid.regexpSpace' => 'No se permite un espacio junto a una coma',
			'settings.routing.invalid.other' => 'Esta regla no se puede aplicar',
			'settings.routing.invalid.domain' => 'No es un dominio',
			'settings.routing.invalid.ipAddress' => 'No es una dirección IP',
			'settings.routing.invalid.dnsServer' => 'No es una dirección de servidor DNS',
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
			'settings.routing.ruleOutcome.route' => 'Servidor',
			'settings.routing.appPicker.search' => 'Buscar',
			'settings.routing.appPicker.hideSystemApps' => 'Ocultar apps del sistema',
			'settings.routing.appPicker.installed' => 'Instaladas',
			'settings.routing.appPicker.running' => 'En ejecución',
			'settings.routing.appPicker.useName' => ({required Object name}) => 'Usar ${name}',
			'settings.routing.appPicker.empty' => 'No se encontraron apps',
			'settings.routing.appPicker.unsupported' => 'La selección de apps no está disponible en este dispositivo',
			'settings.routing.appPicker.loadFailed' => 'No se pudieron cargar las apps instaladas',
			'settings.routing.entityHint' => 'valor',
			'settings.routing.textView.block' => 'block',
			'settings.routing.textView.unknownType' => ({required Object line}) => '«${line}» no es un tipo de regla',
			'settings.routing.textView.unknownAction' => ({required Object line}) => '«${line}» no es una acción',
			'settings.routing.textView.malformed' => ({required Object line}) => '«${line}» no es una regla válida',
			'settings.routing.textView.appCannotBlock' => ({required Object line}) => '«${line}» es una regla de app y no puede bloquear el tráfico',
			'settings.routing.geo.geoip' => 'Geoip.dat',
			'settings.routing.geo.geosite' => 'Geosite.dat',
			'settings.routing.geo.updated' => ({required Object date}) => 'Actualizado ${date}',
			'settings.routing.geo.never' => 'Aún no descargado',
			'settings.routing.geo.downloading' => 'Descargando…',
			'settings.routing.geo.title' => 'Archivos geo',
			'settings.routing.geo.progress' => ({required Object done, required Object total}) => '${done} MB / ${total} MB',
			'settings.routing.viewMode.table' => 'Tabla',
			'settings.routing.viewMode.text' => 'Texto',
			'settings.routing.scope.provider' => ({required Object provider}) => 'Servidores de ${provider}',
			'settings.routing.scope.all' => 'Todos los servidores',
			'settings.routing.scope.selected' => 'Servidores seleccionados',
			'settings.routing.scope.none' => 'Ningún servidor',
			'settings.routing.scope.appliesToNone' => 'No se aplica a ningún servidor',
			'settings.routing.appliesTo' => 'Se aplica a',
			'settings.routing.orderNote' => 'Gana el primer grupo que se aplica',
			'settings.routing.fakeIp.title' => 'Activar FakeIp',
			'settings.routing.fakeIp.description' => 'Muestra los dominios en el Inspector de rutas',
			'settings.routing.fakeIp.dnsLeak' => 'Fuga de DNS: tu proveedor de internet verá los sitios que visitan las apps elegidas',
			'settings.routing.dns.title' => 'DNS',
			'settings.routing.dns.servers' => 'DNS a través de la VPN',
			'settings.routing.dns.directServers' => 'DNS que omite la VPN',
			'settings.routing.dns.dotNote' => 'DoT: solo Mihomo',
			'settings.routing.dns.hosts.title' => 'Registros DNS personalizados',
			'settings.routing.dns.hosts.add' => 'Añadir registro',
			'settings.routing.dns.hosts.removed' => 'Registro eliminado',
			'settings.routing.domainStrategy.label' => 'Estrategia de dominio',
			'settings.routing.domainStrategy.engineNote' => 'Solo Xray-Core',
			'settings.routing.domainStrategy.warning' => 'IpIfNonMatch e IpOnDemand pueden provocar fugas de DNS',
			'settings.routing.domainStrategy.asis' => 'AsIs',
			'settings.routing.domainStrategy.ifNonMatch' => 'IpIfNonMatch',
			'settings.routing.domainStrategy.onDemand' => 'IpOnDemand',
			'settings.routing.dnsServer.title' => 'Servidor DNS',
			'settings.routing.dnsServer.automatic' => 'Automático',
			'settings.routing.dnsServer.provider' => 'Proveedor',
			'settings.routing.dnsServer.custom' => 'Personalizado',
			'settings.routing.dnsServer.notSetByProvider' => 'No definido por el proveedor',
			'settings.routing.dnsServer.outOfForce.everyProviderAuto' => _root.settings.routing.outOfForce.everyProviderAuto,
			'settings.routing.dnsServer.outOfForce.chosenServers' => _root.settings.routing.outOfForce.chosenServers,
			'settings.routing.dnsServer.outOfForce.instead' => 'En lugar del proveedor',
			'settings.routing.group.kNew' => 'Nuevo grupo',
			'settings.routing.group.rename' => 'Renombrar',
			'settings.routing.group.export' => 'Exportar',
			'settings.routing.group.delete' => 'Eliminar',
			'settings.routing.group.deleteTitle' => ({required Object name}) => '¿Eliminar «${name}»?',
			'settings.routing.group.deleteBody' => 'Sus reglas se eliminan con él.',
			'settings.routing.group.providerReset' => 'Los cambios se restablecen cuando se actualiza la suscripción',
			'settings.routing.group.exportWithout' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '¿Exportar sin ${n} regla?', other: '¿Exportar sin ${n} reglas?', ), 
			'settings.routing.group.notInFile' => 'El archivo no incluirá las reglas hacia servidores, Auto y cadenas',
			'settings.routing.newGroup.name' => 'Nombre',
			'settings.routing.newGroup.rules' => 'Reglas',
			'settings.routing.newGroup.empty' => 'Vacío',
			'settings.routing.newGroup.fromGroup' => 'Copiar reglas de otro grupo',
			'settings.routing.newGroup.fromFile' => 'Importar desde archivo',
			'settings.routing.newGroup.fromLink' => 'Importar desde enlace',
			'settings.routing.newGroup.create' => 'Crear',
			'settings.routing.newGroup.createdOff' => 'El grupo estará desactivado',
			'settings.routing.profile.leftOut' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} entrada excluida', other: '${n} entradas excluidas', ), 
			'settings.routing.preview.action' => 'Ver qué se aplica a un servidor',
			'settings.routing.preview.title' => 'Qué se aplica',
			'settings.routing.preview.groups' => 'Grupos',
			'settings.routing.preview.from' => ({required Object group}) => 'De ${group}',
			'settings.routing.preview.throughVpn' => 'Por la VPN',
			'settings.routing.preview.bypassVpn' => 'Omite la VPN',
			'settings.routing.preview.block' => 'Bloquear',
			'settings.routing.preview.direct' => 'Directo',
			'settings.routing.preview.proxy' => 'Proxy',
			'settings.routing.preview.everythingElse' => 'Todo lo demás',
			'settings.routing.chooseApps' => 'Elegir apps',
			'settings.routing.chooseProcesses' => 'Elegir procesos',
			'settings.routing.mode.title' => 'Modo de enrutamiento',
			'settings.routing.mode.proxy' => 'Todo por la VPN',
			'settings.routing.mode.direct' => 'Solo lo seleccionado',
			'settings.routing.list.bypass' => 'Omite la VPN',
			'settings.routing.list.through' => 'Por la VPN',
			'settings.routing.list.block' => 'Bloquear',
			'settings.routing.outcome.direct' => 'Directo',
			'settings.routing.outcome.proxy' => 'Proxy',
			'settings.routing.outcome.block' => 'Bloquear',
			'settings.routing.route.title' => 'Enrutar a',
			'settings.routing.route.server' => 'Servidor',
			'settings.routing.route.chain' => 'Cadena',
			'settings.routing.route.discardChain' => 'La cadena no se guardará.',
			'settings.routing.route.chooseServer' => 'Elegir servidor',
			'settings.routing.route.choose' => 'Elegir',
			'settings.routing.route.addServer' => 'Añadir servidor',
			'settings.routing.route.inChain' => 'Ya está en la cadena',
			_ => null,
		} ?? switch (path) {
			'settings.routing.route.exitNote' => 'El tráfico pasa por cada servidor en orden y sale por el último',
			'settings.routing.route.group' => ({required Object provider}) => '${provider} Auto',
			'settings.routing.route.missing.server' => 'Servidor no encontrado, tráfico bloqueado',
			'settings.routing.route.missing.chain' => 'Servidor de la cadena no encontrado, tráfico bloqueado',
			'settings.routing.entryKind.site' => 'Sitio',
			'settings.routing.entryKind.app' => 'App',
			'settings.routing.entryKind.country' => 'País',
			'settings.routing.entryKind.ip' => 'Dirección IP',
			'settings.routing.entryStatus.ipOnly' => 'Solo IP',
			'settings.routing.entryStatus.overrides' => ({required Object provider}) => 'Anula la regla de ${provider}',
			'settings.routing.entryStatus.progress' => ({required Object done, required Object total}) => '${done} / ${total} MB',
			'settings.routing.entryLeftOut.android' => 'No compatible con Android',
			'settings.routing.entryLeftOut.proxy' => 'No compatible con el modo Proxy',
			'settings.routing.entryLeftOut.engine' => ({required Object engine}) => 'No compatible con ${engine}',
			'settings.routing.entryLeftOut.chainEngine' => ({required Object engine}) => 'Cadena no compatible con ${engine}',
			'settings.routing.entryLeftOut.geoMissing' => 'Falta el archivo geo',
			'settings.routing.moreRules' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} regla más en modo Avanzado', other: '${n} reglas más en modo Avanzado', ), 
			'settings.routing.namedInTable' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} regla con servidor está en «Tabla»', other: '${n} reglas con servidor están en «Tabla»', ), 
			'settings.routing.adsPreset' => 'Anuncios y rastreadores',
			'settings.routing.ownServers' => 'Solo sus servidores',
			'settings.routing.outOfForce.everyProviderAuto' => 'Sin efecto con el Auto general',
			'settings.routing.outOfForce.chosenServers' => 'Sin efecto en los servidores elegidos',
			'settings.routing.outOfForce.providerAuto' => 'Auto de este proveedor',
			'settings.routing.priority' => 'Prioridad',
			'settings.routing.removed' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Regla eliminada', other: '${n} reglas eliminadas', ), 
			'settings.routing.splitTunneling' => 'Túnel dividido',
			'settings.routing.appCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} app', other: '${n} apps', ), 
			'settings.routing.wizard.step' => ({required Object step, required Object steps}) => 'Paso ${step} de ${steps}',
			'settings.routing.wizard.domain' => 'Dominio',
			'settings.routing.wizard.ipRange' => 'Dirección IP o rango',
			'settings.routing.wizard.appsNotBlocked' => 'Las apps no se pueden bloquear',
			'settings.routing.wizard.addCount' => ({required Object count}) => 'Añadir ${count}',
			'settings.routing.wizard.browse' => 'Examinar…',
			'settings.routing.wizard.ruleType' => 'Tipo de regla',
			'settings.routing.wizard.movesHere.bypass' => 'Se moverá desde «Omite la VPN»',
			'settings.routing.wizard.movesHere.through' => 'Se moverá desde «Por la VPN»',
			'settings.routing.wizard.movesHere.block' => 'Se moverá desde «Bloquear»',
			'settings.routing.form.type' => 'Tipo',
			'settings.routing.form.value' => 'Valor',
			'settings.routing.form.action' => 'Acción',
			'settings.routing.form.editTitle' => 'Editar regla',
			'settings.routing.selected' => ({required Object count}) => 'Seleccionados: ${count}',
			'settings.routing.filter.all' => 'Todas',
			'settings.routing.filter.errors' => 'Errores',
			'settings.routing.filter.unsupported' => 'No compatibles',
			'settings.dns.serverPlaceholder' => '1.1.1.1',
			'settings.dns.serverFormats' => 'Formatos admitidos: ip (puerto opcional), https://, quic://, tls://, tcp://',
			'settings.disableIpv6.title' => 'Desactivar IPv6',
			'settings.disableIpv6.description' => 'Evita fugas de IPv6',
			'settings.disableUdp.title' => 'Desactivar UDP',
			'settings.disableUdp.warning' => 'QUIC, DoH y WebRTC dejan de funcionar',
			'settings.tlsFingerprint.title' => 'Huella TLS',
			'settings.tlsFingerprint.description' => 'Sustituye la huella del servidor',
			'settings.tlsFingerprint.fromServer' => 'Del servidor',
			'settings.pingAddress.title' => 'Dirección de ping',
			'settings.pingAddress.description' => 'También comprueba la conexión',
			'settings.pingAddress.kDefault' => 'Predeterminada',
			'settings.pingAddress.custom' => 'Personalizada',
			'settings.connectOnLaunch' => 'Conectar al abrir',
			'settings.autostart.title' => 'Iniciar automáticamente',
			'settings.autostart.description' => 'Se inicia con el dispositivo',
			'settings.autostart.vpnAccess.title' => 'Acceso a VPN',
			'settings.autostart.vpnAccess.allowed' => 'Permitido',
			'settings.autostart.vpnAccess.notAllowed' => 'No permitido',
			'settings.autostart.batteryUsage.title' => 'Uso de batería',
			'settings.autostart.batteryUsage.unrestricted' => 'Sin restricciones',
			'settings.autostart.batteryUsage.optimized' => 'Optimizado',
			'settings.autostart.batteryUsage.restricted' => 'Restringido',
			'settings.autostart.xiaomiAutostart' => 'Inicio automático',
			'settings.autostart.unreadable' => 'No se puede comprobar',
			'settings.autostart.on' => 'Activado',
			'settings.autostart.off' => 'Desactivado',
			'settings.tab.general' => 'General',
			'settings.tab.connection' => 'Conexión',
			'settings.tab.about' => 'Acerca de',
			'settings.aboutSection' => 'Acerca de',
			'settings.engine.title' => 'Motor',
			'settings.engine.auto' => 'AUTO',
			'settings.engine.unavailable' => 'No está en esta compilación',
			'settings.mimic.title' => 'Disfrazar como app',
			'settings.mimic.description' => 'Nombre e icono en la pantalla de inicio',
			'settings.mimic.weather' => 'Fast Weather',
			'settings.mimic.camera' => 'Easy Cam',
			'settings.mimic.glitch' => _root.appName,
			'settings.mimic.confirm.title' => ({required Object identity}) => '¿Cambiar a ${identity}?',
			'settings.mimic.confirm.body' => 'La app se cierra. La VPN sigue activa.',
			'settings.mimic.confirm.action' => 'Cambiar',
			'settings.mimic.confirm.proxyBody' => 'La app se cierra. El proxy sigue activo.',
			'settings.mimic.confirm.offBody' => 'La app se cierra.',
			'settings.mimic.confirm.disclosure' => ({required Object status}) => '${status} Android sigue mostrando ${_root.appName} en las notificaciones y en la lista de apps.',
			'settings.updates.title' => 'Descargar actualizaciones',
			'settings.updates.description' => 'Suscripciones y archivos geo',
			'settings.updates.direct' => 'Directo',
			'settings.updates.proxy' => 'A través de mi proxy',
			'settings.updates.server' => 'A través de un servidor',
			'settings.updates.providerReset' => ({required Object provider}) => 'Las actualizaciones ahora van por ${provider} Auto',
			'settings.updates.ownReset' => 'Las actualizaciones ahora van directamente',
			'settings.updates.proxyInvalid' => 'No es una dirección de proxy',
			'settings.backgroundWifiOnly' => 'Descargas automáticas solo con Wi-Fi',
			'settings.about.core' => 'Núcleo',
			'settings.about.support' => 'Soporte',
			'settings.about.collectDiagnostics' => 'Recopilar diagnóstico',
			'settings.about.telegramGroup' => 'Grupo de Telegram',
			'settings.about.licences.title' => 'Licencias de código abierto',
			'settings.about.licences.backLabel' => 'Licencias',
			'settings.about.licences.note' => 'Esta app, en su conjunto, se distribuye bajo GPL-3.0',
			'settings.about.licences.sourceCode' => 'Código fuente',
			'settings.about.licences.goModules' => 'Módulos de Go',
			'settings.about.licences.groups.app' => 'App',
			'settings.about.licences.groups.core' => 'Núcleo y motores',
			'settings.about.licences.groups.fonts' => 'Fuentes e iconos',
			'settings.about.licences.groups.packages' => 'Paquetes de Flutter',
			'settings.about.update.checkNow' => 'Comprobar',
			'settings.about.update.check' => 'Buscar actualizaciones',
			'settings.about.update.upToDate' => 'Al día',
			'settings.about.update.checking' => 'Comprobando…',
			'settings.about.update.available' => ({required Object version}) => '${version} disponible',
			'settings.about.update.securityFix' => ({required Object version}) => '${version} corrige una vulnerabilidad',
			'settings.about.update.whatsNew' => 'Novedades',
			'settings.about.update.failed' => 'No se pudo conectar con GitHub',
			'settings.about.update.off' => 'Sin comprobación automática',
			'settings.killSwitch.title' => 'Kill switch',
			'settings.killSwitch.description' => 'Se configura en los ajustes de VPN de Android',
			'settings.killSwitch.on' => 'Activado',
			'settings.killSwitch.off' => 'Desactivado',
			'settings.killSwitch.windowsDescription' => 'Sin internet si la VPN está desactivada',
			'settings.killSwitch.unavailable' => 'El servicio VPN no se está ejecutando',
			'settings.killSwitch.needsRestart' => 'El servicio VPN necesita reiniciarse',
			'settings.killSwitch.serviceNotAutomatic' => 'El servicio VPN no se inicia automáticamente',
			'settings.killSwitch.confirm.title' => '¿Activar el kill switch?',
			'settings.killSwitch.confirm.body' => 'Las apps solo acceden a internet a través de la VPN, incluso después de desconectar o reiniciar. ${_root.appName} también se abre al iniciar sesión. Si la app no se abre, busca Kill switch en el menú Inicio.',
			'settings.killSwitch.confirm.action' => 'Activar',
			'settings.killSwitch.launchOff.title' => 'El kill switch sigue activado tras reiniciar',
			'settings.killSwitch.connectFirst' => 'El kill switch está activado. Conéctate primero.',
			'settings.killSwitch.keep.title' => '¿Mantener el kill switch activado?',
			'settings.killSwitch.keep.body' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Se desactiva en ${n} segundo si no lo mantienes.', other: 'Se desactiva en ${n} segundos si no lo mantienes.', ), 
			'settings.killSwitch.keep.turnOff' => 'Desactivar',
			'settings.killSwitch.keep.keep' => 'Mantener',
			'settings.killSwitch.notKept' => 'El kill switch está desactivado. No se mantuvo.',
			'settings.notifications.announcementsOn' => ({required Object on, required Object total}) => '${on} de ${total} activados',
			'settings.notifications.off' => 'Desactivado',
			'settings.notifications.testVersions' => 'Versiones de prueba',
			'settings.notifications.systemSection' => 'Notificaciones del sistema',
			'settings.notifications.sound' => 'Con sonido',
			'settings.notifications.silent' => 'Silencioso',
			'routingImport.title' => 'Importar perfil de enrutamiento',
			'routingImport.name' => 'Nombre',
			'routingImport.rules' => 'Reglas',
			'routingImport.dnsThroughVpn' => 'DNS a través de la VPN',
			'routingImport.dnsBypassVpn' => 'DNS que omite la VPN',
			'routingImport.nameTaken' => 'Ya existe un grupo con este nombre',
			'routingImport.outsideVpn' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} regla envía tráfico fuera de la VPN', other: '${n} reglas envían tráfico fuera de la VPN', ), 
			'routingLink.refused.geoAddress' => 'Dirección del archivo geo rechazada',
			'routingLink.refused.resolvers' => 'Lista de servidores DNS rechazada',
			'routingLink.refused.domainStrategy' => 'Estrategia de dominio rechazada',
			'routingLink.refused.profile' => 'Perfil rechazado',
			'diagnostics.title' => 'Diagnóstico',
			'diagnostics.reportTitle' => 'Informe de diagnóstico',
			'diagnostics.checkAddresses' => 'Direcciones de prueba',
			'diagnostics.addAddress' => 'Añadir dirección',
			'diagnostics.addressRemoved' => 'Dirección eliminada',
			'diagnostics.run' => 'Ejecutar',
			'diagnostics.stop' => 'Detener',
			'diagnostics.waiting' => 'En espera',
			'diagnostics.connect' => 'Conexión',
			'diagnostics.checks' => 'Test',
			'diagnostics.progress' => ({required num n, required Object done}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${done} de ${n} servidor', other: '${done} de ${n} servidores', ), 
			'diagnostics.serversToCheck' => ({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, other: '${n} servidores, ${checked} por comprobar', ), 
			'diagnostics.answering' => ({required num n, required Object answering}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${answering} de ${n} servidor responde', other: '${answering} de ${n} servidores responden', ), 
			'diagnostics.stoppedAt' => ({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Detenido en ${checked} de ${n} servidor', other: 'Detenido en ${checked} de ${n} servidores', ), 
			'diagnostics.openProviderSupport' => 'Abrir soporte del proveedor',
			'diagnostics.saveFailed' => 'No se pudo guardar el informe',
			'diagnostics.failure.refused' => 'Conexión rechazada',
			'diagnostics.failure.unreachable' => 'Inaccesible',
			'diagnostics.failure.tlsHandshake' => 'Error en el handshake TLS',
			'diagnostics.failure.nameNotResolved' => 'Error de resolución DNS',
			'diagnostics.failure.closed' => 'Conexión cerrada',
			'diagnostics.failure.notCarried' => 'Protocolo no compatible',
			'diagnostics.failure.engineRefused' => 'El motor lo rechazó',
			'diagnostics.failure.other' => 'Error de conexión',
			'diagnostics.discard.title' => '¿Descartar el informe?',
			'diagnostics.discard.body' => 'Aún no se ha guardado ni compartido.',
			'diagnostics.discard.verb' => 'Descartar',
			'accessibility.addFavourite' => 'Añadir a favoritos',
			'accessibility.removeFavourite' => 'Quitar de favoritos',
			'accessibility.pingServer' => 'Medir ping del servidor',
			'accessibility.add' => 'Añadir configuración',
			'accessibility.scanQr' => 'Escanear código QR',
			'accessibility.notifications' => 'Notificaciones',
			'accessibility.back' => 'Atrás',
			'accessibility.backToTop' => 'Volver arriba',
			'accessibility.close' => 'Cerrar',
			'accessibility.minimize' => 'Minimizar',
			'accessibility.paste' => 'Pegar',
			'accessibility.update' => 'Actualizar',
			'accessibility.copy' => 'Copiar',
			'accessibility.share' => 'Compartir',
			'accessibility.showAddress' => 'Mostrar dirección',
			'accessibility.hideAddress' => 'Ocultar dirección',
			'accessibility.moreOptions' => 'Más opciones',
			'accessibility.connect' => 'Conectar',
			'accessibility.disconnect' => 'Desconectar',
			'accessibility.cancelConnection' => 'Cancelar conexión',
			'accessibility.retry' => 'Reintentar',
			'accessibility.connecting' => 'Conectando',
			'tray.status.notConnected' => 'No conectado',
			'tray.status.connecting' => ({required Object server}) => 'Conectando a ${server}…',
			'tray.status.switching' => ({required Object server}) => 'Cambiando a ${server}',
			'tray.status.connected' => ({required Object server}) => 'Conectado a ${server}',
			'tray.status.failed' => 'Error de conexión',
			'tray.connect' => 'Conectar',
			'tray.disconnect' => 'Desconectar',
			'tray.showWindow' => 'Mostrar ventana',
			'tray.quit' => 'Salir de ${_root.appName}',
			'tray.tooltip' => ({required Object status}) => '${_root.appName}\n${status}',
			'tray.firstClose.title' => 'Sigue activo en la bandeja',
			'tray.firstClose.body' => 'Para salir, usa el menú del icono de la bandeja.',
			'tray.proxy' => ({required Object address}) => 'Proxy ${address}',
			'tray.systemProxy' => ({required Object address}) => 'Proxy del sistema ${address}',
			'tray.signInNeedsAdministrator' => 'VPN no conectada. Se requieren permisos de administrador',
			'tray.signInKillSwitch' => 'El kill switch bloquea internet',
			'notification.title' => _root.appName,
			'notification.channel' => 'Estado de la VPN',
			'notification.connecting' => 'Conectando…',
			'notification.connected' => 'Conectado',
			'notification.disconnecting' => 'Desconectando…',
			'notification.disconnectAction' => 'Desconectar',
			'notification.units.bytes' => 'B',
			'notification.units.kilobytes' => 'KB',
			'notification.units.megabytes' => 'MB',
			'notification.units.gigabytes' => 'GB',
			'notification.units.terabytes' => 'TB',
			'notification.channelUpdates' => 'Actualizaciones de la app',
			'notification.channelAnnouncements' => 'Anuncios',
			'notification.proxy' => ({required Object address}) => 'Proxy ${address}',
			'notificationCentre.title' => 'Notificaciones',
			'notificationCentre.empty' => 'Sin notificaciones',
			'notificationCentre.time.now' => 'Ahora mismo',
			'notificationCentre.time.minutes' => ({required Object n}) => 'hace ${n} min',
			'notificationCentre.time.hours' => ({required Object n}) => 'hace ${n} h',
			'notificationCentre.time.days' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'hace ${n} día', other: 'hace ${n} días', ), 
			'notificationCentre.time.yesterday' => 'Ayer',
			'notificationCentre.markAllRead' => 'Marcar todo como leído',
			'notificationCentre.settings' => 'Ajustes de notificaciones',
			'notificationCentre.clearAll' => 'Borrar todo',
			'notificationCentre.cleared' => 'Notificaciones borradas',
			'notificationCentre.dismiss' => 'Descartar',
			'notificationCentre.unread' => 'No leída',
			'notificationCentre.group.today' => 'Hoy',
			'notificationCentre.group.thisWeek' => 'Esta semana',
			'notificationCentre.kind.version.title' => 'Nueva versión',
			'notificationCentre.kind.version.text' => ({required Object version}) => '${_root.appName} ${version} ya está disponible',
			'notificationCentre.kind.security.title' => 'Actualización de seguridad',
			'notificationCentre.kind.security.text' => ({required Object version}) => '${_root.appName} ${version} corrige una vulnerabilidad',
			'notificationCentre.kind.refused.text' => 'No se pudo actualizar la suscripción',
			'notificationCentre.kind.refused.code' => ({required Object code}) => 'HTTP ${code}',
			'notificationCentre.several' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} notificación nueva', other: '${n} notificaciones nuevas', ), 
			'notificationCentre.private' => 'Nueva notificación',
			'subscriptionDetails.title' => 'Detalles de la suscripción',
			'subscriptionDetails.section.subscription' => 'Suscripción',
			'subscriptionDetails.section.updates' => 'Actualizaciones',
			'subscriptionDetails.section.routingProfile' => 'Perfil de enrutamiento',
			'subscriptionDetails.section.connection' => 'Conexión',
			'subscriptionDetails.row.address' => 'Dirección',
			'subscriptionDetails.row.updated' => 'Actualizado',
			'subscriptionDetails.row.interval' => 'Intervalo',
			'subscriptionDetails.row.throughVpn' => 'Por la VPN',
			'subscriptionDetails.row.bypassVpn' => 'Omite la VPN',
			'subscriptionDetails.row.tlsFingerprint' => 'Huella TLS',
			'subscriptionDetails.intervalAuto' => 'Auto',
			'subscriptionDetails.fromSettings' => 'De los ajustes',
			'linkConfirm.section.server' => 'Servidor',
			'linkConfirm.row.name' => 'Nombre',
			'linkConfirm.row.sni' => 'SNI',
			'linkConfirm.row.path' => 'Ruta',
			'hotspot.title' => 'Punto de acceso Wi-Fi',
			'hotspot.state.running' => 'Activo',
			'hotspot.state.runningNoInternet' => 'Activo sin internet',
			'hotspot.state.runningNoVpn' => 'Activo sin VPN',
			'hotspot.state.starting' => 'Iniciando…',
			'hotspot.state.failed' => 'No se pudo iniciar',
			'hotspot.state.failedWith' => ({required Object reason}) => 'No se pudo iniciar: ${reason}',
			'hotspot.reason.wifiOff' => 'Wi-Fi desactivado',
			'hotspot.reason.busy' => 'Adaptador Wi-Fi ocupado',
			'hotspot.reason.noAdapter' => 'Sin adaptador Wi-Fi',
			'hotspot.reason.noConnection' => 'Sin conexión a internet',
			'hotspot.reason.cannotHost' => 'El adaptador no admite punto de acceso',
			'hotspot.reason.bandUnavailable' => 'Banda no disponible junto a tu Wi-Fi',
			'hotspot.reason.sharingBroken' => 'El servicio de uso compartido de Windows falla',
			'hotspot.reason.serviceUnavailable' => 'El servicio de VPN no responde',
			'hotspot.reason.needsAdmin' => 'Se requieren permisos de administrador',
			'hotspot.unavailable.noAdapter' => 'Sin adaptador Wi-Fi',
			'hotspot.unavailable.hardware' => 'No compatible con el adaptador Wi-Fi',
			'hotspot.unavailable.noConnection' => 'Sin conexión a internet',
			'hotspot.retry' => 'Reintentar',
			'hotspot.share' => 'Compartir Wi-Fi',
			'hotspot.network' => 'Red Wi-Fi',
			'hotspot.name' => 'Nombre de red',
			'hotspot.password' => 'Contraseña',
			'hotspot.passwordShort' => ({required Object min}) => 'Al menos ${min} caracteres',
			'hotspot.passwordLong' => ({required Object max}) => 'Como máximo ${max} caracteres',
			'hotspot.passwordChars' => 'Solo letras latinas, números y símbolos',
			'hotspot.blockLimit' => ({required Object max}) => 'Se pueden bloquear hasta ${max} dispositivos',
			'hotspot.band' => 'Banda',
			'hotspot.bandAuto' => 'Auto',
			'hotspot.band24' => '2,4 GHz',
			'hotspot.band5' => '5 GHz',
			'hotspot.blockWithoutVpn' => 'Bloquear conexiones sin VPN',
			'hotspot.blockLockedByKillSwitch' => 'El kill switch está activado',
			'hotspot.devices' => 'Dispositivos',
			'hotspot.deviceCount' => ({required Object count, required Object max}) => '${count} de ${max}',
			'hotspot.noDevices' => 'Ningún dispositivo conectado',
			'hotspot.unnamedDevice' => 'Dispositivo sin nombre',
			'hotspot.block' => 'Bloquear',
			'hotspot.unblock' => 'Desbloquear',
			'hotspot.blocked' => 'Bloqueado',
			'hotspot.showPassword' => 'Mostrar contraseña',
			'hotspot.hidePassword' => 'Ocultar contraseña',
			'hotspot.newPassword' => 'Nueva contraseña',
			'proxy.mode.title' => 'Modo de conexión',
			'proxy.mode.vpn' => 'VPN',
			'proxy.mode.proxy' => 'Proxy',
			'proxy.mode.systemProxy' => 'Proxy del sistema',
			'proxy.scope' => 'Las apps sin proxy se conectan directamente',
			'proxy.auth' => 'Autenticación',
			'proxy.noAuth' => 'Sin autenticación',
			'proxy.login' => 'Usuario',
			'proxy.characters' => 'Letras latinas, números y - . _ ~',
			'proxy.warning.blockWithoutVpn' => '«Bloquear conexiones sin VPN» activado',
			'proxy.warning.killSwitch' => 'El kill switch bloquea el proxy',
			'proxy.port.inUse' => 'Puerto en uso por otra app',
			'proxy.port.range' => 'De 1024 a 65535',
			'proxy.disableAuth.title' => '¿Desactivar la autenticación?',
			'proxy.disableAuth.body' => 'Cualquier app de este dispositivo podrá usar el proxy.',
			'proxy.notRunning' => 'Proxy detenido',
			'proxy.systemNotRunning' => 'Proxy del sistema detenido',
			'proxy.copyAsUrl' => 'Copiar como URL',
			'deviceLink.sendToTv' => 'Enviar a la TV',
			'deviceLink.receiveFromTv' => 'Recibir desde la TV',
			'deviceLink.sendToAnotherDevice' => 'Enviar a otro dispositivo',
			'deviceLink.chooseSendToTv' => 'En ${_root.appName} del otro dispositivo, elige «Enviar a la TV» e introduce la dirección y el código',
			'deviceLink.chooseReceiveFromTv' => 'En ${_root.appName} del otro dispositivo, elige «Recibir desde la TV» e introduce la dirección y el código',
			'deviceLink.scanWithCamera' => 'Escanea con la cámara del teléfono',
			'deviceLink.sameNetwork' => 'Ambos dispositivos en la misma red',
			'deviceLink.address' => 'Dirección',
			'deviceLink.code' => 'Código',
			'deviceLink.closesIn' => ({required Object time}) => 'Se cierra en ${time}',
			'deviceLink.codeExpired' => 'Código caducado',
			'deviceLink.newCode' => 'Código nuevo',
			'deviceLink.send' => 'Enviar',
			'deviceLink.records' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} registro', other: '${n} registros', ), 
			'deviceLink.sentTo' => ({required Object name}) => 'Enviado a ${name}',
			'deviceLink.pressAddOnTv' => 'Pulsa Añadir en la TV',
			'deviceLink.codeSource' => 'Se muestran en la TV bajo el código QR',
			'deviceLink.connect' => 'Conectar',
			'deviceLink.wrongCode' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Código incorrecto, queda ${n} intento', other: 'Código incorrecto, quedan ${n} intentos', ), 
			'deviceLink.codeExpiredHint' => 'Código caducado. Pulsa Código nuevo en la TV',
			'deviceLink.pressNewCode' => 'Pulsa Código nuevo en la TV',
			'deviceLink.tvNotReached' => 'No se encontró la TV',
			'deviceLink.scanAgain' => 'Escanear de nuevo',
			'deviceLink.tooLarge' => 'Demasiado grande para transferir',
			'deviceLink.connectionLost' => 'Conexión perdida. Inténtalo de nuevo',
			'deviceLink.unreadableData' => 'No se pueden leer los datos',
			'deviceLink.closed' => 'Conexión cerrada',
			'deviceLink.to' => ({required Object name}) => 'Para: ${name}',
			'deviceLink.from' => ({required Object name}) => 'De: ${name}',
			'deviceLink.receivingFrom' => ({required Object name}) => 'Recibiendo desde ${name}',
			'deviceLink.receivingFromAnotherDevice' => 'Recibiendo desde otro dispositivo',
			'deviceLink.tvName' => 'TV',
			'deviceLink.noNetwork' => 'Sin conexión de red',
			'deviceLink.noNetworkHint' => 'Conecta la TV a Wi-Fi o Ethernet',
			'deviceLink.sendingTo' => ({required Object name}) => 'Enviando a ${name}',
			'deviceLink.sendingToAnotherDevice' => 'Enviando a otro dispositivo',
			'scanner.title' => 'Escanear código QR',
			'scanner.notGlitchCode' => 'No es un código de ${_root.appName}',
			'scanner.connecting' => 'Conectando',
			'onboarding.addServers.title' => 'Añadir servidores',
			'onboarding.addServers.pasteLink' => 'Pegar enlace o configuración',
			'onboarding.addServers.scanDescription' => 'De un proveedor o de otro dispositivo',
			'onboarding.changeLater' => 'Se puede cambiar más tarde en Ajustes',
			'onboarding.homeStyle.captionButton' => 'Botón de conexión grande',
			'onboarding.homeStyle.captionList' => 'Servidores en Inicio',
			'onboarding.homeStyle.captionTable' => 'Servidores en una tabla',
			'onboarding.mode.title' => 'Modo de ajustes',
			'onboarding.mode.standard' => 'Estándar',
			'onboarding.mode.standardDescription' => 'Conexión y elección de servidores',
			'onboarding.mode.advanced' => 'Avanzado',
			'onboarding.otherWays' => 'Otras formas',
			'onboarding.vpnDisclosure.title' => 'Conexión VPN',
			'onboarding.vpnDisclosure.line' => '${_root.appName} se conecta mediante el servicio VPN de Android.',
			'onboarding.vpnDisclosure.routeTitle' => 'El tráfico pasa por el servidor elegido',
			'onboarding.vpnDisclosure.routeDescription' => 'Qué tráfico, lo deciden las reglas de enrutamiento.',
			'onboarding.vpnDisclosure.telemetryTitle' => 'Sin telemetría',
			'onboarding.vpnDisclosure.telemetryDescription' => '${_root.appName} no envía nada sobre ti. Quien gestiona el servidor ve el tráfico que pasa por él.',
			'onboarding.vpnDisclosure.next' => 'A continuación, Android pedirá permiso para la conexión.',
			'onboarding.vpnDisclosure.killSwitchLine' => '${_root.appName} se conecta mediante el servicio VPN de Android. El kill switch solo funciona con las apps que pueden usar ese servicio.',
			'onboarding.vpnDisclosure.killSwitchNext' => 'A continuación, Android pedirá permiso para la conexión y después se abrirán los ajustes de VPN.',
			'onboarding.notifications.title' => 'Notificaciones',
			'onboarding.notifications.line' => 'Estado de la conexión, anuncios y actualizaciones de la app.',
			'onboarding.notifications.next' => 'A continuación, Android pedirá permiso para las notificaciones.',
			'onboarding.notifications.dontAskAgain' => 'No volver a preguntar',
			'vpnConsent.alwaysOnElsewhere' => 'Otra app está configurada como VPN siempre activada',
			'vpnConsent.vpnSettings' => 'Ajustes de VPN',
			'vpnConsent.taken' => 'Otra app de VPN tomó el control de la conexión',
			'batteryRequest.stoppedBySystem' => 'El sistema detuvo la VPN en segundo plano',
			'linkWarning.title' => '¿Abrir este enlace?',
			'linkWarning.line' => 'No es un enlace de ${_root.appName}. Ábrelo bajo tu responsabilidad.',
			'linkWarning.open' => 'Abrir',
			'appUpdate.title' => ({required Object version}) => '${_root.appName} ${version}',
			'appUpdate.installed' => 'Instalada',
			'appUpdate.securityNote' => 'Esta versión corrige una vulnerabilidad.',
			'appUpdate.later' => 'Más tarde',
			'appUpdate.update' => 'Actualizar',
			'appUpdate.opens.play' => 'Se abre Google Play.',
			'appUpdate.opens.release' => 'Se abre la versión en GitHub.',
			'appUpdate.opens.download' => ({required Object size}) => 'Descarga ${size} MB y después Android ofrece instalarla.',
			'appUpdate.install' => 'Instalar',
			'appUpdate.disconnects' => 'La VPN se desconecta durante la instalación y se reconecta sola.',
			'appUpdate.stopsDuringInstall' => 'La VPN se detiene durante la instalación. Abre la app para reconectar.',
			'appUpdate.connectsAfterInstall' => 'La VPN se conecta sola tras la instalación.',
			'appUpdate.autostartPath' => 'Ajustes › Conexión › Iniciar automáticamente',
			'appUpdate.failed.network' => 'Sin conexión. La descarga se interrumpió.',
			'appUpdate.failed.damaged' => 'El archivo llegó dañado y se eliminó.',
			'appUpdate.failed.refused' => 'Android no instaló la actualización.',
			'appUpdate.tryAgain' => 'Reintentar',
			'appUpdate.openRelease' => 'Abrir versión',
			'appUpdate.allow.title' => 'Permitir instalaciones desde ${_root.appName}',
			'appUpdate.allow.line' => 'Android lo pregunta una sola vez. Activa «Autorizar de esta fuente» y vuelve.',
			'appUpdate.openSettings' => 'Abrir ajustes',
			'appUpdate.tvAllow.line' => 'Android solo instala actualizaciones de las apps permitidas.',
			'appUpdate.tvAllow.steps' => 'Abre los ajustes, activa ${_root.appName} y pulsa Atrás.',
			'appUpdate.tvAllow.where' => 'Si no se abren los ajustes',
			'appUpdate.tvAllow.path' => 'Ajustes › Preferencias del dispositivo › Seguridad y restricciones › Fuentes desconocidas',
			_ => null,
		};
	}
}
