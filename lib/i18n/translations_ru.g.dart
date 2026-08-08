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
class TranslationsRu extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsRu({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.ru,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <ru>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final TranslationsRu _root = this; // ignore: unused_field

	@override 
	TranslationsRu $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsRu(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$navigation$ru navigation = _Translations$navigation$ru._(_root);
	@override late final _Translations$connect$ru connect = _Translations$connect$ru._(_root);
	@override late final _Translations$connectFailure$ru connectFailure = _Translations$connectFailure$ru._(_root);
	@override late final _Translations$connectionInfo$ru connectionInfo = _Translations$connectionInfo$ru._(_root);
	@override late final _Translations$home$ru home = _Translations$home$ru._(_root);
	@override late final _Translations$addConfig$ru addConfig = _Translations$addConfig$ru._(_root);
	@override late final _Translations$configImport$ru configImport = _Translations$configImport$ru._(_root);
	@override late final _Translations$storeFailure$ru storeFailure = _Translations$storeFailure$ru._(_root);
	@override late final _Translations$providerGroup$ru providerGroup = _Translations$providerGroup$ru._(_root);
	@override late final _Translations$subscription$ru subscription = _Translations$subscription$ru._(_root);
	@override late final _Translations$url$ru url = _Translations$url$ru._(_root);
	@override late final _Translations$geo$ru geo = _Translations$geo$ru._(_root);
	@override late final _Translations$routingRules$ru routingRules = _Translations$routingRules$ru._(_root);
	@override late final _Translations$balancer$ru balancer = _Translations$balancer$ru._(_root);
}

// Path: navigation
class _Translations$navigation$ru extends Translations$navigation$en {
	_Translations$navigation$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get home => 'Главная';
	@override String get info => 'Инфо';
	@override String get settings => 'Настройки';
}

// Path: connect
class _Translations$connect$ru extends Translations$connect$en {
	_Translations$connect$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get connect => 'ПОДКЛЮЧИТЬ';
	@override String get disconnect => 'ОТКЛЮЧИТЬ';
	@override String get error => 'ОШИБКА';
}

// Path: connectFailure
class _Translations$connectFailure$ru extends Translations$connectFailure$en {
	_Translations$connectFailure$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get nothingSelected => 'Не к чему подключаться';
	@override String noEngineCarriesGroup({required Object protocols, required Object engines}) => 'Ни один движок не поддерживает ${protocols} вместе — в этой сборке есть только ${engines}';
	@override String get permissionDenied => 'Разрешение на VPN отклонено — разрешите его, чтобы подключиться';
	@override String get notificationPermissionDenied => 'Разрешение на уведомления отклонено — разрешите его, чтобы подключиться';
	@override String get tunnelSetupFailed => 'Не удалось создать туннельный интерфейс';
	@override String engineStartFailed({required Object engine}) => 'Движок ${engine} не запустился';
	@override String get coreUnavailable => 'Не удалось загрузить ядро VPN';
	@override String get configsUnreadable => 'Не удалось прочитать сохранённые серверы, подключение не начато';
	@override String get selectionNotSaved => 'Не удалось сохранить выбор — он пропадёт при следующем запуске';
}

// Path: connectionInfo
class _Translations$connectionInfo$ru extends Translations$connectionInfo$en {
	_Translations$connectionInfo$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get provider => 'Провайдер';
	@override String get serverName => 'Имя сервера';
	@override String get country => 'Страна';
	@override String get protocol => 'Протокол';
	@override String get ipv4 => 'IPv4:';
	@override String get ipv6 => 'IPv6:';
	@override late final _Translations$connectionInfo$address$ru address = _Translations$connectionInfo$address$ru._(_root);
	@override String get downloaded => 'Загружено';
	@override String get uploaded => 'Отправлено';
	@override String get duration => 'Длительность';
	@override String get notSelected => 'Сервер не выбран';
	@override late final _Translations$connectionInfo$live$ru live = _Translations$connectionInfo$live$ru._(_root);
	@override late final _Translations$connectionInfo$state$ru state = _Translations$connectionInfo$state$ru._(_root);
}

// Path: home
class _Translations$home$ru extends Translations$home$en {
	_Translations$home$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get balancer => 'Балансер';
	@override String updated({required Object date}) => 'Обновлено: ${date}';
	@override String get noServers => 'Нет сохранённых серверов';
	@override String get addConfiguration => 'Добавить конфигурацию';
	@override String get delete => 'Удалить';
	@override String get rename => 'Переименовать';
	@override late final _Translations$home$deleteServer$ru deleteServer = _Translations$home$deleteServer$ru._(_root);
}

// Path: addConfig
class _Translations$addConfig$ru extends Translations$addConfig$en {
	_Translations$addConfig$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Добавление конфигурации';
	@override String get subtitle => 'Конфигурация впн сервера или подписка на сервера:';
	@override String get hint => 'Полный список поддерживаемых протоколов и ссылок, а также их формат см. в документации';
	@override String get placeholder => 'vless:// ...\nhysteria2:// ...\nawg:// ...\n\nили INI-конфиг AmneziaWG\n\n[Interface]\n...';
	@override String get submit => 'Добавить';
	@override String get qrPrompt => 'Наведите камеру на QR-код';
	@override String added({required Object count}) => 'Добавлено: ${count}';
	@override String duplicates({required Object count}) => 'Уже в группе: ${count}';
	@override String rejected({required Object count}) => 'Не удалось разобрать: ${count}';
	@override String unstored({required Object count}) => 'Не удалось сохранить: ${count}';
}

// Path: configImport
class _Translations$configImport$ru extends Translations$configImport$en {
	_Translations$configImport$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String unsupportedScheme({required Object scheme}) => 'Схема "${scheme}" не поддерживается';
	@override String get notAConfigLink => 'Это не ссылка на конфигурацию';
	@override String get malformedLink => 'Не удалось разобрать ссылку';
	@override String get missingEndpoint => 'В ссылке нет адреса сервера';
}

// Path: storeFailure
class _Translations$storeFailure$ru extends Translations$storeFailure$en {
	_Translations$storeFailure$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Не удалось загрузить сохранённые серверы';
	@override String get keyUnavailable => 'Системное хранилище ключей не ответило, поэтому зашифрованная база данных осталась заблокированной.';
	@override String get unreadable => 'Не удалось открыть локальную базу данных.';
	@override String get notSaved => 'Не удалось записать локальную базу данных, поэтому изменение не сохранено.';
	@override String get retry => 'Повторить';
}

// Path: providerGroup
class _Translations$providerGroup$ru extends Translations$providerGroup$en {
	_Translations$providerGroup$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String permanent({required Object name}) => '«${name}» нельзя удалить';
	@override String get nameEmpty => 'Название не может быть пустым';
	@override String get missing => 'Этой группы больше нет';
	@override String get serverNameEmpty => 'Имя не может быть пустым';
	@override String get serverMissing => 'Этого сервера больше нет';
	@override String serverManaged({required Object name}) => 'Серверы в «${name}» перезаписываются при каждом обновлении';
	@override String serverConnected({required Object name}) => 'Вы подключены через «${name}» — отключитесь, чтобы удалить сервер';
	@override String groupConnected({required Object name}) => 'Вы подключены через сервер из «${name}» — отключитесь, чтобы удалить группу';
	@override String serverGroupMissing({required Object name}) => '«${name}» нельзя вернуть — его группы больше нет';
	@override String serverAlreadyInGroup({required Object name}) => '«${name}» нельзя вернуть — эта ссылка снова есть в группе';
}

// Path: subscription
class _Translations$subscription$ru extends Translations$subscription$en {
	_Translations$subscription$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get urlInvalid => 'Это не адрес подписки';
}

// Path: url
class _Translations$url$ru extends Translations$url$en {
	_Translations$url$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get schemeUnsupported => 'Поддерживаются только адреса http и https';
}

// Path: geo
class _Translations$geo$ru extends Translations$geo$en {
	_Translations$geo$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get sourceMissing => 'Этой базы geo больше нет';
}

// Path: routingRules
class _Translations$routingRules$ru extends Translations$routingRules$en {
	_Translations$routingRules$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get groupMissing => 'Этой группы правил больше нет';
	@override String groupManaged({required Object name}) => 'Правила из «${name}» заменяются при каждом обновлении';
	@override String get ruleMissing => 'Этого правила больше нет';
	@override String get valueEmpty => 'Значение не может быть пустым';
	@override String get appCannotReject => 'Правило для приложения направляет трафик, но не блокирует его';
	@override String entryInvalid({required Object value}) => '«${value}» — правило, которое приложение не может применить';
}

// Path: balancer
class _Translations$balancer$ru extends Translations$balancer$en {
	_Translations$balancer$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Стратегия балансера';
	@override String get kDefault => 'По умолчанию';
	@override String get leastping => 'Мин. задержка';
	@override String get random => 'Случайно';
	@override String get roundrobin => 'По кругу';
	@override String get urlTest => 'URL-тест';
	@override String get fallback => 'Резервный';
	@override String get loadBalance => 'Балансировка';
	@override String get loadBalanceHash => 'Балансировка (хеш)';
}

// Path: connectionInfo.address
class _Translations$connectionInfo$address$ru extends Translations$connectionInfo$address$en {
	_Translations$connectionInfo$address$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get pending => 'Ещё не получен';
	@override String get unsupported => 'Недоступно на этом движке';
	@override String get disabled => 'Отключено для этого сеанса';
	@override String get failed => 'Не удалось определить';
}

// Path: connectionInfo.live
class _Translations$connectionInfo$live$ru extends Translations$connectionInfo$live$en {
	_Translations$connectionInfo$live$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String balancing({required Object count}) => 'Балансировка по ${count} серверам';
}

// Path: connectionInfo.state
class _Translations$connectionInfo$state$ru extends Translations$connectionInfo$state$en {
	_Translations$connectionInfo$state$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get connected => 'Подключено';
	@override String get connecting => 'Подключение';
	@override String get disconnecting => 'Отключение';
	@override String get disconnected => 'Отключено';
	@override String get error => 'Ошибка';
}

// Path: home.deleteServer
class _Translations$home$deleteServer$ru extends Translations$home$deleteServer$en {
	_Translations$home$deleteServer$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Удаление сервера';
	@override String countdown({required num n, required Object name}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		one: 'Сервер ${name} будет удалён через ${n} секунду',
		few: 'Сервер ${name} будет удалён через ${n} секунды',
		many: 'Сервер ${name} будет удалён через ${n} секунд',
		other: 'Сервер ${name} будет удалён через ${n} секунды',
	);
	@override String get undo => 'Отмена';
}

/// The flat map containing all translations for locale <ru>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsRu {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'navigation.home' => 'Главная',
			'navigation.info' => 'Инфо',
			'navigation.settings' => 'Настройки',
			'connect.connect' => 'ПОДКЛЮЧИТЬ',
			'connect.disconnect' => 'ОТКЛЮЧИТЬ',
			'connect.error' => 'ОШИБКА',
			'connectFailure.nothingSelected' => 'Не к чему подключаться',
			'connectFailure.noEngineCarriesGroup' => ({required Object protocols, required Object engines}) => 'Ни один движок не поддерживает ${protocols} вместе — в этой сборке есть только ${engines}',
			'connectFailure.permissionDenied' => 'Разрешение на VPN отклонено — разрешите его, чтобы подключиться',
			'connectFailure.notificationPermissionDenied' => 'Разрешение на уведомления отклонено — разрешите его, чтобы подключиться',
			'connectFailure.tunnelSetupFailed' => 'Не удалось создать туннельный интерфейс',
			'connectFailure.engineStartFailed' => ({required Object engine}) => 'Движок ${engine} не запустился',
			'connectFailure.coreUnavailable' => 'Не удалось загрузить ядро VPN',
			'connectFailure.configsUnreadable' => 'Не удалось прочитать сохранённые серверы, подключение не начато',
			'connectFailure.selectionNotSaved' => 'Не удалось сохранить выбор — он пропадёт при следующем запуске',
			'connectionInfo.provider' => 'Провайдер',
			'connectionInfo.serverName' => 'Имя сервера',
			'connectionInfo.country' => 'Страна',
			'connectionInfo.protocol' => 'Протокол',
			'connectionInfo.ipv4' => 'IPv4:',
			'connectionInfo.ipv6' => 'IPv6:',
			'connectionInfo.address.pending' => 'Ещё не получен',
			'connectionInfo.address.unsupported' => 'Недоступно на этом движке',
			'connectionInfo.address.disabled' => 'Отключено для этого сеанса',
			'connectionInfo.address.failed' => 'Не удалось определить',
			'connectionInfo.downloaded' => 'Загружено',
			'connectionInfo.uploaded' => 'Отправлено',
			'connectionInfo.duration' => 'Длительность',
			'connectionInfo.notSelected' => 'Сервер не выбран',
			'connectionInfo.live.balancing' => ({required Object count}) => 'Балансировка по ${count} серверам',
			'connectionInfo.state.connected' => 'Подключено',
			'connectionInfo.state.connecting' => 'Подключение',
			'connectionInfo.state.disconnecting' => 'Отключение',
			'connectionInfo.state.disconnected' => 'Отключено',
			'connectionInfo.state.error' => 'Ошибка',
			'home.balancer' => 'Балансер',
			'home.updated' => ({required Object date}) => 'Обновлено: ${date}',
			'home.noServers' => 'Нет сохранённых серверов',
			'home.addConfiguration' => 'Добавить конфигурацию',
			'home.delete' => 'Удалить',
			'home.rename' => 'Переименовать',
			'home.deleteServer.title' => 'Удаление сервера',
			'home.deleteServer.countdown' => ({required num n, required Object name}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, one: 'Сервер ${name} будет удалён через ${n} секунду', few: 'Сервер ${name} будет удалён через ${n} секунды', many: 'Сервер ${name} будет удалён через ${n} секунд', other: 'Сервер ${name} будет удалён через ${n} секунды', ), 
			'home.deleteServer.undo' => 'Отмена',
			'addConfig.title' => 'Добавление конфигурации',
			'addConfig.subtitle' => 'Конфигурация впн сервера или подписка на сервера:',
			'addConfig.hint' => 'Полный список поддерживаемых протоколов и ссылок, а также их формат см. в документации',
			'addConfig.placeholder' => 'vless:// ...\nhysteria2:// ...\nawg:// ...\n\nили INI-конфиг AmneziaWG\n\n[Interface]\n...',
			'addConfig.submit' => 'Добавить',
			'addConfig.qrPrompt' => 'Наведите камеру на QR-код',
			'addConfig.added' => ({required Object count}) => 'Добавлено: ${count}',
			'addConfig.duplicates' => ({required Object count}) => 'Уже в группе: ${count}',
			'addConfig.rejected' => ({required Object count}) => 'Не удалось разобрать: ${count}',
			'addConfig.unstored' => ({required Object count}) => 'Не удалось сохранить: ${count}',
			'configImport.unsupportedScheme' => ({required Object scheme}) => 'Схема "${scheme}" не поддерживается',
			'configImport.notAConfigLink' => 'Это не ссылка на конфигурацию',
			'configImport.malformedLink' => 'Не удалось разобрать ссылку',
			'configImport.missingEndpoint' => 'В ссылке нет адреса сервера',
			'storeFailure.title' => 'Не удалось загрузить сохранённые серверы',
			'storeFailure.keyUnavailable' => 'Системное хранилище ключей не ответило, поэтому зашифрованная база данных осталась заблокированной.',
			'storeFailure.unreadable' => 'Не удалось открыть локальную базу данных.',
			'storeFailure.notSaved' => 'Не удалось записать локальную базу данных, поэтому изменение не сохранено.',
			'storeFailure.retry' => 'Повторить',
			'providerGroup.permanent' => ({required Object name}) => '«${name}» нельзя удалить',
			'providerGroup.nameEmpty' => 'Название не может быть пустым',
			'providerGroup.missing' => 'Этой группы больше нет',
			'providerGroup.serverNameEmpty' => 'Имя не может быть пустым',
			'providerGroup.serverMissing' => 'Этого сервера больше нет',
			'providerGroup.serverManaged' => ({required Object name}) => 'Серверы в «${name}» перезаписываются при каждом обновлении',
			'providerGroup.serverConnected' => ({required Object name}) => 'Вы подключены через «${name}» — отключитесь, чтобы удалить сервер',
			'providerGroup.groupConnected' => ({required Object name}) => 'Вы подключены через сервер из «${name}» — отключитесь, чтобы удалить группу',
			'providerGroup.serverGroupMissing' => ({required Object name}) => '«${name}» нельзя вернуть — его группы больше нет',
			'providerGroup.serverAlreadyInGroup' => ({required Object name}) => '«${name}» нельзя вернуть — эта ссылка снова есть в группе',
			'subscription.urlInvalid' => 'Это не адрес подписки',
			'url.schemeUnsupported' => 'Поддерживаются только адреса http и https',
			'geo.sourceMissing' => 'Этой базы geo больше нет',
			'routingRules.groupMissing' => 'Этой группы правил больше нет',
			'routingRules.groupManaged' => ({required Object name}) => 'Правила из «${name}» заменяются при каждом обновлении',
			'routingRules.ruleMissing' => 'Этого правила больше нет',
			'routingRules.valueEmpty' => 'Значение не может быть пустым',
			'routingRules.appCannotReject' => 'Правило для приложения направляет трафик, но не блокирует его',
			'routingRules.entryInvalid' => ({required Object value}) => '«${value}» — правило, которое приложение не может применить',
			'balancer.title' => 'Стратегия балансера',
			'balancer.kDefault' => 'По умолчанию',
			'balancer.leastping' => 'Мин. задержка',
			'balancer.random' => 'Случайно',
			'balancer.roundrobin' => 'По кругу',
			'balancer.urlTest' => 'URL-тест',
			'balancer.fallback' => 'Резервный',
			'balancer.loadBalance' => 'Балансировка',
			'balancer.loadBalanceHash' => 'Балансировка (хеш)',
			_ => null,
		};
	}
}
