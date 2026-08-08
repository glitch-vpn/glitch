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
	@override late final _Translations$navigation$es navigation = _Translations$navigation$es._(_root);
	@override late final _Translations$connect$es connect = _Translations$connect$es._(_root);
	@override late final _Translations$connectFailure$es connectFailure = _Translations$connectFailure$es._(_root);
	@override late final _Translations$connectionInfo$es connectionInfo = _Translations$connectionInfo$es._(_root);
	@override late final _Translations$home$es home = _Translations$home$es._(_root);
	@override late final _Translations$addConfig$es addConfig = _Translations$addConfig$es._(_root);
	@override late final _Translations$configImport$es configImport = _Translations$configImport$es._(_root);
	@override late final _Translations$storeFailure$es storeFailure = _Translations$storeFailure$es._(_root);
	@override late final _Translations$providerGroup$es providerGroup = _Translations$providerGroup$es._(_root);
	@override late final _Translations$subscription$es subscription = _Translations$subscription$es._(_root);
	@override late final _Translations$url$es url = _Translations$url$es._(_root);
	@override late final _Translations$geo$es geo = _Translations$geo$es._(_root);
	@override late final _Translations$routingRules$es routingRules = _Translations$routingRules$es._(_root);
	@override late final _Translations$balancer$es balancer = _Translations$balancer$es._(_root);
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

// Path: connect
class _Translations$connect$es extends Translations$connect$en {
	_Translations$connect$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get connect => 'CONECTAR';
	@override String get disconnect => 'DESCONECTAR';
	@override String get error => 'ERROR';
}

// Path: connectFailure
class _Translations$connectFailure$es extends Translations$connectFailure$en {
	_Translations$connectFailure$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get nothingSelected => 'No hay nada a lo que conectarse';
	@override String noEngineCarriesGroup({required Object protocols, required Object engines}) => 'Ningún motor admite ${protocols} a la vez: esta compilación solo incluye ${engines}';
	@override String get permissionDenied => 'Se denegó el permiso de VPN: concédelo para conectar';
	@override String get notificationPermissionDenied => 'Se denegó el permiso de notificaciones: concédelo para conectar';
	@override String get tunnelSetupFailed => 'No se pudo crear la interfaz del túnel';
	@override String engineStartFailed({required Object engine}) => 'El motor ${engine} no se inició';
	@override String get coreUnavailable => 'No se pudo cargar el núcleo de VPN';
	@override String get configsUnreadable => 'No se pudieron leer los servidores guardados, así que no se inició la conexión';
	@override String get selectionNotSaved => 'No se pudo guardar la elección y se perderá en el próximo inicio';
}

// Path: connectionInfo
class _Translations$connectionInfo$es extends Translations$connectionInfo$en {
	_Translations$connectionInfo$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get provider => 'Proveedor';
	@override String get serverName => 'Nombre del servidor';
	@override String get country => 'País';
	@override String get protocol => 'Protocolo';
	@override String get ipv4 => 'IPv4:';
	@override String get ipv6 => 'IPv6:';
	@override late final _Translations$connectionInfo$address$es address = _Translations$connectionInfo$address$es._(_root);
	@override String get downloaded => 'Descargado';
	@override String get uploaded => 'Subido';
	@override String get duration => 'Duración';
	@override String get notSelected => 'Servidor no seleccionado';
	@override late final _Translations$connectionInfo$live$es live = _Translations$connectionInfo$live$es._(_root);
	@override late final _Translations$connectionInfo$state$es state = _Translations$connectionInfo$state$es._(_root);
}

// Path: home
class _Translations$home$es extends Translations$home$en {
	_Translations$home$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get balancer => 'Balanceador';
	@override String updated({required Object date}) => 'Actualizado: ${date}';
	@override String get noServers => 'No hay servidores guardados';
	@override String get addConfiguration => 'Añadir configuración';
	@override String get delete => 'Eliminar';
	@override String get rename => 'Renombrar';
	@override late final _Translations$home$deleteServer$es deleteServer = _Translations$home$deleteServer$es._(_root);
}

// Path: addConfig
class _Translations$addConfig$es extends Translations$addConfig$en {
	_Translations$addConfig$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Añadir configuración';
	@override String get subtitle => 'Una configuración de servidor VPN o una suscripción:';
	@override String get hint => 'Los enlaces admitidos y sus formatos están en la documentación';
	@override String get placeholder => 'vless:// ...\nhysteria2:// ...\nawg:// ...\n\no un INI de AmneziaWG\n\n[Interface]\n...';
	@override String get submit => 'Añadir';
	@override String get qrPrompt => 'Apunta la cámara a un código QR';
	@override String added({required Object count}) => '${count} añadidos';
	@override String duplicates({required Object count}) => '${count} ya en el grupo';
	@override String rejected({required Object count}) => '${count} no se pudieron leer';
	@override String unstored({required Object count}) => '${count} no se pudieron guardar';
}

// Path: configImport
class _Translations$configImport$es extends Translations$configImport$en {
	_Translations$configImport$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String unsupportedScheme({required Object scheme}) => 'Esquema "${scheme}" no admitido';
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
	@override String get keyUnavailable => 'El llavero del sistema no respondió, por lo que la base de datos cifrada siguió bloqueada.';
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
	@override String serverManaged({required Object name}) => 'Los servidores de «${name}» se reescriben en cada actualización';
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
	@override String get urlInvalid => 'Esta no es una dirección de suscripción';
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
	@override String get appCannotReject => 'Una regla de aplicación puede enrutar el tráfico, pero no bloquearlo';
	@override String entryInvalid({required Object value}) => '«${value}» no es una regla que esta app pueda aplicar';
}

// Path: balancer
class _Translations$balancer$es extends Translations$balancer$en {
	_Translations$balancer$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Estrategia del balanceador';
	@override String get kDefault => 'Predeterminada';
	@override String get leastping => 'Menor latencia';
	@override String get random => 'Aleatoria';
	@override String get roundrobin => 'Turno rotatorio';
	@override String get urlTest => 'Prueba de URL';
	@override String get fallback => 'Reserva';
	@override String get loadBalance => 'Balanceo de carga';
	@override String get loadBalanceHash => 'Balanceo de carga (hash)';
}

// Path: connectionInfo.address
class _Translations$connectionInfo$address$es extends Translations$connectionInfo$address$en {
	_Translations$connectionInfo$address$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get pending => 'Aún sin informar';
	@override String get unsupported => 'No disponible en este motor';
	@override String get disabled => 'Desactivado en esta sesión';
	@override String get failed => 'No se pudo determinar';
}

// Path: connectionInfo.live
class _Translations$connectionInfo$live$es extends Translations$connectionInfo$live$en {
	_Translations$connectionInfo$live$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String balancing({required Object count}) => 'Balanceando entre ${count} servidores';
}

// Path: connectionInfo.state
class _Translations$connectionInfo$state$es extends Translations$connectionInfo$state$en {
	_Translations$connectionInfo$state$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get connected => 'Conectado';
	@override String get connecting => 'Conectando';
	@override String get disconnecting => 'Desconectando';
	@override String get disconnected => 'Desconectado';
	@override String get error => 'Error';
}

// Path: home.deleteServer
class _Translations$home$deleteServer$es extends Translations$home$deleteServer$en {
	_Translations$home$deleteServer$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Eliminando servidor';
	@override String countdown({required num n, required Object name}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'El servidor ${name} se eliminará en ${n} segundo',
		other: 'El servidor ${name} se eliminará en ${n} segundos',
	);
	@override String get undo => 'Deshacer';
}

/// The flat map containing all translations for locale <es>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsEs {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'navigation.home' => 'Inicio',
			'navigation.info' => 'Info',
			'navigation.settings' => 'Ajustes',
			'connect.connect' => 'CONECTAR',
			'connect.disconnect' => 'DESCONECTAR',
			'connect.error' => 'ERROR',
			'connectFailure.nothingSelected' => 'No hay nada a lo que conectarse',
			'connectFailure.noEngineCarriesGroup' => ({required Object protocols, required Object engines}) => 'Ningún motor admite ${protocols} a la vez: esta compilación solo incluye ${engines}',
			'connectFailure.permissionDenied' => 'Se denegó el permiso de VPN: concédelo para conectar',
			'connectFailure.notificationPermissionDenied' => 'Se denegó el permiso de notificaciones: concédelo para conectar',
			'connectFailure.tunnelSetupFailed' => 'No se pudo crear la interfaz del túnel',
			'connectFailure.engineStartFailed' => ({required Object engine}) => 'El motor ${engine} no se inició',
			'connectFailure.coreUnavailable' => 'No se pudo cargar el núcleo de VPN',
			'connectFailure.configsUnreadable' => 'No se pudieron leer los servidores guardados, así que no se inició la conexión',
			'connectFailure.selectionNotSaved' => 'No se pudo guardar la elección y se perderá en el próximo inicio',
			'connectionInfo.provider' => 'Proveedor',
			'connectionInfo.serverName' => 'Nombre del servidor',
			'connectionInfo.country' => 'País',
			'connectionInfo.protocol' => 'Protocolo',
			'connectionInfo.ipv4' => 'IPv4:',
			'connectionInfo.ipv6' => 'IPv6:',
			'connectionInfo.address.pending' => 'Aún sin informar',
			'connectionInfo.address.unsupported' => 'No disponible en este motor',
			'connectionInfo.address.disabled' => 'Desactivado en esta sesión',
			'connectionInfo.address.failed' => 'No se pudo determinar',
			'connectionInfo.downloaded' => 'Descargado',
			'connectionInfo.uploaded' => 'Subido',
			'connectionInfo.duration' => 'Duración',
			'connectionInfo.notSelected' => 'Servidor no seleccionado',
			'connectionInfo.live.balancing' => ({required Object count}) => 'Balanceando entre ${count} servidores',
			'connectionInfo.state.connected' => 'Conectado',
			'connectionInfo.state.connecting' => 'Conectando',
			'connectionInfo.state.disconnecting' => 'Desconectando',
			'connectionInfo.state.disconnected' => 'Desconectado',
			'connectionInfo.state.error' => 'Error',
			'home.balancer' => 'Balanceador',
			'home.updated' => ({required Object date}) => 'Actualizado: ${date}',
			'home.noServers' => 'No hay servidores guardados',
			'home.addConfiguration' => 'Añadir configuración',
			'home.delete' => 'Eliminar',
			'home.rename' => 'Renombrar',
			'home.deleteServer.title' => 'Eliminando servidor',
			'home.deleteServer.countdown' => ({required num n, required Object name}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'El servidor ${name} se eliminará en ${n} segundo', other: 'El servidor ${name} se eliminará en ${n} segundos', ), 
			'home.deleteServer.undo' => 'Deshacer',
			'addConfig.title' => 'Añadir configuración',
			'addConfig.subtitle' => 'Una configuración de servidor VPN o una suscripción:',
			'addConfig.hint' => 'Los enlaces admitidos y sus formatos están en la documentación',
			'addConfig.placeholder' => 'vless:// ...\nhysteria2:// ...\nawg:// ...\n\no un INI de AmneziaWG\n\n[Interface]\n...',
			'addConfig.submit' => 'Añadir',
			'addConfig.qrPrompt' => 'Apunta la cámara a un código QR',
			'addConfig.added' => ({required Object count}) => '${count} añadidos',
			'addConfig.duplicates' => ({required Object count}) => '${count} ya en el grupo',
			'addConfig.rejected' => ({required Object count}) => '${count} no se pudieron leer',
			'addConfig.unstored' => ({required Object count}) => '${count} no se pudieron guardar',
			'configImport.unsupportedScheme' => ({required Object scheme}) => 'Esquema "${scheme}" no admitido',
			'configImport.notAConfigLink' => 'Esto no es un enlace de configuración',
			'configImport.malformedLink' => 'No se pudo leer el enlace',
			'configImport.missingEndpoint' => 'El enlace no tiene dirección de servidor',
			'storeFailure.title' => 'No se pudieron cargar los servidores guardados',
			'storeFailure.keyUnavailable' => 'El llavero del sistema no respondió, por lo que la base de datos cifrada siguió bloqueada.',
			'storeFailure.unreadable' => 'No se pudo abrir la base de datos local.',
			'storeFailure.notSaved' => 'No se pudo escribir en la base de datos local, por lo que este cambio no se guardó.',
			'storeFailure.retry' => 'Reintentar',
			'providerGroup.permanent' => ({required Object name}) => 'No se puede eliminar «${name}»',
			'providerGroup.nameEmpty' => 'El nombre no puede estar vacío',
			'providerGroup.missing' => 'Este grupo ya no existe',
			'providerGroup.serverNameEmpty' => 'El nombre no puede estar vacío',
			'providerGroup.serverMissing' => 'Este servidor ya no existe',
			'providerGroup.serverManaged' => ({required Object name}) => 'Los servidores de «${name}» se reescriben en cada actualización',
			'providerGroup.serverConnected' => ({required Object name}) => 'Estás conectado a través de «${name}»: desconéctate para eliminarlo',
			'providerGroup.groupConnected' => ({required Object name}) => 'Estás conectado a través de un servidor de «${name}»: desconéctate para eliminar el grupo',
			'providerGroup.serverGroupMissing' => ({required Object name}) => '«${name}» no se puede recuperar: su grupo ya no existe',
			'providerGroup.serverAlreadyInGroup' => ({required Object name}) => '«${name}» no se puede recuperar: el mismo enlace está de nuevo en el grupo',
			'subscription.urlInvalid' => 'Esta no es una dirección de suscripción',
			'url.schemeUnsupported' => 'Solo se admiten direcciones http y https',
			'geo.sourceMissing' => 'Esta base de datos geo ya no existe',
			'routingRules.groupMissing' => 'Este grupo de reglas ya no existe',
			'routingRules.groupManaged' => ({required Object name}) => 'Las reglas de «${name}» se reemplazan en cada actualización',
			'routingRules.ruleMissing' => 'Esta regla ya no existe',
			'routingRules.valueEmpty' => 'El valor no puede estar vacío',
			'routingRules.appCannotReject' => 'Una regla de aplicación puede enrutar el tráfico, pero no bloquearlo',
			'routingRules.entryInvalid' => ({required Object value}) => '«${value}» no es una regla que esta app pueda aplicar',
			'balancer.title' => 'Estrategia del balanceador',
			'balancer.kDefault' => 'Predeterminada',
			'balancer.leastping' => 'Menor latencia',
			'balancer.random' => 'Aleatoria',
			'balancer.roundrobin' => 'Turno rotatorio',
			'balancer.urlTest' => 'Prueba de URL',
			'balancer.fallback' => 'Reserva',
			'balancer.loadBalance' => 'Balanceo de carga',
			'balancer.loadBalanceHash' => 'Balanceo de carga (hash)',
			_ => null,
		};
	}
}
