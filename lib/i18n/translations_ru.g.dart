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
	@override String get appName => 'Glitch';
	@override late final _Translations$navigation$ru navigation = _Translations$navigation$ru._(_root);
	@override late final _Translations$common$ru common = _Translations$common$ru._(_root);
	@override late final _Translations$connect$ru connect = _Translations$connect$ru._(_root);
	@override late final _Translations$connectFailure$ru connectFailure = _Translations$connectFailure$ru._(_root);
	@override late final _Translations$connectionInfo$ru connectionInfo = _Translations$connectionInfo$ru._(_root);
	@override late final _Translations$logs$ru logs = _Translations$logs$ru._(_root);
	@override late final _Translations$inspector$ru inspector = _Translations$inspector$ru._(_root);
	@override late final _Translations$stream$ru stream = _Translations$stream$ru._(_root);
	@override late final _Translations$shareSheet$ru shareSheet = _Translations$shareSheet$ru._(_root);
	@override late final _Translations$record$ru record = _Translations$record$ru._(_root);
	@override late final _Translations$home$ru home = _Translations$home$ru._(_root);
	@override late final _Translations$addConfig$ru addConfig = _Translations$addConfig$ru._(_root);
	@override late final _Translations$editConfig$ru editConfig = _Translations$editConfig$ru._(_root);
	@override late final _Translations$configImport$ru configImport = _Translations$configImport$ru._(_root);
	@override late final _Translations$storeFailure$ru storeFailure = _Translations$storeFailure$ru._(_root);
	@override late final _Translations$providerGroup$ru providerGroup = _Translations$providerGroup$ru._(_root);
	@override late final _Translations$subscription$ru subscription = _Translations$subscription$ru._(_root);
	@override late final _Translations$serverSelection$ru serverSelection = _Translations$serverSelection$ru._(_root);
	@override late final _Translations$ping$ru ping = _Translations$ping$ru._(_root);
	@override late final _Translations$statusBar$ru statusBar = _Translations$statusBar$ru._(_root);
	@override late final _Translations$duration$ru duration = _Translations$duration$ru._(_root);
	@override late final _Translations$url$ru url = _Translations$url$ru._(_root);
	@override late final _Translations$geo$ru geo = _Translations$geo$ru._(_root);
	@override late final _Translations$routingRules$ru routingRules = _Translations$routingRules$ru._(_root);
	@override late final _Translations$balancer$ru balancer = _Translations$balancer$ru._(_root);
	@override late final _Translations$settings$ru settings = _Translations$settings$ru._(_root);
	@override late final _Translations$routingImport$ru routingImport = _Translations$routingImport$ru._(_root);
	@override late final _Translations$routingLink$ru routingLink = _Translations$routingLink$ru._(_root);
	@override late final _Translations$diagnostics$ru diagnostics = _Translations$diagnostics$ru._(_root);
	@override late final _Translations$accessibility$ru accessibility = _Translations$accessibility$ru._(_root);
	@override late final _Translations$tray$ru tray = _Translations$tray$ru._(_root);
	@override late final _Translations$notification$ru notification = _Translations$notification$ru._(_root);
	@override late final _Translations$notificationCentre$ru notificationCentre = _Translations$notificationCentre$ru._(_root);
	@override late final _Translations$subscriptionDetails$ru subscriptionDetails = _Translations$subscriptionDetails$ru._(_root);
	@override late final _Translations$linkConfirm$ru linkConfirm = _Translations$linkConfirm$ru._(_root);
	@override late final _Translations$hotspot$ru hotspot = _Translations$hotspot$ru._(_root);
	@override late final _Translations$proxy$ru proxy = _Translations$proxy$ru._(_root);
	@override late final _Translations$deviceLink$ru deviceLink = _Translations$deviceLink$ru._(_root);
	@override late final _Translations$scanner$ru scanner = _Translations$scanner$ru._(_root);
	@override late final _Translations$onboarding$ru onboarding = _Translations$onboarding$ru._(_root);
	@override late final _Translations$vpnConsent$ru vpnConsent = _Translations$vpnConsent$ru._(_root);
	@override late final _Translations$batteryRequest$ru batteryRequest = _Translations$batteryRequest$ru._(_root);
	@override late final _Translations$linkWarning$ru linkWarning = _Translations$linkWarning$ru._(_root);
	@override late final _Translations$appUpdate$ru appUpdate = _Translations$appUpdate$ru._(_root);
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

// Path: common
class _Translations$common$ru extends Translations$common$en {
	_Translations$common$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get cancel => 'Отмена';
	@override String get add => 'Добавить';
	@override String get edit => 'Изменить';
	@override String get done => 'Готово';
	@override String get save => 'Сохранить';
	@override String get delete => 'Удалить';
	@override String get undo => 'Отменить';
	@override String get refresh => 'Обновить';
	@override String get search => 'Поиск';
	@override String get fold => 'Свернуть';
	@override String get unfold => 'Развернуть';
	@override String get skip => 'Пропустить';
	@override String get next => 'Далее';
	@override String get back => 'Назад';
	@override String get kContinue => 'Продолжить';
	@override String get notNow => 'Не сейчас';
	@override String get scanWithPhone => 'Наведите камеру телефона';
	@override String get close => 'Закрыть';
	@override String get show => 'Показать';
	@override String get noInternet => 'Нет интернета';
}

// Path: connect
class _Translations$connect$ru extends Translations$connect$en {
	_Translations$connect$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get connect => 'ПОДКЛЮЧИТЬ';
	@override String get disconnect => 'ОТКЛЮЧИТЬ';
	@override String get error => 'ПОВТОРИТЬ';
}

// Path: connectFailure
class _Translations$connectFailure$ru extends Translations$connectFailure$en {
	_Translations$connectFailure$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get nothingSelected => 'Не к чему подключаться';
	@override String get permissionDenied => 'Нет разрешения на VPN';
	@override String get selectionNotSaved => 'Не удалось сохранить выбор, и он пропадёт при следующем запуске';
	@override String get coreConflict => 'Активен другой VPN';
	@override String get tunnelLost => 'VPN отключён системой';
	@override String get other => 'VPN не запустился';
	@override String couldNotSwitch({required Object server}) => 'Не удалось переключиться. Работает прежний сервер: ${server}.';
	@override String get changeNotApplied => 'Не удалось применить изменение';
	@override String get switchUnconfirmed => 'Не удалось подтвердить смену сервера';
	@override String portInUse({required Object port}) => 'Порт ${port} занят';
	@override String get notEnoughStorage => 'Недостаточно места';
	@override String get systemProxyRefused => 'Windows отклонила системный прокси';
	@override String get serverNotSupported => 'Сервер не поддерживается';
	@override String notSupportedInEngine({required Object engine}) => 'Не поддерживается в ${engine}';
	@override String get serviceNotRunning => 'Служба VPN не запущена';
	@override String get alwaysOnElsewhere => 'Постоянная VPN: другое приложение';
	@override String get alwaysOnBlocksProxy => 'Постоянная VPN блокирует прокси';
	@override String get appAlreadyRunning => '${_root.appName} уже запущен';
	@override String get invalidRule => 'Ошибка в правиле';
}

// Path: connectionInfo
class _Translations$connectionInfo$ru extends Translations$connectionInfo$en {
	_Translations$connectionInfo$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Сведения о подключении';
	@override String get provider => 'Провайдер';
	@override String get serverName => 'Имя сервера';
	@override String get country => 'Страна';
	@override String get protocol => 'Протокол';
	@override String get ipv4 => 'IPv4';
	@override String get ipv6 => 'IPv6';
	@override late final _Translations$connectionInfo$address$ru address = _Translations$connectionInfo$address$ru._(_root);
	@override String get downloaded => 'Загружено';
	@override String get uploaded => 'Отправлено';
	@override String get duration => 'Длительность';
	@override String get notSelected => 'Сервер не выбран';
	@override late final _Translations$connectionInfo$live$ru live = _Translations$connectionInfo$live$ru._(_root);
	@override late final _Translations$connectionInfo$state$ru state = _Translations$connectionInfo$state$ru._(_root);
}

// Path: logs
class _Translations$logs$ru extends Translations$logs$en {
	_Translations$logs$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Логи';
	@override String get level => 'Уровень';
	@override String get levelHead => 'Level';
	@override late final _Translations$logs$levels$ru levels = _Translations$logs$levels$ru._(_root);
	@override String get search => 'Поиск по логам';
}

// Path: inspector
class _Translations$inspector$ru extends Translations$inspector$en {
	_Translations$inspector$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Инспектор маршрутов';
	@override String get search => 'Поиск по хостам';
	@override String get networkHead => 'Сеть';
	@override String get hostHead => 'Хост';
	@override String get startRecording => 'Начать запись';
	@override String get stopRecording => 'Остановить';
	@override String timeLeft({required Object time}) => 'Осталось ${time}';
	@override String get nothingRecorded => 'Ничего не записано';
	@override String get noRoutes => 'Нет маршрутов';
	@override String get routes => 'Маршруты';
	@override String routeCount({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		zero: '${count} маршрутов',
		one: '${count} маршрут',
		few: '${count} маршрута',
		many: '${count} маршрутов',
		other: '${count} маршрута',
	);
}

// Path: stream
class _Translations$stream$ru extends Translations$stream$en {
	_Translations$stream$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get pause => 'Пауза';
	@override String get resume => 'Продолжить';
	@override String get clear => 'Очистить';
}

// Path: shareSheet
class _Translations$shareSheet$ru extends Translations$shareSheet$en {
	_Translations$shareSheet$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get hideAppNames => 'Скрыть имена приложений';
	@override String get copy => 'Копировать';
}

// Path: record
class _Translations$record$ru extends Translations$record$en {
	_Translations$record$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get time => 'Время';
	@override String get level => 'Уровень';
	@override String get component => 'Компонент';
	@override String get message => 'Сообщение';
	@override String get network => 'Сеть';
	@override String get source => 'Источник';
	@override String get inbound => 'Inbound';
	@override String get outbound => 'Outbound';
	@override String get rule => 'Правило';
	@override String get port => 'Порт';
	@override String get engine => 'Движок';
	@override String get copyJson => 'Копировать JSON';
	@override String notReported({required Object engine}) => '${engine} не сообщает';
}

// Path: home
class _Translations$home$ru extends Translations$home$en {
	_Translations$home$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override late final _Translations$home$exit$ru exit = _Translations$home$exit$ru._(_root);
	@override String get balancer => 'Балансировщик';
	@override String updated({required Object date}) => 'Обновлено: ${date}';
	@override late final _Translations$home$empty$ru empty = _Translations$home$empty$ru._(_root);
	@override String get delete => 'Удалить';
	@override late final _Translations$home$confirmDelete$ru confirmDelete = _Translations$home$confirmDelete$ru._(_root);
	@override String get rename => 'Переименовать';
	@override late final _Translations$home$deleteServer$ru deleteServer = _Translations$home$deleteServer$ru._(_root);
	@override late final _Translations$home$status$ru status = _Translations$home$status$ru._(_root);
	@override String get killSwitchHolds => 'Kill switch блокирует интернет';
	@override late final _Translations$home$action$ru action = _Translations$home$action$ru._(_root);
}

// Path: addConfig
class _Translations$addConfig$ru extends Translations$addConfig$en {
	_Translations$addConfig$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Добавление конфигурации';
	@override String get titleShort => 'Добавление';
	@override String get submit => 'Добавить';
	@override String added({required Object count}) => 'Добавлено: ${count}';
	@override String duplicates({required Object count}) => 'Уже в группе: ${count}';
	@override String rejected({required Object count}) => 'Не удалось разобрать: ${count}';
	@override String unstored({required Object count}) => 'Не удалось сохранить: ${count}';
	@override String get unsupportedFormat => 'формат не поддерживается';
	@override String rejectedEntry({required Object entry, required Object reason}) => '${entry}: ${reason}';
	@override String get addedTitle => 'Подписка добавлена';
	@override String get fieldPlaceholder => 'Вставьте конфиг или ссылку подписки';
	@override String get tvReceiveFromPhone => 'Получить с телефона или компьютера';
	@override String get tvReceiveTitle => 'Получить с другого устройства';
	@override String get tvTypeLink => 'Ввести ссылку';
	@override String get tvImportFromFile => 'Импорт из файла';
	@override String get tvFileUnreadable => 'Не удалось прочитать файл';
	@override String get tvFieldPlaceholder => 'Конфиг или ссылка подписки';
	@override String get insecureLink => 'небезопасная http-ссылка';
	@override String get localLink => 'ссылка на локальный адрес';
	@override String get fetching => 'Загрузка серверов…';
	@override String get subscriptionKind => 'Подписка';
	@override String get valid => 'корректна';
	@override String get done => 'Готово';
	@override late final _Translations$addConfig$camera$ru camera = _Translations$addConfig$camera$ru._(_root);
	@override late final _Translations$addConfig$formats$ru formats = _Translations$addConfig$formats$ru._(_root);
	@override late final _Translations$addConfig$facts$ru facts = _Translations$addConfig$facts$ru._(_root);
	@override late final _Translations$addConfig$failure$ru failure = _Translations$addConfig$failure$ru._(_root);
	@override late final _Translations$addConfig$exit$ru exit = _Translations$addConfig$exit$ru._(_root);
	@override String appLinks({required Object app}) => 'Ссылки ${app} не поддерживаются';
	@override String get oneLinkOnly => 'Допустима одна ссылка';
	@override String get noLinkOrConfig => 'Ссылка или конфиг не найдены';
}

// Path: editConfig
class _Translations$editConfig$ru extends Translations$editConfig$en {
	_Translations$editConfig$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Изменить конфиг';
	@override String severalServers({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		zero: 'Найдено серверов: ${n}, оставьте один',
		one: 'Найдено серверов: ${n}, оставьте один',
		few: 'Найдено серверов: ${n}, оставьте один',
		many: 'Найдено серверов: ${n}, оставьте один',
		other: 'Найдено серверов: ${n}, оставьте один',
	);
	@override String get duplicate => 'Уже в «${_root.serverSelection.myOwnServers}»';
	@override late final _Translations$editConfig$discard$ru discard = _Translations$editConfig$discard$ru._(_root);
}

// Path: configImport
class _Translations$configImport$ru extends Translations$configImport$en {
	_Translations$configImport$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get openLosesInput => 'Открыть ссылку? Введённое пропадёт';
	@override String get openStopsDiagnostics => 'Открыть ссылку? Диагностика прервётся';
	@override String get openDropsPrevious => 'Открыть ссылку? Прошлая не добавится';
	@override String get openEndsTvLink => 'Открыть ссылку? Связь с ТВ прервётся';
	@override String get openLosesReport => 'Открыть ссылку? Отчёт пропадёт';
	@override String get openLosesReceived => 'Открыть ссылку? Полученная конфигурация пропадёт';
	@override String get fullAccessAmneziaKey => 'Ключ AmneziaVPN с полным доступом';
	@override String unsupportedScheme({required Object scheme}) => 'Схема «${scheme}» не поддерживается';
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
	@override String get keyUnavailable => 'Хранилище ключей не отвечает';
	@override String get unavailableHere => 'На этом устройстве нет доступа к сохранённым данным';
	@override String get startOver => 'Начать заново';
	@override String get windowsPassword => 'Если пароль Windows сбросили, попробуйте вернуть прежний.';
	@override String get confirm => 'Начать заново?';
	@override String get loss => 'С устройства удалятся все данные ${_root.appName}, включая подписки, серверы, правила и настройки.';
	@override String get deleteData => 'Удалить';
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
	@override String serverManaged({required Object name}) => 'Серверами управляет «${name}»';
	@override String serverConnected({required Object name}) => 'Вы подключены через «${name}». Отключитесь, чтобы удалить сервер';
	@override String groupConnected({required Object name}) => 'Вы подключены через сервер из «${name}». Отключитесь, чтобы удалить группу';
	@override String serverGroupMissing({required Object name}) => '«${name}» нельзя вернуть, так как его группы больше нет';
	@override String serverAlreadyInGroup({required Object name}) => '«${name}» нельзя вернуть, так как эта ссылка снова есть в группе';
}

// Path: subscription
class _Translations$subscription$ru extends Translations$subscription$en {
	_Translations$subscription$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get updating => 'Обновление…';
	@override String get urlInvalid => 'Это не адрес подписки';
	@override String limit({required Object value}) => 'Лимит: ${value}';
	@override String limitReached({required Object value}) => 'Лимит (исчерпан): ${value}';
	@override String expires({required Object date}) => 'Истекает: ${date}';
	@override String get expired => 'Истекла';
	@override String get insecure => 'Внимание: провайдер использует http-соединение';
	@override String get paymentRequired => 'Требуется оплата. Свяжитесь с провайдером';
	@override String get updateFailed => 'Не удалось обновить, повторим попытку';
	@override String get updateRejected => 'Провайдер отклонил обновление';
	@override late final _Translations$subscription$expiresIn$ru expiresIn = _Translations$subscription$expiresIn$ru._(_root);
	@override String refill({required Object date}) => 'сброс ${date}';
	@override String resetsOn({required Object date}) => 'лимит обновится: ${date}';
	@override String updatedAt({required Object date}) => 'Обновлено ${date}';
	@override String get geoFilesNotDownloaded => 'Ещё не загружены';
	@override late final _Translations$subscription$noServers$ru noServers = _Translations$subscription$noServers$ru._(_root);
	@override late final _Translations$subscription$bypassKillSwitch$ru bypassKillSwitch = _Translations$subscription$bypassKillSwitch$ru._(_root);
	@override String triedAtNext({required Object time, required Object next}) => 'Попытка ${time}, следующая ${next}';
	@override String triedAt({required Object time}) => 'Попытка ${time}';
	@override String get pasteLink => 'Вставить ссылку';
}

// Path: serverSelection
class _Translations$serverSelection$ru extends Translations$serverSelection$en {
	_Translations$serverSelection$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get favourites => 'Избранное';
	@override String get noResults => 'Серверы не найдены';
	@override late final _Translations$serverSelection$serverMenu$ru serverMenu = _Translations$serverSelection$serverMenu$ru._(_root);
	@override String get update => 'Обновить';
	@override String get myOwnServers => 'Мои серверы';
	@override String get chooseProvider => 'Выбор провайдера';
	@override late final _Translations$serverSelection$search$ru search = _Translations$serverSelection$search$ru._(_root);
	@override late final _Translations$serverSelection$auto$ru auto = _Translations$serverSelection$auto$ru._(_root);
	@override late final _Translations$serverSelection$meta$ru meta = _Translations$serverSelection$meta$ru._(_root);
	@override String serverCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		zero: '${n} серверов',
		one: '${n} сервер',
		few: '${n} сервера',
		many: '${n} серверов',
		other: '${n} сервера',
	);
	@override String get pingAll => 'Пинг всех';
	@override String get stop => 'Стоп';
	@override String stopPing({required Object measured, required Object total}) => 'Остановить пинг, ${measured} из ${total}';
	@override String get updateAll => 'Обновить все';
	@override String updateAllFailed({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		zero: 'Не удалось обновить ${n} подписок',
		one: 'Не удалось обновить ${n} подписку',
		few: 'Не удалось обновить ${n} подписки',
		many: 'Не удалось обновить ${n} подписок',
		other: 'Не удалось обновить ${n} подписки',
	);
	@override late final _Translations$serverSelection$summary$ru summary = _Translations$serverSelection$summary$ru._(_root);
	@override String get account => 'Аккаунт';
	@override String get renew => 'Продлить';
	@override String get support => 'Поддержка';
	@override String get details => 'Подробнее';
	@override String get share => 'Поделиться';
	@override late final _Translations$serverSelection$shareRows$ru shareRows = _Translations$serverSelection$shareRows$ru._(_root);
	@override String get change => 'Сменить';
	@override String get unencrypted => 'не защищено';
	@override String get tlsUnverified => 'TLS без проверки';
	@override late final _Translations$serverSelection$table$ru table = _Translations$serverSelection$table$ru._(_root);
}

// Path: ping
class _Translations$ping$ru extends Translations$ping$en {
	_Translations$ping$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get unit => 'мс';
	@override String get unavailable => 'н/д';
}

// Path: statusBar
class _Translations$statusBar$ru extends Translations$statusBar$en {
	_Translations$statusBar$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get subscriptions => 'Подписки';
	@override String get none => 'пока нет';
	@override String get manageAll => 'Все подписки';
	@override String more({required Object n}) => 'ещё ${n}';
	@override String get nothingRunningLow => 'ничего не заканчивается';
}

// Path: duration
class _Translations$duration$ru extends Translations$duration$en {
	_Translations$duration$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get hours => 'ч';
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
	@override String get prepFailed => 'Не удалось подготовить базы geo';
	@override String get filesDamaged => 'Geo-файлы повреждены';
	@override String get sitesBypassVpn => 'Часть трафика идёт без VPN';
	@override String get sitesBypassProxy => 'Часть трафика идёт без прокси';
	@override late final _Translations$geo$refresh$ru refresh = _Translations$geo$refresh$ru._(_root);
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
	@override String get xrayTitle => 'Балансировщик Xray';
	@override String get mihomoTitle => 'Балансировщик Mihomo';
	@override String get kDefault => 'По умолчанию';
	@override String get leastping => 'Мин. задержка';
	@override String get random => 'Случайно';
	@override String get roundrobin => 'По кругу';
	@override String get urlTest => 'URL-тест';
	@override String get fallback => 'Резервный';
	@override String get loadBalance => 'Балансировка';
	@override String get loadBalanceHash => 'Балансировка (хеш)';
}

// Path: settings
class _Translations$settings$ru extends Translations$settings$en {
	_Translations$settings$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Настройки';
	@override String get interfaceSection => 'Интерфейс';
	@override String get connectionSection => 'Подключение';
	@override String get announcementsSection => 'Объявления';
	@override late final _Translations$settings$reduceMotion$ru reduceMotion = _Translations$settings$reduceMotion$ru._(_root);
	@override String get minimizeToTrayOnClose => 'Сворачивать в трей при закрытии';
	@override String get launchAtSignIn => 'Запускать при входе в систему';
	@override late final _Translations$settings$homeStyle$ru homeStyle = _Translations$settings$homeStyle$ru._(_root);
	@override late final _Translations$settings$connectButton$ru connectButton = _Translations$settings$connectButton$ru._(_root);
	@override late final _Translations$settings$advancedSettings$ru advancedSettings = _Translations$settings$advancedSettings$ru._(_root);
	@override late final _Translations$settings$language$ru language = _Translations$settings$language$ru._(_root);
	@override late final _Translations$settings$theme$ru theme = _Translations$settings$theme$ru._(_root);
	@override late final _Translations$settings$scale$ru scale = _Translations$settings$scale$ru._(_root);
	@override late final _Translations$settings$hwid$ru hwid = _Translations$settings$hwid$ru._(_root);
	@override late final _Translations$settings$routing$ru routing = _Translations$settings$routing$ru._(_root);
	@override late final _Translations$settings$dns$ru dns = _Translations$settings$dns$ru._(_root);
	@override late final _Translations$settings$disableIpv6$ru disableIpv6 = _Translations$settings$disableIpv6$ru._(_root);
	@override late final _Translations$settings$disableUdp$ru disableUdp = _Translations$settings$disableUdp$ru._(_root);
	@override late final _Translations$settings$tlsFingerprint$ru tlsFingerprint = _Translations$settings$tlsFingerprint$ru._(_root);
	@override late final _Translations$settings$pingAddress$ru pingAddress = _Translations$settings$pingAddress$ru._(_root);
	@override String get connectOnLaunch => 'Подключать при запуске';
	@override late final _Translations$settings$autostart$ru autostart = _Translations$settings$autostart$ru._(_root);
	@override late final _Translations$settings$tab$ru tab = _Translations$settings$tab$ru._(_root);
	@override String get aboutSection => 'О приложении';
	@override late final _Translations$settings$engine$ru engine = _Translations$settings$engine$ru._(_root);
	@override late final _Translations$settings$mimic$ru mimic = _Translations$settings$mimic$ru._(_root);
	@override late final _Translations$settings$updates$ru updates = _Translations$settings$updates$ru._(_root);
	@override String get backgroundWifiOnly => 'Фоновые загрузки только по Wi-Fi';
	@override late final _Translations$settings$about$ru about = _Translations$settings$about$ru._(_root);
	@override late final _Translations$settings$killSwitch$ru killSwitch = _Translations$settings$killSwitch$ru._(_root);
	@override late final _Translations$settings$notifications$ru notifications = _Translations$settings$notifications$ru._(_root);
}

// Path: routingImport
class _Translations$routingImport$ru extends Translations$routingImport$en {
	_Translations$routingImport$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Импорт профиля маршрутизации';
	@override String get name => 'Название';
	@override String get rules => 'Правила';
	@override String get dnsThroughVpn => 'DNS через VPN';
	@override String get dnsBypassVpn => 'DNS в обход VPN';
	@override String get nameTaken => 'Группа с таким названием уже есть';
	@override String outsideVpn({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		zero: '${n} правил пускают трафик мимо VPN',
		one: '${n} правило пускает трафик мимо VPN',
		few: '${n} правила пускают трафик мимо VPN',
		many: '${n} правил пускают трафик мимо VPN',
		other: '${n} правила пускают трафик мимо VPN',
	);
}

// Path: routingLink
class _Translations$routingLink$ru extends Translations$routingLink$en {
	_Translations$routingLink$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override late final _Translations$routingLink$refused$ru refused = _Translations$routingLink$refused$ru._(_root);
}

// Path: diagnostics
class _Translations$diagnostics$ru extends Translations$diagnostics$en {
	_Translations$diagnostics$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Диагностика';
	@override String get reportTitle => 'Отчёт диагностики';
	@override String get checkAddresses => 'Адреса проверки';
	@override String get addAddress => 'Добавить адрес';
	@override String get addressRemoved => 'Адрес удалён';
	@override String get run => 'Запустить';
	@override String get stop => 'Остановить';
	@override String get waiting => 'Ожидание';
	@override String get connect => 'Коннект';
	@override String get checks => 'Тесты';
	@override String progress({required num n, required Object done}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		zero: '${done} из ${n} серверов',
		one: '${done} из ${n} сервера',
		few: '${done} из ${n} серверов',
		many: '${done} из ${n} серверов',
		other: '${done} из ${n} серверов',
	);
	@override String serversToCheck({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		zero: '${n} серверов, проверим ${checked}',
		one: '${n} сервер, проверим ${checked}',
		few: '${n} сервера, проверим ${checked}',
		many: '${n} серверов, проверим ${checked}',
		other: '${n} сервера, проверим ${checked}',
	);
	@override String answering({required num n, required Object answering}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		zero: 'Доступно ${answering} из ${n} серверов',
		one: 'Доступно ${answering} из ${n} сервера',
		few: 'Доступно ${answering} из ${n} серверов',
		many: 'Доступно ${answering} из ${n} серверов',
		other: 'Доступно ${answering} из ${n} серверов',
	);
	@override String stoppedAt({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		zero: 'Остановлено: ${checked} из ${n} серверов',
		one: 'Остановлено: ${checked} из ${n} сервера',
		few: 'Остановлено: ${checked} из ${n} серверов',
		many: 'Остановлено: ${checked} из ${n} серверов',
		other: 'Остановлено: ${checked} из ${n} серверов',
	);
	@override String get openProviderSupport => 'Открыть поддержку провайдера';
	@override String get saveFailed => 'Не удалось сохранить отчёт';
	@override late final _Translations$diagnostics$failure$ru failure = _Translations$diagnostics$failure$ru._(_root);
	@override late final _Translations$diagnostics$discard$ru discard = _Translations$diagnostics$discard$ru._(_root);
}

// Path: accessibility
class _Translations$accessibility$ru extends Translations$accessibility$en {
	_Translations$accessibility$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get addFavourite => 'Добавить в избранное';
	@override String get removeFavourite => 'Убрать из избранного';
	@override String get pingServer => 'Пинг сервера';
	@override String get add => 'Добавить конфигурацию';
	@override String get scanQr => 'Сканировать QR-код';
	@override String get notifications => 'Уведомления';
	@override String get back => 'Назад';
	@override String get backToTop => 'Наверх';
	@override String get close => 'Закрыть';
	@override String get minimize => 'Свернуть';
	@override String get paste => 'Вставить';
	@override String get update => 'Обновить';
	@override String get copy => 'Копировать';
	@override String get share => 'Поделиться';
	@override String get showAddress => 'Показать адрес';
	@override String get hideAddress => 'Скрыть адрес';
	@override String get moreOptions => 'Ещё';
	@override String get connect => 'Подключиться';
	@override String get disconnect => 'Отключиться';
	@override String get cancelConnection => 'Отменить подключение';
	@override String get retry => 'Повторить';
	@override String get connecting => 'Подключение';
}

// Path: tray
class _Translations$tray$ru extends Translations$tray$en {
	_Translations$tray$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override late final _Translations$tray$status$ru status = _Translations$tray$status$ru._(_root);
	@override String get connect => 'Подключиться';
	@override String get disconnect => 'Отключиться';
	@override String get showWindow => 'Показать окно';
	@override String get quit => 'Выйти из ${_root.appName}';
	@override String tooltip({required Object status}) => '${_root.appName}\n${status}';
	@override late final _Translations$tray$firstClose$ru firstClose = _Translations$tray$firstClose$ru._(_root);
	@override String proxy({required Object address}) => 'Прокси ${address}';
	@override String systemProxy({required Object address}) => 'Системный прокси ${address}';
	@override String get signInNeedsAdministrator => 'VPN не подключён. Нужны права администратора';
	@override String get signInKillSwitch => 'Kill switch блокирует интернет';
}

// Path: notification
class _Translations$notification$ru extends Translations$notification$en {
	_Translations$notification$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => _root.appName;
	@override String get channel => 'Статус VPN';
	@override String get connecting => 'Подключение…';
	@override String get connected => 'Подключено';
	@override String get disconnecting => 'Отключение…';
	@override String get disconnectAction => 'Отключиться';
	@override late final _Translations$notification$units$ru units = _Translations$notification$units$ru._(_root);
	@override String get channelUpdates => 'Обновления приложения';
	@override String get channelAnnouncements => 'Объявления';
	@override String proxy({required Object address}) => 'Прокси ${address}';
}

// Path: notificationCentre
class _Translations$notificationCentre$ru extends Translations$notificationCentre$en {
	_Translations$notificationCentre$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Уведомления';
	@override String get empty => 'Нет уведомлений';
	@override late final _Translations$notificationCentre$time$ru time = _Translations$notificationCentre$time$ru._(_root);
	@override String get markAllRead => 'Прочитать все';
	@override String get settings => 'Настройки уведомлений';
	@override String get clearAll => 'Очистить все';
	@override String get cleared => 'Уведомления удалены';
	@override String get dismiss => 'Убрать';
	@override String get unread => 'Не прочитано';
	@override late final _Translations$notificationCentre$group$ru group = _Translations$notificationCentre$group$ru._(_root);
	@override late final _Translations$notificationCentre$kind$ru kind = _Translations$notificationCentre$kind$ru._(_root);
	@override String several({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		zero: '${n} новых уведомлений',
		one: '${n} новое уведомление',
		few: '${n} новых уведомления',
		many: '${n} новых уведомлений',
		other: '${n} новых уведомления',
	);
	@override String get private => 'Новое уведомление';
}

// Path: subscriptionDetails
class _Translations$subscriptionDetails$ru extends Translations$subscriptionDetails$en {
	_Translations$subscriptionDetails$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Подробности подписки';
	@override late final _Translations$subscriptionDetails$section$ru section = _Translations$subscriptionDetails$section$ru._(_root);
	@override late final _Translations$subscriptionDetails$row$ru row = _Translations$subscriptionDetails$row$ru._(_root);
	@override String get intervalAuto => 'Авто';
	@override String get fromSettings => 'Из настроек';
}

// Path: linkConfirm
class _Translations$linkConfirm$ru extends Translations$linkConfirm$en {
	_Translations$linkConfirm$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override late final _Translations$linkConfirm$section$ru section = _Translations$linkConfirm$section$ru._(_root);
	@override late final _Translations$linkConfirm$row$ru row = _Translations$linkConfirm$row$ru._(_root);
}

// Path: hotspot
class _Translations$hotspot$ru extends Translations$hotspot$en {
	_Translations$hotspot$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Точка доступа Wi-Fi';
	@override late final _Translations$hotspot$state$ru state = _Translations$hotspot$state$ru._(_root);
	@override late final _Translations$hotspot$reason$ru reason = _Translations$hotspot$reason$ru._(_root);
	@override late final _Translations$hotspot$unavailable$ru unavailable = _Translations$hotspot$unavailable$ru._(_root);
	@override String get retry => 'Повторить';
	@override String get share => 'Поделиться Wi-Fi';
	@override String get network => 'Сеть Wi-Fi';
	@override String get name => 'Имя сети';
	@override String get password => 'Пароль';
	@override String passwordShort({required Object min}) => 'Не короче ${min} символов';
	@override String passwordLong({required Object max}) => 'Не длиннее ${max} символов';
	@override String get passwordChars => 'Только латиница, цифры и символы';
	@override String blockLimit({required Object max}) => 'Можно заблокировать не больше ${max} устройств';
	@override String get band => 'Диапазон';
	@override String get bandAuto => 'Авто';
	@override String get band24 => '2,4 ГГц';
	@override String get band5 => '5 ГГц';
	@override String get blockWithoutVpn => 'Блокировать подключения без VPN';
	@override String get blockLockedByKillSwitch => 'Включён kill switch';
	@override String get devices => 'Устройства';
	@override String deviceCount({required Object count, required Object max}) => '${count} из ${max}';
	@override String get noDevices => 'Нет подключённых устройств';
	@override String get unnamedDevice => 'Устройство без имени';
	@override String get block => 'Заблокировать';
	@override String get unblock => 'Разблокировать';
	@override String get blocked => 'Заблокировано';
	@override String get showPassword => 'Показать пароль';
	@override String get hidePassword => 'Скрыть пароль';
	@override String get newPassword => 'Новый пароль';
}

// Path: proxy
class _Translations$proxy$ru extends Translations$proxy$en {
	_Translations$proxy$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override late final _Translations$proxy$mode$ru mode = _Translations$proxy$mode$ru._(_root);
	@override String get scope => 'Приложения без прокси идут напрямую';
	@override String get auth => 'Авторизация';
	@override String get noAuth => 'Без авторизации';
	@override String get login => 'Логин';
	@override String get characters => 'Латинские буквы, цифры и - . _ ~';
	@override late final _Translations$proxy$warning$ru warning = _Translations$proxy$warning$ru._(_root);
	@override late final _Translations$proxy$port$ru port = _Translations$proxy$port$ru._(_root);
	@override late final _Translations$proxy$disableAuth$ru disableAuth = _Translations$proxy$disableAuth$ru._(_root);
	@override String get notRunning => 'Прокси не запущен';
	@override String get systemNotRunning => 'Системный прокси не запущен';
	@override String get copyAsUrl => 'Скопировать как URL';
}

// Path: deviceLink
class _Translations$deviceLink$ru extends Translations$deviceLink$en {
	_Translations$deviceLink$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get sendToTv => 'Отправить на ТВ';
	@override String get receiveFromTv => 'Получить с ТВ';
	@override String get sendToAnotherDevice => 'Отправить на другое устройство';
	@override String get chooseSendToTv => 'В ${_root.appName} на другом устройстве выберите «Отправить на ТВ» и введите адрес и код';
	@override String get chooseReceiveFromTv => 'В ${_root.appName} на другом устройстве выберите «Получить с ТВ» и введите адрес и код';
	@override String get scanWithCamera => 'Наведите камеру телефона';
	@override String get sameNetwork => 'Оба устройства в одной сети';
	@override String get address => 'Адрес';
	@override String get code => 'Код';
	@override String closesIn({required Object time}) => 'Закроется через ${time}';
	@override String get codeExpired => 'Код истёк';
	@override String get newCode => 'Новый код';
	@override String get send => 'Отправить';
	@override String records({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		zero: '${n} записей',
		one: '${n} запись',
		few: '${n} записи',
		many: '${n} записей',
		other: '${n} записи',
	);
	@override String sentTo({required Object name}) => 'Отправлено на ${name}';
	@override String get pressAddOnTv => 'Нажмите «Добавить» на ТВ';
	@override String get codeSource => 'Показаны на ТВ под QR-кодом';
	@override String get connect => 'Подключиться';
	@override String wrongCode({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		zero: 'Неверный код, осталось ${n} попыток',
		one: 'Неверный код, осталась ${n} попытка',
		few: 'Неверный код, осталось ${n} попытки',
		many: 'Неверный код, осталось ${n} попыток',
		other: 'Неверный код, осталось ${n} попытки',
	);
	@override String get codeExpiredHint => 'Код истёк. Нажмите «Новый код» на ТВ';
	@override String get pressNewCode => 'Нажмите «Новый код» на ТВ';
	@override String get tvNotReached => 'ТВ не отвечает';
	@override String get scanAgain => 'Сканировать снова';
	@override String get tooLarge => 'Слишком много данных для передачи';
	@override String get connectionLost => 'Соединение прервано. Повторите';
	@override String get unreadableData => 'Данные не читаются';
	@override String get closed => 'Соединение закрыто';
	@override String to({required Object name}) => 'Кому: ${name}';
	@override String from({required Object name}) => 'От: ${name}';
	@override String receivingFrom({required Object name}) => 'Получение с ${name}';
	@override String get receivingFromAnotherDevice => 'Получение с другого устройства';
	@override String get tvName => 'ТВ';
	@override String get noNetwork => 'Нет подключения к сети';
	@override String get noNetworkHint => 'Подключите ТВ к Wi-Fi или Ethernet';
	@override String sendingTo({required Object name}) => 'Отправка на ${name}';
	@override String get sendingToAnotherDevice => 'Отправка на другое устройство';
}

// Path: scanner
class _Translations$scanner$ru extends Translations$scanner$en {
	_Translations$scanner$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Сканировать QR-код';
	@override String get notGlitchCode => 'Это не код ${_root.appName}';
	@override String get connecting => 'Подключение';
}

// Path: onboarding
class _Translations$onboarding$ru extends Translations$onboarding$en {
	_Translations$onboarding$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override late final _Translations$onboarding$addServers$ru addServers = _Translations$onboarding$addServers$ru._(_root);
	@override String get changeLater => 'Можно изменить позже в настройках';
	@override late final _Translations$onboarding$homeStyle$ru homeStyle = _Translations$onboarding$homeStyle$ru._(_root);
	@override late final _Translations$onboarding$mode$ru mode = _Translations$onboarding$mode$ru._(_root);
	@override String get otherWays => 'Другие способы';
	@override late final _Translations$onboarding$vpnDisclosure$ru vpnDisclosure = _Translations$onboarding$vpnDisclosure$ru._(_root);
	@override late final _Translations$onboarding$notifications$ru notifications = _Translations$onboarding$notifications$ru._(_root);
}

// Path: vpnConsent
class _Translations$vpnConsent$ru extends Translations$vpnConsent$en {
	_Translations$vpnConsent$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get alwaysOnElsewhere => 'Постоянный VPN включён для другого приложения';
	@override String get vpnSettings => 'Настройки VPN';
	@override String get taken => 'Другое VPN-приложение перехватило подключение';
}

// Path: batteryRequest
class _Translations$batteryRequest$ru extends Translations$batteryRequest$en {
	_Translations$batteryRequest$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get stoppedBySystem => 'Система остановила VPN в фоновом режиме';
}

// Path: linkWarning
class _Translations$linkWarning$ru extends Translations$linkWarning$en {
	_Translations$linkWarning$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Открыть ссылку?';
	@override String get line => 'Это не ссылка ${_root.appName}. Открывайте на свой страх и риск.';
	@override String get open => 'Открыть';
}

// Path: appUpdate
class _Translations$appUpdate$ru extends Translations$appUpdate$en {
	_Translations$appUpdate$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String title({required Object version}) => '${_root.appName} ${version}';
	@override String get installed => 'Установлена';
	@override String get securityNote => 'Эта версия исправляет уязвимость.';
	@override String get later => 'Позже';
	@override String get update => 'Обновить';
	@override late final _Translations$appUpdate$opens$ru opens = _Translations$appUpdate$opens$ru._(_root);
	@override String get install => 'Установить';
	@override String get disconnects => 'VPN отключится на время установки и снова подключится сам.';
	@override String get stopsDuringInstall => 'VPN отключится на время установки. Чтобы подключиться, откройте приложение.';
	@override String get connectsAfterInstall => 'VPN подключится сам после установки.';
	@override String get autostartPath => 'Настройки › Подключение › Запускать автоматически';
	@override late final _Translations$appUpdate$failed$ru failed = _Translations$appUpdate$failed$ru._(_root);
	@override String get tryAgain => 'Повторить';
	@override String get openRelease => 'Открыть релиз';
	@override late final _Translations$appUpdate$allow$ru allow = _Translations$appUpdate$allow$ru._(_root);
	@override String get openSettings => 'Открыть настройки';
	@override late final _Translations$appUpdate$tvAllow$ru tvAllow = _Translations$appUpdate$tvAllow$ru._(_root);
}

// Path: connectionInfo.address
class _Translations$connectionInfo$address$ru extends Translations$connectionInfo$address$en {
	_Translations$connectionInfo$address$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get pending => 'Ещё не получен';
	@override String get disabled => 'Отключено для этого сеанса';
	@override String get failed => 'Не удалось определить';
	@override String get absent => 'Недоступно';
}

// Path: connectionInfo.live
class _Translations$connectionInfo$live$ru extends Translations$connectionInfo$live$en {
	_Translations$connectionInfo$live$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String balancing({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		zero: 'Балансировка по ${n} серверам',
		one: 'Балансировка по ${n} серверу',
		few: 'Балансировка по ${n} серверам',
		many: 'Балансировка по ${n} серверам',
		other: 'Балансировка по ${n} серверам',
	);
}

// Path: connectionInfo.state
class _Translations$connectionInfo$state$ru extends Translations$connectionInfo$state$en {
	_Translations$connectionInfo$state$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get connected => 'Подключено';
	@override String get connecting => 'Подключение';
	@override String get tunnelGone => 'VPN не работает, подключение';
	@override String get reconnecting => 'Переподключение';
	@override String get disconnecting => 'Отключение';
	@override String get disconnected => 'Отключено';
	@override String get error => 'Ошибка';
}

// Path: logs.levels
class _Translations$logs$levels$ru extends Translations$logs$levels$en {
	_Translations$logs$levels$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get off => 'Выкл';
	@override String get errors => 'Error';
	@override String get info => 'Info';
	@override String get debug => 'Debug';
}

// Path: home.exit
class _Translations$home$exit$ru extends Translations$home$exit$en {
	_Translations$home$exit$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Выйти из ${_root.appName}?';
	@override String get body => 'VPN остаётся включённым.';
	@override String get verb => 'Выйти';
}

// Path: home.empty
class _Translations$home$empty$ru extends Translations$home$empty$en {
	_Translations$home$empty$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Нет серверов';
	@override String get description => 'Добавьте вашу подписку на VPN или свою конфигурацию';
	@override String get action => 'Добавить конфигурацию';
}

// Path: home.confirmDelete
class _Translations$home$confirmDelete$ru extends Translations$home$confirmDelete$en {
	_Translations$home$confirmDelete$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get providerTitle => 'Удалить провайдера?';
	@override String get providerBody => 'Его серверы и группа маршрутизации тоже удаляются.';
	@override String get providerInUseBody => 'VPN отключится. Серверы и правила провайдера будут удалены';
	@override String get serverInUseBody => 'VPN отключится';
	@override String get providerInUseKillSwitchBody => 'VPN отключится, Kill switch заблокирует интернет. Серверы и правила провайдера будут удалены';
	@override String get serverInUseKillSwitchBody => 'VPN отключится, Kill switch заблокирует интернет';
	@override String get providerInUseProxyBody => 'Прокси отключится. Серверы и правила провайдера будут удалены';
	@override String get serverInUseProxyBody => 'Прокси отключится';
	@override String get serverTitle => 'Удалить сервер?';
}

// Path: home.deleteServer
class _Translations$home$deleteServer$ru extends Translations$home$deleteServer$en {
	_Translations$home$deleteServer$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get message => 'Сервер удалён';
	@override String get undo => 'Отменить';
}

// Path: home.status
class _Translations$home$status$ru extends Translations$home$status$en {
	_Translations$home$status$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get notConnected => 'Не подключено';
	@override String get noServer => 'Нет сервера';
	@override String get collecting => 'Сбор информации';
	@override String get switching => 'Переключение';
	@override String switchingTo({required Object server}) => 'Переключение на ${server}';
	@override String get waitingForNetwork => 'Ожидание сети';
}

// Path: home.action
class _Translations$home$action$ru extends Translations$home$action$en {
	_Translations$home$action$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get changeServer => 'Другой сервер';
	@override String get changePort => 'Сменить порт';
	@override String get vpnMode => 'Режим VPN';
	@override String get proxyMode => 'Режим прокси';
	@override String get connect => 'Подключить';
}

// Path: addConfig.camera
class _Translations$addConfig$camera$ru extends Translations$addConfig$camera$en {
	_Translations$addConfig$camera$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get off => 'Доступ к камере выключен';
	@override String get allow => 'Разрешить доступ';
	@override String get unavailable => 'Камера недоступна';
}

// Path: addConfig.formats
class _Translations$addConfig$formats$ru extends Translations$addConfig$formats$en {
	_Translations$addConfig$formats$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get toggle => 'Поддерживаемые форматы';
	@override String get deepLinks => 'Deep links';
	@override String get serverLinks => 'Ссылки на серверы';
	@override String get configFiles => 'Файлы конфигурации';
	@override String docs({required Object host}) => 'Подробнее на ${host}';
}

// Path: addConfig.facts
class _Translations$addConfig$facts$ru extends Translations$addConfig$facts$en {
	_Translations$addConfig$facts$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get servers => 'Серверы';
	@override String get trafficLimit => 'Лимит трафика';
	@override String get trafficReset => 'Лимит обновится';
	@override String get expires => 'Истекает';
}

// Path: addConfig.failure
class _Translations$addConfig$failure$ru extends Translations$addConfig$failure$en {
	_Translations$addConfig$failure$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String serverUnavailable({required Object status}) => 'Сервер недоступен (${status})';
	@override String tooManyRequests({required Object status}) => 'Слишком много запросов (${status})';
	@override String get timeout => 'Превышено время ожидания';
	@override String get tls => 'Сбой TLS-рукопожатия';
	@override String notFound({required Object status}) => 'Не найдено (${status})';
	@override String rejected({required Object status}) => 'Отклонено провайдером (${status})';
	@override String get other => 'Не удалось загрузить';
}

// Path: addConfig.exit
class _Translations$addConfig$exit$ru extends Translations$addConfig$exit$en {
	_Translations$addConfig$exit$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Прервать добавление?';
	@override String get body => 'Данные не сохранятся.';
	@override String get verb => 'Прервать';
}

// Path: editConfig.discard
class _Translations$editConfig$discard$ru extends Translations$editConfig$discard$en {
	_Translations$editConfig$discard$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Отбросить изменения?';
	@override String get body => 'Сервер сохранит прежний конфиг.';
	@override String get verb => 'Отбросить';
}

// Path: subscription.expiresIn
class _Translations$subscription$expiresIn$ru extends Translations$subscription$expiresIn$en {
	_Translations$subscription$expiresIn$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String days({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		one: 'Истекает через ${n} день',
		few: 'Истекает через ${n} дня',
		many: 'Истекает через ${n} дней',
		other: 'Истекает через ${n} дня',
	);
	@override String hours({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		one: 'Истекает через ${n} час',
		few: 'Истекает через ${n} часа',
		many: 'Истекает через ${n} часов',
		other: 'Истекает через ${n} часа',
	);
	@override String minutes({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		one: 'Истекает через ${n} минуту',
		few: 'Истекает через ${n} минуты',
		many: 'Истекает через ${n} минут',
		other: 'Истекает через ${n} минуты',
	);
}

// Path: subscription.noServers
class _Translations$subscription$noServers$ru extends Translations$subscription$noServers$en {
	_Translations$subscription$noServers$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get unreachable => 'Адрес недоступен';
	@override String hostTimedOut({required Object host}) => '${host}, время ожидания истекло';
	@override String get deviceLimit => 'Лимит устройств исчерпан';
	@override String get expired => 'Подписка истекла';
	@override String get trafficUsed => 'Трафик исчерпан';
	@override String resets({required Object date}) => 'Сброс ${date}';
	@override String get noSubscription => 'По ссылке нет подписки';
	@override String get tooLarge => 'Подписка слишком большая';
	@override String get insecureRedirect => 'Ссылка ведёт на небезопасный http';
	@override String get unsupportedFormat => 'Формат серверов не поддерживается';
	@override String get killSwitch => 'Загрузка заблокирована Kill switch';
	@override String get connectOrTurnOff => 'Подключитесь или выключите Kill switch';
	@override String get restartComputer => 'Перезагрузите компьютер';
	@override late final _Translations$subscription$noServers$letThrough$ru letThrough = _Translations$subscription$noServers$letThrough$ru._(_root);
}

// Path: subscription.bypassKillSwitch
class _Translations$subscription$bypassKillSwitch$ru extends Translations$subscription$bypassKillSwitch$en {
	_Translations$subscription$bypassKillSwitch$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String update({required Object name}) => 'Обновить «${name}» в обход Kill switch?';
	@override String get updateAll => 'Обновить все подписки в обход Kill switch?';
	@override String get add => 'Добавить подписку в обход Kill switch?';
	@override String request({required Object host}) => 'Запрос к ${host} пойдёт без VPN.';
	@override String requestUnencrypted({required Object host}) => 'Запрос к ${host} пойдёт без VPN и шифрования.';
	@override String get requests => 'Запросы к провайдерам пойдут без VPN.';
	@override String get requestsPartlyUnencrypted => 'Запросы к провайдерам пойдут без VPN, не все с шифрованием.';
	@override String connectToUpdate({required Object request}) => '${request} Чтобы обновить через VPN, сначала подключитесь.';
	@override String connectToLoad({required Object request}) => '${request} Чтобы загрузить через VPN, сначала подключитесь.';
}

// Path: serverSelection.serverMenu
class _Translations$serverSelection$serverMenu$ru extends Translations$serverSelection$serverMenu$en {
	_Translations$serverSelection$serverMenu$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get addFavourite => 'Добавить в избранное';
	@override String get removeFavourite => 'Убрать из избранного';
	@override String get checkPing => 'Замерить пинг';
	@override String get editConfig => 'Изменить конфиг';
}

// Path: serverSelection.search
class _Translations$serverSelection$search$ru extends Translations$serverSelection$search$en {
	_Translations$serverSelection$search$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get all => 'Поиск по имени, протоколу или стране';
	@override String get allServers => 'Поиск по всем серверам';
	@override String inProvider({required Object provider}) => 'Поиск: ${provider}';
}

// Path: serverSelection.auto
class _Translations$serverSelection$auto$ru extends Translations$serverSelection$auto$en {
	_Translations$serverSelection$auto$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Авто';
	@override String get chip => 'Автоматически';
	@override String get allProviders => 'Все провайдеры';
}

// Path: serverSelection.meta
class _Translations$serverSelection$meta$ru extends Translations$serverSelection$meta$en {
	_Translations$serverSelection$meta$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get paymentRequired => 'Требуется оплата';
	@override String get trafficEnded => 'трафик исчерпан';
	@override String traffic({required Object used, required Object limit, required Object unit}) => '${used} из ${limit} ${unit}';
}

// Path: serverSelection.summary
class _Translations$serverSelection$summary$ru extends Translations$serverSelection$summary$en {
	_Translations$serverSelection$summary$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get limitReached => 'Лимит (исчерпан)';
	@override String get checkPing => 'Замерить пинг';
}

// Path: serverSelection.shareRows
class _Translations$serverSelection$shareRows$ru extends Translations$serverSelection$shareRows$en {
	_Translations$serverSelection$shareRows$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get server => 'Сервер';
	@override String get link => 'Ссылка';
	@override String get config => 'Конфиг';
}

// Path: serverSelection.table
class _Translations$serverSelection$table$ru extends Translations$serverSelection$table$en {
	_Translations$serverSelection$table$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get server => 'Сервер';
	@override String get ping => 'Пинг';
	@override String get updated => 'Обновлён';
}

// Path: geo.refresh
class _Translations$geo$refresh$ru extends Translations$geo$refresh$en {
	_Translations$geo$refresh$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get tooLarge => 'База geo слишком большая для загрузки';
	@override String get unreachable => 'Не удалось загрузить базу geo';
	@override String get unparseable => 'Загруженный файл не является корректной базой geo';
}

// Path: settings.reduceMotion
class _Translations$settings$reduceMotion$ru extends Translations$settings$reduceMotion$en {
	_Translations$settings$reduceMotion$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Меньше анимации';
	@override String get description => 'Логотип и кнопка подключения без анимации';
}

// Path: settings.homeStyle
class _Translations$settings$homeStyle$ru extends Translations$settings$homeStyle$en {
	_Translations$settings$homeStyle$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Стиль главной';
	@override String get button => 'Кнопка';
	@override String get list => 'Список';
	@override String get table => 'Таблица';
}

// Path: settings.connectButton
class _Translations$settings$connectButton$ru extends Translations$settings$connectButton$en {
	_Translations$settings$connectButton$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Кнопка подключения';
	@override String get glitchDog => 'Glitch Dog';
	@override String get powerComet => 'Power Comet';
}

// Path: settings.advancedSettings
class _Translations$settings$advancedSettings$ru extends Translations$settings$advancedSettings$en {
	_Translations$settings$advancedSettings$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Расширенные настройки';
	@override String get description => 'Маршрутизация, DNS и подключение полностью';
}

// Path: settings.language
class _Translations$settings$language$ru extends Translations$settings$language$en {
	_Translations$settings$language$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Язык';
	@override String get en => 'English';
	@override String get ru => 'Русский';
	@override String get de => 'Deutsch';
	@override String get es => 'Español';
	@override String get tr => 'Türkçe';
	@override String get zh => '中文';
}

// Path: settings.theme
class _Translations$settings$theme$ru extends Translations$settings$theme$en {
	_Translations$settings$theme$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Тема приложения';
	@override String get dark => 'Тёмная';
	@override String get lightNeutral => 'Светлая нейтральная';
	@override String get lightRose => 'Светлая розовая';
	@override String get lightCyan => 'Светлая бирюзовая';
}

// Path: settings.scale
class _Translations$settings$scale$ru extends Translations$settings$scale$en {
	_Translations$settings$scale$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Масштаб интерфейса';
}

// Path: settings.hwid
class _Translations$settings$hwid$ru extends Translations$settings$hwid$en {
	_Translations$settings$hwid$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Передавать HWID провайдерам';
	@override String get description => 'Нужен для лимита устройств';
	@override late final _Translations$settings$hwid$change$ru change = _Translations$settings$hwid$change$ru._(_root);
	@override late final _Translations$settings$hwid$turnOff$ru turnOff = _Translations$settings$hwid$turnOff$ru._(_root);
}

// Path: settings.routing
class _Translations$settings$routing$ru extends Translations$settings$routing$en {
	_Translations$settings$routing$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Маршрутизация';
	@override late final _Translations$settings$routing$catchAll$ru catchAll = _Translations$settings$routing$catchAll$ru._(_root);
	@override String get userRules => 'Мои правила';
	@override String get providerRules => 'Правила провайдеров';
	@override String get rulesLabel => 'Правила';
	@override String get noRules => 'Нет правил';
	@override String get noRulesAllDirect => 'Нет правил, весь трафик напрямую';
	@override String get addRule => 'Добавить правило';
	@override String get openRule => 'Открыть правило';
	@override late final _Translations$settings$routing$invalid$ru invalid = _Translations$settings$routing$invalid$ru._(_root);
	@override late final _Translations$settings$routing$ruleKind$ru ruleKind = _Translations$settings$routing$ruleKind$ru._(_root);
	@override late final _Translations$settings$routing$ruleOutcome$ru ruleOutcome = _Translations$settings$routing$ruleOutcome$ru._(_root);
	@override late final _Translations$settings$routing$appPicker$ru appPicker = _Translations$settings$routing$appPicker$ru._(_root);
	@override String get entityHint => 'значение';
	@override late final _Translations$settings$routing$textView$ru textView = _Translations$settings$routing$textView$ru._(_root);
	@override late final _Translations$settings$routing$geo$ru geo = _Translations$settings$routing$geo$ru._(_root);
	@override late final _Translations$settings$routing$viewMode$ru viewMode = _Translations$settings$routing$viewMode$ru._(_root);
	@override late final _Translations$settings$routing$scope$ru scope = _Translations$settings$routing$scope$ru._(_root);
	@override String get appliesTo => 'Применяется к';
	@override String get orderNote => 'Действует первая подходящая группа';
	@override late final _Translations$settings$routing$fakeIp$ru fakeIp = _Translations$settings$routing$fakeIp$ru._(_root);
	@override late final _Translations$settings$routing$dns$ru dns = _Translations$settings$routing$dns$ru._(_root);
	@override late final _Translations$settings$routing$domainStrategy$ru domainStrategy = _Translations$settings$routing$domainStrategy$ru._(_root);
	@override late final _Translations$settings$routing$dnsServer$ru dnsServer = _Translations$settings$routing$dnsServer$ru._(_root);
	@override late final _Translations$settings$routing$group$ru group = _Translations$settings$routing$group$ru._(_root);
	@override late final _Translations$settings$routing$newGroup$ru newGroup = _Translations$settings$routing$newGroup$ru._(_root);
	@override late final _Translations$settings$routing$profile$ru profile = _Translations$settings$routing$profile$ru._(_root);
	@override late final _Translations$settings$routing$preview$ru preview = _Translations$settings$routing$preview$ru._(_root);
	@override String get chooseApps => 'Выбор приложений';
	@override String get chooseProcesses => 'Выбор процессов';
	@override late final _Translations$settings$routing$mode$ru mode = _Translations$settings$routing$mode$ru._(_root);
	@override late final _Translations$settings$routing$list$ru list = _Translations$settings$routing$list$ru._(_root);
	@override late final _Translations$settings$routing$outcome$ru outcome = _Translations$settings$routing$outcome$ru._(_root);
	@override late final _Translations$settings$routing$route$ru route = _Translations$settings$routing$route$ru._(_root);
	@override late final _Translations$settings$routing$entryKind$ru entryKind = _Translations$settings$routing$entryKind$ru._(_root);
	@override late final _Translations$settings$routing$entryStatus$ru entryStatus = _Translations$settings$routing$entryStatus$ru._(_root);
	@override late final _Translations$settings$routing$entryLeftOut$ru entryLeftOut = _Translations$settings$routing$entryLeftOut$ru._(_root);
	@override String moreRules({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		zero: 'Ещё ${n} правил в расширенном режиме',
		one: 'Ещё ${n} правило в расширенном режиме',
		few: 'Ещё ${n} правила в расширенном режиме',
		many: 'Ещё ${n} правил в расширенном режиме',
		other: 'Ещё ${n} правила в расширенном режиме',
	);
	@override String namedInTable({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		zero: '${n} правил с сервером — в таблице',
		one: '${n} правило с сервером — в таблице',
		few: '${n} правила с сервером — в таблице',
		many: '${n} правил с сервером — в таблице',
		other: '${n} правила с сервером — в таблице',
	);
	@override String get adsPreset => 'Реклама и трекеры';
	@override String get ownServers => 'Только его серверы';
	@override late final _Translations$settings$routing$outOfForce$ru outOfForce = _Translations$settings$routing$outOfForce$ru._(_root);
	@override String get priority => 'Приоритет';
	@override String removed({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		zero: 'Удалено ${n} правил',
		one: 'Удалено ${n} правило',
		few: 'Удалено ${n} правила',
		many: 'Удалено ${n} правил',
		other: 'Удалено ${n} правила',
	);
	@override String get splitTunneling => 'Раздельное туннелирование';
	@override String appCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		zero: '${n} приложений',
		one: '${n} приложение',
		few: '${n} приложения',
		many: '${n} приложений',
		other: '${n} приложения',
	);
	@override late final _Translations$settings$routing$wizard$ru wizard = _Translations$settings$routing$wizard$ru._(_root);
	@override late final _Translations$settings$routing$form$ru form = _Translations$settings$routing$form$ru._(_root);
	@override String selected({required Object count}) => 'Выбрано: ${count}';
	@override late final _Translations$settings$routing$filter$ru filter = _Translations$settings$routing$filter$ru._(_root);
}

// Path: settings.dns
class _Translations$settings$dns$ru extends Translations$settings$dns$en {
	_Translations$settings$dns$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get serverPlaceholder => '1.1.1.1';
	@override String get serverFormats => 'Поддерживаемые форматы: ip (порт опционально), https://, quic://, tls://, tcp://';
}

// Path: settings.disableIpv6
class _Translations$settings$disableIpv6$ru extends Translations$settings$disableIpv6$en {
	_Translations$settings$disableIpv6$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Отключить IPv6';
	@override String get description => 'Предотвращает утечки IPv6';
}

// Path: settings.disableUdp
class _Translations$settings$disableUdp$ru extends Translations$settings$disableUdp$en {
	_Translations$settings$disableUdp$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Отключить UDP';
	@override String get warning => 'Ломает QUIC, DoH и WebRTC';
}

// Path: settings.tlsFingerprint
class _Translations$settings$tlsFingerprint$ru extends Translations$settings$tlsFingerprint$en {
	_Translations$settings$tlsFingerprint$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'TLS-отпечаток';
	@override String get description => 'Заменяет отпечаток сервера';
	@override String get fromServer => 'От сервера';
}

// Path: settings.pingAddress
class _Translations$settings$pingAddress$ru extends Translations$settings$pingAddress$en {
	_Translations$settings$pingAddress$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Адрес для пинга';
	@override String get description => 'Также проверяет соединение';
	@override String get kDefault => 'По умолчанию';
	@override String get custom => 'Свой';
}

// Path: settings.autostart
class _Translations$settings$autostart$ru extends Translations$settings$autostart$en {
	_Translations$settings$autostart$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Запускать автоматически';
	@override String get description => 'Запускается вместе с устройством';
	@override late final _Translations$settings$autostart$vpnAccess$ru vpnAccess = _Translations$settings$autostart$vpnAccess$ru._(_root);
	@override late final _Translations$settings$autostart$batteryUsage$ru batteryUsage = _Translations$settings$autostart$batteryUsage$ru._(_root);
	@override String get xiaomiAutostart => 'Автозапуск';
	@override String get unreadable => 'Не удаётся проверить';
	@override String get on => 'Вкл';
	@override String get off => 'Выкл';
}

// Path: settings.tab
class _Translations$settings$tab$ru extends Translations$settings$tab$en {
	_Translations$settings$tab$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get general => 'Общие';
	@override String get connection => 'Подключение';
	@override String get about => 'О приложении';
}

// Path: settings.engine
class _Translations$settings$engine$ru extends Translations$settings$engine$en {
	_Translations$settings$engine$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Движок';
	@override String get auto => 'АВТО';
	@override String get unavailable => 'Нет в этой сборке';
}

// Path: settings.mimic
class _Translations$settings$mimic$ru extends Translations$settings$mimic$en {
	_Translations$settings$mimic$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Маскировка под приложение';
	@override String get description => 'Название и значок на главном экране';
	@override String get weather => 'Fast Weather';
	@override String get camera => 'Easy Cam';
	@override String get glitch => _root.appName;
	@override late final _Translations$settings$mimic$confirm$ru confirm = _Translations$settings$mimic$confirm$ru._(_root);
}

// Path: settings.updates
class _Translations$settings$updates$ru extends Translations$settings$updates$en {
	_Translations$settings$updates$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Загрузка обновлений';
	@override String get description => 'Подписки и geo-файлы';
	@override String get direct => 'Напрямую';
	@override String get proxy => 'Через свой прокси';
	@override String get server => 'Через сервер';
	@override String providerReset({required Object provider}) => 'Обновления теперь идут через Авто: ${provider}';
	@override String get ownReset => 'Теперь обновления идут напрямую';
	@override String get proxyInvalid => 'Неверный адрес прокси';
}

// Path: settings.about
class _Translations$settings$about$ru extends Translations$settings$about$en {
	_Translations$settings$about$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get core => 'Ядро';
	@override String get support => 'Поддержка';
	@override String get collectDiagnostics => 'Собрать диагностику';
	@override String get telegramGroup => 'Группа в Telegram';
	@override late final _Translations$settings$about$licences$ru licences = _Translations$settings$about$licences$ru._(_root);
	@override late final _Translations$settings$about$update$ru update = _Translations$settings$about$update$ru._(_root);
}

// Path: settings.killSwitch
class _Translations$settings$killSwitch$ru extends Translations$settings$killSwitch$en {
	_Translations$settings$killSwitch$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kill switch';
	@override String get description => 'Включается в настройках VPN Android';
	@override String get on => 'Вкл';
	@override String get off => 'Выкл';
	@override String get windowsDescription => 'Нет интернета, пока VPN выключен';
	@override String get unavailable => 'Служба VPN не запущена';
	@override String get needsRestart => 'Службе VPN нужен перезапуск';
	@override String get serviceNotAutomatic => 'Служба VPN не запускается автоматически';
	@override late final _Translations$settings$killSwitch$confirm$ru confirm = _Translations$settings$killSwitch$confirm$ru._(_root);
	@override late final _Translations$settings$killSwitch$launchOff$ru launchOff = _Translations$settings$killSwitch$launchOff$ru._(_root);
	@override String get connectFirst => 'Kill switch включён. Сначала подключитесь.';
	@override late final _Translations$settings$killSwitch$keep$ru keep = _Translations$settings$killSwitch$keep$ru._(_root);
	@override String get notKept => 'Kill switch выключен. Изменение не сохранено.';
}

// Path: settings.notifications
class _Translations$settings$notifications$ru extends Translations$settings$notifications$en {
	_Translations$settings$notifications$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String announcementsOn({required Object on, required Object total}) => '${on} из ${total} включено';
	@override String get off => 'Выкл';
	@override String get testVersions => 'Тестовые версии';
	@override String get systemSection => 'Системные уведомления';
	@override String get sound => 'Со звуком';
	@override String get silent => 'Без звука';
}

// Path: routingLink.refused
class _Translations$routingLink$refused$ru extends Translations$routingLink$refused$en {
	_Translations$routingLink$refused$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get geoAddress => 'Адрес geo-файла отклонён';
	@override String get resolvers => 'Список DNS-серверов отклонён';
	@override String get domainStrategy => 'Стратегия доменов отклонена';
	@override String get profile => 'Профиль отклонён';
}

// Path: diagnostics.failure
class _Translations$diagnostics$failure$ru extends Translations$diagnostics$failure$en {
	_Translations$diagnostics$failure$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get refused => 'Соединение отклонено';
	@override String get unreachable => 'Недоступен';
	@override String get tlsHandshake => 'Сбой TLS-рукопожатия';
	@override String get nameNotResolved => 'Сбой DNS-запроса';
	@override String get closed => 'Соединение закрыто';
	@override String get notCarried => 'Протокол не поддерживается';
	@override String get engineRefused => 'Отказ движка';
	@override String get other => 'Не удалось подключиться';
}

// Path: diagnostics.discard
class _Translations$diagnostics$discard$ru extends Translations$diagnostics$discard$en {
	_Translations$diagnostics$discard$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Удалить отчёт?';
	@override String get body => 'Он ещё не сохранён и не отправлен.';
	@override String get verb => 'Удалить';
}

// Path: tray.status
class _Translations$tray$status$ru extends Translations$tray$status$en {
	_Translations$tray$status$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get notConnected => 'Не подключено';
	@override String connecting({required Object server}) => 'Подключение к ${server}…';
	@override String switching({required Object server}) => 'Переключение на ${server}';
	@override String connected({required Object server}) => 'Подключено: ${server}';
	@override String get failed => 'Не удалось подключиться';
}

// Path: tray.firstClose
class _Translations$tray$firstClose$ru extends Translations$tray$firstClose$en {
	_Translations$tray$firstClose$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Работает в трее';
	@override String get body => 'Чтобы выйти, откройте меню значка в трее.';
}

// Path: notification.units
class _Translations$notification$units$ru extends Translations$notification$units$en {
	_Translations$notification$units$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get bytes => 'Б';
	@override String get kilobytes => 'КБ';
	@override String get megabytes => 'МБ';
	@override String get gigabytes => 'ГБ';
	@override String get terabytes => 'ТБ';
}

// Path: notificationCentre.time
class _Translations$notificationCentre$time$ru extends Translations$notificationCentre$time$en {
	_Translations$notificationCentre$time$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get now => 'Только что';
	@override String minutes({required Object n}) => '${n} мин назад';
	@override String hours({required Object n}) => '${n} ч назад';
	@override String days({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		zero: '${n} дней назад',
		one: '${n} день назад',
		few: '${n} дня назад',
		many: '${n} дней назад',
		other: '${n} дня назад',
	);
	@override String get yesterday => 'Вчера';
}

// Path: notificationCentre.group
class _Translations$notificationCentre$group$ru extends Translations$notificationCentre$group$en {
	_Translations$notificationCentre$group$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get today => 'Сегодня';
	@override String get thisWeek => 'На этой неделе';
}

// Path: notificationCentre.kind
class _Translations$notificationCentre$kind$ru extends Translations$notificationCentre$kind$en {
	_Translations$notificationCentre$kind$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override late final _Translations$notificationCentre$kind$version$ru version = _Translations$notificationCentre$kind$version$ru._(_root);
	@override late final _Translations$notificationCentre$kind$security$ru security = _Translations$notificationCentre$kind$security$ru._(_root);
	@override late final _Translations$notificationCentre$kind$refused$ru refused = _Translations$notificationCentre$kind$refused$ru._(_root);
}

// Path: subscriptionDetails.section
class _Translations$subscriptionDetails$section$ru extends Translations$subscriptionDetails$section$en {
	_Translations$subscriptionDetails$section$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get subscription => 'Подписка';
	@override String get updates => 'Обновления';
	@override String get routingProfile => 'Профиль маршрутизации';
	@override String get connection => 'Подключение';
}

// Path: subscriptionDetails.row
class _Translations$subscriptionDetails$row$ru extends Translations$subscriptionDetails$row$en {
	_Translations$subscriptionDetails$row$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get address => 'Адрес';
	@override String get updated => 'Обновлено';
	@override String get interval => 'Интервал';
	@override String get throughVpn => 'Через VPN';
	@override String get bypassVpn => 'В обход VPN';
	@override String get tlsFingerprint => 'TLS-отпечаток';
}

// Path: linkConfirm.section
class _Translations$linkConfirm$section$ru extends Translations$linkConfirm$section$en {
	_Translations$linkConfirm$section$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get server => 'Сервер';
}

// Path: linkConfirm.row
class _Translations$linkConfirm$row$ru extends Translations$linkConfirm$row$en {
	_Translations$linkConfirm$row$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get name => 'Название';
	@override String get sni => 'SNI';
	@override String get path => 'Путь';
}

// Path: hotspot.state
class _Translations$hotspot$state$ru extends Translations$hotspot$state$en {
	_Translations$hotspot$state$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get running => 'Работает';
	@override String get runningNoInternet => 'Работает без интернета';
	@override String get runningNoVpn => 'Работает без VPN';
	@override String get starting => 'Запускается…';
	@override String get failed => 'Не удалось запустить';
	@override String failedWith({required Object reason}) => 'Не удалось запустить: ${reason}';
}

// Path: hotspot.reason
class _Translations$hotspot$reason$ru extends Translations$hotspot$reason$en {
	_Translations$hotspot$reason$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get wifiOff => 'Wi-Fi выключен';
	@override String get busy => 'Адаптер Wi-Fi занят';
	@override String get noAdapter => 'Нет адаптера Wi-Fi';
	@override String get noConnection => 'Нет подключения к интернету';
	@override String get cannotHost => 'Адаптер не поддерживает точку доступа';
	@override String get bandUnavailable => 'Диапазон недоступен рядом с вашим Wi-Fi';
	@override String get sharingBroken => 'Служба общего доступа Windows не работает';
	@override String get serviceUnavailable => 'Служба VPN не отвечает';
	@override String get needsAdmin => 'Нужны права администратора';
}

// Path: hotspot.unavailable
class _Translations$hotspot$unavailable$ru extends Translations$hotspot$unavailable$en {
	_Translations$hotspot$unavailable$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get noAdapter => 'Нет адаптера Wi-Fi';
	@override String get hardware => 'Не поддерживается адаптером Wi-Fi';
	@override String get noConnection => 'Нет подключения к интернету';
}

// Path: proxy.mode
class _Translations$proxy$mode$ru extends Translations$proxy$mode$en {
	_Translations$proxy$mode$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Режим подключения';
	@override String get vpn => 'VPN';
	@override String get proxy => 'Прокси';
	@override String get systemProxy => 'Системный прокси';
}

// Path: proxy.warning
class _Translations$proxy$warning$ru extends Translations$proxy$warning$en {
	_Translations$proxy$warning$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get blockWithoutVpn => 'Включено «Блокировать соединения без VPN»';
	@override String get killSwitch => 'Kill switch блокирует прокси';
}

// Path: proxy.port
class _Translations$proxy$port$ru extends Translations$proxy$port$en {
	_Translations$proxy$port$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get inUse => 'Порт занят другим приложением';
	@override String get range => 'От 1024 до 65535';
}

// Path: proxy.disableAuth
class _Translations$proxy$disableAuth$ru extends Translations$proxy$disableAuth$en {
	_Translations$proxy$disableAuth$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Выключить авторизацию?';
	@override String get body => 'Любое приложение на этом устройстве сможет использовать прокси.';
}

// Path: onboarding.addServers
class _Translations$onboarding$addServers$ru extends Translations$onboarding$addServers$en {
	_Translations$onboarding$addServers$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Добавление серверов';
	@override String get pasteLink => 'Вставить ссылку или конфиг';
	@override String get scanDescription => 'От провайдера или с другого устройства';
}

// Path: onboarding.homeStyle
class _Translations$onboarding$homeStyle$ru extends Translations$onboarding$homeStyle$en {
	_Translations$onboarding$homeStyle$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get captionButton => 'Крупная кнопка подключения';
	@override String get captionList => 'Серверы на главной';
	@override String get captionTable => 'Серверы в таблице';
}

// Path: onboarding.mode
class _Translations$onboarding$mode$ru extends Translations$onboarding$mode$en {
	_Translations$onboarding$mode$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Режим настроек';
	@override String get standard => 'Стандартный';
	@override String get standardDescription => 'Подключение и выбор серверов';
	@override String get advanced => 'Расширенный';
}

// Path: onboarding.vpnDisclosure
class _Translations$onboarding$vpnDisclosure$ru extends Translations$onboarding$vpnDisclosure$en {
	_Translations$onboarding$vpnDisclosure$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'VPN-подключение';
	@override String get line => '${_root.appName} подключается через службу VPN Android.';
	@override String get routeTitle => 'Трафик идёт через выбранный сервер';
	@override String get routeDescription => 'Какой именно — решают правила маршрутизации.';
	@override String get telemetryTitle => 'Без телеметрии';
	@override String get telemetryDescription => 'Приложение ничего о вас не передаёт. Трафик виден тому, кто управляет сервером.';
	@override String get next => 'Далее Android попросит разрешить подключение.';
	@override String get killSwitchLine => '${_root.appName} подключается через службу VPN Android. Kill switch работает только для приложений, которым она разрешена.';
	@override String get killSwitchNext => 'Далее Android попросит разрешить подключение, затем откроются настройки VPN.';
}

// Path: onboarding.notifications
class _Translations$onboarding$notifications$ru extends Translations$onboarding$notifications$en {
	_Translations$onboarding$notifications$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Уведомления';
	@override String get line => 'Состояние подключения, объявления и обновления приложения.';
	@override String get next => 'Далее Android попросит разрешить уведомления.';
	@override String get dontAskAgain => 'Больше не спрашивать';
}

// Path: appUpdate.opens
class _Translations$appUpdate$opens$ru extends Translations$appUpdate$opens$en {
	_Translations$appUpdate$opens$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get play => 'Откроется Google Play.';
	@override String get release => 'Откроется релиз на GitHub.';
	@override String download({required Object size}) => 'Скачает ${size} МБ, затем Android предложит установить.';
}

// Path: appUpdate.failed
class _Translations$appUpdate$failed$ru extends Translations$appUpdate$failed$en {
	_Translations$appUpdate$failed$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get network => 'Нет соединения. Загрузка прервана.';
	@override String get damaged => 'Файл повреждён и удалён.';
	@override String get refused => 'Android не установил обновление.';
}

// Path: appUpdate.allow
class _Translations$appUpdate$allow$ru extends Translations$appUpdate$allow$en {
	_Translations$appUpdate$allow$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Разрешить установку из ${_root.appName}';
	@override String get line => 'Android спросит один раз. Включите «Разрешить установку из этого источника» и вернитесь.';
}

// Path: appUpdate.tvAllow
class _Translations$appUpdate$tvAllow$ru extends Translations$appUpdate$tvAllow$en {
	_Translations$appUpdate$tvAllow$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get line => 'Android устанавливает обновления только из разрешённых приложений.';
	@override String get steps => 'Откройте настройки, включите ${_root.appName} и нажмите «Назад».';
	@override String get where => 'Если настройки не открываются';
	@override String get path => 'Настройки › Настройки устройства › Безопасность и ограничения › Неизвестные источники';
}

// Path: subscription.noServers.letThrough
class _Translations$subscription$noServers$letThrough$ru extends Translations$subscription$noServers$letThrough$en {
	_Translations$subscription$noServers$letThrough$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get notLetThrough => 'Kill switch не пропустил загрузку';
	@override String get interrupted => 'Загрузка прервана';
}

// Path: settings.hwid.change
class _Translations$settings$hwid$change$ru extends Translations$settings$hwid$change$en {
	_Translations$settings$hwid$change$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Сменить HWID';
	@override late final _Translations$settings$hwid$change$confirm$ru confirm = _Translations$settings$hwid$change$confirm$ru._(_root);
}

// Path: settings.hwid.turnOff
class _Translations$settings$hwid$turnOff$ru extends Translations$settings$hwid$turnOff$en {
	_Translations$settings$hwid$turnOff$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Выключить передачу HWID?';
	@override String get body => 'Провайдеры с лимитом устройств пришлют уведомление вместо серверов.';
}

// Path: settings.routing.catchAll
class _Translations$settings$routing$catchAll$ru extends Translations$settings$routing$catchAll$en {
	_Translations$settings$routing$catchAll$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'По умолчанию';
	@override String get description => 'Куда идёт трафик, если ни одно правило не подошло';
}

// Path: settings.routing.invalid
class _Translations$settings$routing$invalid$ru extends Translations$settings$routing$invalid$en {
	_Translations$settings$routing$invalid$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get geosite => 'Категория не найдена в файле geosite';
	@override String get geoip => 'Страна не найдена в файле geoip';
	@override String get comma => 'Не должно содержать символы: ,';
	@override String get regexpSpace => 'Рядом с запятой не может быть пробела';
	@override String get other => 'Это правило нельзя применить';
	@override String get domain => 'Неверный домен';
	@override String get ipAddress => 'Неверный IP-адрес';
	@override String get dnsServer => 'Неверный адрес DNS-сервера';
}

// Path: settings.routing.ruleKind
class _Translations$settings$routing$ruleKind$ru extends Translations$settings$routing$ruleKind$en {
	_Translations$settings$routing$ruleKind$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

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
class _Translations$settings$routing$ruleOutcome$ru extends Translations$settings$routing$ruleOutcome$en {
	_Translations$settings$routing$ruleOutcome$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get proxy => 'proxy';
	@override String get direct => 'direct';
	@override String get reject => 'reject';
	@override String get route => 'Сервер';
}

// Path: settings.routing.appPicker
class _Translations$settings$routing$appPicker$ru extends Translations$settings$routing$appPicker$en {
	_Translations$settings$routing$appPicker$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get search => 'Поиск';
	@override String get hideSystemApps => 'Скрыть системные приложения';
	@override String get installed => 'Установленные';
	@override String get running => 'Запущенные';
	@override String useName({required Object name}) => 'Использовать ${name}';
	@override String get empty => 'Приложения не найдены';
	@override String get unsupported => 'Выбор приложений недоступен на этом устройстве';
	@override String get loadFailed => 'Не удалось загрузить установленные приложения';
}

// Path: settings.routing.textView
class _Translations$settings$routing$textView$ru extends Translations$settings$routing$textView$en {
	_Translations$settings$routing$textView$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get block => 'block';
	@override String unknownType({required Object line}) => '«${line}» — неизвестный тип правила';
	@override String unknownAction({required Object line}) => '«${line}» — неизвестное действие';
	@override String malformed({required Object line}) => '«${line}» — недопустимое правило';
	@override String appCannotBlock({required Object line}) => '«${line}» — правило для приложения, которое не может блокировать трафик';
}

// Path: settings.routing.geo
class _Translations$settings$routing$geo$ru extends Translations$settings$routing$geo$en {
	_Translations$settings$routing$geo$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get geoip => 'Geoip.dat';
	@override String get geosite => 'Geosite.dat';
	@override String updated({required Object date}) => 'Обновлено ${date}';
	@override String get never => 'Ещё не загружено';
	@override String get downloading => 'Загрузка…';
	@override String get title => 'Geo-файлы';
	@override String progress({required Object done, required Object total}) => '${done} МБ / ${total} МБ';
}

// Path: settings.routing.viewMode
class _Translations$settings$routing$viewMode$ru extends Translations$settings$routing$viewMode$en {
	_Translations$settings$routing$viewMode$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get table => 'Таблица';
	@override String get text => 'Текст';
}

// Path: settings.routing.scope
class _Translations$settings$routing$scope$ru extends Translations$settings$routing$scope$en {
	_Translations$settings$routing$scope$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String provider({required Object provider}) => 'Серверы ${provider}';
	@override String get all => 'Все серверы';
	@override String get selected => 'Выбранные серверы';
	@override String get none => 'Нет серверов';
	@override String get appliesToNone => 'Не применяется ни к одному серверу';
}

// Path: settings.routing.fakeIp
class _Translations$settings$routing$fakeIp$ru extends Translations$settings$routing$fakeIp$en {
	_Translations$settings$routing$fakeIp$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Включить FakeIp';
	@override String get description => 'Показывает домены в инспекторе маршрутов';
	@override String get dnsLeak => 'Утечка DNS: интернет-провайдер увидит сайты выбранных программ';
}

// Path: settings.routing.dns
class _Translations$settings$routing$dns$ru extends Translations$settings$routing$dns$en {
	_Translations$settings$routing$dns$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'DNS';
	@override String get servers => 'DNS через VPN';
	@override String get directServers => 'DNS в обход VPN';
	@override String get dotNote => 'DoT: только Mihomo';
	@override late final _Translations$settings$routing$dns$hosts$ru hosts = _Translations$settings$routing$dns$hosts$ru._(_root);
}

// Path: settings.routing.domainStrategy
class _Translations$settings$routing$domainStrategy$ru extends Translations$settings$routing$domainStrategy$en {
	_Translations$settings$routing$domainStrategy$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get label => 'Стратегия доменов';
	@override String get engineNote => 'Только Xray-Core';
	@override String get warning => 'IpIfNonMatch и IpOnDemand могут вызвать утечку DNS';
	@override String get asis => 'AsIs';
	@override String get ifNonMatch => 'IpIfNonMatch';
	@override String get onDemand => 'IpOnDemand';
}

// Path: settings.routing.dnsServer
class _Translations$settings$routing$dnsServer$ru extends Translations$settings$routing$dnsServer$en {
	_Translations$settings$routing$dnsServer$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'DNS-сервер';
	@override String get automatic => 'Автоматически';
	@override String get provider => 'Провайдер';
	@override String get custom => 'Свой';
	@override String get notSetByProvider => 'Не задан провайдером';
	@override late final _Translations$settings$routing$dnsServer$outOfForce$ru outOfForce = _Translations$settings$routing$dnsServer$outOfForce$ru._(_root);
}

// Path: settings.routing.group
class _Translations$settings$routing$group$ru extends Translations$settings$routing$group$en {
	_Translations$settings$routing$group$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get kNew => 'Новая группа';
	@override String get rename => 'Переименовать';
	@override String get export => 'Экспорт';
	@override String get delete => 'Удалить';
	@override String deleteTitle({required Object name}) => 'Удалить «${name}»?';
	@override String get deleteBody => 'Её правила удаляются вместе с ней.';
	@override String get providerReset => 'Изменения сбрасываются при обновлении подписки';
	@override String exportWithout({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		one: 'Экспортировать без ${n} правила?',
		few: 'Экспортировать без ${n} правил?',
		many: 'Экспортировать без ${n} правил?',
		other: 'Экспортировать без ${n} правила?',
	);
	@override String get notInFile => 'В файле не будет правил на серверы, Авто и цепочки';
}

// Path: settings.routing.newGroup
class _Translations$settings$routing$newGroup$ru extends Translations$settings$routing$newGroup$en {
	_Translations$settings$routing$newGroup$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get name => 'Название';
	@override String get rules => 'Правила';
	@override String get empty => 'Пустая';
	@override String get fromGroup => 'Копировать правила из другой группы';
	@override String get fromFile => 'Импорт из файла';
	@override String get fromLink => 'Импорт по ссылке';
	@override String get create => 'Создать';
	@override String get createdOff => 'Группа будет выключена';
}

// Path: settings.routing.profile
class _Translations$settings$routing$profile$ru extends Translations$settings$routing$profile$en {
	_Translations$settings$routing$profile$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String leftOut({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		zero: 'Исключено ${n} записей',
		one: 'Исключена ${n} запись',
		few: 'Исключено ${n} записи',
		many: 'Исключено ${n} записей',
		other: 'Исключено ${n} записи',
	);
}

// Path: settings.routing.preview
class _Translations$settings$routing$preview$ru extends Translations$settings$routing$preview$en {
	_Translations$settings$routing$preview$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get action => 'Что применяется к серверу';
	@override String get title => 'Что применяется';
	@override String get groups => 'Группы';
	@override String from({required Object group}) => 'Из группы ${group}';
	@override String get throughVpn => 'Через VPN';
	@override String get bypassVpn => 'В обход VPN';
	@override String get block => 'Блокировка';
	@override String get direct => 'Напрямую';
	@override String get proxy => 'Прокси';
	@override String get everythingElse => 'Всё остальное';
}

// Path: settings.routing.mode
class _Translations$settings$routing$mode$ru extends Translations$settings$routing$mode$en {
	_Translations$settings$routing$mode$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Режим маршрутизации';
	@override String get proxy => 'Всё через VPN';
	@override String get direct => 'Только выбранное';
}

// Path: settings.routing.list
class _Translations$settings$routing$list$ru extends Translations$settings$routing$list$en {
	_Translations$settings$routing$list$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get bypass => 'В обход VPN';
	@override String get through => 'Через VPN';
	@override String get block => 'Блокировка';
}

// Path: settings.routing.outcome
class _Translations$settings$routing$outcome$ru extends Translations$settings$routing$outcome$en {
	_Translations$settings$routing$outcome$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get direct => 'Напрямую';
	@override String get proxy => 'Прокси';
	@override String get block => 'Блокировка';
}

// Path: settings.routing.route
class _Translations$settings$routing$route$ru extends Translations$settings$routing$route$en {
	_Translations$settings$routing$route$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Маршрут';
	@override String get server => 'Сервер';
	@override String get chain => 'Цепочка';
	@override String get discardChain => 'Цепочка не сохранится.';
	@override String get chooseServer => 'Выберите сервер';
	@override String get choose => 'Выбрать';
	@override String get addServer => 'Добавить сервер';
	@override String get inChain => 'Уже в цепочке';
	@override String get exitNote => 'Трафик идёт через серверы по порядку и выходит через последний';
	@override String group({required Object provider}) => 'Авто: ${provider}';
	@override late final _Translations$settings$routing$route$missing$ru missing = _Translations$settings$routing$route$missing$ru._(_root);
}

// Path: settings.routing.entryKind
class _Translations$settings$routing$entryKind$ru extends Translations$settings$routing$entryKind$en {
	_Translations$settings$routing$entryKind$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get site => 'Сайт';
	@override String get app => 'Приложение';
	@override String get country => 'Страна';
	@override String get ip => 'IP-адрес';
}

// Path: settings.routing.entryStatus
class _Translations$settings$routing$entryStatus$ru extends Translations$settings$routing$entryStatus$en {
	_Translations$settings$routing$entryStatus$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get ipOnly => 'Только IP';
	@override String overrides({required Object provider}) => 'Заменяет правило ${provider}';
	@override String progress({required Object done, required Object total}) => '${done} / ${total} МБ';
}

// Path: settings.routing.entryLeftOut
class _Translations$settings$routing$entryLeftOut$ru extends Translations$settings$routing$entryLeftOut$en {
	_Translations$settings$routing$entryLeftOut$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get android => 'Не поддерживается на Android';
	@override String get proxy => 'Не поддерживается в режиме прокси';
	@override String engine({required Object engine}) => 'Не поддерживается в ${engine}';
	@override String chainEngine({required Object engine}) => 'Цепочка не поддерживается в ${engine}';
	@override String get geoMissing => 'Нет geo-файла';
}

// Path: settings.routing.outOfForce
class _Translations$settings$routing$outOfForce$ru extends Translations$settings$routing$outOfForce$en {
	_Translations$settings$routing$outOfForce$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get everyProviderAuto => 'Не действуют под общим Авто';
	@override String get chosenServers => 'Не действуют для выбранных серверов';
	@override String get providerAuto => 'Авто этого провайдера';
}

// Path: settings.routing.wizard
class _Translations$settings$routing$wizard$ru extends Translations$settings$routing$wizard$en {
	_Translations$settings$routing$wizard$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String step({required Object step, required Object steps}) => 'Шаг ${step} из ${steps}';
	@override String get domain => 'Домен';
	@override String get ipRange => 'IP-адрес или диапазон';
	@override String get appsNotBlocked => 'Приложения нельзя блокировать';
	@override String addCount({required Object count}) => 'Добавить ${count}';
	@override String get browse => 'Обзор…';
	@override String get ruleType => 'Тип правила';
	@override late final _Translations$settings$routing$wizard$movesHere$ru movesHere = _Translations$settings$routing$wizard$movesHere$ru._(_root);
}

// Path: settings.routing.form
class _Translations$settings$routing$form$ru extends Translations$settings$routing$form$en {
	_Translations$settings$routing$form$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get type => 'Тип';
	@override String get value => 'Значение';
	@override String get action => 'Действие';
	@override String get editTitle => 'Изменить правило';
}

// Path: settings.routing.filter
class _Translations$settings$routing$filter$ru extends Translations$settings$routing$filter$en {
	_Translations$settings$routing$filter$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get all => 'Все';
	@override String get errors => 'Ошибки';
	@override String get unsupported => 'Не поддерживаются';
}

// Path: settings.autostart.vpnAccess
class _Translations$settings$autostart$vpnAccess$ru extends Translations$settings$autostart$vpnAccess$en {
	_Translations$settings$autostart$vpnAccess$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Доступ к VPN';
	@override String get allowed => 'Разрешён';
	@override String get notAllowed => 'Не разрешён';
}

// Path: settings.autostart.batteryUsage
class _Translations$settings$autostart$batteryUsage$ru extends Translations$settings$autostart$batteryUsage$en {
	_Translations$settings$autostart$batteryUsage$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Использование батареи';
	@override String get unrestricted => 'Без ограничений';
	@override String get optimized => 'С оптимизацией';
	@override String get restricted => 'Ограничено';
}

// Path: settings.mimic.confirm
class _Translations$settings$mimic$confirm$ru extends Translations$settings$mimic$confirm$en {
	_Translations$settings$mimic$confirm$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String title({required Object identity}) => 'Переключить на ${identity}?';
	@override String get body => 'Приложение закроется. VPN продолжит работать.';
	@override String get action => 'Переключить';
	@override String get proxyBody => 'Приложение закроется. Прокси продолжит работать.';
	@override String get offBody => 'Приложение закроется.';
	@override String disclosure({required Object status}) => '${status} Android по-прежнему показывает ${_root.appName} в уведомлениях и списке приложений.';
}

// Path: settings.about.licences
class _Translations$settings$about$licences$ru extends Translations$settings$about$licences$en {
	_Translations$settings$about$licences$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Лицензии открытого ПО';
	@override String get backLabel => 'Лицензии';
	@override String get note => 'Приложение в целом распространяется по лицензии GPL-3.0';
	@override String get sourceCode => 'Исходный код';
	@override String get goModules => 'Модули Go';
	@override late final _Translations$settings$about$licences$groups$ru groups = _Translations$settings$about$licences$groups$ru._(_root);
}

// Path: settings.about.update
class _Translations$settings$about$update$ru extends Translations$settings$about$update$en {
	_Translations$settings$about$update$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get checkNow => 'Проверить';
	@override String get check => 'Проверить обновления';
	@override String get upToDate => 'Обновлений нет';
	@override String get checking => 'Проверка…';
	@override String available({required Object version}) => 'Доступна версия ${version}';
	@override String securityFix({required Object version}) => '${version} исправляет уязвимость';
	@override String get whatsNew => 'Что нового';
	@override String get failed => 'GitHub недоступен';
	@override String get off => 'Автопроверка выключена';
}

// Path: settings.killSwitch.confirm
class _Translations$settings$killSwitch$confirm$ru extends Translations$settings$killSwitch$confirm$en {
	_Translations$settings$killSwitch$confirm$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Включить kill switch?';
	@override String get body => 'Приложения выходят в интернет только через VPN, даже после отключения или перезагрузки. ${_root.appName} также запускается при входе в систему. Если приложение не открылось, найдите в меню «Пуск» Kill switch.';
	@override String get action => 'Включить';
}

// Path: settings.killSwitch.launchOff
class _Translations$settings$killSwitch$launchOff$ru extends Translations$settings$killSwitch$launchOff$en {
	_Translations$settings$killSwitch$launchOff$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kill switch останется включён после перезапуска';
}

// Path: settings.killSwitch.keep
class _Translations$settings$killSwitch$keep$ru extends Translations$settings$killSwitch$keep$en {
	_Translations$settings$killSwitch$keep$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Оставить kill switch включённым?';
	@override String body({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		one: 'Выключится через ${n} секунду, если не оставить.',
		few: 'Выключится через ${n} секунды, если не оставить.',
		many: 'Выключится через ${n} секунд, если не оставить.',
		other: 'Выключится через ${n} секунды, если не оставить.',
	);
	@override String get turnOff => 'Выключить';
	@override String get keep => 'Оставить';
}

// Path: notificationCentre.kind.version
class _Translations$notificationCentre$kind$version$ru extends Translations$notificationCentre$kind$version$en {
	_Translations$notificationCentre$kind$version$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Новая версия';
	@override String text({required Object version}) => 'Доступна версия ${_root.appName} ${version}';
}

// Path: notificationCentre.kind.security
class _Translations$notificationCentre$kind$security$ru extends Translations$notificationCentre$kind$security$en {
	_Translations$notificationCentre$kind$security$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Обновление безопасности';
	@override String text({required Object version}) => '${_root.appName} ${version} исправляет уязвимость';
}

// Path: notificationCentre.kind.refused
class _Translations$notificationCentre$kind$refused$ru extends Translations$notificationCentre$kind$refused$en {
	_Translations$notificationCentre$kind$refused$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get text => 'Не удалось обновить подписку';
	@override String code({required Object code}) => 'HTTP ${code}';
}

// Path: settings.hwid.change.confirm
class _Translations$settings$hwid$change$confirm$ru extends Translations$settings$hwid$change$confirm$en {
	_Translations$settings$hwid$change$confirm$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Сменить HWID?';
	@override String get body => 'Провайдеры засчитают ещё одно устройство; если лимит исчерпан, удалите у провайдера старое, чтобы получать серверы.';
	@override String get action => 'Сменить';
}

// Path: settings.routing.dns.hosts
class _Translations$settings$routing$dns$hosts$ru extends Translations$settings$routing$dns$hosts$en {
	_Translations$settings$routing$dns$hosts$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Свои DNS-записи';
	@override String get add => 'Добавить запись';
	@override String get removed => 'Запись удалена';
}

// Path: settings.routing.dnsServer.outOfForce
class _Translations$settings$routing$dnsServer$outOfForce$ru extends Translations$settings$routing$dnsServer$outOfForce$en {
	_Translations$settings$routing$dnsServer$outOfForce$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get everyProviderAuto => 'Не действует под общим Авто';
	@override String get chosenServers => 'Не действует для выбранных серверов';
	@override String get instead => 'Вместо провайдера';
}

// Path: settings.routing.route.missing
class _Translations$settings$routing$route$missing$ru extends Translations$settings$routing$route$missing$en {
	_Translations$settings$routing$route$missing$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get server => 'Сервер не найден, трафик заблокирован';
	@override String get chain => 'Сервер цепочки не найден, трафик заблокирован';
}

// Path: settings.routing.wizard.movesHere
class _Translations$settings$routing$wizard$movesHere$ru extends Translations$settings$routing$wizard$movesHere$en {
	_Translations$settings$routing$wizard$movesHere$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get bypass => 'Перенесётся из «В обход VPN»';
	@override String get through => 'Перенесётся из «Через VPN»';
	@override String get block => 'Перенесётся из «Блокировка»';
}

// Path: settings.about.licences.groups
class _Translations$settings$about$licences$groups$ru extends Translations$settings$about$licences$groups$en {
	_Translations$settings$about$licences$groups$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get app => 'Приложение';
	@override String get core => 'Ядро и движки';
	@override String get fonts => 'Шрифты и значки';
	@override String get packages => 'Пакеты Flutter';
}

/// The flat map containing all translations for locale <ru>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsRu {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'appName' => 'Glitch',
			'navigation.home' => 'Главная',
			'navigation.info' => 'Инфо',
			'navigation.settings' => 'Настройки',
			'common.cancel' => 'Отмена',
			'common.add' => 'Добавить',
			'common.edit' => 'Изменить',
			'common.done' => 'Готово',
			'common.save' => 'Сохранить',
			'common.delete' => 'Удалить',
			'common.undo' => 'Отменить',
			'common.refresh' => 'Обновить',
			'common.search' => 'Поиск',
			'common.fold' => 'Свернуть',
			'common.unfold' => 'Развернуть',
			'common.skip' => 'Пропустить',
			'common.next' => 'Далее',
			'common.back' => 'Назад',
			'common.kContinue' => 'Продолжить',
			'common.notNow' => 'Не сейчас',
			'common.scanWithPhone' => 'Наведите камеру телефона',
			'common.close' => 'Закрыть',
			'common.show' => 'Показать',
			'common.noInternet' => 'Нет интернета',
			'connect.connect' => 'ПОДКЛЮЧИТЬ',
			'connect.disconnect' => 'ОТКЛЮЧИТЬ',
			'connect.error' => 'ПОВТОРИТЬ',
			'connectFailure.nothingSelected' => 'Не к чему подключаться',
			'connectFailure.permissionDenied' => 'Нет разрешения на VPN',
			'connectFailure.selectionNotSaved' => 'Не удалось сохранить выбор, и он пропадёт при следующем запуске',
			'connectFailure.coreConflict' => 'Активен другой VPN',
			'connectFailure.tunnelLost' => 'VPN отключён системой',
			'connectFailure.other' => 'VPN не запустился',
			'connectFailure.couldNotSwitch' => ({required Object server}) => 'Не удалось переключиться. Работает прежний сервер: ${server}.',
			'connectFailure.changeNotApplied' => 'Не удалось применить изменение',
			'connectFailure.switchUnconfirmed' => 'Не удалось подтвердить смену сервера',
			'connectFailure.portInUse' => ({required Object port}) => 'Порт ${port} занят',
			'connectFailure.notEnoughStorage' => 'Недостаточно места',
			'connectFailure.systemProxyRefused' => 'Windows отклонила системный прокси',
			'connectFailure.serverNotSupported' => 'Сервер не поддерживается',
			'connectFailure.notSupportedInEngine' => ({required Object engine}) => 'Не поддерживается в ${engine}',
			'connectFailure.serviceNotRunning' => 'Служба VPN не запущена',
			'connectFailure.alwaysOnElsewhere' => 'Постоянная VPN: другое приложение',
			'connectFailure.alwaysOnBlocksProxy' => 'Постоянная VPN блокирует прокси',
			'connectFailure.appAlreadyRunning' => '${_root.appName} уже запущен',
			'connectFailure.invalidRule' => 'Ошибка в правиле',
			'connectionInfo.title' => 'Сведения о подключении',
			'connectionInfo.provider' => 'Провайдер',
			'connectionInfo.serverName' => 'Имя сервера',
			'connectionInfo.country' => 'Страна',
			'connectionInfo.protocol' => 'Протокол',
			'connectionInfo.ipv4' => 'IPv4',
			'connectionInfo.ipv6' => 'IPv6',
			'connectionInfo.address.pending' => 'Ещё не получен',
			'connectionInfo.address.disabled' => 'Отключено для этого сеанса',
			'connectionInfo.address.failed' => 'Не удалось определить',
			'connectionInfo.address.absent' => 'Недоступно',
			'connectionInfo.downloaded' => 'Загружено',
			'connectionInfo.uploaded' => 'Отправлено',
			'connectionInfo.duration' => 'Длительность',
			'connectionInfo.notSelected' => 'Сервер не выбран',
			'connectionInfo.live.balancing' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, zero: 'Балансировка по ${n} серверам', one: 'Балансировка по ${n} серверу', few: 'Балансировка по ${n} серверам', many: 'Балансировка по ${n} серверам', other: 'Балансировка по ${n} серверам', ), 
			'connectionInfo.state.connected' => 'Подключено',
			'connectionInfo.state.connecting' => 'Подключение',
			'connectionInfo.state.tunnelGone' => 'VPN не работает, подключение',
			'connectionInfo.state.reconnecting' => 'Переподключение',
			'connectionInfo.state.disconnecting' => 'Отключение',
			'connectionInfo.state.disconnected' => 'Отключено',
			'connectionInfo.state.error' => 'Ошибка',
			'logs.title' => 'Логи',
			'logs.level' => 'Уровень',
			'logs.levelHead' => 'Level',
			'logs.levels.off' => 'Выкл',
			'logs.levels.errors' => 'Error',
			'logs.levels.info' => 'Info',
			'logs.levels.debug' => 'Debug',
			'logs.search' => 'Поиск по логам',
			'inspector.title' => 'Инспектор маршрутов',
			'inspector.search' => 'Поиск по хостам',
			'inspector.networkHead' => 'Сеть',
			'inspector.hostHead' => 'Хост',
			'inspector.startRecording' => 'Начать запись',
			'inspector.stopRecording' => 'Остановить',
			'inspector.timeLeft' => ({required Object time}) => 'Осталось ${time}',
			'inspector.nothingRecorded' => 'Ничего не записано',
			'inspector.noRoutes' => 'Нет маршрутов',
			'inspector.routes' => 'Маршруты',
			'inspector.routeCount' => ({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, zero: '${count} маршрутов', one: '${count} маршрут', few: '${count} маршрута', many: '${count} маршрутов', other: '${count} маршрута', ), 
			'stream.pause' => 'Пауза',
			'stream.resume' => 'Продолжить',
			'stream.clear' => 'Очистить',
			'shareSheet.hideAppNames' => 'Скрыть имена приложений',
			'shareSheet.copy' => 'Копировать',
			'record.time' => 'Время',
			'record.level' => 'Уровень',
			'record.component' => 'Компонент',
			'record.message' => 'Сообщение',
			'record.network' => 'Сеть',
			'record.source' => 'Источник',
			'record.inbound' => 'Inbound',
			'record.outbound' => 'Outbound',
			'record.rule' => 'Правило',
			'record.port' => 'Порт',
			'record.engine' => 'Движок',
			'record.copyJson' => 'Копировать JSON',
			'record.notReported' => ({required Object engine}) => '${engine} не сообщает',
			'home.exit.title' => 'Выйти из ${_root.appName}?',
			'home.exit.body' => 'VPN остаётся включённым.',
			'home.exit.verb' => 'Выйти',
			'home.balancer' => 'Балансировщик',
			'home.updated' => ({required Object date}) => 'Обновлено: ${date}',
			'home.empty.title' => 'Нет серверов',
			'home.empty.description' => 'Добавьте вашу подписку на VPN или свою конфигурацию',
			'home.empty.action' => 'Добавить конфигурацию',
			'home.delete' => 'Удалить',
			'home.confirmDelete.providerTitle' => 'Удалить провайдера?',
			'home.confirmDelete.providerBody' => 'Его серверы и группа маршрутизации тоже удаляются.',
			'home.confirmDelete.providerInUseBody' => 'VPN отключится. Серверы и правила провайдера будут удалены',
			'home.confirmDelete.serverInUseBody' => 'VPN отключится',
			'home.confirmDelete.providerInUseKillSwitchBody' => 'VPN отключится, Kill switch заблокирует интернет. Серверы и правила провайдера будут удалены',
			'home.confirmDelete.serverInUseKillSwitchBody' => 'VPN отключится, Kill switch заблокирует интернет',
			'home.confirmDelete.providerInUseProxyBody' => 'Прокси отключится. Серверы и правила провайдера будут удалены',
			'home.confirmDelete.serverInUseProxyBody' => 'Прокси отключится',
			'home.confirmDelete.serverTitle' => 'Удалить сервер?',
			'home.rename' => 'Переименовать',
			'home.deleteServer.message' => 'Сервер удалён',
			'home.deleteServer.undo' => 'Отменить',
			'home.status.notConnected' => 'Не подключено',
			'home.status.noServer' => 'Нет сервера',
			'home.status.collecting' => 'Сбор информации',
			'home.status.switching' => 'Переключение',
			'home.status.switchingTo' => ({required Object server}) => 'Переключение на ${server}',
			'home.status.waitingForNetwork' => 'Ожидание сети',
			'home.killSwitchHolds' => 'Kill switch блокирует интернет',
			'home.action.changeServer' => 'Другой сервер',
			'home.action.changePort' => 'Сменить порт',
			'home.action.vpnMode' => 'Режим VPN',
			'home.action.proxyMode' => 'Режим прокси',
			'home.action.connect' => 'Подключить',
			'addConfig.title' => 'Добавление конфигурации',
			'addConfig.titleShort' => 'Добавление',
			'addConfig.submit' => 'Добавить',
			'addConfig.added' => ({required Object count}) => 'Добавлено: ${count}',
			'addConfig.duplicates' => ({required Object count}) => 'Уже в группе: ${count}',
			'addConfig.rejected' => ({required Object count}) => 'Не удалось разобрать: ${count}',
			'addConfig.unstored' => ({required Object count}) => 'Не удалось сохранить: ${count}',
			'addConfig.unsupportedFormat' => 'формат не поддерживается',
			'addConfig.rejectedEntry' => ({required Object entry, required Object reason}) => '${entry}: ${reason}',
			'addConfig.addedTitle' => 'Подписка добавлена',
			'addConfig.fieldPlaceholder' => 'Вставьте конфиг или ссылку подписки',
			'addConfig.tvReceiveFromPhone' => 'Получить с телефона или компьютера',
			'addConfig.tvReceiveTitle' => 'Получить с другого устройства',
			'addConfig.tvTypeLink' => 'Ввести ссылку',
			'addConfig.tvImportFromFile' => 'Импорт из файла',
			'addConfig.tvFileUnreadable' => 'Не удалось прочитать файл',
			'addConfig.tvFieldPlaceholder' => 'Конфиг или ссылка подписки',
			'addConfig.insecureLink' => 'небезопасная http-ссылка',
			'addConfig.localLink' => 'ссылка на локальный адрес',
			'addConfig.fetching' => 'Загрузка серверов…',
			'addConfig.subscriptionKind' => 'Подписка',
			'addConfig.valid' => 'корректна',
			'addConfig.done' => 'Готово',
			'addConfig.camera.off' => 'Доступ к камере выключен',
			'addConfig.camera.allow' => 'Разрешить доступ',
			'addConfig.camera.unavailable' => 'Камера недоступна',
			'addConfig.formats.toggle' => 'Поддерживаемые форматы',
			'addConfig.formats.deepLinks' => 'Deep links',
			'addConfig.formats.serverLinks' => 'Ссылки на серверы',
			'addConfig.formats.configFiles' => 'Файлы конфигурации',
			'addConfig.formats.docs' => ({required Object host}) => 'Подробнее на ${host}',
			'addConfig.facts.servers' => 'Серверы',
			'addConfig.facts.trafficLimit' => 'Лимит трафика',
			'addConfig.facts.trafficReset' => 'Лимит обновится',
			'addConfig.facts.expires' => 'Истекает',
			'addConfig.failure.serverUnavailable' => ({required Object status}) => 'Сервер недоступен (${status})',
			'addConfig.failure.tooManyRequests' => ({required Object status}) => 'Слишком много запросов (${status})',
			'addConfig.failure.timeout' => 'Превышено время ожидания',
			'addConfig.failure.tls' => 'Сбой TLS-рукопожатия',
			'addConfig.failure.notFound' => ({required Object status}) => 'Не найдено (${status})',
			'addConfig.failure.rejected' => ({required Object status}) => 'Отклонено провайдером (${status})',
			'addConfig.failure.other' => 'Не удалось загрузить',
			'addConfig.exit.title' => 'Прервать добавление?',
			'addConfig.exit.body' => 'Данные не сохранятся.',
			'addConfig.exit.verb' => 'Прервать',
			'addConfig.appLinks' => ({required Object app}) => 'Ссылки ${app} не поддерживаются',
			'addConfig.oneLinkOnly' => 'Допустима одна ссылка',
			'addConfig.noLinkOrConfig' => 'Ссылка или конфиг не найдены',
			'editConfig.title' => 'Изменить конфиг',
			'editConfig.severalServers' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, zero: 'Найдено серверов: ${n}, оставьте один', one: 'Найдено серверов: ${n}, оставьте один', few: 'Найдено серверов: ${n}, оставьте один', many: 'Найдено серверов: ${n}, оставьте один', other: 'Найдено серверов: ${n}, оставьте один', ), 
			'editConfig.duplicate' => 'Уже в «${_root.serverSelection.myOwnServers}»',
			'editConfig.discard.title' => 'Отбросить изменения?',
			'editConfig.discard.body' => 'Сервер сохранит прежний конфиг.',
			'editConfig.discard.verb' => 'Отбросить',
			'configImport.openLosesInput' => 'Открыть ссылку? Введённое пропадёт',
			'configImport.openStopsDiagnostics' => 'Открыть ссылку? Диагностика прервётся',
			'configImport.openDropsPrevious' => 'Открыть ссылку? Прошлая не добавится',
			'configImport.openEndsTvLink' => 'Открыть ссылку? Связь с ТВ прервётся',
			'configImport.openLosesReport' => 'Открыть ссылку? Отчёт пропадёт',
			'configImport.openLosesReceived' => 'Открыть ссылку? Полученная конфигурация пропадёт',
			'configImport.fullAccessAmneziaKey' => 'Ключ AmneziaVPN с полным доступом',
			'configImport.unsupportedScheme' => ({required Object scheme}) => 'Схема «${scheme}» не поддерживается',
			'configImport.notAConfigLink' => 'Это не ссылка на конфигурацию',
			'configImport.malformedLink' => 'Не удалось разобрать ссылку',
			'configImport.missingEndpoint' => 'В ссылке нет адреса сервера',
			'storeFailure.title' => 'Не удалось загрузить сохранённые серверы',
			'storeFailure.keyUnavailable' => 'Хранилище ключей не отвечает',
			'storeFailure.unavailableHere' => 'На этом устройстве нет доступа к сохранённым данным',
			'storeFailure.startOver' => 'Начать заново',
			'storeFailure.windowsPassword' => 'Если пароль Windows сбросили, попробуйте вернуть прежний.',
			'storeFailure.confirm' => 'Начать заново?',
			'storeFailure.loss' => 'С устройства удалятся все данные ${_root.appName}, включая подписки, серверы, правила и настройки.',
			'storeFailure.deleteData' => 'Удалить',
			'storeFailure.unreadable' => 'Не удалось открыть локальную базу данных.',
			'storeFailure.notSaved' => 'Не удалось записать локальную базу данных, поэтому изменение не сохранено.',
			'storeFailure.retry' => 'Повторить',
			'providerGroup.permanent' => ({required Object name}) => '«${name}» нельзя удалить',
			'providerGroup.nameEmpty' => 'Название не может быть пустым',
			'providerGroup.missing' => 'Этой группы больше нет',
			'providerGroup.serverNameEmpty' => 'Имя не может быть пустым',
			'providerGroup.serverMissing' => 'Этого сервера больше нет',
			'providerGroup.serverManaged' => ({required Object name}) => 'Серверами управляет «${name}»',
			'providerGroup.serverConnected' => ({required Object name}) => 'Вы подключены через «${name}». Отключитесь, чтобы удалить сервер',
			'providerGroup.groupConnected' => ({required Object name}) => 'Вы подключены через сервер из «${name}». Отключитесь, чтобы удалить группу',
			'providerGroup.serverGroupMissing' => ({required Object name}) => '«${name}» нельзя вернуть, так как его группы больше нет',
			'providerGroup.serverAlreadyInGroup' => ({required Object name}) => '«${name}» нельзя вернуть, так как эта ссылка снова есть в группе',
			'subscription.updating' => 'Обновление…',
			'subscription.urlInvalid' => 'Это не адрес подписки',
			'subscription.limit' => ({required Object value}) => 'Лимит: ${value}',
			'subscription.limitReached' => ({required Object value}) => 'Лимит (исчерпан): ${value}',
			'subscription.expires' => ({required Object date}) => 'Истекает: ${date}',
			'subscription.expired' => 'Истекла',
			'subscription.insecure' => 'Внимание: провайдер использует http-соединение',
			'subscription.paymentRequired' => 'Требуется оплата. Свяжитесь с провайдером',
			'subscription.updateFailed' => 'Не удалось обновить, повторим попытку',
			'subscription.updateRejected' => 'Провайдер отклонил обновление',
			'subscription.expiresIn.days' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, one: 'Истекает через ${n} день', few: 'Истекает через ${n} дня', many: 'Истекает через ${n} дней', other: 'Истекает через ${n} дня', ), 
			'subscription.expiresIn.hours' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, one: 'Истекает через ${n} час', few: 'Истекает через ${n} часа', many: 'Истекает через ${n} часов', other: 'Истекает через ${n} часа', ), 
			'subscription.expiresIn.minutes' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, one: 'Истекает через ${n} минуту', few: 'Истекает через ${n} минуты', many: 'Истекает через ${n} минут', other: 'Истекает через ${n} минуты', ), 
			'subscription.refill' => ({required Object date}) => 'сброс ${date}',
			'subscription.resetsOn' => ({required Object date}) => 'лимит обновится: ${date}',
			'subscription.updatedAt' => ({required Object date}) => 'Обновлено ${date}',
			'subscription.geoFilesNotDownloaded' => 'Ещё не загружены',
			'subscription.noServers.unreachable' => 'Адрес недоступен',
			'subscription.noServers.hostTimedOut' => ({required Object host}) => '${host}, время ожидания истекло',
			'subscription.noServers.deviceLimit' => 'Лимит устройств исчерпан',
			'subscription.noServers.expired' => 'Подписка истекла',
			'subscription.noServers.trafficUsed' => 'Трафик исчерпан',
			'subscription.noServers.resets' => ({required Object date}) => 'Сброс ${date}',
			'subscription.noServers.noSubscription' => 'По ссылке нет подписки',
			'subscription.noServers.tooLarge' => 'Подписка слишком большая',
			'subscription.noServers.insecureRedirect' => 'Ссылка ведёт на небезопасный http',
			'subscription.noServers.unsupportedFormat' => 'Формат серверов не поддерживается',
			'subscription.noServers.killSwitch' => 'Загрузка заблокирована Kill switch',
			'subscription.noServers.connectOrTurnOff' => 'Подключитесь или выключите Kill switch',
			'subscription.noServers.restartComputer' => 'Перезагрузите компьютер',
			'subscription.noServers.letThrough.notLetThrough' => 'Kill switch не пропустил загрузку',
			'subscription.noServers.letThrough.interrupted' => 'Загрузка прервана',
			'subscription.bypassKillSwitch.update' => ({required Object name}) => 'Обновить «${name}» в обход Kill switch?',
			'subscription.bypassKillSwitch.updateAll' => 'Обновить все подписки в обход Kill switch?',
			'subscription.bypassKillSwitch.add' => 'Добавить подписку в обход Kill switch?',
			'subscription.bypassKillSwitch.request' => ({required Object host}) => 'Запрос к ${host} пойдёт без VPN.',
			'subscription.bypassKillSwitch.requestUnencrypted' => ({required Object host}) => 'Запрос к ${host} пойдёт без VPN и шифрования.',
			'subscription.bypassKillSwitch.requests' => 'Запросы к провайдерам пойдут без VPN.',
			'subscription.bypassKillSwitch.requestsPartlyUnencrypted' => 'Запросы к провайдерам пойдут без VPN, не все с шифрованием.',
			'subscription.bypassKillSwitch.connectToUpdate' => ({required Object request}) => '${request} Чтобы обновить через VPN, сначала подключитесь.',
			'subscription.bypassKillSwitch.connectToLoad' => ({required Object request}) => '${request} Чтобы загрузить через VPN, сначала подключитесь.',
			'subscription.triedAtNext' => ({required Object time, required Object next}) => 'Попытка ${time}, следующая ${next}',
			'subscription.triedAt' => ({required Object time}) => 'Попытка ${time}',
			'subscription.pasteLink' => 'Вставить ссылку',
			'serverSelection.favourites' => 'Избранное',
			'serverSelection.noResults' => 'Серверы не найдены',
			'serverSelection.serverMenu.addFavourite' => 'Добавить в избранное',
			'serverSelection.serverMenu.removeFavourite' => 'Убрать из избранного',
			'serverSelection.serverMenu.checkPing' => 'Замерить пинг',
			'serverSelection.serverMenu.editConfig' => 'Изменить конфиг',
			'serverSelection.update' => 'Обновить',
			'serverSelection.myOwnServers' => 'Мои серверы',
			'serverSelection.chooseProvider' => 'Выбор провайдера',
			'serverSelection.search.all' => 'Поиск по имени, протоколу или стране',
			'serverSelection.search.allServers' => 'Поиск по всем серверам',
			'serverSelection.search.inProvider' => ({required Object provider}) => 'Поиск: ${provider}',
			'serverSelection.auto.title' => 'Авто',
			'serverSelection.auto.chip' => 'Автоматически',
			'serverSelection.auto.allProviders' => 'Все провайдеры',
			'serverSelection.meta.paymentRequired' => 'Требуется оплата',
			'serverSelection.meta.trafficEnded' => 'трафик исчерпан',
			'serverSelection.meta.traffic' => ({required Object used, required Object limit, required Object unit}) => '${used} из ${limit} ${unit}',
			'serverSelection.serverCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, zero: '${n} серверов', one: '${n} сервер', few: '${n} сервера', many: '${n} серверов', other: '${n} сервера', ), 
			'serverSelection.pingAll' => 'Пинг всех',
			'serverSelection.stop' => 'Стоп',
			'serverSelection.stopPing' => ({required Object measured, required Object total}) => 'Остановить пинг, ${measured} из ${total}',
			'serverSelection.updateAll' => 'Обновить все',
			'serverSelection.updateAllFailed' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, zero: 'Не удалось обновить ${n} подписок', one: 'Не удалось обновить ${n} подписку', few: 'Не удалось обновить ${n} подписки', many: 'Не удалось обновить ${n} подписок', other: 'Не удалось обновить ${n} подписки', ), 
			'serverSelection.summary.limitReached' => 'Лимит (исчерпан)',
			'serverSelection.summary.checkPing' => 'Замерить пинг',
			'serverSelection.account' => 'Аккаунт',
			'serverSelection.renew' => 'Продлить',
			'serverSelection.support' => 'Поддержка',
			'serverSelection.details' => 'Подробнее',
			'serverSelection.share' => 'Поделиться',
			'serverSelection.shareRows.server' => 'Сервер',
			'serverSelection.shareRows.link' => 'Ссылка',
			'serverSelection.shareRows.config' => 'Конфиг',
			'serverSelection.change' => 'Сменить',
			'serverSelection.unencrypted' => 'не защищено',
			'serverSelection.tlsUnverified' => 'TLS без проверки',
			'serverSelection.table.server' => 'Сервер',
			'serverSelection.table.ping' => 'Пинг',
			'serverSelection.table.updated' => 'Обновлён',
			'ping.unit' => 'мс',
			'ping.unavailable' => 'н/д',
			'statusBar.subscriptions' => 'Подписки',
			'statusBar.none' => 'пока нет',
			'statusBar.manageAll' => 'Все подписки',
			'statusBar.more' => ({required Object n}) => 'ещё ${n}',
			'statusBar.nothingRunningLow' => 'ничего не заканчивается',
			'duration.hours' => 'ч',
			'url.schemeUnsupported' => 'Поддерживаются только адреса http и https',
			'geo.sourceMissing' => 'Этой базы geo больше нет',
			'geo.prepFailed' => 'Не удалось подготовить базы geo',
			'geo.filesDamaged' => 'Geo-файлы повреждены',
			'geo.sitesBypassVpn' => 'Часть трафика идёт без VPN',
			'geo.sitesBypassProxy' => 'Часть трафика идёт без прокси',
			'geo.refresh.tooLarge' => 'База geo слишком большая для загрузки',
			'geo.refresh.unreachable' => 'Не удалось загрузить базу geo',
			'geo.refresh.unparseable' => 'Загруженный файл не является корректной базой geo',
			'routingRules.groupMissing' => 'Этой группы правил больше нет',
			'routingRules.groupManaged' => ({required Object name}) => 'Правила из «${name}» заменяются при каждом обновлении',
			'routingRules.ruleMissing' => 'Этого правила больше нет',
			'routingRules.valueEmpty' => 'Значение не может быть пустым',
			'routingRules.appCannotReject' => 'Правило для приложения направляет трафик, но не блокирует его',
			'routingRules.entryInvalid' => ({required Object value}) => '«${value}» — правило, которое приложение не может применить',
			'balancer.xrayTitle' => 'Балансировщик Xray',
			'balancer.mihomoTitle' => 'Балансировщик Mihomo',
			'balancer.kDefault' => 'По умолчанию',
			'balancer.leastping' => 'Мин. задержка',
			'balancer.random' => 'Случайно',
			'balancer.roundrobin' => 'По кругу',
			'balancer.urlTest' => 'URL-тест',
			'balancer.fallback' => 'Резервный',
			'balancer.loadBalance' => 'Балансировка',
			'balancer.loadBalanceHash' => 'Балансировка (хеш)',
			'settings.title' => 'Настройки',
			'settings.interfaceSection' => 'Интерфейс',
			'settings.connectionSection' => 'Подключение',
			'settings.announcementsSection' => 'Объявления',
			'settings.reduceMotion.title' => 'Меньше анимации',
			'settings.reduceMotion.description' => 'Логотип и кнопка подключения без анимации',
			'settings.minimizeToTrayOnClose' => 'Сворачивать в трей при закрытии',
			'settings.launchAtSignIn' => 'Запускать при входе в систему',
			'settings.homeStyle.title' => 'Стиль главной',
			'settings.homeStyle.button' => 'Кнопка',
			'settings.homeStyle.list' => 'Список',
			'settings.homeStyle.table' => 'Таблица',
			'settings.connectButton.title' => 'Кнопка подключения',
			'settings.connectButton.glitchDog' => 'Glitch Dog',
			'settings.connectButton.powerComet' => 'Power Comet',
			'settings.advancedSettings.title' => 'Расширенные настройки',
			'settings.advancedSettings.description' => 'Маршрутизация, DNS и подключение полностью',
			'settings.language.title' => 'Язык',
			'settings.language.en' => 'English',
			'settings.language.ru' => 'Русский',
			'settings.language.de' => 'Deutsch',
			'settings.language.es' => 'Español',
			'settings.language.tr' => 'Türkçe',
			'settings.language.zh' => '中文',
			'settings.theme.title' => 'Тема приложения',
			'settings.theme.dark' => 'Тёмная',
			'settings.theme.lightNeutral' => 'Светлая нейтральная',
			'settings.theme.lightRose' => 'Светлая розовая',
			'settings.theme.lightCyan' => 'Светлая бирюзовая',
			'settings.scale.title' => 'Масштаб интерфейса',
			'settings.hwid.title' => 'Передавать HWID провайдерам',
			'settings.hwid.description' => 'Нужен для лимита устройств',
			'settings.hwid.change.title' => 'Сменить HWID',
			'settings.hwid.change.confirm.title' => 'Сменить HWID?',
			'settings.hwid.change.confirm.body' => 'Провайдеры засчитают ещё одно устройство; если лимит исчерпан, удалите у провайдера старое, чтобы получать серверы.',
			'settings.hwid.change.confirm.action' => 'Сменить',
			'settings.hwid.turnOff.title' => 'Выключить передачу HWID?',
			'settings.hwid.turnOff.body' => 'Провайдеры с лимитом устройств пришлют уведомление вместо серверов.',
			'settings.routing.title' => 'Маршрутизация',
			'settings.routing.catchAll.title' => 'По умолчанию',
			'settings.routing.catchAll.description' => 'Куда идёт трафик, если ни одно правило не подошло',
			'settings.routing.userRules' => 'Мои правила',
			'settings.routing.providerRules' => 'Правила провайдеров',
			'settings.routing.rulesLabel' => 'Правила',
			'settings.routing.noRules' => 'Нет правил',
			'settings.routing.noRulesAllDirect' => 'Нет правил, весь трафик напрямую',
			'settings.routing.addRule' => 'Добавить правило',
			'settings.routing.openRule' => 'Открыть правило',
			'settings.routing.invalid.geosite' => 'Категория не найдена в файле geosite',
			'settings.routing.invalid.geoip' => 'Страна не найдена в файле geoip',
			'settings.routing.invalid.comma' => 'Не должно содержать символы: ,',
			'settings.routing.invalid.regexpSpace' => 'Рядом с запятой не может быть пробела',
			'settings.routing.invalid.other' => 'Это правило нельзя применить',
			'settings.routing.invalid.domain' => 'Неверный домен',
			'settings.routing.invalid.ipAddress' => 'Неверный IP-адрес',
			'settings.routing.invalid.dnsServer' => 'Неверный адрес DNS-сервера',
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
			'settings.routing.ruleOutcome.route' => 'Сервер',
			'settings.routing.appPicker.search' => 'Поиск',
			'settings.routing.appPicker.hideSystemApps' => 'Скрыть системные приложения',
			'settings.routing.appPicker.installed' => 'Установленные',
			'settings.routing.appPicker.running' => 'Запущенные',
			'settings.routing.appPicker.useName' => ({required Object name}) => 'Использовать ${name}',
			'settings.routing.appPicker.empty' => 'Приложения не найдены',
			'settings.routing.appPicker.unsupported' => 'Выбор приложений недоступен на этом устройстве',
			'settings.routing.appPicker.loadFailed' => 'Не удалось загрузить установленные приложения',
			'settings.routing.entityHint' => 'значение',
			'settings.routing.textView.block' => 'block',
			'settings.routing.textView.unknownType' => ({required Object line}) => '«${line}» — неизвестный тип правила',
			'settings.routing.textView.unknownAction' => ({required Object line}) => '«${line}» — неизвестное действие',
			'settings.routing.textView.malformed' => ({required Object line}) => '«${line}» — недопустимое правило',
			'settings.routing.textView.appCannotBlock' => ({required Object line}) => '«${line}» — правило для приложения, которое не может блокировать трафик',
			'settings.routing.geo.geoip' => 'Geoip.dat',
			'settings.routing.geo.geosite' => 'Geosite.dat',
			'settings.routing.geo.updated' => ({required Object date}) => 'Обновлено ${date}',
			'settings.routing.geo.never' => 'Ещё не загружено',
			'settings.routing.geo.downloading' => 'Загрузка…',
			'settings.routing.geo.title' => 'Geo-файлы',
			'settings.routing.geo.progress' => ({required Object done, required Object total}) => '${done} МБ / ${total} МБ',
			'settings.routing.viewMode.table' => 'Таблица',
			'settings.routing.viewMode.text' => 'Текст',
			'settings.routing.scope.provider' => ({required Object provider}) => 'Серверы ${provider}',
			'settings.routing.scope.all' => 'Все серверы',
			'settings.routing.scope.selected' => 'Выбранные серверы',
			'settings.routing.scope.none' => 'Нет серверов',
			'settings.routing.scope.appliesToNone' => 'Не применяется ни к одному серверу',
			'settings.routing.appliesTo' => 'Применяется к',
			'settings.routing.orderNote' => 'Действует первая подходящая группа',
			'settings.routing.fakeIp.title' => 'Включить FakeIp',
			'settings.routing.fakeIp.description' => 'Показывает домены в инспекторе маршрутов',
			'settings.routing.fakeIp.dnsLeak' => 'Утечка DNS: интернет-провайдер увидит сайты выбранных программ',
			'settings.routing.dns.title' => 'DNS',
			'settings.routing.dns.servers' => 'DNS через VPN',
			'settings.routing.dns.directServers' => 'DNS в обход VPN',
			'settings.routing.dns.dotNote' => 'DoT: только Mihomo',
			'settings.routing.dns.hosts.title' => 'Свои DNS-записи',
			'settings.routing.dns.hosts.add' => 'Добавить запись',
			'settings.routing.dns.hosts.removed' => 'Запись удалена',
			'settings.routing.domainStrategy.label' => 'Стратегия доменов',
			'settings.routing.domainStrategy.engineNote' => 'Только Xray-Core',
			'settings.routing.domainStrategy.warning' => 'IpIfNonMatch и IpOnDemand могут вызвать утечку DNS',
			'settings.routing.domainStrategy.asis' => 'AsIs',
			'settings.routing.domainStrategy.ifNonMatch' => 'IpIfNonMatch',
			'settings.routing.domainStrategy.onDemand' => 'IpOnDemand',
			'settings.routing.dnsServer.title' => 'DNS-сервер',
			'settings.routing.dnsServer.automatic' => 'Автоматически',
			'settings.routing.dnsServer.provider' => 'Провайдер',
			'settings.routing.dnsServer.custom' => 'Свой',
			'settings.routing.dnsServer.notSetByProvider' => 'Не задан провайдером',
			'settings.routing.dnsServer.outOfForce.everyProviderAuto' => 'Не действует под общим Авто',
			'settings.routing.dnsServer.outOfForce.chosenServers' => 'Не действует для выбранных серверов',
			'settings.routing.dnsServer.outOfForce.instead' => 'Вместо провайдера',
			'settings.routing.group.kNew' => 'Новая группа',
			'settings.routing.group.rename' => 'Переименовать',
			'settings.routing.group.export' => 'Экспорт',
			'settings.routing.group.delete' => 'Удалить',
			'settings.routing.group.deleteTitle' => ({required Object name}) => 'Удалить «${name}»?',
			'settings.routing.group.deleteBody' => 'Её правила удаляются вместе с ней.',
			'settings.routing.group.providerReset' => 'Изменения сбрасываются при обновлении подписки',
			'settings.routing.group.exportWithout' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, one: 'Экспортировать без ${n} правила?', few: 'Экспортировать без ${n} правил?', many: 'Экспортировать без ${n} правил?', other: 'Экспортировать без ${n} правила?', ), 
			'settings.routing.group.notInFile' => 'В файле не будет правил на серверы, Авто и цепочки',
			'settings.routing.newGroup.name' => 'Название',
			'settings.routing.newGroup.rules' => 'Правила',
			'settings.routing.newGroup.empty' => 'Пустая',
			'settings.routing.newGroup.fromGroup' => 'Копировать правила из другой группы',
			'settings.routing.newGroup.fromFile' => 'Импорт из файла',
			'settings.routing.newGroup.fromLink' => 'Импорт по ссылке',
			'settings.routing.newGroup.create' => 'Создать',
			'settings.routing.newGroup.createdOff' => 'Группа будет выключена',
			'settings.routing.profile.leftOut' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, zero: 'Исключено ${n} записей', one: 'Исключена ${n} запись', few: 'Исключено ${n} записи', many: 'Исключено ${n} записей', other: 'Исключено ${n} записи', ), 
			'settings.routing.preview.action' => 'Что применяется к серверу',
			'settings.routing.preview.title' => 'Что применяется',
			'settings.routing.preview.groups' => 'Группы',
			'settings.routing.preview.from' => ({required Object group}) => 'Из группы ${group}',
			'settings.routing.preview.throughVpn' => 'Через VPN',
			'settings.routing.preview.bypassVpn' => 'В обход VPN',
			'settings.routing.preview.block' => 'Блокировка',
			'settings.routing.preview.direct' => 'Напрямую',
			'settings.routing.preview.proxy' => 'Прокси',
			'settings.routing.preview.everythingElse' => 'Всё остальное',
			'settings.routing.chooseApps' => 'Выбор приложений',
			'settings.routing.chooseProcesses' => 'Выбор процессов',
			'settings.routing.mode.title' => 'Режим маршрутизации',
			'settings.routing.mode.proxy' => 'Всё через VPN',
			'settings.routing.mode.direct' => 'Только выбранное',
			'settings.routing.list.bypass' => 'В обход VPN',
			'settings.routing.list.through' => 'Через VPN',
			'settings.routing.list.block' => 'Блокировка',
			'settings.routing.outcome.direct' => 'Напрямую',
			'settings.routing.outcome.proxy' => 'Прокси',
			'settings.routing.outcome.block' => 'Блокировка',
			'settings.routing.route.title' => 'Маршрут',
			'settings.routing.route.server' => 'Сервер',
			'settings.routing.route.chain' => 'Цепочка',
			'settings.routing.route.discardChain' => 'Цепочка не сохранится.',
			'settings.routing.route.chooseServer' => 'Выберите сервер',
			'settings.routing.route.choose' => 'Выбрать',
			'settings.routing.route.addServer' => 'Добавить сервер',
			'settings.routing.route.inChain' => 'Уже в цепочке',
			_ => null,
		} ?? switch (path) {
			'settings.routing.route.exitNote' => 'Трафик идёт через серверы по порядку и выходит через последний',
			'settings.routing.route.group' => ({required Object provider}) => 'Авто: ${provider}',
			'settings.routing.route.missing.server' => 'Сервер не найден, трафик заблокирован',
			'settings.routing.route.missing.chain' => 'Сервер цепочки не найден, трафик заблокирован',
			'settings.routing.entryKind.site' => 'Сайт',
			'settings.routing.entryKind.app' => 'Приложение',
			'settings.routing.entryKind.country' => 'Страна',
			'settings.routing.entryKind.ip' => 'IP-адрес',
			'settings.routing.entryStatus.ipOnly' => 'Только IP',
			'settings.routing.entryStatus.overrides' => ({required Object provider}) => 'Заменяет правило ${provider}',
			'settings.routing.entryStatus.progress' => ({required Object done, required Object total}) => '${done} / ${total} МБ',
			'settings.routing.entryLeftOut.android' => 'Не поддерживается на Android',
			'settings.routing.entryLeftOut.proxy' => 'Не поддерживается в режиме прокси',
			'settings.routing.entryLeftOut.engine' => ({required Object engine}) => 'Не поддерживается в ${engine}',
			'settings.routing.entryLeftOut.chainEngine' => ({required Object engine}) => 'Цепочка не поддерживается в ${engine}',
			'settings.routing.entryLeftOut.geoMissing' => 'Нет geo-файла',
			'settings.routing.moreRules' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, zero: 'Ещё ${n} правил в расширенном режиме', one: 'Ещё ${n} правило в расширенном режиме', few: 'Ещё ${n} правила в расширенном режиме', many: 'Ещё ${n} правил в расширенном режиме', other: 'Ещё ${n} правила в расширенном режиме', ), 
			'settings.routing.namedInTable' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, zero: '${n} правил с сервером — в таблице', one: '${n} правило с сервером — в таблице', few: '${n} правила с сервером — в таблице', many: '${n} правил с сервером — в таблице', other: '${n} правила с сервером — в таблице', ), 
			'settings.routing.adsPreset' => 'Реклама и трекеры',
			'settings.routing.ownServers' => 'Только его серверы',
			'settings.routing.outOfForce.everyProviderAuto' => 'Не действуют под общим Авто',
			'settings.routing.outOfForce.chosenServers' => 'Не действуют для выбранных серверов',
			'settings.routing.outOfForce.providerAuto' => 'Авто этого провайдера',
			'settings.routing.priority' => 'Приоритет',
			'settings.routing.removed' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, zero: 'Удалено ${n} правил', one: 'Удалено ${n} правило', few: 'Удалено ${n} правила', many: 'Удалено ${n} правил', other: 'Удалено ${n} правила', ), 
			'settings.routing.splitTunneling' => 'Раздельное туннелирование',
			'settings.routing.appCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, zero: '${n} приложений', one: '${n} приложение', few: '${n} приложения', many: '${n} приложений', other: '${n} приложения', ), 
			'settings.routing.wizard.step' => ({required Object step, required Object steps}) => 'Шаг ${step} из ${steps}',
			'settings.routing.wizard.domain' => 'Домен',
			'settings.routing.wizard.ipRange' => 'IP-адрес или диапазон',
			'settings.routing.wizard.appsNotBlocked' => 'Приложения нельзя блокировать',
			'settings.routing.wizard.addCount' => ({required Object count}) => 'Добавить ${count}',
			'settings.routing.wizard.browse' => 'Обзор…',
			'settings.routing.wizard.ruleType' => 'Тип правила',
			'settings.routing.wizard.movesHere.bypass' => 'Перенесётся из «В обход VPN»',
			'settings.routing.wizard.movesHere.through' => 'Перенесётся из «Через VPN»',
			'settings.routing.wizard.movesHere.block' => 'Перенесётся из «Блокировка»',
			'settings.routing.form.type' => 'Тип',
			'settings.routing.form.value' => 'Значение',
			'settings.routing.form.action' => 'Действие',
			'settings.routing.form.editTitle' => 'Изменить правило',
			'settings.routing.selected' => ({required Object count}) => 'Выбрано: ${count}',
			'settings.routing.filter.all' => 'Все',
			'settings.routing.filter.errors' => 'Ошибки',
			'settings.routing.filter.unsupported' => 'Не поддерживаются',
			'settings.dns.serverPlaceholder' => '1.1.1.1',
			'settings.dns.serverFormats' => 'Поддерживаемые форматы: ip (порт опционально), https://, quic://, tls://, tcp://',
			'settings.disableIpv6.title' => 'Отключить IPv6',
			'settings.disableIpv6.description' => 'Предотвращает утечки IPv6',
			'settings.disableUdp.title' => 'Отключить UDP',
			'settings.disableUdp.warning' => 'Ломает QUIC, DoH и WebRTC',
			'settings.tlsFingerprint.title' => 'TLS-отпечаток',
			'settings.tlsFingerprint.description' => 'Заменяет отпечаток сервера',
			'settings.tlsFingerprint.fromServer' => 'От сервера',
			'settings.pingAddress.title' => 'Адрес для пинга',
			'settings.pingAddress.description' => 'Также проверяет соединение',
			'settings.pingAddress.kDefault' => 'По умолчанию',
			'settings.pingAddress.custom' => 'Свой',
			'settings.connectOnLaunch' => 'Подключать при запуске',
			'settings.autostart.title' => 'Запускать автоматически',
			'settings.autostart.description' => 'Запускается вместе с устройством',
			'settings.autostart.vpnAccess.title' => 'Доступ к VPN',
			'settings.autostart.vpnAccess.allowed' => 'Разрешён',
			'settings.autostart.vpnAccess.notAllowed' => 'Не разрешён',
			'settings.autostart.batteryUsage.title' => 'Использование батареи',
			'settings.autostart.batteryUsage.unrestricted' => 'Без ограничений',
			'settings.autostart.batteryUsage.optimized' => 'С оптимизацией',
			'settings.autostart.batteryUsage.restricted' => 'Ограничено',
			'settings.autostart.xiaomiAutostart' => 'Автозапуск',
			'settings.autostart.unreadable' => 'Не удаётся проверить',
			'settings.autostart.on' => 'Вкл',
			'settings.autostart.off' => 'Выкл',
			'settings.tab.general' => 'Общие',
			'settings.tab.connection' => 'Подключение',
			'settings.tab.about' => 'О приложении',
			'settings.aboutSection' => 'О приложении',
			'settings.engine.title' => 'Движок',
			'settings.engine.auto' => 'АВТО',
			'settings.engine.unavailable' => 'Нет в этой сборке',
			'settings.mimic.title' => 'Маскировка под приложение',
			'settings.mimic.description' => 'Название и значок на главном экране',
			'settings.mimic.weather' => 'Fast Weather',
			'settings.mimic.camera' => 'Easy Cam',
			'settings.mimic.glitch' => _root.appName,
			'settings.mimic.confirm.title' => ({required Object identity}) => 'Переключить на ${identity}?',
			'settings.mimic.confirm.body' => 'Приложение закроется. VPN продолжит работать.',
			'settings.mimic.confirm.action' => 'Переключить',
			'settings.mimic.confirm.proxyBody' => 'Приложение закроется. Прокси продолжит работать.',
			'settings.mimic.confirm.offBody' => 'Приложение закроется.',
			'settings.mimic.confirm.disclosure' => ({required Object status}) => '${status} Android по-прежнему показывает ${_root.appName} в уведомлениях и списке приложений.',
			'settings.updates.title' => 'Загрузка обновлений',
			'settings.updates.description' => 'Подписки и geo-файлы',
			'settings.updates.direct' => 'Напрямую',
			'settings.updates.proxy' => 'Через свой прокси',
			'settings.updates.server' => 'Через сервер',
			'settings.updates.providerReset' => ({required Object provider}) => 'Обновления теперь идут через Авто: ${provider}',
			'settings.updates.ownReset' => 'Теперь обновления идут напрямую',
			'settings.updates.proxyInvalid' => 'Неверный адрес прокси',
			'settings.backgroundWifiOnly' => 'Фоновые загрузки только по Wi-Fi',
			'settings.about.core' => 'Ядро',
			'settings.about.support' => 'Поддержка',
			'settings.about.collectDiagnostics' => 'Собрать диагностику',
			'settings.about.telegramGroup' => 'Группа в Telegram',
			'settings.about.licences.title' => 'Лицензии открытого ПО',
			'settings.about.licences.backLabel' => 'Лицензии',
			'settings.about.licences.note' => 'Приложение в целом распространяется по лицензии GPL-3.0',
			'settings.about.licences.sourceCode' => 'Исходный код',
			'settings.about.licences.goModules' => 'Модули Go',
			'settings.about.licences.groups.app' => 'Приложение',
			'settings.about.licences.groups.core' => 'Ядро и движки',
			'settings.about.licences.groups.fonts' => 'Шрифты и значки',
			'settings.about.licences.groups.packages' => 'Пакеты Flutter',
			'settings.about.update.checkNow' => 'Проверить',
			'settings.about.update.check' => 'Проверить обновления',
			'settings.about.update.upToDate' => 'Обновлений нет',
			'settings.about.update.checking' => 'Проверка…',
			'settings.about.update.available' => ({required Object version}) => 'Доступна версия ${version}',
			'settings.about.update.securityFix' => ({required Object version}) => '${version} исправляет уязвимость',
			'settings.about.update.whatsNew' => 'Что нового',
			'settings.about.update.failed' => 'GitHub недоступен',
			'settings.about.update.off' => 'Автопроверка выключена',
			'settings.killSwitch.title' => 'Kill switch',
			'settings.killSwitch.description' => 'Включается в настройках VPN Android',
			'settings.killSwitch.on' => 'Вкл',
			'settings.killSwitch.off' => 'Выкл',
			'settings.killSwitch.windowsDescription' => 'Нет интернета, пока VPN выключен',
			'settings.killSwitch.unavailable' => 'Служба VPN не запущена',
			'settings.killSwitch.needsRestart' => 'Службе VPN нужен перезапуск',
			'settings.killSwitch.serviceNotAutomatic' => 'Служба VPN не запускается автоматически',
			'settings.killSwitch.confirm.title' => 'Включить kill switch?',
			'settings.killSwitch.confirm.body' => 'Приложения выходят в интернет только через VPN, даже после отключения или перезагрузки. ${_root.appName} также запускается при входе в систему. Если приложение не открылось, найдите в меню «Пуск» Kill switch.',
			'settings.killSwitch.confirm.action' => 'Включить',
			'settings.killSwitch.launchOff.title' => 'Kill switch останется включён после перезапуска',
			'settings.killSwitch.connectFirst' => 'Kill switch включён. Сначала подключитесь.',
			'settings.killSwitch.keep.title' => 'Оставить kill switch включённым?',
			'settings.killSwitch.keep.body' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, one: 'Выключится через ${n} секунду, если не оставить.', few: 'Выключится через ${n} секунды, если не оставить.', many: 'Выключится через ${n} секунд, если не оставить.', other: 'Выключится через ${n} секунды, если не оставить.', ), 
			'settings.killSwitch.keep.turnOff' => 'Выключить',
			'settings.killSwitch.keep.keep' => 'Оставить',
			'settings.killSwitch.notKept' => 'Kill switch выключен. Изменение не сохранено.',
			'settings.notifications.announcementsOn' => ({required Object on, required Object total}) => '${on} из ${total} включено',
			'settings.notifications.off' => 'Выкл',
			'settings.notifications.testVersions' => 'Тестовые версии',
			'settings.notifications.systemSection' => 'Системные уведомления',
			'settings.notifications.sound' => 'Со звуком',
			'settings.notifications.silent' => 'Без звука',
			'routingImport.title' => 'Импорт профиля маршрутизации',
			'routingImport.name' => 'Название',
			'routingImport.rules' => 'Правила',
			'routingImport.dnsThroughVpn' => 'DNS через VPN',
			'routingImport.dnsBypassVpn' => 'DNS в обход VPN',
			'routingImport.nameTaken' => 'Группа с таким названием уже есть',
			'routingImport.outsideVpn' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, zero: '${n} правил пускают трафик мимо VPN', one: '${n} правило пускает трафик мимо VPN', few: '${n} правила пускают трафик мимо VPN', many: '${n} правил пускают трафик мимо VPN', other: '${n} правила пускают трафик мимо VPN', ), 
			'routingLink.refused.geoAddress' => 'Адрес geo-файла отклонён',
			'routingLink.refused.resolvers' => 'Список DNS-серверов отклонён',
			'routingLink.refused.domainStrategy' => 'Стратегия доменов отклонена',
			'routingLink.refused.profile' => 'Профиль отклонён',
			'diagnostics.title' => 'Диагностика',
			'diagnostics.reportTitle' => 'Отчёт диагностики',
			'diagnostics.checkAddresses' => 'Адреса проверки',
			'diagnostics.addAddress' => 'Добавить адрес',
			'diagnostics.addressRemoved' => 'Адрес удалён',
			'diagnostics.run' => 'Запустить',
			'diagnostics.stop' => 'Остановить',
			'diagnostics.waiting' => 'Ожидание',
			'diagnostics.connect' => 'Коннект',
			'diagnostics.checks' => 'Тесты',
			'diagnostics.progress' => ({required num n, required Object done}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, zero: '${done} из ${n} серверов', one: '${done} из ${n} сервера', few: '${done} из ${n} серверов', many: '${done} из ${n} серверов', other: '${done} из ${n} серверов', ), 
			'diagnostics.serversToCheck' => ({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, zero: '${n} серверов, проверим ${checked}', one: '${n} сервер, проверим ${checked}', few: '${n} сервера, проверим ${checked}', many: '${n} серверов, проверим ${checked}', other: '${n} сервера, проверим ${checked}', ), 
			'diagnostics.answering' => ({required num n, required Object answering}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, zero: 'Доступно ${answering} из ${n} серверов', one: 'Доступно ${answering} из ${n} сервера', few: 'Доступно ${answering} из ${n} серверов', many: 'Доступно ${answering} из ${n} серверов', other: 'Доступно ${answering} из ${n} серверов', ), 
			'diagnostics.stoppedAt' => ({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, zero: 'Остановлено: ${checked} из ${n} серверов', one: 'Остановлено: ${checked} из ${n} сервера', few: 'Остановлено: ${checked} из ${n} серверов', many: 'Остановлено: ${checked} из ${n} серверов', other: 'Остановлено: ${checked} из ${n} серверов', ), 
			'diagnostics.openProviderSupport' => 'Открыть поддержку провайдера',
			'diagnostics.saveFailed' => 'Не удалось сохранить отчёт',
			'diagnostics.failure.refused' => 'Соединение отклонено',
			'diagnostics.failure.unreachable' => 'Недоступен',
			'diagnostics.failure.tlsHandshake' => 'Сбой TLS-рукопожатия',
			'diagnostics.failure.nameNotResolved' => 'Сбой DNS-запроса',
			'diagnostics.failure.closed' => 'Соединение закрыто',
			'diagnostics.failure.notCarried' => 'Протокол не поддерживается',
			'diagnostics.failure.engineRefused' => 'Отказ движка',
			'diagnostics.failure.other' => 'Не удалось подключиться',
			'diagnostics.discard.title' => 'Удалить отчёт?',
			'diagnostics.discard.body' => 'Он ещё не сохранён и не отправлен.',
			'diagnostics.discard.verb' => 'Удалить',
			'accessibility.addFavourite' => 'Добавить в избранное',
			'accessibility.removeFavourite' => 'Убрать из избранного',
			'accessibility.pingServer' => 'Пинг сервера',
			'accessibility.add' => 'Добавить конфигурацию',
			'accessibility.scanQr' => 'Сканировать QR-код',
			'accessibility.notifications' => 'Уведомления',
			'accessibility.back' => 'Назад',
			'accessibility.backToTop' => 'Наверх',
			'accessibility.close' => 'Закрыть',
			'accessibility.minimize' => 'Свернуть',
			'accessibility.paste' => 'Вставить',
			'accessibility.update' => 'Обновить',
			'accessibility.copy' => 'Копировать',
			'accessibility.share' => 'Поделиться',
			'accessibility.showAddress' => 'Показать адрес',
			'accessibility.hideAddress' => 'Скрыть адрес',
			'accessibility.moreOptions' => 'Ещё',
			'accessibility.connect' => 'Подключиться',
			'accessibility.disconnect' => 'Отключиться',
			'accessibility.cancelConnection' => 'Отменить подключение',
			'accessibility.retry' => 'Повторить',
			'accessibility.connecting' => 'Подключение',
			'tray.status.notConnected' => 'Не подключено',
			'tray.status.connecting' => ({required Object server}) => 'Подключение к ${server}…',
			'tray.status.switching' => ({required Object server}) => 'Переключение на ${server}',
			'tray.status.connected' => ({required Object server}) => 'Подключено: ${server}',
			'tray.status.failed' => 'Не удалось подключиться',
			'tray.connect' => 'Подключиться',
			'tray.disconnect' => 'Отключиться',
			'tray.showWindow' => 'Показать окно',
			'tray.quit' => 'Выйти из ${_root.appName}',
			'tray.tooltip' => ({required Object status}) => '${_root.appName}\n${status}',
			'tray.firstClose.title' => 'Работает в трее',
			'tray.firstClose.body' => 'Чтобы выйти, откройте меню значка в трее.',
			'tray.proxy' => ({required Object address}) => 'Прокси ${address}',
			'tray.systemProxy' => ({required Object address}) => 'Системный прокси ${address}',
			'tray.signInNeedsAdministrator' => 'VPN не подключён. Нужны права администратора',
			'tray.signInKillSwitch' => 'Kill switch блокирует интернет',
			'notification.title' => _root.appName,
			'notification.channel' => 'Статус VPN',
			'notification.connecting' => 'Подключение…',
			'notification.connected' => 'Подключено',
			'notification.disconnecting' => 'Отключение…',
			'notification.disconnectAction' => 'Отключиться',
			'notification.units.bytes' => 'Б',
			'notification.units.kilobytes' => 'КБ',
			'notification.units.megabytes' => 'МБ',
			'notification.units.gigabytes' => 'ГБ',
			'notification.units.terabytes' => 'ТБ',
			'notification.channelUpdates' => 'Обновления приложения',
			'notification.channelAnnouncements' => 'Объявления',
			'notification.proxy' => ({required Object address}) => 'Прокси ${address}',
			'notificationCentre.title' => 'Уведомления',
			'notificationCentre.empty' => 'Нет уведомлений',
			'notificationCentre.time.now' => 'Только что',
			'notificationCentre.time.minutes' => ({required Object n}) => '${n} мин назад',
			'notificationCentre.time.hours' => ({required Object n}) => '${n} ч назад',
			'notificationCentre.time.days' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, zero: '${n} дней назад', one: '${n} день назад', few: '${n} дня назад', many: '${n} дней назад', other: '${n} дня назад', ), 
			'notificationCentre.time.yesterday' => 'Вчера',
			'notificationCentre.markAllRead' => 'Прочитать все',
			'notificationCentre.settings' => 'Настройки уведомлений',
			'notificationCentre.clearAll' => 'Очистить все',
			'notificationCentre.cleared' => 'Уведомления удалены',
			'notificationCentre.dismiss' => 'Убрать',
			'notificationCentre.unread' => 'Не прочитано',
			'notificationCentre.group.today' => 'Сегодня',
			'notificationCentre.group.thisWeek' => 'На этой неделе',
			'notificationCentre.kind.version.title' => 'Новая версия',
			'notificationCentre.kind.version.text' => ({required Object version}) => 'Доступна версия ${_root.appName} ${version}',
			'notificationCentre.kind.security.title' => 'Обновление безопасности',
			'notificationCentre.kind.security.text' => ({required Object version}) => '${_root.appName} ${version} исправляет уязвимость',
			'notificationCentre.kind.refused.text' => 'Не удалось обновить подписку',
			'notificationCentre.kind.refused.code' => ({required Object code}) => 'HTTP ${code}',
			'notificationCentre.several' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, zero: '${n} новых уведомлений', one: '${n} новое уведомление', few: '${n} новых уведомления', many: '${n} новых уведомлений', other: '${n} новых уведомления', ), 
			'notificationCentre.private' => 'Новое уведомление',
			'subscriptionDetails.title' => 'Подробности подписки',
			'subscriptionDetails.section.subscription' => 'Подписка',
			'subscriptionDetails.section.updates' => 'Обновления',
			'subscriptionDetails.section.routingProfile' => 'Профиль маршрутизации',
			'subscriptionDetails.section.connection' => 'Подключение',
			'subscriptionDetails.row.address' => 'Адрес',
			'subscriptionDetails.row.updated' => 'Обновлено',
			'subscriptionDetails.row.interval' => 'Интервал',
			'subscriptionDetails.row.throughVpn' => 'Через VPN',
			'subscriptionDetails.row.bypassVpn' => 'В обход VPN',
			'subscriptionDetails.row.tlsFingerprint' => 'TLS-отпечаток',
			'subscriptionDetails.intervalAuto' => 'Авто',
			'subscriptionDetails.fromSettings' => 'Из настроек',
			'linkConfirm.section.server' => 'Сервер',
			'linkConfirm.row.name' => 'Название',
			'linkConfirm.row.sni' => 'SNI',
			'linkConfirm.row.path' => 'Путь',
			'hotspot.title' => 'Точка доступа Wi-Fi',
			'hotspot.state.running' => 'Работает',
			'hotspot.state.runningNoInternet' => 'Работает без интернета',
			'hotspot.state.runningNoVpn' => 'Работает без VPN',
			'hotspot.state.starting' => 'Запускается…',
			'hotspot.state.failed' => 'Не удалось запустить',
			'hotspot.state.failedWith' => ({required Object reason}) => 'Не удалось запустить: ${reason}',
			'hotspot.reason.wifiOff' => 'Wi-Fi выключен',
			'hotspot.reason.busy' => 'Адаптер Wi-Fi занят',
			'hotspot.reason.noAdapter' => 'Нет адаптера Wi-Fi',
			'hotspot.reason.noConnection' => 'Нет подключения к интернету',
			'hotspot.reason.cannotHost' => 'Адаптер не поддерживает точку доступа',
			'hotspot.reason.bandUnavailable' => 'Диапазон недоступен рядом с вашим Wi-Fi',
			'hotspot.reason.sharingBroken' => 'Служба общего доступа Windows не работает',
			'hotspot.reason.serviceUnavailable' => 'Служба VPN не отвечает',
			'hotspot.reason.needsAdmin' => 'Нужны права администратора',
			'hotspot.unavailable.noAdapter' => 'Нет адаптера Wi-Fi',
			'hotspot.unavailable.hardware' => 'Не поддерживается адаптером Wi-Fi',
			'hotspot.unavailable.noConnection' => 'Нет подключения к интернету',
			'hotspot.retry' => 'Повторить',
			'hotspot.share' => 'Поделиться Wi-Fi',
			'hotspot.network' => 'Сеть Wi-Fi',
			'hotspot.name' => 'Имя сети',
			'hotspot.password' => 'Пароль',
			'hotspot.passwordShort' => ({required Object min}) => 'Не короче ${min} символов',
			'hotspot.passwordLong' => ({required Object max}) => 'Не длиннее ${max} символов',
			'hotspot.passwordChars' => 'Только латиница, цифры и символы',
			'hotspot.blockLimit' => ({required Object max}) => 'Можно заблокировать не больше ${max} устройств',
			'hotspot.band' => 'Диапазон',
			'hotspot.bandAuto' => 'Авто',
			'hotspot.band24' => '2,4 ГГц',
			'hotspot.band5' => '5 ГГц',
			'hotspot.blockWithoutVpn' => 'Блокировать подключения без VPN',
			'hotspot.blockLockedByKillSwitch' => 'Включён kill switch',
			'hotspot.devices' => 'Устройства',
			'hotspot.deviceCount' => ({required Object count, required Object max}) => '${count} из ${max}',
			'hotspot.noDevices' => 'Нет подключённых устройств',
			'hotspot.unnamedDevice' => 'Устройство без имени',
			'hotspot.block' => 'Заблокировать',
			'hotspot.unblock' => 'Разблокировать',
			'hotspot.blocked' => 'Заблокировано',
			'hotspot.showPassword' => 'Показать пароль',
			'hotspot.hidePassword' => 'Скрыть пароль',
			'hotspot.newPassword' => 'Новый пароль',
			'proxy.mode.title' => 'Режим подключения',
			'proxy.mode.vpn' => 'VPN',
			'proxy.mode.proxy' => 'Прокси',
			'proxy.mode.systemProxy' => 'Системный прокси',
			'proxy.scope' => 'Приложения без прокси идут напрямую',
			'proxy.auth' => 'Авторизация',
			'proxy.noAuth' => 'Без авторизации',
			'proxy.login' => 'Логин',
			'proxy.characters' => 'Латинские буквы, цифры и - . _ ~',
			'proxy.warning.blockWithoutVpn' => 'Включено «Блокировать соединения без VPN»',
			'proxy.warning.killSwitch' => 'Kill switch блокирует прокси',
			'proxy.port.inUse' => 'Порт занят другим приложением',
			'proxy.port.range' => 'От 1024 до 65535',
			'proxy.disableAuth.title' => 'Выключить авторизацию?',
			'proxy.disableAuth.body' => 'Любое приложение на этом устройстве сможет использовать прокси.',
			'proxy.notRunning' => 'Прокси не запущен',
			'proxy.systemNotRunning' => 'Системный прокси не запущен',
			'proxy.copyAsUrl' => 'Скопировать как URL',
			'deviceLink.sendToTv' => 'Отправить на ТВ',
			'deviceLink.receiveFromTv' => 'Получить с ТВ',
			'deviceLink.sendToAnotherDevice' => 'Отправить на другое устройство',
			'deviceLink.chooseSendToTv' => 'В ${_root.appName} на другом устройстве выберите «Отправить на ТВ» и введите адрес и код',
			'deviceLink.chooseReceiveFromTv' => 'В ${_root.appName} на другом устройстве выберите «Получить с ТВ» и введите адрес и код',
			'deviceLink.scanWithCamera' => 'Наведите камеру телефона',
			'deviceLink.sameNetwork' => 'Оба устройства в одной сети',
			'deviceLink.address' => 'Адрес',
			'deviceLink.code' => 'Код',
			'deviceLink.closesIn' => ({required Object time}) => 'Закроется через ${time}',
			'deviceLink.codeExpired' => 'Код истёк',
			'deviceLink.newCode' => 'Новый код',
			'deviceLink.send' => 'Отправить',
			'deviceLink.records' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, zero: '${n} записей', one: '${n} запись', few: '${n} записи', many: '${n} записей', other: '${n} записи', ), 
			'deviceLink.sentTo' => ({required Object name}) => 'Отправлено на ${name}',
			'deviceLink.pressAddOnTv' => 'Нажмите «Добавить» на ТВ',
			'deviceLink.codeSource' => 'Показаны на ТВ под QR-кодом',
			'deviceLink.connect' => 'Подключиться',
			'deviceLink.wrongCode' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, zero: 'Неверный код, осталось ${n} попыток', one: 'Неверный код, осталась ${n} попытка', few: 'Неверный код, осталось ${n} попытки', many: 'Неверный код, осталось ${n} попыток', other: 'Неверный код, осталось ${n} попытки', ), 
			'deviceLink.codeExpiredHint' => 'Код истёк. Нажмите «Новый код» на ТВ',
			'deviceLink.pressNewCode' => 'Нажмите «Новый код» на ТВ',
			'deviceLink.tvNotReached' => 'ТВ не отвечает',
			'deviceLink.scanAgain' => 'Сканировать снова',
			'deviceLink.tooLarge' => 'Слишком много данных для передачи',
			'deviceLink.connectionLost' => 'Соединение прервано. Повторите',
			'deviceLink.unreadableData' => 'Данные не читаются',
			'deviceLink.closed' => 'Соединение закрыто',
			'deviceLink.to' => ({required Object name}) => 'Кому: ${name}',
			'deviceLink.from' => ({required Object name}) => 'От: ${name}',
			'deviceLink.receivingFrom' => ({required Object name}) => 'Получение с ${name}',
			'deviceLink.receivingFromAnotherDevice' => 'Получение с другого устройства',
			'deviceLink.tvName' => 'ТВ',
			'deviceLink.noNetwork' => 'Нет подключения к сети',
			'deviceLink.noNetworkHint' => 'Подключите ТВ к Wi-Fi или Ethernet',
			'deviceLink.sendingTo' => ({required Object name}) => 'Отправка на ${name}',
			'deviceLink.sendingToAnotherDevice' => 'Отправка на другое устройство',
			'scanner.title' => 'Сканировать QR-код',
			'scanner.notGlitchCode' => 'Это не код ${_root.appName}',
			'scanner.connecting' => 'Подключение',
			'onboarding.addServers.title' => 'Добавление серверов',
			'onboarding.addServers.pasteLink' => 'Вставить ссылку или конфиг',
			'onboarding.addServers.scanDescription' => 'От провайдера или с другого устройства',
			'onboarding.changeLater' => 'Можно изменить позже в настройках',
			'onboarding.homeStyle.captionButton' => 'Крупная кнопка подключения',
			'onboarding.homeStyle.captionList' => 'Серверы на главной',
			'onboarding.homeStyle.captionTable' => 'Серверы в таблице',
			'onboarding.mode.title' => 'Режим настроек',
			'onboarding.mode.standard' => 'Стандартный',
			'onboarding.mode.standardDescription' => 'Подключение и выбор серверов',
			'onboarding.mode.advanced' => 'Расширенный',
			'onboarding.otherWays' => 'Другие способы',
			'onboarding.vpnDisclosure.title' => 'VPN-подключение',
			'onboarding.vpnDisclosure.line' => '${_root.appName} подключается через службу VPN Android.',
			'onboarding.vpnDisclosure.routeTitle' => 'Трафик идёт через выбранный сервер',
			'onboarding.vpnDisclosure.routeDescription' => 'Какой именно — решают правила маршрутизации.',
			'onboarding.vpnDisclosure.telemetryTitle' => 'Без телеметрии',
			'onboarding.vpnDisclosure.telemetryDescription' => 'Приложение ничего о вас не передаёт. Трафик виден тому, кто управляет сервером.',
			'onboarding.vpnDisclosure.next' => 'Далее Android попросит разрешить подключение.',
			'onboarding.vpnDisclosure.killSwitchLine' => '${_root.appName} подключается через службу VPN Android. Kill switch работает только для приложений, которым она разрешена.',
			'onboarding.vpnDisclosure.killSwitchNext' => 'Далее Android попросит разрешить подключение, затем откроются настройки VPN.',
			'onboarding.notifications.title' => 'Уведомления',
			'onboarding.notifications.line' => 'Состояние подключения, объявления и обновления приложения.',
			'onboarding.notifications.next' => 'Далее Android попросит разрешить уведомления.',
			'onboarding.notifications.dontAskAgain' => 'Больше не спрашивать',
			'vpnConsent.alwaysOnElsewhere' => 'Постоянный VPN включён для другого приложения',
			'vpnConsent.vpnSettings' => 'Настройки VPN',
			'vpnConsent.taken' => 'Другое VPN-приложение перехватило подключение',
			'batteryRequest.stoppedBySystem' => 'Система остановила VPN в фоновом режиме',
			'linkWarning.title' => 'Открыть ссылку?',
			'linkWarning.line' => 'Это не ссылка ${_root.appName}. Открывайте на свой страх и риск.',
			'linkWarning.open' => 'Открыть',
			'appUpdate.title' => ({required Object version}) => '${_root.appName} ${version}',
			'appUpdate.installed' => 'Установлена',
			'appUpdate.securityNote' => 'Эта версия исправляет уязвимость.',
			'appUpdate.later' => 'Позже',
			'appUpdate.update' => 'Обновить',
			'appUpdate.opens.play' => 'Откроется Google Play.',
			'appUpdate.opens.release' => 'Откроется релиз на GitHub.',
			'appUpdate.opens.download' => ({required Object size}) => 'Скачает ${size} МБ, затем Android предложит установить.',
			'appUpdate.install' => 'Установить',
			'appUpdate.disconnects' => 'VPN отключится на время установки и снова подключится сам.',
			'appUpdate.stopsDuringInstall' => 'VPN отключится на время установки. Чтобы подключиться, откройте приложение.',
			'appUpdate.connectsAfterInstall' => 'VPN подключится сам после установки.',
			'appUpdate.autostartPath' => 'Настройки › Подключение › Запускать автоматически',
			'appUpdate.failed.network' => 'Нет соединения. Загрузка прервана.',
			'appUpdate.failed.damaged' => 'Файл повреждён и удалён.',
			'appUpdate.failed.refused' => 'Android не установил обновление.',
			'appUpdate.tryAgain' => 'Повторить',
			'appUpdate.openRelease' => 'Открыть релиз',
			'appUpdate.allow.title' => 'Разрешить установку из ${_root.appName}',
			'appUpdate.allow.line' => 'Android спросит один раз. Включите «Разрешить установку из этого источника» и вернитесь.',
			'appUpdate.openSettings' => 'Открыть настройки',
			'appUpdate.tvAllow.line' => 'Android устанавливает обновления только из разрешённых приложений.',
			'appUpdate.tvAllow.steps' => 'Откройте настройки, включите ${_root.appName} и нажмите «Назад».',
			'appUpdate.tvAllow.where' => 'Если настройки не открываются',
			'appUpdate.tvAllow.path' => 'Настройки › Настройки устройства › Безопасность и ограничения › Неизвестные источники',
			_ => null,
		};
	}
}
