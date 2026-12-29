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
class TranslationsTr extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsTr({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.tr,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <tr>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final TranslationsTr _root = this; // ignore: unused_field

	@override 
	TranslationsTr $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsTr(meta: meta ?? this.$meta);

	// Translations
	@override String get appName => 'Glitch';
	@override late final _Translations$navigation$tr navigation = _Translations$navigation$tr._(_root);
	@override late final _Translations$common$tr common = _Translations$common$tr._(_root);
	@override late final _Translations$connect$tr connect = _Translations$connect$tr._(_root);
	@override late final _Translations$connectFailure$tr connectFailure = _Translations$connectFailure$tr._(_root);
	@override late final _Translations$connectionInfo$tr connectionInfo = _Translations$connectionInfo$tr._(_root);
	@override late final _Translations$logs$tr logs = _Translations$logs$tr._(_root);
	@override late final _Translations$inspector$tr inspector = _Translations$inspector$tr._(_root);
	@override late final _Translations$stream$tr stream = _Translations$stream$tr._(_root);
	@override late final _Translations$shareSheet$tr shareSheet = _Translations$shareSheet$tr._(_root);
	@override late final _Translations$record$tr record = _Translations$record$tr._(_root);
	@override late final _Translations$home$tr home = _Translations$home$tr._(_root);
	@override late final _Translations$addConfig$tr addConfig = _Translations$addConfig$tr._(_root);
	@override late final _Translations$editConfig$tr editConfig = _Translations$editConfig$tr._(_root);
	@override late final _Translations$configImport$tr configImport = _Translations$configImport$tr._(_root);
	@override late final _Translations$storeFailure$tr storeFailure = _Translations$storeFailure$tr._(_root);
	@override late final _Translations$providerGroup$tr providerGroup = _Translations$providerGroup$tr._(_root);
	@override late final _Translations$subscription$tr subscription = _Translations$subscription$tr._(_root);
	@override late final _Translations$serverSelection$tr serverSelection = _Translations$serverSelection$tr._(_root);
	@override late final _Translations$ping$tr ping = _Translations$ping$tr._(_root);
	@override late final _Translations$statusBar$tr statusBar = _Translations$statusBar$tr._(_root);
	@override late final _Translations$duration$tr duration = _Translations$duration$tr._(_root);
	@override late final _Translations$url$tr url = _Translations$url$tr._(_root);
	@override late final _Translations$geo$tr geo = _Translations$geo$tr._(_root);
	@override late final _Translations$routingRules$tr routingRules = _Translations$routingRules$tr._(_root);
	@override late final _Translations$balancer$tr balancer = _Translations$balancer$tr._(_root);
	@override late final _Translations$settings$tr settings = _Translations$settings$tr._(_root);
	@override late final _Translations$routingImport$tr routingImport = _Translations$routingImport$tr._(_root);
	@override late final _Translations$routingLink$tr routingLink = _Translations$routingLink$tr._(_root);
	@override late final _Translations$diagnostics$tr diagnostics = _Translations$diagnostics$tr._(_root);
	@override late final _Translations$accessibility$tr accessibility = _Translations$accessibility$tr._(_root);
	@override late final _Translations$tray$tr tray = _Translations$tray$tr._(_root);
	@override late final _Translations$notification$tr notification = _Translations$notification$tr._(_root);
	@override late final _Translations$notificationCentre$tr notificationCentre = _Translations$notificationCentre$tr._(_root);
	@override late final _Translations$subscriptionDetails$tr subscriptionDetails = _Translations$subscriptionDetails$tr._(_root);
	@override late final _Translations$linkConfirm$tr linkConfirm = _Translations$linkConfirm$tr._(_root);
	@override late final _Translations$hotspot$tr hotspot = _Translations$hotspot$tr._(_root);
	@override late final _Translations$proxy$tr proxy = _Translations$proxy$tr._(_root);
	@override late final _Translations$deviceLink$tr deviceLink = _Translations$deviceLink$tr._(_root);
	@override late final _Translations$scanner$tr scanner = _Translations$scanner$tr._(_root);
	@override late final _Translations$onboarding$tr onboarding = _Translations$onboarding$tr._(_root);
	@override late final _Translations$vpnConsent$tr vpnConsent = _Translations$vpnConsent$tr._(_root);
	@override late final _Translations$batteryRequest$tr batteryRequest = _Translations$batteryRequest$tr._(_root);
	@override late final _Translations$linkWarning$tr linkWarning = _Translations$linkWarning$tr._(_root);
	@override late final _Translations$appUpdate$tr appUpdate = _Translations$appUpdate$tr._(_root);
}

// Path: navigation
class _Translations$navigation$tr extends Translations$navigation$en {
	_Translations$navigation$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get home => 'Ana sayfa';
	@override String get info => 'Bilgi';
	@override String get settings => 'Ayarlar';
}

// Path: common
class _Translations$common$tr extends Translations$common$en {
	_Translations$common$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get cancel => 'İptal';
	@override String get add => 'Ekle';
	@override String get edit => 'Düzenle';
	@override String get done => 'Bitti';
	@override String get save => 'Kaydet';
	@override String get delete => 'Sil';
	@override String get undo => 'Geri al';
	@override String get refresh => 'Yenile';
	@override String get search => 'Ara';
	@override String get fold => 'Daralt';
	@override String get unfold => 'Genişlet';
	@override String get skip => 'Atla';
	@override String get next => 'İleri';
	@override String get back => 'Geri';
	@override String get kContinue => 'Devam';
	@override String get notNow => 'Şimdi değil';
	@override String get scanWithPhone => 'Telefonunuzun kamerasıyla tarayın';
	@override String get close => 'Kapat';
	@override String get show => 'Göster';
	@override String get noInternet => 'İnternet yok';
}

// Path: connect
class _Translations$connect$tr extends Translations$connect$en {
	_Translations$connect$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get connect => 'BAĞLAN';
	@override String get disconnect => 'KES';
	@override String get error => 'TEKRAR DENE';
}

// Path: connectFailure
class _Translations$connectFailure$tr extends Translations$connectFailure$en {
	_Translations$connectFailure$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get nothingSelected => 'Bağlanılacak bir şey yok';
	@override String get permissionDenied => 'VPN izni reddedildi';
	@override String get selectionNotSaved => 'Seçim kaydedilemedi ve bir sonraki açılışta kaybolacak';
	@override String get coreConflict => 'Başka bir VPN etkin';
	@override String get tunnelLost => 'VPN\'i sistem kapattı';
	@override String get other => 'VPN başlatılamadı';
	@override String couldNotSwitch({required Object server}) => 'Geçilemedi. Hâlâ ${server} sunucusunda.';
	@override String get changeNotApplied => 'Değişiklik uygulanamadı';
	@override String get switchUnconfirmed => 'Sunucu değişikliği doğrulanamadı';
	@override String portInUse({required Object port}) => '${port} portu kullanımda';
	@override String get notEnoughStorage => 'Yetersiz depolama alanı';
	@override String get systemProxyRefused => 'Windows sistem proxy\'sine izin vermedi';
	@override String get serverNotSupported => 'Sunucu desteklenmiyor';
	@override String notSupportedInEngine({required Object engine}) => '${engine} tarafından desteklenmiyor';
	@override String get serviceNotRunning => 'VPN hizmeti çalışmıyor';
	@override String get alwaysOnElsewhere => 'Sürekli VPN: başka uygulama';
	@override String get alwaysOnBlocksProxy => 'Sürekli VPN proxy\'yi engelliyor';
	@override String get appAlreadyRunning => '${_root.appName} zaten çalışıyor';
	@override String get invalidRule => 'Kuralda hata';
}

// Path: connectionInfo
class _Translations$connectionInfo$tr extends Translations$connectionInfo$en {
	_Translations$connectionInfo$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Bağlantı bilgisi';
	@override String get provider => 'Sağlayıcı';
	@override String get serverName => 'Sunucu Adı';
	@override String get country => 'Ülke';
	@override String get protocol => 'Protokol';
	@override String get ipv4 => 'IPv4';
	@override String get ipv6 => 'IPv6';
	@override late final _Translations$connectionInfo$address$tr address = _Translations$connectionInfo$address$tr._(_root);
	@override String get downloaded => 'İndirilen';
	@override String get uploaded => 'Yüklenen';
	@override String get duration => 'Süre';
	@override String get notSelected => 'Sunucu seçilmedi';
	@override late final _Translations$connectionInfo$live$tr live = _Translations$connectionInfo$live$tr._(_root);
	@override late final _Translations$connectionInfo$state$tr state = _Translations$connectionInfo$state$tr._(_root);
}

// Path: logs
class _Translations$logs$tr extends Translations$logs$en {
	_Translations$logs$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Günlükler';
	@override String get level => 'Günlük düzeyi';
	@override String get levelHead => 'Düzey';
	@override late final _Translations$logs$levels$tr levels = _Translations$logs$levels$tr._(_root);
	@override String get search => 'Günlüklerde ara';
}

// Path: inspector
class _Translations$inspector$tr extends Translations$inspector$en {
	_Translations$inspector$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Yönlendirme inceleyicisi';
	@override String get search => 'Hostlarda ara';
	@override String get networkHead => 'Ağ';
	@override String get hostHead => 'Host';
	@override String get startRecording => 'Kaydı başlat';
	@override String get stopRecording => 'Durdur';
	@override String timeLeft({required Object time}) => '${time} kaldı';
	@override String get nothingRecorded => 'Hiçbir şey kaydedilmedi';
	@override String get noRoutes => 'Rota yok';
	@override String get routes => 'Rotalar';
	@override String routeCount({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: '${count} rota',
	);
}

// Path: stream
class _Translations$stream$tr extends Translations$stream$en {
	_Translations$stream$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get pause => 'Duraklat';
	@override String get resume => 'Sürdür';
	@override String get clear => 'Temizle';
}

// Path: shareSheet
class _Translations$shareSheet$tr extends Translations$shareSheet$en {
	_Translations$shareSheet$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get hideAppNames => 'Uygulama adlarını gizle';
	@override String get copy => 'Kopyala';
}

// Path: record
class _Translations$record$tr extends Translations$record$en {
	_Translations$record$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get time => 'Zaman';
	@override String get level => 'Düzey';
	@override String get component => 'Bileşen';
	@override String get message => 'Mesaj';
	@override String get network => 'Ağ';
	@override String get source => 'Kaynak';
	@override String get inbound => 'Inbound';
	@override String get outbound => 'Outbound';
	@override String get rule => 'Kural';
	@override String get port => 'Port';
	@override String get engine => 'Motor';
	@override String get copyJson => 'JSON\'u kopyala';
	@override String notReported({required Object engine}) => '${engine} bildirmiyor';
}

// Path: home
class _Translations$home$tr extends Translations$home$en {
	_Translations$home$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override late final _Translations$home$exit$tr exit = _Translations$home$exit$tr._(_root);
	@override String get balancer => 'Dengeleyici';
	@override String updated({required Object date}) => 'Güncellendi: ${date}';
	@override late final _Translations$home$empty$tr empty = _Translations$home$empty$tr._(_root);
	@override String get delete => 'Sil';
	@override late final _Translations$home$confirmDelete$tr confirmDelete = _Translations$home$confirmDelete$tr._(_root);
	@override String get rename => 'Yeniden adlandır';
	@override late final _Translations$home$deleteServer$tr deleteServer = _Translations$home$deleteServer$tr._(_root);
	@override late final _Translations$home$status$tr status = _Translations$home$status$tr._(_root);
	@override String get killSwitchHolds => 'Kill switch interneti engelliyor';
	@override late final _Translations$home$action$tr action = _Translations$home$action$tr._(_root);
}

// Path: addConfig
class _Translations$addConfig$tr extends Translations$addConfig$en {
	_Translations$addConfig$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Yapılandırma ekle';
	@override String get titleShort => 'Yapılandırma ekle';
	@override String get submit => 'Ekle';
	@override String added({required Object count}) => '${count} eklendi';
	@override String duplicates({required Object count}) => '${count} zaten grupta';
	@override String rejected({required Object count}) => '${count} okunamadı';
	@override String unstored({required Object count}) => '${count} kaydedilemedi';
	@override String get unsupportedFormat => 'desteklenmeyen biçim';
	@override String rejectedEntry({required Object entry, required Object reason}) => '${entry}: ${reason}';
	@override String get addedTitle => 'Abonelik eklendi';
	@override String get fieldPlaceholder => 'Yapılandırma veya abonelik bağlantısı yapıştırın';
	@override String get tvReceiveFromPhone => 'Telefondan veya bilgisayardan al';
	@override String get tvReceiveTitle => 'Başka bir cihazdan al';
	@override String get tvTypeLink => 'Bağlantı yaz';
	@override String get tvImportFromFile => 'Dosyadan içe aktar';
	@override String get tvFileUnreadable => 'Dosya okunamadı';
	@override String get tvFieldPlaceholder => 'Yapılandırma veya abonelik bağlantısı';
	@override String get insecureLink => 'güvensiz http bağlantısı';
	@override String get localLink => 'yerel adrese bağlantı';
	@override String get fetching => 'Sunucular getiriliyor…';
	@override String get subscriptionKind => 'Abonelik';
	@override String get valid => 'geçerli';
	@override String get done => 'Bitti';
	@override late final _Translations$addConfig$camera$tr camera = _Translations$addConfig$camera$tr._(_root);
	@override late final _Translations$addConfig$formats$tr formats = _Translations$addConfig$formats$tr._(_root);
	@override late final _Translations$addConfig$facts$tr facts = _Translations$addConfig$facts$tr._(_root);
	@override late final _Translations$addConfig$failure$tr failure = _Translations$addConfig$failure$tr._(_root);
	@override late final _Translations$addConfig$exit$tr exit = _Translations$addConfig$exit$tr._(_root);
	@override String appLinks({required Object app}) => '${app} bağlantıları desteklenmiyor';
	@override String get oneLinkOnly => 'Yalnızca bir bağlantı girilebilir';
	@override String get noLinkOrConfig => 'Bağlantı veya yapılandırma bulunamadı';
}

// Path: editConfig
class _Translations$editConfig$tr extends Translations$editConfig$en {
	_Translations$editConfig$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Yapılandırmayı düzenle';
	@override String severalServers({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: '${n} sunucu bulundu, yalnızca birini tutun',
	);
	@override String get duplicate => 'Zaten ${_root.serverSelection.myOwnServers} içinde';
	@override late final _Translations$editConfig$discard$tr discard = _Translations$editConfig$discard$tr._(_root);
}

// Path: configImport
class _Translations$configImport$tr extends Translations$configImport$en {
	_Translations$configImport$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get openLosesInput => 'Bağlantı açılsın mı? Girdikleriniz kaybolacak';
	@override String get openStopsDiagnostics => 'Bağlantı açılsın mı? Tanılama duracak';
	@override String get openDropsPrevious => 'Bağlantı açılsın mı? Önceki eklenmeyecek';
	@override String get openEndsTvLink => 'Bağlantı açılsın mı? TV ile bağlantı kesilecek';
	@override String get openLosesReport => 'Bağlantı açılsın mı? Rapor kaybolacak';
	@override String get openLosesReceived => 'Bağlantı açılsın mı? Alınan yapılandırma kaybolacak';
	@override String get fullAccessAmneziaKey => 'Tam erişimli AmneziaVPN anahtarı';
	@override String unsupportedScheme({required Object scheme}) => '“${scheme}” şeması desteklenmiyor';
	@override String get notAConfigLink => 'Bu bir yapılandırma bağlantısı değil';
	@override String get malformedLink => 'Bağlantı okunamadı';
	@override String get missingEndpoint => 'Bağlantıda sunucu adresi yok';
}

// Path: storeFailure
class _Translations$storeFailure$tr extends Translations$storeFailure$en {
	_Translations$storeFailure$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kayıtlı sunucular yüklenemedi';
	@override String get keyUnavailable => 'Sistem anahtar zinciri yanıt vermiyor';
	@override String get unavailableHere => 'Bu cihazda kayıtlı verilere erişilemiyor';
	@override String get startOver => 'Baştan başla';
	@override String get windowsPassword => 'Windows parolası sıfırlandıysa eski parolaya dönmek erişimi geri sağlayabilir.';
	@override String get confirm => 'Baştan başlansın mı?';
	@override String get loss => 'Abonelikler, sunucular, kurallar ve ayarlar dahil bu cihazdaki tüm ${_root.appName} verileri silinecek.';
	@override String get deleteData => 'Verileri sil';
	@override String get unreadable => 'Yerel veritabanı açılamadı.';
	@override String get notSaved => 'Yerel veritabanına yazılamadı, bu yüzden bu değişiklik kaydedilmedi.';
	@override String get retry => 'Yeniden dene';
}

// Path: providerGroup
class _Translations$providerGroup$tr extends Translations$providerGroup$en {
	_Translations$providerGroup$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String permanent({required Object name}) => '“${name}” silinemez';
	@override String get nameEmpty => 'Ad boş olamaz';
	@override String get missing => 'Bu grup artık mevcut değil';
	@override String get serverNameEmpty => 'Ad boş olamaz';
	@override String get serverMissing => 'Bu sunucu artık yok';
	@override String serverManaged({required Object name}) => 'Sunucuları “${name}” yönetir';
	@override String serverConnected({required Object name}) => 'Şu anda “${name}” üzerinden bağlısınız. Silmek için bağlantıyı kesin';
	@override String groupConnected({required Object name}) => 'Şu anda “${name}” içindeki bir sunucu üzerinden bağlısınız. Grubu silmek için bağlantıyı kesin';
	@override String serverGroupMissing({required Object name}) => '“${name}” geri getirilemiyor, çünkü ait olduğu grup artık yok';
	@override String serverAlreadyInGroup({required Object name}) => '“${name}” geri getirilemiyor, çünkü aynı bağlantı grupta yeniden var';
}

// Path: subscription
class _Translations$subscription$tr extends Translations$subscription$en {
	_Translations$subscription$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get updating => 'Güncelleniyor…';
	@override String get urlInvalid => 'Bu bir abonelik adresi değil';
	@override String limit({required Object value}) => 'Sınır: ${value}';
	@override String limitReached({required Object value}) => 'Sınır (doldu): ${value}';
	@override String expires({required Object date}) => 'Bitiş: ${date}';
	@override String get expired => 'Süresi doldu';
	@override String get insecure => 'Uyarı: sağlayıcı güvensiz bağlantı (http) kullanıyor';
	@override String get paymentRequired => 'Ödeme gerekli. Sağlayıcıyla iletişime geçin';
	@override String get updateFailed => 'Güncellenemedi, yeniden denenecek';
	@override String get updateRejected => 'Sağlayıcı güncellemeyi reddetti';
	@override late final _Translations$subscription$expiresIn$tr expiresIn = _Translations$subscription$expiresIn$tr._(_root);
	@override String refill({required Object date}) => 'sıfırlanma: ${date}';
	@override String resetsOn({required Object date}) => 'sıfırlanma: ${date}';
	@override String updatedAt({required Object date}) => '${date} tarihinde güncellendi';
	@override String get geoFilesNotDownloaded => 'Henüz indirilmedi';
	@override late final _Translations$subscription$noServers$tr noServers = _Translations$subscription$noServers$tr._(_root);
	@override late final _Translations$subscription$bypassKillSwitch$tr bypassKillSwitch = _Translations$subscription$bypassKillSwitch$tr._(_root);
	@override String triedAtNext({required Object time, required Object next}) => 'Son deneme ${time}, sonraki ${next}';
	@override String triedAt({required Object time}) => 'Son deneme ${time}';
	@override String get pasteLink => 'Bağlantı yapıştır';
}

// Path: serverSelection
class _Translations$serverSelection$tr extends Translations$serverSelection$en {
	_Translations$serverSelection$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get favourites => 'Favoriler';
	@override String get noResults => 'Sunucu bulunamadı';
	@override late final _Translations$serverSelection$serverMenu$tr serverMenu = _Translations$serverSelection$serverMenu$tr._(_root);
	@override String get update => 'Güncelle';
	@override String get myOwnServers => 'Kendi sunucularım';
	@override String get chooseProvider => 'Sağlayıcı seç';
	@override late final _Translations$serverSelection$search$tr search = _Translations$serverSelection$search$tr._(_root);
	@override late final _Translations$serverSelection$auto$tr auto = _Translations$serverSelection$auto$tr._(_root);
	@override late final _Translations$serverSelection$meta$tr meta = _Translations$serverSelection$meta$tr._(_root);
	@override String serverCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: '${n} sunucu',
	);
	@override String get pingAll => 'Tüm ping\'leri ölç';
	@override String get stop => 'Durdur';
	@override String stopPing({required Object total, required Object measured}) => 'Ping ölçümünü durdur, ${total} içinde ${measured}';
	@override String get updateAll => 'Tümünü güncelle';
	@override String updateAllFailed({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: '${n} abonelik güncellenemedi',
	);
	@override late final _Translations$serverSelection$summary$tr summary = _Translations$serverSelection$summary$tr._(_root);
	@override String get account => 'Hesap';
	@override String get renew => 'Uzat';
	@override String get support => 'Destek';
	@override String get details => 'Ayrıntılar';
	@override String get share => 'Paylaş';
	@override late final _Translations$serverSelection$shareRows$tr shareRows = _Translations$serverSelection$shareRows$tr._(_root);
	@override String get change => 'Değiştir';
	@override String get unencrypted => 'şifresiz';
	@override String get tlsUnverified => 'TLS doğrulanmadı';
	@override late final _Translations$serverSelection$table$tr table = _Translations$serverSelection$table$tr._(_root);
}

// Path: ping
class _Translations$ping$tr extends Translations$ping$en {
	_Translations$ping$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get unit => 'ms';
	@override String get unavailable => 'yok';
}

// Path: statusBar
class _Translations$statusBar$tr extends Translations$statusBar$en {
	_Translations$statusBar$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get subscriptions => 'Abonelikler';
	@override String get none => 'henüz yok';
	@override String get manageAll => 'Tümünü yönet';
	@override String more({required Object n}) => '${n} daha';
	@override String get nothingRunningLow => 'azalan yok';
}

// Path: duration
class _Translations$duration$tr extends Translations$duration$en {
	_Translations$duration$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get hours => 'sa';
}

// Path: url
class _Translations$url$tr extends Translations$url$en {
	_Translations$url$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get schemeUnsupported => 'Yalnızca http ve https adresleri desteklenir';
}

// Path: geo
class _Translations$geo$tr extends Translations$geo$en {
	_Translations$geo$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get sourceMissing => 'Bu geo veritabanı artık yok';
	@override String get prepFailed => 'Geo veritabanları hazırlanamadı';
	@override String get filesDamaged => 'Geo dosyaları bozuk';
	@override String get sitesBypassVpn => 'Trafiğin bir kısmı VPN dışında';
	@override String get sitesBypassProxy => 'Trafiğin bir kısmı proxy dışında';
	@override late final _Translations$geo$refresh$tr refresh = _Translations$geo$refresh$tr._(_root);
}

// Path: routingRules
class _Translations$routingRules$tr extends Translations$routingRules$en {
	_Translations$routingRules$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get groupMissing => 'Bu kural grubu artık yok';
	@override String groupManaged({required Object name}) => '“${name}” kuralları her güncellemede değiştirilir';
	@override String get ruleMissing => 'Bu kural artık yok';
	@override String get valueEmpty => 'Değer boş olamaz';
	@override String get appCannotReject => 'Uygulama kuralı trafiği yönlendirir, engelleyemez';
	@override String entryInvalid({required Object value}) => '“${value}” bu uygulamanın uygulayabileceği bir kural değil';
}

// Path: balancer
class _Translations$balancer$tr extends Translations$balancer$en {
	_Translations$balancer$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get xrayTitle => 'Xray dengeleyici';
	@override String get mihomoTitle => 'Mihomo dengeleyici';
	@override String get kDefault => 'Varsayılan';
	@override String get leastping => 'En düşük gecikme';
	@override String get random => 'Rastgele';
	@override String get roundrobin => 'Sırayla';
	@override String get urlTest => 'URL testi';
	@override String get fallback => 'Yedek';
	@override String get loadBalance => 'Yük dengeleme';
	@override String get loadBalanceHash => 'Yük dengeleme (hash)';
}

// Path: settings
class _Translations$settings$tr extends Translations$settings$en {
	_Translations$settings$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ayarlar';
	@override String get interfaceSection => 'Arayüz';
	@override String get connectionSection => 'Bağlantı';
	@override String get announcementsSection => 'Duyurular';
	@override late final _Translations$settings$reduceMotion$tr reduceMotion = _Translations$settings$reduceMotion$tr._(_root);
	@override String get minimizeToTrayOnClose => 'Kapatınca tepsiye küçült';
	@override String get launchAtSignIn => 'Oturum açınca başlat';
	@override late final _Translations$settings$homeStyle$tr homeStyle = _Translations$settings$homeStyle$tr._(_root);
	@override late final _Translations$settings$connectButton$tr connectButton = _Translations$settings$connectButton$tr._(_root);
	@override late final _Translations$settings$advancedSettings$tr advancedSettings = _Translations$settings$advancedSettings$tr._(_root);
	@override late final _Translations$settings$language$tr language = _Translations$settings$language$tr._(_root);
	@override late final _Translations$settings$theme$tr theme = _Translations$settings$theme$tr._(_root);
	@override late final _Translations$settings$scale$tr scale = _Translations$settings$scale$tr._(_root);
	@override late final _Translations$settings$hwid$tr hwid = _Translations$settings$hwid$tr._(_root);
	@override late final _Translations$settings$routing$tr routing = _Translations$settings$routing$tr._(_root);
	@override late final _Translations$settings$dns$tr dns = _Translations$settings$dns$tr._(_root);
	@override late final _Translations$settings$disableIpv6$tr disableIpv6 = _Translations$settings$disableIpv6$tr._(_root);
	@override late final _Translations$settings$disableUdp$tr disableUdp = _Translations$settings$disableUdp$tr._(_root);
	@override late final _Translations$settings$tlsFingerprint$tr tlsFingerprint = _Translations$settings$tlsFingerprint$tr._(_root);
	@override late final _Translations$settings$pingAddress$tr pingAddress = _Translations$settings$pingAddress$tr._(_root);
	@override String get connectOnLaunch => 'Açılışta bağlan';
	@override late final _Translations$settings$autostart$tr autostart = _Translations$settings$autostart$tr._(_root);
	@override late final _Translations$settings$tab$tr tab = _Translations$settings$tab$tr._(_root);
	@override String get aboutSection => 'Hakkında';
	@override late final _Translations$settings$engine$tr engine = _Translations$settings$engine$tr._(_root);
	@override late final _Translations$settings$mimic$tr mimic = _Translations$settings$mimic$tr._(_root);
	@override late final _Translations$settings$updates$tr updates = _Translations$settings$updates$tr._(_root);
	@override String get backgroundWifiOnly => 'Arka plan indirmeleri yalnızca Wi-Fi\'de';
	@override late final _Translations$settings$about$tr about = _Translations$settings$about$tr._(_root);
	@override late final _Translations$settings$killSwitch$tr killSwitch = _Translations$settings$killSwitch$tr._(_root);
	@override late final _Translations$settings$notifications$tr notifications = _Translations$settings$notifications$tr._(_root);
}

// Path: routingImport
class _Translations$routingImport$tr extends Translations$routingImport$en {
	_Translations$routingImport$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Yönlendirme profilini içe aktar';
	@override String get name => 'Ad';
	@override String get rules => 'Kurallar';
	@override String get dnsThroughVpn => 'VPN üzerinden DNS';
	@override String get dnsBypassVpn => 'VPN\'i atlayan DNS';
	@override String get nameTaken => 'Bu adda bir grup zaten var';
	@override String outsideVpn({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: '${n} kural trafiği VPN dışına gönderiyor',
	);
}

// Path: routingLink
class _Translations$routingLink$tr extends Translations$routingLink$en {
	_Translations$routingLink$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override late final _Translations$routingLink$refused$tr refused = _Translations$routingLink$refused$tr._(_root);
}

// Path: diagnostics
class _Translations$diagnostics$tr extends Translations$diagnostics$en {
	_Translations$diagnostics$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Tanılama';
	@override String get reportTitle => 'Tanılama raporu';
	@override String get checkAddresses => 'Kontrol adresleri';
	@override String get addAddress => 'Adres ekle';
	@override String get addressRemoved => 'Adres kaldırıldı';
	@override String get run => 'Çalıştır';
	@override String get stop => 'Durdur';
	@override String get waiting => 'Bekliyor';
	@override String get connect => 'Bağlantı';
	@override String get checks => 'Test';
	@override String progress({required num n, required Object done}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: '${done} / ${n} sunucu',
	);
	@override String serversToCheck({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: '${n} sunucu, ${checked} tanesi denetlenecek',
	);
	@override String answering({required num n, required Object answering}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: '${answering} / ${n} sunucu yanıt veriyor',
	);
	@override String stoppedAt({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'Durduruldu: ${checked} / ${n} sunucu',
	);
	@override String get openProviderSupport => 'Sağlayıcı desteğini aç';
	@override String get saveFailed => 'Rapor kaydedilemedi';
	@override late final _Translations$diagnostics$failure$tr failure = _Translations$diagnostics$failure$tr._(_root);
	@override late final _Translations$diagnostics$discard$tr discard = _Translations$diagnostics$discard$tr._(_root);
}

// Path: accessibility
class _Translations$accessibility$tr extends Translations$accessibility$en {
	_Translations$accessibility$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get addFavourite => 'Favorilere ekle';
	@override String get removeFavourite => 'Favorilerden kaldır';
	@override String get pingServer => 'Sunucunun ping\'ini ölç';
	@override String get add => 'Yapılandırma ekle';
	@override String get scanQr => 'QR kodunu tara';
	@override String get notifications => 'Bildirimler';
	@override String get back => 'Geri';
	@override String get backToTop => 'Başa dön';
	@override String get close => 'Kapat';
	@override String get minimize => 'Küçült';
	@override String get paste => 'Yapıştır';
	@override String get update => 'Güncelle';
	@override String get copy => 'Kopyala';
	@override String get share => 'Paylaş';
	@override String get showAddress => 'Adresi göster';
	@override String get hideAddress => 'Adresi gizle';
	@override String get moreOptions => 'Diğer seçenekler';
	@override String get connect => 'Bağlan';
	@override String get disconnect => 'Bağlantıyı kes';
	@override String get cancelConnection => 'Bağlanmayı iptal et';
	@override String get retry => 'Yeniden dene';
	@override String get connecting => 'Bağlanıyor';
}

// Path: tray
class _Translations$tray$tr extends Translations$tray$en {
	_Translations$tray$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override late final _Translations$tray$status$tr status = _Translations$tray$status$tr._(_root);
	@override String get connect => 'Bağlan';
	@override String get disconnect => 'Bağlantıyı kes';
	@override String get showWindow => 'Pencereyi göster';
	@override String get quit => '${_root.appName}\'ten çık';
	@override String tooltip({required Object status}) => '${_root.appName}\n${status}';
	@override late final _Translations$tray$firstClose$tr firstClose = _Translations$tray$firstClose$tr._(_root);
	@override String proxy({required Object address}) => 'Proxy ${address}';
	@override String systemProxy({required Object address}) => 'Sistem proxy\'si ${address}';
	@override String get signInNeedsAdministrator => 'VPN bağlı değil. Yönetici izni gerekiyor';
	@override String get signInKillSwitch => 'Kill switch interneti engelliyor';
}

// Path: notification
class _Translations$notification$tr extends Translations$notification$en {
	_Translations$notification$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => _root.appName;
	@override String get channel => 'VPN durumu';
	@override String get connecting => 'Bağlanıyor…';
	@override String get connected => 'Bağlandı';
	@override String get disconnecting => 'Bağlantı kesiliyor…';
	@override String get disconnectAction => 'Bağlantıyı kes';
	@override late final _Translations$notification$units$tr units = _Translations$notification$units$tr._(_root);
	@override String get channelUpdates => 'Uygulama güncellemeleri';
	@override String get channelAnnouncements => 'Duyurular';
	@override String proxy({required Object address}) => 'Proxy ${address}';
}

// Path: notificationCentre
class _Translations$notificationCentre$tr extends Translations$notificationCentre$en {
	_Translations$notificationCentre$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Bildirimler';
	@override String get empty => 'Bildirim yok';
	@override late final _Translations$notificationCentre$time$tr time = _Translations$notificationCentre$time$tr._(_root);
	@override String get markAllRead => 'Tümünü okundu işaretle';
	@override String get settings => 'Bildirim ayarları';
	@override String get clearAll => 'Tümünü temizle';
	@override String get cleared => 'Bildirimler silindi';
	@override String get dismiss => 'Kaldır';
	@override String get unread => 'Okunmadı';
	@override late final _Translations$notificationCentre$group$tr group = _Translations$notificationCentre$group$tr._(_root);
	@override late final _Translations$notificationCentre$kind$tr kind = _Translations$notificationCentre$kind$tr._(_root);
	@override String several({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: '${n} yeni bildirim',
	);
	@override String get private => 'Yeni bildirim';
}

// Path: subscriptionDetails
class _Translations$subscriptionDetails$tr extends Translations$subscriptionDetails$en {
	_Translations$subscriptionDetails$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Abonelik ayrıntıları';
	@override late final _Translations$subscriptionDetails$section$tr section = _Translations$subscriptionDetails$section$tr._(_root);
	@override late final _Translations$subscriptionDetails$row$tr row = _Translations$subscriptionDetails$row$tr._(_root);
	@override String get intervalAuto => 'Otomatik';
	@override String get fromSettings => 'Ayarlardan';
}

// Path: linkConfirm
class _Translations$linkConfirm$tr extends Translations$linkConfirm$en {
	_Translations$linkConfirm$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override late final _Translations$linkConfirm$section$tr section = _Translations$linkConfirm$section$tr._(_root);
	@override late final _Translations$linkConfirm$row$tr row = _Translations$linkConfirm$row$tr._(_root);
}

// Path: hotspot
class _Translations$hotspot$tr extends Translations$hotspot$en {
	_Translations$hotspot$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Wi-Fi erişim noktası';
	@override late final _Translations$hotspot$state$tr state = _Translations$hotspot$state$tr._(_root);
	@override late final _Translations$hotspot$reason$tr reason = _Translations$hotspot$reason$tr._(_root);
	@override late final _Translations$hotspot$unavailable$tr unavailable = _Translations$hotspot$unavailable$tr._(_root);
	@override String get retry => 'Yeniden dene';
	@override String get share => 'Wi-Fi\'yi paylaş';
	@override String get network => 'Wi-Fi ağı';
	@override String get name => 'Ağ adı';
	@override String get password => 'Parola';
	@override String passwordShort({required Object min}) => 'En az ${min} karakter';
	@override String passwordLong({required Object max}) => 'En fazla ${max} karakter';
	@override String get passwordChars => 'Yalnızca Latin harfleri, rakamlar ve simgeler';
	@override String blockLimit({required Object max}) => 'En fazla ${max} cihaz engellenebilir';
	@override String get band => 'Bant';
	@override String get bandAuto => 'Otomatik';
	@override String get band24 => '2,4 GHz';
	@override String get band5 => '5 GHz';
	@override String get blockWithoutVpn => 'VPN olmadan bağlantıları engelle';
	@override String get blockLockedByKillSwitch => 'Kill switch açık';
	@override String get devices => 'Cihazlar';
	@override String deviceCount({required Object count, required Object max}) => '${count} / ${max}';
	@override String get noDevices => 'Bağlı cihaz yok';
	@override String get unnamedDevice => 'Adsız cihaz';
	@override String get block => 'Engelle';
	@override String get unblock => 'Engeli kaldır';
	@override String get blocked => 'Engellendi';
	@override String get showPassword => 'Parolayı göster';
	@override String get hidePassword => 'Parolayı gizle';
	@override String get newPassword => 'Yeni parola';
}

// Path: proxy
class _Translations$proxy$tr extends Translations$proxy$en {
	_Translations$proxy$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override late final _Translations$proxy$mode$tr mode = _Translations$proxy$mode$tr._(_root);
	@override String get scope => 'Proxy kullanmayan uygulamalar doğrudan bağlanır';
	@override String get auth => 'Kimlik doğrulama';
	@override String get noAuth => 'Kimlik doğrulama yok';
	@override String get login => 'Kullanıcı adı';
	@override String get characters => 'Latin harfleri, rakamlar ve - . _ ~';
	@override late final _Translations$proxy$warning$tr warning = _Translations$proxy$warning$tr._(_root);
	@override late final _Translations$proxy$port$tr port = _Translations$proxy$port$tr._(_root);
	@override late final _Translations$proxy$disableAuth$tr disableAuth = _Translations$proxy$disableAuth$tr._(_root);
	@override String get notRunning => 'Proxy çalışmıyor';
	@override String get systemNotRunning => 'Sistem proxy\'si çalışmıyor';
	@override String get copyAsUrl => 'URL olarak kopyala';
}

// Path: deviceLink
class _Translations$deviceLink$tr extends Translations$deviceLink$en {
	_Translations$deviceLink$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get sendToTv => 'TV\'ye gönder';
	@override String get receiveFromTv => 'TV\'den al';
	@override String get sendToAnotherDevice => 'Başka cihaza gönder';
	@override String get chooseSendToTv => 'Diğer cihazdaki ${_root.appName}\'te “TV\'ye gönder” seçin, ardından adresi ve kodu girin';
	@override String get chooseReceiveFromTv => 'Diğer cihazdaki ${_root.appName}\'te “TV\'den al” seçin, ardından adresi ve kodu girin';
	@override String get scanWithCamera => 'Telefonunuzun kamerasıyla tarayın';
	@override String get sameNetwork => 'İki cihaz da aynı ağda';
	@override String get address => 'Adres';
	@override String get code => 'Kod';
	@override String closesIn({required Object time}) => '${time} içinde kapanır';
	@override String get codeExpired => 'Kodun süresi doldu';
	@override String get newCode => 'Yeni kod';
	@override String get send => 'Gönder';
	@override String records({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: '${n} kayıt',
	);
	@override String sentTo({required Object name}) => '${name} cihazına gönderildi';
	@override String get pressAddOnTv => 'TV\'de Ekle düğmesine basın';
	@override String get codeSource => 'TV\'de QR kodunun altında gösterilir';
	@override String get connect => 'Bağlan';
	@override String wrongCode({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'Yanlış kod, ${n} deneme hakkı kaldı',
	);
	@override String get codeExpiredHint => 'Kodun süresi doldu. TV\'de Yeni kod düğmesine basın';
	@override String get pressNewCode => 'TV\'de Yeni kod düğmesine basın';
	@override String get tvNotReached => 'TV\'ye ulaşılamadı';
	@override String get scanAgain => 'Yeniden tara';
	@override String get tooLarge => 'Aktarılamayacak kadar büyük';
	@override String get connectionLost => 'Bağlantı kesildi. Yeniden deneyin';
	@override String get unreadableData => 'Veriler okunamıyor';
	@override String get closed => 'Bağlantı kapatıldı';
	@override String to({required Object name}) => 'Alıcı: ${name}';
	@override String from({required Object name}) => 'Gönderen: ${name}';
	@override String receivingFrom({required Object name}) => '${name} cihazından alınıyor';
	@override String get receivingFromAnotherDevice => 'Başka cihazdan alınıyor';
	@override String get tvName => 'TV';
	@override String get noNetwork => 'Ağ bağlantısı yok';
	@override String get noNetworkHint => 'TV\'yi Wi-Fi\'ye veya Ethernet\'e bağlayın';
	@override String sendingTo({required Object name}) => '${name} cihazına gönderiliyor';
	@override String get sendingToAnotherDevice => 'Başka cihaza gönderiliyor';
}

// Path: scanner
class _Translations$scanner$tr extends Translations$scanner$en {
	_Translations$scanner$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'QR kodunu tara';
	@override String get notGlitchCode => '${_root.appName} kodu değil';
	@override String get connecting => 'Bağlanıyor';
}

// Path: onboarding
class _Translations$onboarding$tr extends Translations$onboarding$en {
	_Translations$onboarding$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override late final _Translations$onboarding$addServers$tr addServers = _Translations$onboarding$addServers$tr._(_root);
	@override String get changeLater => 'Daha sonra Ayarlar\'dan değiştirilebilir';
	@override late final _Translations$onboarding$homeStyle$tr homeStyle = _Translations$onboarding$homeStyle$tr._(_root);
	@override late final _Translations$onboarding$mode$tr mode = _Translations$onboarding$mode$tr._(_root);
	@override String get otherWays => 'Diğer yollar';
	@override late final _Translations$onboarding$vpnDisclosure$tr vpnDisclosure = _Translations$onboarding$vpnDisclosure$tr._(_root);
	@override late final _Translations$onboarding$notifications$tr notifications = _Translations$onboarding$notifications$tr._(_root);
}

// Path: vpnConsent
class _Translations$vpnConsent$tr extends Translations$vpnConsent$en {
	_Translations$vpnConsent$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get alwaysOnElsewhere => 'Başka bir uygulama her zaman açık VPN olarak ayarlı';
	@override String get vpnSettings => 'VPN ayarları';
	@override String get taken => 'Başka bir VPN uygulaması bağlantıyı devraldı';
}

// Path: batteryRequest
class _Translations$batteryRequest$tr extends Translations$batteryRequest$en {
	_Translations$batteryRequest$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get stoppedBySystem => 'Sistem VPN\'i arka planda durdurdu';
}

// Path: linkWarning
class _Translations$linkWarning$tr extends Translations$linkWarning$en {
	_Translations$linkWarning$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Bu bağlantı açılsın mı?';
	@override String get line => 'Bu bir ${_root.appName} bağlantısı değil. Kendi sorumluluğunuzda açın.';
	@override String get open => 'Aç';
}

// Path: appUpdate
class _Translations$appUpdate$tr extends Translations$appUpdate$en {
	_Translations$appUpdate$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String title({required Object version}) => '${_root.appName} ${version}';
	@override String get installed => 'Yüklü';
	@override String get securityNote => 'Bu sürüm bir güvenlik açığını kapatıyor.';
	@override String get later => 'Sonra';
	@override String get update => 'Güncelle';
	@override late final _Translations$appUpdate$opens$tr opens = _Translations$appUpdate$opens$tr._(_root);
	@override String get install => 'Yükle';
	@override String get disconnects => 'VPN kurulum sırasında kesilir, sonra kendiliğinden yeniden bağlanır.';
	@override String get stopsDuringInstall => 'VPN kurulum sırasında durur. Yeniden bağlanmak için uygulamayı açın.';
	@override String get connectsAfterInstall => 'VPN kurulumdan sonra kendiliğinden bağlanır.';
	@override String get autostartPath => 'Ayarlar › Bağlantı › Otomatik başlat';
	@override late final _Translations$appUpdate$failed$tr failed = _Translations$appUpdate$failed$tr._(_root);
	@override String get tryAgain => 'Yeniden dene';
	@override String get openRelease => 'Sürümü aç';
	@override late final _Translations$appUpdate$allow$tr allow = _Translations$appUpdate$allow$tr._(_root);
	@override String get openSettings => 'Ayarları aç';
	@override late final _Translations$appUpdate$tvAllow$tr tvAllow = _Translations$appUpdate$tvAllow$tr._(_root);
}

// Path: connectionInfo.address
class _Translations$connectionInfo$address$tr extends Translations$connectionInfo$address$en {
	_Translations$connectionInfo$address$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get pending => 'Henüz bildirilmedi';
	@override String get disabled => 'Bu oturum için kapalı';
	@override String get failed => 'Belirlenemedi';
	@override String get absent => 'Mevcut değil';
}

// Path: connectionInfo.live
class _Translations$connectionInfo$live$tr extends Translations$connectionInfo$live$en {
	_Translations$connectionInfo$live$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String balancing({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: '${n} sunucu arasında dengeleniyor',
	);
}

// Path: connectionInfo.state
class _Translations$connectionInfo$state$tr extends Translations$connectionInfo$state$en {
	_Translations$connectionInfo$state$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get connected => 'Bağlandı';
	@override String get connecting => 'Bağlanıyor';
	@override String get tunnelGone => 'VPN kapalı, bağlanıyor';
	@override String get reconnecting => 'Yeniden bağlanıyor';
	@override String get disconnecting => 'Bağlantı kesiliyor';
	@override String get disconnected => 'Bağlı değil';
	@override String get error => 'Hata';
}

// Path: logs.levels
class _Translations$logs$levels$tr extends Translations$logs$levels$en {
	_Translations$logs$levels$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get off => 'Kapalı';
	@override String get errors => 'Error';
	@override String get info => 'Info';
	@override String get debug => 'Debug';
}

// Path: home.exit
class _Translations$home$exit$tr extends Translations$home$exit$en {
	_Translations$home$exit$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => '${_root.appName}\'ten çıkılsın mı?';
	@override String get body => 'VPN açık kalır.';
	@override String get verb => 'Çık';
}

// Path: home.empty
class _Translations$home$empty$tr extends Translations$home$empty$en {
	_Translations$home$empty$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sunucu yok';
	@override String get description => 'VPN aboneliğinizi veya kendi yapılandırmanızı ekleyin';
	@override String get action => 'Yapılandırma ekle';
}

// Path: home.confirmDelete
class _Translations$home$confirmDelete$tr extends Translations$home$confirmDelete$en {
	_Translations$home$confirmDelete$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get providerTitle => 'Sağlayıcı silinsin mi?';
	@override String get providerBody => 'Sunucuları ve yönlendirme grubu da silinir.';
	@override String get providerInUseBody => 'VPN bağlantısı kesilecek. Sağlayıcının sunucuları ve kuralları silinecek';
	@override String get serverInUseBody => 'VPN bağlantısı kesilecek';
	@override String get providerInUseKillSwitchBody => 'VPN bağlantısı kesilecek, Kill switch interneti engelleyecek. Sağlayıcının sunucuları ve kuralları silinecek';
	@override String get serverInUseKillSwitchBody => 'VPN bağlantısı kesilecek, Kill switch interneti engelleyecek';
	@override String get providerInUseProxyBody => 'Proxy bağlantısı kesilecek. Sağlayıcının sunucuları ve kuralları silinecek';
	@override String get serverInUseProxyBody => 'Proxy bağlantısı kesilecek';
	@override String get serverTitle => 'Sunucu silinsin mi?';
}

// Path: home.deleteServer
class _Translations$home$deleteServer$tr extends Translations$home$deleteServer$en {
	_Translations$home$deleteServer$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get message => 'Sunucu silindi';
	@override String get undo => 'Geri al';
}

// Path: home.status
class _Translations$home$status$tr extends Translations$home$status$en {
	_Translations$home$status$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get notConnected => 'Bağlı değil';
	@override String get noServer => 'Sunucu yok';
	@override String get collecting => 'Bilgi toplanıyor';
	@override String get switching => 'Geçiliyor';
	@override String switchingTo({required Object server}) => '${server} sunucusuna geçiliyor';
	@override String get waitingForNetwork => 'Ağ bekleniyor';
}

// Path: home.action
class _Translations$home$action$tr extends Translations$home$action$en {
	_Translations$home$action$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get changeServer => 'Sunucuyu değiştir';
	@override String get changePort => 'Portu değiştir';
	@override String get vpnMode => 'VPN modu';
	@override String get proxyMode => 'Proxy modu';
	@override String get connect => 'Bağlan';
}

// Path: addConfig.camera
class _Translations$addConfig$camera$tr extends Translations$addConfig$camera$en {
	_Translations$addConfig$camera$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get off => 'Kamera erişimi kapalı';
	@override String get allow => 'Erişime izin ver';
	@override String get unavailable => 'Kamera kullanılamıyor';
}

// Path: addConfig.formats
class _Translations$addConfig$formats$tr extends Translations$addConfig$formats$en {
	_Translations$addConfig$formats$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get toggle => 'Desteklenen biçimler';
	@override String get deepLinks => 'Deep links';
	@override String get serverLinks => 'Sunucu bağlantıları';
	@override String get configFiles => 'Yapılandırma dosyaları';
	@override String docs({required Object host}) => 'Daha fazlası: ${host}';
}

// Path: addConfig.facts
class _Translations$addConfig$facts$tr extends Translations$addConfig$facts$en {
	_Translations$addConfig$facts$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get servers => 'Sunucular';
	@override String get trafficLimit => 'Trafik sınırı';
	@override String get trafficReset => 'Sınır sıfırlanır';
	@override String get expires => 'Bitiş';
}

// Path: addConfig.failure
class _Translations$addConfig$failure$tr extends Translations$addConfig$failure$en {
	_Translations$addConfig$failure$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String serverUnavailable({required Object status}) => 'Sunucu kullanılamıyor (${status})';
	@override String tooManyRequests({required Object status}) => 'Çok fazla istek (${status})';
	@override String get timeout => 'Zaman aşımı';
	@override String get tls => 'TLS el sıkışması başarısız';
	@override String notFound({required Object status}) => 'Bulunamadı (${status})';
	@override String rejected({required Object status}) => 'Sağlayıcı reddetti (${status})';
	@override String get other => 'Alınamadı';
}

// Path: addConfig.exit
class _Translations$addConfig$exit$tr extends Translations$addConfig$exit$en {
	_Translations$addConfig$exit$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ekleme durdurulsun mu?';
	@override String get body => 'Hiçbir şey kaydedilmeyecek.';
	@override String get verb => 'Durdur';
}

// Path: editConfig.discard
class _Translations$editConfig$discard$tr extends Translations$editConfig$discard$en {
	_Translations$editConfig$discard$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Değişiklikler silinsin mi?';
	@override String get body => 'Sunucu mevcut yapılandırmasını korur.';
	@override String get verb => 'Sil';
}

// Path: subscription.expiresIn
class _Translations$subscription$expiresIn$tr extends Translations$subscription$expiresIn$en {
	_Translations$subscription$expiresIn$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String days({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: '${n} gün sonra bitiyor',
	);
	@override String hours({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: '${n} saat sonra bitiyor',
	);
	@override String minutes({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: '${n} dakika sonra bitiyor',
	);
}

// Path: subscription.noServers
class _Translations$subscription$noServers$tr extends Translations$subscription$noServers$en {
	_Translations$subscription$noServers$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get unreachable => 'Adrese ulaşılamıyor';
	@override String hostTimedOut({required Object host}) => '${host}, zaman aşımı';
	@override String get deviceLimit => 'Cihaz sınırı doldu';
	@override String get expired => 'Abonelik süresi doldu';
	@override String get trafficUsed => 'Trafik bitti';
	@override String resets({required Object date}) => 'Sıfırlanma ${date}';
	@override String get noSubscription => 'Bu bağlantıda abonelik yok';
	@override String get tooLarge => 'Abonelik çok büyük';
	@override String get insecureRedirect => 'Bağlantı güvensiz http\'ye yönlendiriyor';
	@override String get unsupportedFormat => 'Sunucu biçimi desteklenmiyor';
	@override String get killSwitch => 'Kill switch indirmeyi engelliyor';
	@override String get connectOrTurnOff => 'Bağlanın veya Kill switch\'i kapatın';
	@override String get restartComputer => 'Bilgisayarı yeniden başlatın';
	@override late final _Translations$subscription$noServers$letThrough$tr letThrough = _Translations$subscription$noServers$letThrough$tr._(_root);
}

// Path: subscription.bypassKillSwitch
class _Translations$subscription$bypassKillSwitch$tr extends Translations$subscription$bypassKillSwitch$en {
	_Translations$subscription$bypassKillSwitch$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String update({required Object name}) => '“${name}” Kill switch atlanarak güncellensin mi?';
	@override String get updateAll => 'Tüm abonelikler Kill switch atlanarak güncellensin mi?';
	@override String get add => 'Abonelik Kill switch atlanarak eklensin mi?';
	@override String request({required Object host}) => '${host} adresine istek VPN olmadan gönderilir.';
	@override String requestUnencrypted({required Object host}) => '${host} adresine istek VPN ve şifreleme olmadan gönderilir.';
	@override String get requests => 'Sağlayıcılara istekler VPN olmadan gönderilir.';
	@override String get requestsPartlyUnencrypted => 'Sağlayıcılara istekler VPN olmadan, bazıları şifrelenmeden gönderilir.';
	@override String connectToUpdate({required Object request}) => '${request} VPN üzerinden güncellemek için önce bağlanın.';
	@override String connectToLoad({required Object request}) => '${request} VPN üzerinden yüklemek için önce bağlanın.';
}

// Path: serverSelection.serverMenu
class _Translations$serverSelection$serverMenu$tr extends Translations$serverSelection$serverMenu$en {
	_Translations$serverSelection$serverMenu$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get addFavourite => 'Favorilere ekle';
	@override String get removeFavourite => 'Favorilerden kaldır';
	@override String get checkPing => 'Ping\'i ölç';
	@override String get editConfig => 'Yapılandırmayı düzenle';
}

// Path: serverSelection.search
class _Translations$serverSelection$search$tr extends Translations$serverSelection$search$en {
	_Translations$serverSelection$search$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get all => 'Ad, protokol veya ülkeye göre ara';
	@override String get allServers => 'Tüm sunucularda ara';
	@override String inProvider({required Object provider}) => '${provider} içinde ara';
}

// Path: serverSelection.auto
class _Translations$serverSelection$auto$tr extends Translations$serverSelection$auto$en {
	_Translations$serverSelection$auto$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Otomatik';
	@override String get chip => 'Otomatik';
	@override String get allProviders => 'Tüm sağlayıcılar';
}

// Path: serverSelection.meta
class _Translations$serverSelection$meta$tr extends Translations$serverSelection$meta$en {
	_Translations$serverSelection$meta$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get paymentRequired => 'Ödeme gerekli';
	@override String get trafficEnded => 'trafik bitti';
	@override String traffic({required Object used, required Object limit, required Object unit}) => '${used} / ${limit} ${unit}';
}

// Path: serverSelection.summary
class _Translations$serverSelection$summary$tr extends Translations$serverSelection$summary$en {
	_Translations$serverSelection$summary$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get limitReached => 'Sınır (doldu)';
	@override String get checkPing => 'Ping\'i ölç';
}

// Path: serverSelection.shareRows
class _Translations$serverSelection$shareRows$tr extends Translations$serverSelection$shareRows$en {
	_Translations$serverSelection$shareRows$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get server => 'Sunucu';
	@override String get link => 'Bağlantı';
	@override String get config => 'Yapılandırma';
}

// Path: serverSelection.table
class _Translations$serverSelection$table$tr extends Translations$serverSelection$table$en {
	_Translations$serverSelection$table$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get server => 'Sunucu';
	@override String get ping => 'Ping';
	@override String get updated => 'Tarih';
}

// Path: geo.refresh
class _Translations$geo$refresh$tr extends Translations$geo$refresh$en {
	_Translations$geo$refresh$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get tooLarge => 'Geo veritabanı indirilemeyecek kadar büyük';
	@override String get unreachable => 'Geo veritabanı indirilemedi';
	@override String get unparseable => 'İndirilen dosya geçerli bir geo veritabanı değil';
}

// Path: settings.reduceMotion
class _Translations$settings$reduceMotion$tr extends Translations$settings$reduceMotion$en {
	_Translations$settings$reduceMotion$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Hareketi azalt';
	@override String get description => 'Logo ve bağlan düğmesi sabit';
}

// Path: settings.homeStyle
class _Translations$settings$homeStyle$tr extends Translations$settings$homeStyle$en {
	_Translations$settings$homeStyle$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ana ekran stili';
	@override String get button => 'Düğme';
	@override String get list => 'Liste';
	@override String get table => 'Tablo';
}

// Path: settings.connectButton
class _Translations$settings$connectButton$tr extends Translations$settings$connectButton$en {
	_Translations$settings$connectButton$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Bağlan düğmesi';
	@override String get glitchDog => 'Glitch Dog';
	@override String get powerComet => 'Power Comet';
}

// Path: settings.advancedSettings
class _Translations$settings$advancedSettings$tr extends Translations$settings$advancedSettings$en {
	_Translations$settings$advancedSettings$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Gelişmiş ayarlar';
	@override String get description => 'Yönlendirme, DNS ve bağlantı ayrıntılı';
}

// Path: settings.language
class _Translations$settings$language$tr extends Translations$settings$language$en {
	_Translations$settings$language$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Dil';
	@override String get en => 'English';
	@override String get ru => 'Русский';
	@override String get de => 'Deutsch';
	@override String get es => 'Español';
	@override String get tr => 'Türkçe';
	@override String get zh => '中文';
}

// Path: settings.theme
class _Translations$settings$theme$tr extends Translations$settings$theme$en {
	_Translations$settings$theme$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Uygulama teması';
	@override String get dark => 'Koyu';
	@override String get lightNeutral => 'Açık Nötr';
	@override String get lightRose => 'Açık Gül';
	@override String get lightCyan => 'Açık Camgöbeği';
}

// Path: settings.scale
class _Translations$settings$scale$tr extends Translations$settings$scale$en {
	_Translations$settings$scale$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Arayüz ölçeği';
}

// Path: settings.hwid
class _Translations$settings$hwid$tr extends Translations$settings$hwid$en {
	_Translations$settings$hwid$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'HWID\'yi sağlayıcılarla paylaş';
	@override String get description => 'Cihaz sınırı için gerekli';
	@override late final _Translations$settings$hwid$change$tr change = _Translations$settings$hwid$change$tr._(_root);
	@override late final _Translations$settings$hwid$turnOff$tr turnOff = _Translations$settings$hwid$turnOff$tr._(_root);
}

// Path: settings.routing
class _Translations$settings$routing$tr extends Translations$settings$routing$en {
	_Translations$settings$routing$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Yönlendirme';
	@override late final _Translations$settings$routing$catchAll$tr catchAll = _Translations$settings$routing$catchAll$tr._(_root);
	@override String get userRules => 'Kurallarım';
	@override String get providerRules => 'Sağlayıcı kuralları';
	@override String get rulesLabel => 'Kurallar';
	@override String get noRules => 'Kural yok';
	@override String get noRulesAllDirect => 'Kural yok, tüm trafik doğrudan';
	@override String get addRule => 'Kural ekle';
	@override String get openRule => 'Kuralı aç';
	@override late final _Translations$settings$routing$invalid$tr invalid = _Translations$settings$routing$invalid$tr._(_root);
	@override late final _Translations$settings$routing$ruleKind$tr ruleKind = _Translations$settings$routing$ruleKind$tr._(_root);
	@override late final _Translations$settings$routing$ruleOutcome$tr ruleOutcome = _Translations$settings$routing$ruleOutcome$tr._(_root);
	@override late final _Translations$settings$routing$appPicker$tr appPicker = _Translations$settings$routing$appPicker$tr._(_root);
	@override String get entityHint => 'değer';
	@override late final _Translations$settings$routing$textView$tr textView = _Translations$settings$routing$textView$tr._(_root);
	@override late final _Translations$settings$routing$geo$tr geo = _Translations$settings$routing$geo$tr._(_root);
	@override late final _Translations$settings$routing$viewMode$tr viewMode = _Translations$settings$routing$viewMode$tr._(_root);
	@override late final _Translations$settings$routing$scope$tr scope = _Translations$settings$routing$scope$tr._(_root);
	@override String get appliesTo => 'Kapsam';
	@override String get orderNote => 'Uygulanabilen ilk grup geçerlidir';
	@override late final _Translations$settings$routing$fakeIp$tr fakeIp = _Translations$settings$routing$fakeIp$tr._(_root);
	@override late final _Translations$settings$routing$dns$tr dns = _Translations$settings$routing$dns$tr._(_root);
	@override late final _Translations$settings$routing$domainStrategy$tr domainStrategy = _Translations$settings$routing$domainStrategy$tr._(_root);
	@override late final _Translations$settings$routing$dnsServer$tr dnsServer = _Translations$settings$routing$dnsServer$tr._(_root);
	@override late final _Translations$settings$routing$group$tr group = _Translations$settings$routing$group$tr._(_root);
	@override late final _Translations$settings$routing$newGroup$tr newGroup = _Translations$settings$routing$newGroup$tr._(_root);
	@override late final _Translations$settings$routing$profile$tr profile = _Translations$settings$routing$profile$tr._(_root);
	@override late final _Translations$settings$routing$preview$tr preview = _Translations$settings$routing$preview$tr._(_root);
	@override String get chooseApps => 'Uygulama seç';
	@override String get chooseProcesses => 'İşlem seç';
	@override late final _Translations$settings$routing$mode$tr mode = _Translations$settings$routing$mode$tr._(_root);
	@override late final _Translations$settings$routing$list$tr list = _Translations$settings$routing$list$tr._(_root);
	@override late final _Translations$settings$routing$outcome$tr outcome = _Translations$settings$routing$outcome$tr._(_root);
	@override late final _Translations$settings$routing$route$tr route = _Translations$settings$routing$route$tr._(_root);
	@override late final _Translations$settings$routing$entryKind$tr entryKind = _Translations$settings$routing$entryKind$tr._(_root);
	@override late final _Translations$settings$routing$entryStatus$tr entryStatus = _Translations$settings$routing$entryStatus$tr._(_root);
	@override late final _Translations$settings$routing$entryLeftOut$tr entryLeftOut = _Translations$settings$routing$entryLeftOut$tr._(_root);
	@override String moreRules({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'Gelişmiş modda ${n} kural daha',
	);
	@override String namedInTable({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'Sunucuya yönlendiren ${n} kural Tablo görünümünde',
	);
	@override String get adsPreset => 'Reklamlar ve izleyiciler';
	@override String get ownServers => 'Yalnızca kendi sunucuları';
	@override late final _Translations$settings$routing$outOfForce$tr outOfForce = _Translations$settings$routing$outOfForce$tr._(_root);
	@override String get priority => 'Öncelik';
	@override String removed({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: '${n} kural kaldırıldı',
	);
	@override String get splitTunneling => 'Bölünmüş tünelleme';
	@override String appCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} uygulama',
		other: '${n} uygulama',
	);
	@override late final _Translations$settings$routing$wizard$tr wizard = _Translations$settings$routing$wizard$tr._(_root);
	@override late final _Translations$settings$routing$form$tr form = _Translations$settings$routing$form$tr._(_root);
	@override String selected({required Object count}) => '${count} seçili';
	@override late final _Translations$settings$routing$filter$tr filter = _Translations$settings$routing$filter$tr._(_root);
}

// Path: settings.dns
class _Translations$settings$dns$tr extends Translations$settings$dns$en {
	_Translations$settings$dns$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get serverPlaceholder => '1.1.1.1';
	@override String get serverFormats => 'Desteklenen biçimler: ip (port isteğe bağlı), https://, quic://, tls://, tcp://';
}

// Path: settings.disableIpv6
class _Translations$settings$disableIpv6$tr extends Translations$settings$disableIpv6$en {
	_Translations$settings$disableIpv6$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'IPv6\'yı devre dışı bırak';
	@override String get description => 'IPv6 sızıntılarını önler';
}

// Path: settings.disableUdp
class _Translations$settings$disableUdp$tr extends Translations$settings$disableUdp$en {
	_Translations$settings$disableUdp$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'UDP\'yi devre dışı bırak';
	@override String get warning => 'QUIC, DoH ve WebRTC\'yi bozar';
}

// Path: settings.tlsFingerprint
class _Translations$settings$tlsFingerprint$tr extends Translations$settings$tlsFingerprint$en {
	_Translations$settings$tlsFingerprint$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'TLS parmak izi';
	@override String get description => 'Sunucunun parmak izini değiştirir';
	@override String get fromServer => 'Sunucudan';
}

// Path: settings.pingAddress
class _Translations$settings$pingAddress$tr extends Translations$settings$pingAddress$en {
	_Translations$settings$pingAddress$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ping adresi';
	@override String get description => 'Bağlantıyı kontrol etmek için de kullanılır';
	@override String get kDefault => 'Varsayılan';
	@override String get custom => 'Özel';
}

// Path: settings.autostart
class _Translations$settings$autostart$tr extends Translations$settings$autostart$en {
	_Translations$settings$autostart$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Otomatik başlat';
	@override String get description => 'Cihazla birlikte başlar';
	@override late final _Translations$settings$autostart$vpnAccess$tr vpnAccess = _Translations$settings$autostart$vpnAccess$tr._(_root);
	@override late final _Translations$settings$autostart$batteryUsage$tr batteryUsage = _Translations$settings$autostart$batteryUsage$tr._(_root);
	@override String get xiaomiAutostart => 'Otomatik başlatma';
	@override String get unreadable => 'Kontrol edilemiyor';
	@override String get on => 'Açık';
	@override String get off => 'Kapalı';
}

// Path: settings.tab
class _Translations$settings$tab$tr extends Translations$settings$tab$en {
	_Translations$settings$tab$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get general => 'Genel';
	@override String get connection => 'Bağlantı';
	@override String get about => 'Hakkında';
}

// Path: settings.engine
class _Translations$settings$engine$tr extends Translations$settings$engine$en {
	_Translations$settings$engine$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Motor';
	@override String get auto => 'OTOMATİK';
	@override String get unavailable => 'Bu derlemede yok';
}

// Path: settings.mimic
class _Translations$settings$mimic$tr extends Translations$settings$mimic$en {
	_Translations$settings$mimic$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Başka uygulama gibi göster';
	@override String get description => 'Ana ekrandaki ad ve simge';
	@override String get weather => 'Fast Weather';
	@override String get camera => 'Easy Cam';
	@override String get glitch => _root.appName;
	@override late final _Translations$settings$mimic$confirm$tr confirm = _Translations$settings$mimic$confirm$tr._(_root);
}

// Path: settings.updates
class _Translations$settings$updates$tr extends Translations$settings$updates$en {
	_Translations$settings$updates$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Güncellemeleri indir';
	@override String get description => 'Abonelikler ve geo dosyaları';
	@override String get direct => 'Doğrudan';
	@override String get proxy => 'Kendi proxy\'m üzerinden';
	@override String get server => 'Bir sunucu üzerinden';
	@override String providerReset({required Object provider}) => 'Güncellemeler artık ${provider} Otomatik üzerinden gidiyor';
	@override String get ownReset => 'Güncellemeler artık doğrudan gidiyor';
	@override String get proxyInvalid => 'Proxy adresi değil';
}

// Path: settings.about
class _Translations$settings$about$tr extends Translations$settings$about$en {
	_Translations$settings$about$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get core => 'Çekirdek';
	@override String get support => 'Destek';
	@override String get collectDiagnostics => 'Tanılama topla';
	@override String get telegramGroup => 'Telegram grubu';
	@override late final _Translations$settings$about$licences$tr licences = _Translations$settings$about$licences$tr._(_root);
	@override late final _Translations$settings$about$update$tr update = _Translations$settings$about$update$tr._(_root);
}

// Path: settings.killSwitch
class _Translations$settings$killSwitch$tr extends Translations$settings$killSwitch$en {
	_Translations$settings$killSwitch$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kill switch';
	@override String get description => 'Android VPN ayarlarında belirlenir';
	@override String get on => 'Açık';
	@override String get off => 'Kapalı';
	@override String get windowsDescription => 'VPN kapalıyken internet yok';
	@override String get unavailable => 'VPN hizmeti çalışmıyor';
	@override String get needsRestart => 'VPN hizmetinin yeniden başlatılması gerekiyor';
	@override String get serviceNotAutomatic => 'VPN hizmeti otomatik olarak başlamıyor';
	@override late final _Translations$settings$killSwitch$confirm$tr confirm = _Translations$settings$killSwitch$confirm$tr._(_root);
	@override late final _Translations$settings$killSwitch$launchOff$tr launchOff = _Translations$settings$killSwitch$launchOff$tr._(_root);
	@override String get connectFirst => 'Kill switch açık. Önce bağlanın.';
	@override late final _Translations$settings$killSwitch$keep$tr keep = _Translations$settings$killSwitch$keep$tr._(_root);
	@override String get notKept => 'Kill switch kapalı. Açık tutulmadı.';
}

// Path: settings.notifications
class _Translations$settings$notifications$tr extends Translations$settings$notifications$en {
	_Translations$settings$notifications$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String announcementsOn({required Object on, required Object total}) => '${on} / ${total} açık';
	@override String get off => 'Kapalı';
	@override String get testVersions => 'Test sürümleri';
	@override String get systemSection => 'Sistem bildirimleri';
	@override String get sound => 'Sesli';
	@override String get silent => 'Sessiz';
}

// Path: routingLink.refused
class _Translations$routingLink$refused$tr extends Translations$routingLink$refused$en {
	_Translations$routingLink$refused$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get geoAddress => 'Geo dosyası adresi reddedildi';
	@override String get resolvers => 'DNS sunucu listesi reddedildi';
	@override String get domainStrategy => 'Alan Adı Stratejisi reddedildi';
	@override String get profile => 'Profil reddedildi';
}

// Path: diagnostics.failure
class _Translations$diagnostics$failure$tr extends Translations$diagnostics$failure$en {
	_Translations$diagnostics$failure$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get refused => 'Bağlantı reddedildi';
	@override String get unreachable => 'Erişilemiyor';
	@override String get tlsHandshake => 'TLS el sıkışması başarısız';
	@override String get nameNotResolved => 'DNS sorgusu başarısız';
	@override String get closed => 'Bağlantı kapatıldı';
	@override String get notCarried => 'Protokol desteklenmiyor';
	@override String get engineRefused => 'Motor reddetti';
	@override String get other => 'Bağlanılamadı';
}

// Path: diagnostics.discard
class _Translations$diagnostics$discard$tr extends Translations$diagnostics$discard$en {
	_Translations$diagnostics$discard$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Rapor silinsin mi?';
	@override String get body => 'Henüz kaydedilmedi veya paylaşılmadı.';
	@override String get verb => 'Sil';
}

// Path: tray.status
class _Translations$tray$status$tr extends Translations$tray$status$en {
	_Translations$tray$status$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get notConnected => 'Bağlı değil';
	@override String connecting({required Object server}) => 'Bağlanılıyor: ${server}…';
	@override String switching({required Object server}) => '${server} sunucusuna geçiliyor';
	@override String connected({required Object server}) => 'Bağlı: ${server}';
	@override String get failed => 'Bağlanılamadı';
}

// Path: tray.firstClose
class _Translations$tray$firstClose$tr extends Translations$tray$firstClose$en {
	_Translations$tray$firstClose$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Tepside çalışmaya devam ediyor';
	@override String get body => 'Çıkmak için tepsi simgesinin menüsünü kullanın.';
}

// Path: notification.units
class _Translations$notification$units$tr extends Translations$notification$units$en {
	_Translations$notification$units$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get bytes => 'B';
	@override String get kilobytes => 'KB';
	@override String get megabytes => 'MB';
	@override String get gigabytes => 'GB';
	@override String get terabytes => 'TB';
}

// Path: notificationCentre.time
class _Translations$notificationCentre$time$tr extends Translations$notificationCentre$time$en {
	_Translations$notificationCentre$time$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get now => 'Az önce';
	@override String minutes({required Object n}) => '${n} dk önce';
	@override String hours({required Object n}) => '${n} sa önce';
	@override String days({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: '${n} gün önce',
	);
	@override String get yesterday => 'Dün';
}

// Path: notificationCentre.group
class _Translations$notificationCentre$group$tr extends Translations$notificationCentre$group$en {
	_Translations$notificationCentre$group$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get today => 'Bugün';
	@override String get thisWeek => 'Bu hafta';
}

// Path: notificationCentre.kind
class _Translations$notificationCentre$kind$tr extends Translations$notificationCentre$kind$en {
	_Translations$notificationCentre$kind$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override late final _Translations$notificationCentre$kind$version$tr version = _Translations$notificationCentre$kind$version$tr._(_root);
	@override late final _Translations$notificationCentre$kind$security$tr security = _Translations$notificationCentre$kind$security$tr._(_root);
	@override late final _Translations$notificationCentre$kind$refused$tr refused = _Translations$notificationCentre$kind$refused$tr._(_root);
}

// Path: subscriptionDetails.section
class _Translations$subscriptionDetails$section$tr extends Translations$subscriptionDetails$section$en {
	_Translations$subscriptionDetails$section$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get subscription => 'Abonelik';
	@override String get updates => 'Güncellemeler';
	@override String get routingProfile => 'Yönlendirme profili';
	@override String get connection => 'Bağlantı';
}

// Path: subscriptionDetails.row
class _Translations$subscriptionDetails$row$tr extends Translations$subscriptionDetails$row$en {
	_Translations$subscriptionDetails$row$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get address => 'Adres';
	@override String get updated => 'Güncellendi';
	@override String get interval => 'Aralık';
	@override String get throughVpn => 'VPN üzerinden';
	@override String get bypassVpn => 'VPN dışında';
	@override String get tlsFingerprint => 'TLS parmak izi';
}

// Path: linkConfirm.section
class _Translations$linkConfirm$section$tr extends Translations$linkConfirm$section$en {
	_Translations$linkConfirm$section$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get server => 'Sunucu';
}

// Path: linkConfirm.row
class _Translations$linkConfirm$row$tr extends Translations$linkConfirm$row$en {
	_Translations$linkConfirm$row$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get name => 'Ad';
	@override String get sni => 'SNI';
	@override String get path => 'Yol';
}

// Path: hotspot.state
class _Translations$hotspot$state$tr extends Translations$hotspot$state$en {
	_Translations$hotspot$state$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get running => 'Çalışıyor';
	@override String get runningNoInternet => 'İnternet olmadan çalışıyor';
	@override String get runningNoVpn => 'VPN olmadan çalışıyor';
	@override String get starting => 'Başlatılıyor…';
	@override String get failed => 'Başlatılamadı';
	@override String failedWith({required Object reason}) => 'Başlatılamadı: ${reason}';
}

// Path: hotspot.reason
class _Translations$hotspot$reason$tr extends Translations$hotspot$reason$en {
	_Translations$hotspot$reason$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get wifiOff => 'Wi-Fi kapalı';
	@override String get busy => 'Wi-Fi bağdaştırıcısı meşgul';
	@override String get noAdapter => 'Wi-Fi bağdaştırıcısı yok';
	@override String get noConnection => 'İnternet bağlantısı yok';
	@override String get cannotHost => 'Bağdaştırıcı erişim noktası barındıramıyor';
	@override String get bandUnavailable => 'Bant, Wi-Fi bağlantınızın yanında kullanılamıyor';
	@override String get sharingBroken => 'Windows paylaşım hizmeti bozuk';
	@override String get serviceUnavailable => 'VPN hizmeti yanıt vermiyor';
	@override String get needsAdmin => 'Yönetici izni gerekli';
}

// Path: hotspot.unavailable
class _Translations$hotspot$unavailable$tr extends Translations$hotspot$unavailable$en {
	_Translations$hotspot$unavailable$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get noAdapter => 'Wi-Fi bağdaştırıcısı yok';
	@override String get hardware => 'Wi-Fi bağdaştırıcısı desteklemiyor';
	@override String get noConnection => 'İnternet bağlantısı yok';
}

// Path: proxy.mode
class _Translations$proxy$mode$tr extends Translations$proxy$mode$en {
	_Translations$proxy$mode$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Bağlantı modu';
	@override String get vpn => 'VPN';
	@override String get proxy => 'Proxy';
	@override String get systemProxy => 'Sistem proxy\'si';
}

// Path: proxy.warning
class _Translations$proxy$warning$tr extends Translations$proxy$warning$en {
	_Translations$proxy$warning$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get blockWithoutVpn => '“VPN\'si olmayan bağlantıları engelle” açık';
	@override String get killSwitch => 'Kill switch proxy\'yi engelliyor';
}

// Path: proxy.port
class _Translations$proxy$port$tr extends Translations$proxy$port$en {
	_Translations$proxy$port$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get inUse => 'Port başka uygulamada kullanımda';
	@override String get range => '1024 ile 65535 arası';
}

// Path: proxy.disableAuth
class _Translations$proxy$disableAuth$tr extends Translations$proxy$disableAuth$en {
	_Translations$proxy$disableAuth$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kimlik doğrulama kapatılsın mı?';
	@override String get body => 'Bu cihazdaki herhangi bir uygulama proxy\'yi kullanabilir.';
}

// Path: onboarding.addServers
class _Translations$onboarding$addServers$tr extends Translations$onboarding$addServers$en {
	_Translations$onboarding$addServers$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sunucu ekle';
	@override String get pasteLink => 'Bağlantı veya yapılandırma yapıştır';
	@override String get scanDescription => 'Sağlayıcıdan veya başka bir cihazdan';
}

// Path: onboarding.homeStyle
class _Translations$onboarding$homeStyle$tr extends Translations$onboarding$homeStyle$en {
	_Translations$onboarding$homeStyle$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get captionButton => 'Büyük bağlan düğmesi';
	@override String get captionList => 'Ana sayfada sunucular';
	@override String get captionTable => 'Tabloda sunucular';
}

// Path: onboarding.mode
class _Translations$onboarding$mode$tr extends Translations$onboarding$mode$en {
	_Translations$onboarding$mode$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ayar modu';
	@override String get standard => 'Standart';
	@override String get standardDescription => 'Bağlanma ve sunucu seçimi';
	@override String get advanced => 'Gelişmiş';
}

// Path: onboarding.vpnDisclosure
class _Translations$onboarding$vpnDisclosure$tr extends Translations$onboarding$vpnDisclosure$en {
	_Translations$onboarding$vpnDisclosure$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'VPN bağlantısı';
	@override String get line => '${_root.appName}, Android\'in VPN hizmeti üzerinden bağlanır.';
	@override String get routeTitle => 'Trafik seçilen sunucu üzerinden geçer';
	@override String get routeDescription => 'Hangi trafiğin geçeceğine yönlendirme kuralları karar verir.';
	@override String get telemetryTitle => 'Telemetri yok';
	@override String get telemetryDescription => '${_root.appName} hakkınızda hiçbir şey göndermez. Trafiği, sunucuyu işleten kişi görebilir.';
	@override String get next => 'Ardından Android bağlantıya izin vermenizi isteyecek.';
	@override String get killSwitchLine => '${_root.appName}, Android\'in VPN hizmeti üzerinden bağlanır. Kill switch yalnızca bu hizmete izin verilen uygulamalar için çalışır.';
	@override String get killSwitchNext => 'Ardından Android bağlantıya izin vermenizi isteyecek, sonra VPN ayarları açılacak.';
}

// Path: onboarding.notifications
class _Translations$onboarding$notifications$tr extends Translations$onboarding$notifications$en {
	_Translations$onboarding$notifications$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Bildirimler';
	@override String get line => 'Bağlantı durumu, duyurular ve uygulama güncellemeleri.';
	@override String get next => 'Ardından Android bildirimlere izin vermenizi isteyecek.';
	@override String get dontAskAgain => 'Bir daha sorma';
}

// Path: appUpdate.opens
class _Translations$appUpdate$opens$tr extends Translations$appUpdate$opens$en {
	_Translations$appUpdate$opens$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get play => 'Google Play açılır.';
	@override String get release => 'GitHub\'daki sürüm sayfası açılır.';
	@override String download({required Object size}) => '${size} MB indirilir, ardından Android yüklemeyi önerir.';
}

// Path: appUpdate.failed
class _Translations$appUpdate$failed$tr extends Translations$appUpdate$failed$en {
	_Translations$appUpdate$failed$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get network => 'Bağlantı yok. İndirme durdu.';
	@override String get damaged => 'Dosya bozuk geldi ve silindi.';
	@override String get refused => 'Android güncellemeyi yüklemedi.';
}

// Path: appUpdate.allow
class _Translations$appUpdate$allow$tr extends Translations$appUpdate$allow$en {
	_Translations$appUpdate$allow$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => '${_root.appName}\'ten yüklemeye izin ver';
	@override String get line => 'Android bir kez soracak. “Bu kaynaktan izin ver” seçeneğini açıp geri dönün.';
}

// Path: appUpdate.tvAllow
class _Translations$appUpdate$tvAllow$tr extends Translations$appUpdate$tvAllow$en {
	_Translations$appUpdate$tvAllow$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get line => 'Android yalnızca izin verdiğiniz uygulamalardan güncelleme yükler.';
	@override String get steps => 'Ayarları açın, ${_root.appName}\'i etkinleştirin ve Geri\'ye basın.';
	@override String get where => 'Ayarlar açılmıyorsa';
	@override String get path => 'Ayarlar › Cihaz Tercihleri › Güvenlik ve kısıtlamalar › Bilinmeyen kaynaklar';
}

// Path: subscription.noServers.letThrough
class _Translations$subscription$noServers$letThrough$tr extends Translations$subscription$noServers$letThrough$en {
	_Translations$subscription$noServers$letThrough$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get notLetThrough => 'Kill switch indirmeyi engelledi';
	@override String get interrupted => 'İndirme kesildi';
}

// Path: settings.hwid.change
class _Translations$settings$hwid$change$tr extends Translations$settings$hwid$change$en {
	_Translations$settings$hwid$change$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'HWID\'yi değiştir';
	@override late final _Translations$settings$hwid$change$confirm$tr confirm = _Translations$settings$hwid$change$confirm$tr._(_root);
}

// Path: settings.hwid.turnOff
class _Translations$settings$hwid$turnOff$tr extends Translations$settings$hwid$turnOff$en {
	_Translations$settings$hwid$turnOff$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'HWID paylaşımı kapatılsın mı?';
	@override String get body => 'Cihaz sınırı olan sağlayıcılar sunucular yerine bir bildirim gönderir.';
}

// Path: settings.routing.catchAll
class _Translations$settings$routing$catchAll$tr extends Translations$settings$routing$catchAll$en {
	_Translations$settings$routing$catchAll$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Varsayılan yönlendirme';
	@override String get description => 'Hiçbir kural eşleşmediğinde trafiğin nereye gideceği';
}

// Path: settings.routing.invalid
class _Translations$settings$routing$invalid$tr extends Translations$settings$routing$invalid$en {
	_Translations$settings$routing$invalid$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get geosite => 'Kategori geosite dosyasında bulunamadı';
	@override String get geoip => 'Ülke geoip dosyasında bulunamadı';
	@override String get comma => 'Şu karakterleri içermemelidir: ,';
	@override String get regexpSpace => 'Virgülün yanında boşluk olamaz';
	@override String get other => 'Bu kural uygulanamaz';
	@override String get domain => 'Alan adı değil';
	@override String get ipAddress => 'IP adresi değil';
	@override String get dnsServer => 'DNS sunucusu adresi değil';
}

// Path: settings.routing.ruleKind
class _Translations$settings$routing$ruleKind$tr extends Translations$settings$routing$ruleKind$en {
	_Translations$settings$routing$ruleKind$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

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
class _Translations$settings$routing$ruleOutcome$tr extends Translations$settings$routing$ruleOutcome$en {
	_Translations$settings$routing$ruleOutcome$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get proxy => 'proxy';
	@override String get direct => 'direct';
	@override String get reject => 'reject';
	@override String get route => 'Sunucu';
}

// Path: settings.routing.appPicker
class _Translations$settings$routing$appPicker$tr extends Translations$settings$routing$appPicker$en {
	_Translations$settings$routing$appPicker$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get search => 'Ara';
	@override String get hideSystemApps => 'Sistem uygulamalarını gizle';
	@override String get installed => 'Yüklü';
	@override String get running => 'Çalışan';
	@override String useName({required Object name}) => '${name} kullan';
	@override String get empty => 'Uygulama bulunamadı';
	@override String get unsupported => 'Uygulama seçimi bu cihazda kullanılamıyor';
	@override String get loadFailed => 'Yüklü uygulamalar yüklenemedi';
}

// Path: settings.routing.textView
class _Translations$settings$routing$textView$tr extends Translations$settings$routing$textView$en {
	_Translations$settings$routing$textView$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get block => 'block';
	@override String unknownType({required Object line}) => '“${line}” bir kural türü değil';
	@override String unknownAction({required Object line}) => '“${line}” bir eylem değil';
	@override String malformed({required Object line}) => '“${line}” geçerli bir kural değil';
	@override String appCannotBlock({required Object line}) => '“${line}” bir uygulama kuralıdır ve trafiği engelleyemez';
}

// Path: settings.routing.geo
class _Translations$settings$routing$geo$tr extends Translations$settings$routing$geo$en {
	_Translations$settings$routing$geo$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get geoip => 'Geoip.dat';
	@override String get geosite => 'Geosite.dat';
	@override String updated({required Object date}) => 'Güncellendi ${date}';
	@override String get never => 'Henüz indirilmedi';
	@override String get downloading => 'İndiriliyor…';
	@override String get title => 'Geo dosyaları';
	@override String progress({required Object done, required Object total}) => '${done} MB / ${total} MB';
}

// Path: settings.routing.viewMode
class _Translations$settings$routing$viewMode$tr extends Translations$settings$routing$viewMode$en {
	_Translations$settings$routing$viewMode$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get table => 'Tablo';
	@override String get text => 'Metin';
}

// Path: settings.routing.scope
class _Translations$settings$routing$scope$tr extends Translations$settings$routing$scope$en {
	_Translations$settings$routing$scope$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String provider({required Object provider}) => '${provider} sunucuları';
	@override String get all => 'Tüm sunucular';
	@override String get selected => 'Seçili sunucular';
	@override String get none => 'Sunucu yok';
	@override String get appliesToNone => 'Hiçbir sunucuya uygulanmaz';
}

// Path: settings.routing.fakeIp
class _Translations$settings$routing$fakeIp$tr extends Translations$settings$routing$fakeIp$en {
	_Translations$settings$routing$fakeIp$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'FakeIp\'yi etkinleştir';
	@override String get description => 'Alan adlarını Yönlendirme inceleyicisi\'nde gösterir';
	@override String get dnsLeak => 'DNS sızıntısı: İnternet sağlayıcınız seçili uygulamaların eriştiği siteleri görecek';
}

// Path: settings.routing.dns
class _Translations$settings$routing$dns$tr extends Translations$settings$routing$dns$en {
	_Translations$settings$routing$dns$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'DNS';
	@override String get servers => 'VPN üzerinden DNS';
	@override String get directServers => 'VPN\'i atlayan DNS';
	@override String get dotNote => 'DoT: yalnızca Mihomo';
	@override late final _Translations$settings$routing$dns$hosts$tr hosts = _Translations$settings$routing$dns$hosts$tr._(_root);
}

// Path: settings.routing.domainStrategy
class _Translations$settings$routing$domainStrategy$tr extends Translations$settings$routing$domainStrategy$en {
	_Translations$settings$routing$domainStrategy$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get label => 'Alan Adı Stratejisi';
	@override String get engineNote => 'Yalnızca Xray-Core';
	@override String get warning => 'IpIfNonMatch ve IpOnDemand DNS sızıntısına yol açabilir';
	@override String get asis => 'AsIs';
	@override String get ifNonMatch => 'IpIfNonMatch';
	@override String get onDemand => 'IpOnDemand';
}

// Path: settings.routing.dnsServer
class _Translations$settings$routing$dnsServer$tr extends Translations$settings$routing$dnsServer$en {
	_Translations$settings$routing$dnsServer$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'DNS sunucusu';
	@override String get automatic => 'Otomatik';
	@override String get provider => 'Sağlayıcı';
	@override String get custom => 'Özel';
	@override String get notSetByProvider => 'Sağlayıcı tarafından ayarlanmadı';
	@override late final _Translations$settings$routing$dnsServer$outOfForce$tr outOfForce = _Translations$settings$routing$dnsServer$outOfForce$tr._(_root);
}

// Path: settings.routing.group
class _Translations$settings$routing$group$tr extends Translations$settings$routing$group$en {
	_Translations$settings$routing$group$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get kNew => 'Yeni grup';
	@override String get rename => 'Yeniden adlandır';
	@override String get export => 'Dışa aktar';
	@override String get delete => 'Sil';
	@override String deleteTitle({required Object name}) => '“${name}” silinsin mi?';
	@override String get deleteBody => 'Kuralları da birlikte silinir.';
	@override String get providerReset => 'Abonelik güncellendiğinde değişiklikler sıfırlanır';
	@override String exportWithout({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} kural olmadan dışa aktarılsın mı?',
		other: '${n} kural olmadan dışa aktarılsın mı?',
	);
	@override String get notInFile => 'Sunuculara, Otomatik seçeneğine ve zincirlere giden kurallar dosyada olmayacak';
}

// Path: settings.routing.newGroup
class _Translations$settings$routing$newGroup$tr extends Translations$settings$routing$newGroup$en {
	_Translations$settings$routing$newGroup$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get name => 'Ad';
	@override String get rules => 'Kurallar';
	@override String get empty => 'Boş';
	@override String get fromGroup => 'Kuralları başka bir gruptan kopyala';
	@override String get fromFile => 'Dosyadan içe aktar';
	@override String get fromLink => 'Bağlantıdan içe aktar';
	@override String get create => 'Oluştur';
	@override String get createdOff => 'Grup kapalı olacak';
}

// Path: settings.routing.profile
class _Translations$settings$routing$profile$tr extends Translations$settings$routing$profile$en {
	_Translations$settings$routing$profile$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String leftOut({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: '${n} kayıt hariç tutuldu',
	);
}

// Path: settings.routing.preview
class _Translations$settings$routing$preview$tr extends Translations$settings$routing$preview$en {
	_Translations$settings$routing$preview$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get action => 'Sunucuya uygulananları gör';
	@override String get title => 'Neler uygulanır';
	@override String get groups => 'Gruplar';
	@override String from({required Object group}) => 'Kaynak: ${group}';
	@override String get throughVpn => 'VPN üzerinden';
	@override String get bypassVpn => 'VPN dışında';
	@override String get block => 'Engelle';
	@override String get direct => 'Doğrudan';
	@override String get proxy => 'Proxy';
	@override String get everythingElse => 'Geri kalan her şey';
}

// Path: settings.routing.mode
class _Translations$settings$routing$mode$tr extends Translations$settings$routing$mode$en {
	_Translations$settings$routing$mode$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Yönlendirme modu';
	@override String get proxy => 'Tümü VPN üzerinden';
	@override String get direct => 'Yalnızca seçilenler';
}

// Path: settings.routing.list
class _Translations$settings$routing$list$tr extends Translations$settings$routing$list$en {
	_Translations$settings$routing$list$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get bypass => 'VPN dışında';
	@override String get through => 'VPN üzerinden';
	@override String get block => 'Engelle';
}

// Path: settings.routing.outcome
class _Translations$settings$routing$outcome$tr extends Translations$settings$routing$outcome$en {
	_Translations$settings$routing$outcome$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get direct => 'Doğrudan';
	@override String get proxy => 'Proxy';
	@override String get block => 'Engelle';
}

// Path: settings.routing.route
class _Translations$settings$routing$route$tr extends Translations$settings$routing$route$en {
	_Translations$settings$routing$route$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Yönlendirme hedefi';
	@override String get server => 'Sunucu';
	@override String get chain => 'Zincir';
	@override String get discardChain => 'Zincir kaydedilmeyecek.';
	@override String get chooseServer => 'Sunucu seç';
	@override String get choose => 'Seç';
	@override String get addServer => 'Sunucu ekle';
	@override String get inChain => 'Zaten zincirde';
	@override String get exitNote => 'Trafik sunucuların içinden sırayla geçer ve sonuncudan çıkar';
	@override String group({required Object provider}) => '${provider} Otomatik';
	@override late final _Translations$settings$routing$route$missing$tr missing = _Translations$settings$routing$route$missing$tr._(_root);
}

// Path: settings.routing.entryKind
class _Translations$settings$routing$entryKind$tr extends Translations$settings$routing$entryKind$en {
	_Translations$settings$routing$entryKind$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get site => 'Site';
	@override String get app => 'Uygulama';
	@override String get country => 'Ülke';
	@override String get ip => 'IP adresi';
}

// Path: settings.routing.entryStatus
class _Translations$settings$routing$entryStatus$tr extends Translations$settings$routing$entryStatus$en {
	_Translations$settings$routing$entryStatus$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get ipOnly => 'Yalnızca IP';
	@override String overrides({required Object provider}) => '${provider} kuralını geçersiz kılar';
	@override String progress({required Object done, required Object total}) => '${done} / ${total} MB';
}

// Path: settings.routing.entryLeftOut
class _Translations$settings$routing$entryLeftOut$tr extends Translations$settings$routing$entryLeftOut$en {
	_Translations$settings$routing$entryLeftOut$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get android => 'Android\'de desteklenmiyor';
	@override String get proxy => 'Proxy modunda desteklenmiyor';
	@override String engine({required Object engine}) => 'Desteklenmiyor: ${engine}';
	@override String chainEngine({required Object engine}) => 'Zincir ${engine} tarafından desteklenmiyor';
	@override String get geoMissing => 'Geo dosyası yok';
}

// Path: settings.routing.outOfForce
class _Translations$settings$routing$outOfForce$tr extends Translations$settings$routing$outOfForce$en {
	_Translations$settings$routing$outOfForce$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get everyProviderAuto => 'Genel Otomatik\'te geçerli değil';
	@override String get chosenServers => 'Seçilen sunucularda geçerli değil';
	@override String get providerAuto => 'Bu sağlayıcının Otomatik\'i';
}

// Path: settings.routing.wizard
class _Translations$settings$routing$wizard$tr extends Translations$settings$routing$wizard$en {
	_Translations$settings$routing$wizard$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String step({required Object step, required Object steps}) => 'Adım ${step} / ${steps}';
	@override String get domain => 'Alan adı';
	@override String get ipRange => 'IP adresi veya aralığı';
	@override String get appsNotBlocked => 'Uygulamalar engellenemez';
	@override String addCount({required Object count}) => '${count} ekle';
	@override String get browse => 'Gözat…';
	@override String get ruleType => 'Kural türü';
	@override late final _Translations$settings$routing$wizard$movesHere$tr movesHere = _Translations$settings$routing$wizard$movesHere$tr._(_root);
}

// Path: settings.routing.form
class _Translations$settings$routing$form$tr extends Translations$settings$routing$form$en {
	_Translations$settings$routing$form$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get type => 'Tür';
	@override String get value => 'Değer';
	@override String get action => 'Eylem';
	@override String get editTitle => 'Kuralı düzenle';
}

// Path: settings.routing.filter
class _Translations$settings$routing$filter$tr extends Translations$settings$routing$filter$en {
	_Translations$settings$routing$filter$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get all => 'Tümü';
	@override String get errors => 'Hatalar';
	@override String get unsupported => 'Desteklenmeyen';
}

// Path: settings.autostart.vpnAccess
class _Translations$settings$autostart$vpnAccess$tr extends Translations$settings$autostart$vpnAccess$en {
	_Translations$settings$autostart$vpnAccess$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'VPN erişimi';
	@override String get allowed => 'İzin verildi';
	@override String get notAllowed => 'İzin verilmedi';
}

// Path: settings.autostart.batteryUsage
class _Translations$settings$autostart$batteryUsage$tr extends Translations$settings$autostart$batteryUsage$en {
	_Translations$settings$autostart$batteryUsage$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Pil kullanımı';
	@override String get unrestricted => 'Kısıtlanmamış';
	@override String get optimized => 'Optimize edilmiş';
	@override String get restricted => 'Kısıtlı';
}

// Path: settings.mimic.confirm
class _Translations$settings$mimic$confirm$tr extends Translations$settings$mimic$confirm$en {
	_Translations$settings$mimic$confirm$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String title({required Object identity}) => '${identity} görünümüne geçilsin mi?';
	@override String get body => 'Uygulama kapanır. VPN açık kalır.';
	@override String get action => 'Geç';
	@override String get proxyBody => 'Uygulama kapanır. Proxy açık kalır.';
	@override String get offBody => 'Uygulama kapanır.';
	@override String disclosure({required Object status}) => '${status} Android, bildirimlerde ve uygulama listesinde ${_root.appName} adını göstermeye devam eder.';
}

// Path: settings.about.licences
class _Translations$settings$about$licences$tr extends Translations$settings$about$licences$en {
	_Translations$settings$about$licences$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Açık kaynak lisansları';
	@override String get backLabel => 'Lisanslar';
	@override String get note => 'Uygulama bütünüyle GPL-3.0 lisansı altındadır';
	@override String get sourceCode => 'Kaynak kodu';
	@override String get goModules => 'Go modülleri';
	@override late final _Translations$settings$about$licences$groups$tr groups = _Translations$settings$about$licences$groups$tr._(_root);
}

// Path: settings.about.update
class _Translations$settings$about$update$tr extends Translations$settings$about$update$en {
	_Translations$settings$about$update$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get checkNow => 'Şimdi denetle';
	@override String get check => 'Güncellemeleri denetle';
	@override String get upToDate => 'Güncel';
	@override String get checking => 'Denetleniyor…';
	@override String available({required Object version}) => '${version} sürümü hazır';
	@override String securityFix({required Object version}) => '${version} güvenlik açığını kapatıyor';
	@override String get whatsNew => 'Yenilikler';
	@override String get failed => 'GitHub\'a ulaşılamadı';
	@override String get off => 'Otomatik denetim kapalı';
}

// Path: settings.killSwitch.confirm
class _Translations$settings$killSwitch$confirm$tr extends Translations$settings$killSwitch$confirm$en {
	_Translations$settings$killSwitch$confirm$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kill switch açılsın mı?';
	@override String get body => 'Uygulamalar, bağlantıyı kestiğinizde veya yeniden başlattığınızda bile internete yalnızca VPN üzerinden erişir. ${_root.appName} oturum açınca da başlar. Uygulama açılmazsa Başlat menüsünde Kill switch arayın.';
	@override String get action => 'Aç';
}

// Path: settings.killSwitch.launchOff
class _Translations$settings$killSwitch$launchOff$tr extends Translations$settings$killSwitch$launchOff$en {
	_Translations$settings$killSwitch$launchOff$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kill switch yeniden başlatmadan sonra da açık kalır';
}

// Path: settings.killSwitch.keep
class _Translations$settings$killSwitch$keep$tr extends Translations$settings$killSwitch$keep$en {
	_Translations$settings$killSwitch$keep$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kill switch açık kalsın mı?';
	@override String body({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'Açık tutmazsanız ${n} saniye sonra kapanır.',
	);
	@override String get turnOff => 'Kapat';
	@override String get keep => 'Açık tut';
}

// Path: notificationCentre.kind.version
class _Translations$notificationCentre$kind$version$tr extends Translations$notificationCentre$kind$version$en {
	_Translations$notificationCentre$kind$version$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Yeni sürüm';
	@override String text({required Object version}) => '${_root.appName} ${version} sürümü kullanıma hazır';
}

// Path: notificationCentre.kind.security
class _Translations$notificationCentre$kind$security$tr extends Translations$notificationCentre$kind$security$en {
	_Translations$notificationCentre$kind$security$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Güvenlik güncellemesi';
	@override String text({required Object version}) => '${_root.appName} ${version} bir güvenlik açığını kapatıyor';
}

// Path: notificationCentre.kind.refused
class _Translations$notificationCentre$kind$refused$tr extends Translations$notificationCentre$kind$refused$en {
	_Translations$notificationCentre$kind$refused$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get text => 'Abonelik güncellenemedi';
	@override String code({required Object code}) => 'HTTP ${code}';
}

// Path: settings.hwid.change.confirm
class _Translations$settings$hwid$change$confirm$tr extends Translations$settings$hwid$change$confirm$en {
	_Translations$settings$hwid$change$confirm$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'HWID değiştirilsin mi?';
	@override String get body => 'Sağlayıcılar bir cihaz daha sayar; cihaz sınırı dolduysa sunucu almaya devam etmek için eskisini hesabınızdan kaldırın.';
	@override String get action => 'Değiştir';
}

// Path: settings.routing.dns.hosts
class _Translations$settings$routing$dns$hosts$tr extends Translations$settings$routing$dns$hosts$en {
	_Translations$settings$routing$dns$hosts$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Özel DNS kayıtları';
	@override String get add => 'Kayıt ekle';
	@override String get removed => 'Kayıt kaldırıldı';
}

// Path: settings.routing.dnsServer.outOfForce
class _Translations$settings$routing$dnsServer$outOfForce$tr extends Translations$settings$routing$dnsServer$outOfForce$en {
	_Translations$settings$routing$dnsServer$outOfForce$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get everyProviderAuto => _root.settings.routing.outOfForce.everyProviderAuto;
	@override String get chosenServers => _root.settings.routing.outOfForce.chosenServers;
	@override String get instead => 'Sağlayıcı yerine';
}

// Path: settings.routing.route.missing
class _Translations$settings$routing$route$missing$tr extends Translations$settings$routing$route$missing$en {
	_Translations$settings$routing$route$missing$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get server => 'Sunucu bulunamadı, trafik engellendi';
	@override String get chain => 'Zincirdeki sunucu bulunamadı, trafik engellendi';
}

// Path: settings.routing.wizard.movesHere
class _Translations$settings$routing$wizard$movesHere$tr extends Translations$settings$routing$wizard$movesHere$en {
	_Translations$settings$routing$wizard$movesHere$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get bypass => '“VPN dışında” listesinden taşınır';
	@override String get through => '“VPN üzerinden” listesinden taşınır';
	@override String get block => '“Engelle” listesinden taşınır';
}

// Path: settings.about.licences.groups
class _Translations$settings$about$licences$groups$tr extends Translations$settings$about$licences$groups$en {
	_Translations$settings$about$licences$groups$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get app => 'Uygulama';
	@override String get core => 'Çekirdek ve motorlar';
	@override String get fonts => 'Yazı tipleri ve simgeler';
	@override String get packages => 'Flutter paketleri';
}

/// The flat map containing all translations for locale <tr>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsTr {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'appName' => 'Glitch',
			'navigation.home' => 'Ana sayfa',
			'navigation.info' => 'Bilgi',
			'navigation.settings' => 'Ayarlar',
			'common.cancel' => 'İptal',
			'common.add' => 'Ekle',
			'common.edit' => 'Düzenle',
			'common.done' => 'Bitti',
			'common.save' => 'Kaydet',
			'common.delete' => 'Sil',
			'common.undo' => 'Geri al',
			'common.refresh' => 'Yenile',
			'common.search' => 'Ara',
			'common.fold' => 'Daralt',
			'common.unfold' => 'Genişlet',
			'common.skip' => 'Atla',
			'common.next' => 'İleri',
			'common.back' => 'Geri',
			'common.kContinue' => 'Devam',
			'common.notNow' => 'Şimdi değil',
			'common.scanWithPhone' => 'Telefonunuzun kamerasıyla tarayın',
			'common.close' => 'Kapat',
			'common.show' => 'Göster',
			'common.noInternet' => 'İnternet yok',
			'connect.connect' => 'BAĞLAN',
			'connect.disconnect' => 'KES',
			'connect.error' => 'TEKRAR DENE',
			'connectFailure.nothingSelected' => 'Bağlanılacak bir şey yok',
			'connectFailure.permissionDenied' => 'VPN izni reddedildi',
			'connectFailure.selectionNotSaved' => 'Seçim kaydedilemedi ve bir sonraki açılışta kaybolacak',
			'connectFailure.coreConflict' => 'Başka bir VPN etkin',
			'connectFailure.tunnelLost' => 'VPN\'i sistem kapattı',
			'connectFailure.other' => 'VPN başlatılamadı',
			'connectFailure.couldNotSwitch' => ({required Object server}) => 'Geçilemedi. Hâlâ ${server} sunucusunda.',
			'connectFailure.changeNotApplied' => 'Değişiklik uygulanamadı',
			'connectFailure.switchUnconfirmed' => 'Sunucu değişikliği doğrulanamadı',
			'connectFailure.portInUse' => ({required Object port}) => '${port} portu kullanımda',
			'connectFailure.notEnoughStorage' => 'Yetersiz depolama alanı',
			'connectFailure.systemProxyRefused' => 'Windows sistem proxy\'sine izin vermedi',
			'connectFailure.serverNotSupported' => 'Sunucu desteklenmiyor',
			'connectFailure.notSupportedInEngine' => ({required Object engine}) => '${engine} tarafından desteklenmiyor',
			'connectFailure.serviceNotRunning' => 'VPN hizmeti çalışmıyor',
			'connectFailure.alwaysOnElsewhere' => 'Sürekli VPN: başka uygulama',
			'connectFailure.alwaysOnBlocksProxy' => 'Sürekli VPN proxy\'yi engelliyor',
			'connectFailure.appAlreadyRunning' => '${_root.appName} zaten çalışıyor',
			'connectFailure.invalidRule' => 'Kuralda hata',
			'connectionInfo.title' => 'Bağlantı bilgisi',
			'connectionInfo.provider' => 'Sağlayıcı',
			'connectionInfo.serverName' => 'Sunucu Adı',
			'connectionInfo.country' => 'Ülke',
			'connectionInfo.protocol' => 'Protokol',
			'connectionInfo.ipv4' => 'IPv4',
			'connectionInfo.ipv6' => 'IPv6',
			'connectionInfo.address.pending' => 'Henüz bildirilmedi',
			'connectionInfo.address.disabled' => 'Bu oturum için kapalı',
			'connectionInfo.address.failed' => 'Belirlenemedi',
			'connectionInfo.address.absent' => 'Mevcut değil',
			'connectionInfo.downloaded' => 'İndirilen',
			'connectionInfo.uploaded' => 'Yüklenen',
			'connectionInfo.duration' => 'Süre',
			'connectionInfo.notSelected' => 'Sunucu seçilmedi',
			'connectionInfo.live.balancing' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${n} sunucu arasında dengeleniyor', ), 
			'connectionInfo.state.connected' => 'Bağlandı',
			'connectionInfo.state.connecting' => 'Bağlanıyor',
			'connectionInfo.state.tunnelGone' => 'VPN kapalı, bağlanıyor',
			'connectionInfo.state.reconnecting' => 'Yeniden bağlanıyor',
			'connectionInfo.state.disconnecting' => 'Bağlantı kesiliyor',
			'connectionInfo.state.disconnected' => 'Bağlı değil',
			'connectionInfo.state.error' => 'Hata',
			'logs.title' => 'Günlükler',
			'logs.level' => 'Günlük düzeyi',
			'logs.levelHead' => 'Düzey',
			'logs.levels.off' => 'Kapalı',
			'logs.levels.errors' => 'Error',
			'logs.levels.info' => 'Info',
			'logs.levels.debug' => 'Debug',
			'logs.search' => 'Günlüklerde ara',
			'inspector.title' => 'Yönlendirme inceleyicisi',
			'inspector.search' => 'Hostlarda ara',
			'inspector.networkHead' => 'Ağ',
			'inspector.hostHead' => 'Host',
			'inspector.startRecording' => 'Kaydı başlat',
			'inspector.stopRecording' => 'Durdur',
			'inspector.timeLeft' => ({required Object time}) => '${time} kaldı',
			'inspector.nothingRecorded' => 'Hiçbir şey kaydedilmedi',
			'inspector.noRoutes' => 'Rota yok',
			'inspector.routes' => 'Rotalar',
			'inspector.routeCount' => ({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${count} rota', ), 
			'stream.pause' => 'Duraklat',
			'stream.resume' => 'Sürdür',
			'stream.clear' => 'Temizle',
			'shareSheet.hideAppNames' => 'Uygulama adlarını gizle',
			'shareSheet.copy' => 'Kopyala',
			'record.time' => 'Zaman',
			'record.level' => 'Düzey',
			'record.component' => 'Bileşen',
			'record.message' => 'Mesaj',
			'record.network' => 'Ağ',
			'record.source' => 'Kaynak',
			'record.inbound' => 'Inbound',
			'record.outbound' => 'Outbound',
			'record.rule' => 'Kural',
			'record.port' => 'Port',
			'record.engine' => 'Motor',
			'record.copyJson' => 'JSON\'u kopyala',
			'record.notReported' => ({required Object engine}) => '${engine} bildirmiyor',
			'home.exit.title' => '${_root.appName}\'ten çıkılsın mı?',
			'home.exit.body' => 'VPN açık kalır.',
			'home.exit.verb' => 'Çık',
			'home.balancer' => 'Dengeleyici',
			'home.updated' => ({required Object date}) => 'Güncellendi: ${date}',
			'home.empty.title' => 'Sunucu yok',
			'home.empty.description' => 'VPN aboneliğinizi veya kendi yapılandırmanızı ekleyin',
			'home.empty.action' => 'Yapılandırma ekle',
			'home.delete' => 'Sil',
			'home.confirmDelete.providerTitle' => 'Sağlayıcı silinsin mi?',
			'home.confirmDelete.providerBody' => 'Sunucuları ve yönlendirme grubu da silinir.',
			'home.confirmDelete.providerInUseBody' => 'VPN bağlantısı kesilecek. Sağlayıcının sunucuları ve kuralları silinecek',
			'home.confirmDelete.serverInUseBody' => 'VPN bağlantısı kesilecek',
			'home.confirmDelete.providerInUseKillSwitchBody' => 'VPN bağlantısı kesilecek, Kill switch interneti engelleyecek. Sağlayıcının sunucuları ve kuralları silinecek',
			'home.confirmDelete.serverInUseKillSwitchBody' => 'VPN bağlantısı kesilecek, Kill switch interneti engelleyecek',
			'home.confirmDelete.providerInUseProxyBody' => 'Proxy bağlantısı kesilecek. Sağlayıcının sunucuları ve kuralları silinecek',
			'home.confirmDelete.serverInUseProxyBody' => 'Proxy bağlantısı kesilecek',
			'home.confirmDelete.serverTitle' => 'Sunucu silinsin mi?',
			'home.rename' => 'Yeniden adlandır',
			'home.deleteServer.message' => 'Sunucu silindi',
			'home.deleteServer.undo' => 'Geri al',
			'home.status.notConnected' => 'Bağlı değil',
			'home.status.noServer' => 'Sunucu yok',
			'home.status.collecting' => 'Bilgi toplanıyor',
			'home.status.switching' => 'Geçiliyor',
			'home.status.switchingTo' => ({required Object server}) => '${server} sunucusuna geçiliyor',
			'home.status.waitingForNetwork' => 'Ağ bekleniyor',
			'home.killSwitchHolds' => 'Kill switch interneti engelliyor',
			'home.action.changeServer' => 'Sunucuyu değiştir',
			'home.action.changePort' => 'Portu değiştir',
			'home.action.vpnMode' => 'VPN modu',
			'home.action.proxyMode' => 'Proxy modu',
			'home.action.connect' => 'Bağlan',
			'addConfig.title' => 'Yapılandırma ekle',
			'addConfig.titleShort' => 'Yapılandırma ekle',
			'addConfig.submit' => 'Ekle',
			'addConfig.added' => ({required Object count}) => '${count} eklendi',
			'addConfig.duplicates' => ({required Object count}) => '${count} zaten grupta',
			'addConfig.rejected' => ({required Object count}) => '${count} okunamadı',
			'addConfig.unstored' => ({required Object count}) => '${count} kaydedilemedi',
			'addConfig.unsupportedFormat' => 'desteklenmeyen biçim',
			'addConfig.rejectedEntry' => ({required Object entry, required Object reason}) => '${entry}: ${reason}',
			'addConfig.addedTitle' => 'Abonelik eklendi',
			'addConfig.fieldPlaceholder' => 'Yapılandırma veya abonelik bağlantısı yapıştırın',
			'addConfig.tvReceiveFromPhone' => 'Telefondan veya bilgisayardan al',
			'addConfig.tvReceiveTitle' => 'Başka bir cihazdan al',
			'addConfig.tvTypeLink' => 'Bağlantı yaz',
			'addConfig.tvImportFromFile' => 'Dosyadan içe aktar',
			'addConfig.tvFileUnreadable' => 'Dosya okunamadı',
			'addConfig.tvFieldPlaceholder' => 'Yapılandırma veya abonelik bağlantısı',
			'addConfig.insecureLink' => 'güvensiz http bağlantısı',
			'addConfig.localLink' => 'yerel adrese bağlantı',
			'addConfig.fetching' => 'Sunucular getiriliyor…',
			'addConfig.subscriptionKind' => 'Abonelik',
			'addConfig.valid' => 'geçerli',
			'addConfig.done' => 'Bitti',
			'addConfig.camera.off' => 'Kamera erişimi kapalı',
			'addConfig.camera.allow' => 'Erişime izin ver',
			'addConfig.camera.unavailable' => 'Kamera kullanılamıyor',
			'addConfig.formats.toggle' => 'Desteklenen biçimler',
			'addConfig.formats.deepLinks' => 'Deep links',
			'addConfig.formats.serverLinks' => 'Sunucu bağlantıları',
			'addConfig.formats.configFiles' => 'Yapılandırma dosyaları',
			'addConfig.formats.docs' => ({required Object host}) => 'Daha fazlası: ${host}',
			'addConfig.facts.servers' => 'Sunucular',
			'addConfig.facts.trafficLimit' => 'Trafik sınırı',
			'addConfig.facts.trafficReset' => 'Sınır sıfırlanır',
			'addConfig.facts.expires' => 'Bitiş',
			'addConfig.failure.serverUnavailable' => ({required Object status}) => 'Sunucu kullanılamıyor (${status})',
			'addConfig.failure.tooManyRequests' => ({required Object status}) => 'Çok fazla istek (${status})',
			'addConfig.failure.timeout' => 'Zaman aşımı',
			'addConfig.failure.tls' => 'TLS el sıkışması başarısız',
			'addConfig.failure.notFound' => ({required Object status}) => 'Bulunamadı (${status})',
			'addConfig.failure.rejected' => ({required Object status}) => 'Sağlayıcı reddetti (${status})',
			'addConfig.failure.other' => 'Alınamadı',
			'addConfig.exit.title' => 'Ekleme durdurulsun mu?',
			'addConfig.exit.body' => 'Hiçbir şey kaydedilmeyecek.',
			'addConfig.exit.verb' => 'Durdur',
			'addConfig.appLinks' => ({required Object app}) => '${app} bağlantıları desteklenmiyor',
			'addConfig.oneLinkOnly' => 'Yalnızca bir bağlantı girilebilir',
			'addConfig.noLinkOrConfig' => 'Bağlantı veya yapılandırma bulunamadı',
			'editConfig.title' => 'Yapılandırmayı düzenle',
			'editConfig.severalServers' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${n} sunucu bulundu, yalnızca birini tutun', ), 
			'editConfig.duplicate' => 'Zaten ${_root.serverSelection.myOwnServers} içinde',
			'editConfig.discard.title' => 'Değişiklikler silinsin mi?',
			'editConfig.discard.body' => 'Sunucu mevcut yapılandırmasını korur.',
			'editConfig.discard.verb' => 'Sil',
			'configImport.openLosesInput' => 'Bağlantı açılsın mı? Girdikleriniz kaybolacak',
			'configImport.openStopsDiagnostics' => 'Bağlantı açılsın mı? Tanılama duracak',
			'configImport.openDropsPrevious' => 'Bağlantı açılsın mı? Önceki eklenmeyecek',
			'configImport.openEndsTvLink' => 'Bağlantı açılsın mı? TV ile bağlantı kesilecek',
			'configImport.openLosesReport' => 'Bağlantı açılsın mı? Rapor kaybolacak',
			'configImport.openLosesReceived' => 'Bağlantı açılsın mı? Alınan yapılandırma kaybolacak',
			'configImport.fullAccessAmneziaKey' => 'Tam erişimli AmneziaVPN anahtarı',
			'configImport.unsupportedScheme' => ({required Object scheme}) => '“${scheme}” şeması desteklenmiyor',
			'configImport.notAConfigLink' => 'Bu bir yapılandırma bağlantısı değil',
			'configImport.malformedLink' => 'Bağlantı okunamadı',
			'configImport.missingEndpoint' => 'Bağlantıda sunucu adresi yok',
			'storeFailure.title' => 'Kayıtlı sunucular yüklenemedi',
			'storeFailure.keyUnavailable' => 'Sistem anahtar zinciri yanıt vermiyor',
			'storeFailure.unavailableHere' => 'Bu cihazda kayıtlı verilere erişilemiyor',
			'storeFailure.startOver' => 'Baştan başla',
			'storeFailure.windowsPassword' => 'Windows parolası sıfırlandıysa eski parolaya dönmek erişimi geri sağlayabilir.',
			'storeFailure.confirm' => 'Baştan başlansın mı?',
			'storeFailure.loss' => 'Abonelikler, sunucular, kurallar ve ayarlar dahil bu cihazdaki tüm ${_root.appName} verileri silinecek.',
			'storeFailure.deleteData' => 'Verileri sil',
			'storeFailure.unreadable' => 'Yerel veritabanı açılamadı.',
			'storeFailure.notSaved' => 'Yerel veritabanına yazılamadı, bu yüzden bu değişiklik kaydedilmedi.',
			'storeFailure.retry' => 'Yeniden dene',
			'providerGroup.permanent' => ({required Object name}) => '“${name}” silinemez',
			'providerGroup.nameEmpty' => 'Ad boş olamaz',
			'providerGroup.missing' => 'Bu grup artık mevcut değil',
			'providerGroup.serverNameEmpty' => 'Ad boş olamaz',
			'providerGroup.serverMissing' => 'Bu sunucu artık yok',
			'providerGroup.serverManaged' => ({required Object name}) => 'Sunucuları “${name}” yönetir',
			'providerGroup.serverConnected' => ({required Object name}) => 'Şu anda “${name}” üzerinden bağlısınız. Silmek için bağlantıyı kesin',
			'providerGroup.groupConnected' => ({required Object name}) => 'Şu anda “${name}” içindeki bir sunucu üzerinden bağlısınız. Grubu silmek için bağlantıyı kesin',
			'providerGroup.serverGroupMissing' => ({required Object name}) => '“${name}” geri getirilemiyor, çünkü ait olduğu grup artık yok',
			'providerGroup.serverAlreadyInGroup' => ({required Object name}) => '“${name}” geri getirilemiyor, çünkü aynı bağlantı grupta yeniden var',
			'subscription.updating' => 'Güncelleniyor…',
			'subscription.urlInvalid' => 'Bu bir abonelik adresi değil',
			'subscription.limit' => ({required Object value}) => 'Sınır: ${value}',
			'subscription.limitReached' => ({required Object value}) => 'Sınır (doldu): ${value}',
			'subscription.expires' => ({required Object date}) => 'Bitiş: ${date}',
			'subscription.expired' => 'Süresi doldu',
			'subscription.insecure' => 'Uyarı: sağlayıcı güvensiz bağlantı (http) kullanıyor',
			'subscription.paymentRequired' => 'Ödeme gerekli. Sağlayıcıyla iletişime geçin',
			'subscription.updateFailed' => 'Güncellenemedi, yeniden denenecek',
			'subscription.updateRejected' => 'Sağlayıcı güncellemeyi reddetti',
			'subscription.expiresIn.days' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${n} gün sonra bitiyor', ), 
			'subscription.expiresIn.hours' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${n} saat sonra bitiyor', ), 
			'subscription.expiresIn.minutes' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${n} dakika sonra bitiyor', ), 
			'subscription.refill' => ({required Object date}) => 'sıfırlanma: ${date}',
			'subscription.resetsOn' => ({required Object date}) => 'sıfırlanma: ${date}',
			'subscription.updatedAt' => ({required Object date}) => '${date} tarihinde güncellendi',
			'subscription.geoFilesNotDownloaded' => 'Henüz indirilmedi',
			'subscription.noServers.unreachable' => 'Adrese ulaşılamıyor',
			'subscription.noServers.hostTimedOut' => ({required Object host}) => '${host}, zaman aşımı',
			'subscription.noServers.deviceLimit' => 'Cihaz sınırı doldu',
			'subscription.noServers.expired' => 'Abonelik süresi doldu',
			'subscription.noServers.trafficUsed' => 'Trafik bitti',
			'subscription.noServers.resets' => ({required Object date}) => 'Sıfırlanma ${date}',
			'subscription.noServers.noSubscription' => 'Bu bağlantıda abonelik yok',
			'subscription.noServers.tooLarge' => 'Abonelik çok büyük',
			'subscription.noServers.insecureRedirect' => 'Bağlantı güvensiz http\'ye yönlendiriyor',
			'subscription.noServers.unsupportedFormat' => 'Sunucu biçimi desteklenmiyor',
			'subscription.noServers.killSwitch' => 'Kill switch indirmeyi engelliyor',
			'subscription.noServers.connectOrTurnOff' => 'Bağlanın veya Kill switch\'i kapatın',
			'subscription.noServers.restartComputer' => 'Bilgisayarı yeniden başlatın',
			'subscription.noServers.letThrough.notLetThrough' => 'Kill switch indirmeyi engelledi',
			'subscription.noServers.letThrough.interrupted' => 'İndirme kesildi',
			'subscription.bypassKillSwitch.update' => ({required Object name}) => '“${name}” Kill switch atlanarak güncellensin mi?',
			'subscription.bypassKillSwitch.updateAll' => 'Tüm abonelikler Kill switch atlanarak güncellensin mi?',
			'subscription.bypassKillSwitch.add' => 'Abonelik Kill switch atlanarak eklensin mi?',
			'subscription.bypassKillSwitch.request' => ({required Object host}) => '${host} adresine istek VPN olmadan gönderilir.',
			'subscription.bypassKillSwitch.requestUnencrypted' => ({required Object host}) => '${host} adresine istek VPN ve şifreleme olmadan gönderilir.',
			'subscription.bypassKillSwitch.requests' => 'Sağlayıcılara istekler VPN olmadan gönderilir.',
			'subscription.bypassKillSwitch.requestsPartlyUnencrypted' => 'Sağlayıcılara istekler VPN olmadan, bazıları şifrelenmeden gönderilir.',
			'subscription.bypassKillSwitch.connectToUpdate' => ({required Object request}) => '${request} VPN üzerinden güncellemek için önce bağlanın.',
			'subscription.bypassKillSwitch.connectToLoad' => ({required Object request}) => '${request} VPN üzerinden yüklemek için önce bağlanın.',
			'subscription.triedAtNext' => ({required Object time, required Object next}) => 'Son deneme ${time}, sonraki ${next}',
			'subscription.triedAt' => ({required Object time}) => 'Son deneme ${time}',
			'subscription.pasteLink' => 'Bağlantı yapıştır',
			'serverSelection.favourites' => 'Favoriler',
			'serverSelection.noResults' => 'Sunucu bulunamadı',
			'serverSelection.serverMenu.addFavourite' => 'Favorilere ekle',
			'serverSelection.serverMenu.removeFavourite' => 'Favorilerden kaldır',
			'serverSelection.serverMenu.checkPing' => 'Ping\'i ölç',
			'serverSelection.serverMenu.editConfig' => 'Yapılandırmayı düzenle',
			'serverSelection.update' => 'Güncelle',
			'serverSelection.myOwnServers' => 'Kendi sunucularım',
			'serverSelection.chooseProvider' => 'Sağlayıcı seç',
			'serverSelection.search.all' => 'Ad, protokol veya ülkeye göre ara',
			'serverSelection.search.allServers' => 'Tüm sunucularda ara',
			'serverSelection.search.inProvider' => ({required Object provider}) => '${provider} içinde ara',
			'serverSelection.auto.title' => 'Otomatik',
			'serverSelection.auto.chip' => 'Otomatik',
			'serverSelection.auto.allProviders' => 'Tüm sağlayıcılar',
			'serverSelection.meta.paymentRequired' => 'Ödeme gerekli',
			'serverSelection.meta.trafficEnded' => 'trafik bitti',
			'serverSelection.meta.traffic' => ({required Object used, required Object limit, required Object unit}) => '${used} / ${limit} ${unit}',
			'serverSelection.serverCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${n} sunucu', ), 
			'serverSelection.pingAll' => 'Tüm ping\'leri ölç',
			'serverSelection.stop' => 'Durdur',
			'serverSelection.stopPing' => ({required Object total, required Object measured}) => 'Ping ölçümünü durdur, ${total} içinde ${measured}',
			'serverSelection.updateAll' => 'Tümünü güncelle',
			'serverSelection.updateAllFailed' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${n} abonelik güncellenemedi', ), 
			'serverSelection.summary.limitReached' => 'Sınır (doldu)',
			'serverSelection.summary.checkPing' => 'Ping\'i ölç',
			'serverSelection.account' => 'Hesap',
			'serverSelection.renew' => 'Uzat',
			'serverSelection.support' => 'Destek',
			'serverSelection.details' => 'Ayrıntılar',
			'serverSelection.share' => 'Paylaş',
			'serverSelection.shareRows.server' => 'Sunucu',
			'serverSelection.shareRows.link' => 'Bağlantı',
			'serverSelection.shareRows.config' => 'Yapılandırma',
			'serverSelection.change' => 'Değiştir',
			'serverSelection.unencrypted' => 'şifresiz',
			'serverSelection.tlsUnverified' => 'TLS doğrulanmadı',
			'serverSelection.table.server' => 'Sunucu',
			'serverSelection.table.ping' => 'Ping',
			'serverSelection.table.updated' => 'Tarih',
			'ping.unit' => 'ms',
			'ping.unavailable' => 'yok',
			'statusBar.subscriptions' => 'Abonelikler',
			'statusBar.none' => 'henüz yok',
			'statusBar.manageAll' => 'Tümünü yönet',
			'statusBar.more' => ({required Object n}) => '${n} daha',
			'statusBar.nothingRunningLow' => 'azalan yok',
			'duration.hours' => 'sa',
			'url.schemeUnsupported' => 'Yalnızca http ve https adresleri desteklenir',
			'geo.sourceMissing' => 'Bu geo veritabanı artık yok',
			'geo.prepFailed' => 'Geo veritabanları hazırlanamadı',
			'geo.filesDamaged' => 'Geo dosyaları bozuk',
			'geo.sitesBypassVpn' => 'Trafiğin bir kısmı VPN dışında',
			'geo.sitesBypassProxy' => 'Trafiğin bir kısmı proxy dışında',
			'geo.refresh.tooLarge' => 'Geo veritabanı indirilemeyecek kadar büyük',
			'geo.refresh.unreachable' => 'Geo veritabanı indirilemedi',
			'geo.refresh.unparseable' => 'İndirilen dosya geçerli bir geo veritabanı değil',
			'routingRules.groupMissing' => 'Bu kural grubu artık yok',
			'routingRules.groupManaged' => ({required Object name}) => '“${name}” kuralları her güncellemede değiştirilir',
			'routingRules.ruleMissing' => 'Bu kural artık yok',
			'routingRules.valueEmpty' => 'Değer boş olamaz',
			'routingRules.appCannotReject' => 'Uygulama kuralı trafiği yönlendirir, engelleyemez',
			'routingRules.entryInvalid' => ({required Object value}) => '“${value}” bu uygulamanın uygulayabileceği bir kural değil',
			'balancer.xrayTitle' => 'Xray dengeleyici',
			'balancer.mihomoTitle' => 'Mihomo dengeleyici',
			'balancer.kDefault' => 'Varsayılan',
			'balancer.leastping' => 'En düşük gecikme',
			'balancer.random' => 'Rastgele',
			'balancer.roundrobin' => 'Sırayla',
			'balancer.urlTest' => 'URL testi',
			'balancer.fallback' => 'Yedek',
			'balancer.loadBalance' => 'Yük dengeleme',
			'balancer.loadBalanceHash' => 'Yük dengeleme (hash)',
			'settings.title' => 'Ayarlar',
			'settings.interfaceSection' => 'Arayüz',
			'settings.connectionSection' => 'Bağlantı',
			'settings.announcementsSection' => 'Duyurular',
			'settings.reduceMotion.title' => 'Hareketi azalt',
			'settings.reduceMotion.description' => 'Logo ve bağlan düğmesi sabit',
			'settings.minimizeToTrayOnClose' => 'Kapatınca tepsiye küçült',
			'settings.launchAtSignIn' => 'Oturum açınca başlat',
			'settings.homeStyle.title' => 'Ana ekran stili',
			'settings.homeStyle.button' => 'Düğme',
			'settings.homeStyle.list' => 'Liste',
			'settings.homeStyle.table' => 'Tablo',
			'settings.connectButton.title' => 'Bağlan düğmesi',
			'settings.connectButton.glitchDog' => 'Glitch Dog',
			'settings.connectButton.powerComet' => 'Power Comet',
			'settings.advancedSettings.title' => 'Gelişmiş ayarlar',
			'settings.advancedSettings.description' => 'Yönlendirme, DNS ve bağlantı ayrıntılı',
			'settings.language.title' => 'Dil',
			'settings.language.en' => 'English',
			'settings.language.ru' => 'Русский',
			'settings.language.de' => 'Deutsch',
			'settings.language.es' => 'Español',
			'settings.language.tr' => 'Türkçe',
			'settings.language.zh' => '中文',
			'settings.theme.title' => 'Uygulama teması',
			'settings.theme.dark' => 'Koyu',
			'settings.theme.lightNeutral' => 'Açık Nötr',
			'settings.theme.lightRose' => 'Açık Gül',
			'settings.theme.lightCyan' => 'Açık Camgöbeği',
			'settings.scale.title' => 'Arayüz ölçeği',
			'settings.hwid.title' => 'HWID\'yi sağlayıcılarla paylaş',
			'settings.hwid.description' => 'Cihaz sınırı için gerekli',
			'settings.hwid.change.title' => 'HWID\'yi değiştir',
			'settings.hwid.change.confirm.title' => 'HWID değiştirilsin mi?',
			'settings.hwid.change.confirm.body' => 'Sağlayıcılar bir cihaz daha sayar; cihaz sınırı dolduysa sunucu almaya devam etmek için eskisini hesabınızdan kaldırın.',
			'settings.hwid.change.confirm.action' => 'Değiştir',
			'settings.hwid.turnOff.title' => 'HWID paylaşımı kapatılsın mı?',
			'settings.hwid.turnOff.body' => 'Cihaz sınırı olan sağlayıcılar sunucular yerine bir bildirim gönderir.',
			'settings.routing.title' => 'Yönlendirme',
			'settings.routing.catchAll.title' => 'Varsayılan yönlendirme',
			'settings.routing.catchAll.description' => 'Hiçbir kural eşleşmediğinde trafiğin nereye gideceği',
			'settings.routing.userRules' => 'Kurallarım',
			'settings.routing.providerRules' => 'Sağlayıcı kuralları',
			'settings.routing.rulesLabel' => 'Kurallar',
			'settings.routing.noRules' => 'Kural yok',
			'settings.routing.noRulesAllDirect' => 'Kural yok, tüm trafik doğrudan',
			'settings.routing.addRule' => 'Kural ekle',
			'settings.routing.openRule' => 'Kuralı aç',
			'settings.routing.invalid.geosite' => 'Kategori geosite dosyasında bulunamadı',
			'settings.routing.invalid.geoip' => 'Ülke geoip dosyasında bulunamadı',
			'settings.routing.invalid.comma' => 'Şu karakterleri içermemelidir: ,',
			'settings.routing.invalid.regexpSpace' => 'Virgülün yanında boşluk olamaz',
			'settings.routing.invalid.other' => 'Bu kural uygulanamaz',
			'settings.routing.invalid.domain' => 'Alan adı değil',
			'settings.routing.invalid.ipAddress' => 'IP adresi değil',
			'settings.routing.invalid.dnsServer' => 'DNS sunucusu adresi değil',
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
			'settings.routing.ruleOutcome.route' => 'Sunucu',
			'settings.routing.appPicker.search' => 'Ara',
			'settings.routing.appPicker.hideSystemApps' => 'Sistem uygulamalarını gizle',
			'settings.routing.appPicker.installed' => 'Yüklü',
			'settings.routing.appPicker.running' => 'Çalışan',
			'settings.routing.appPicker.useName' => ({required Object name}) => '${name} kullan',
			'settings.routing.appPicker.empty' => 'Uygulama bulunamadı',
			'settings.routing.appPicker.unsupported' => 'Uygulama seçimi bu cihazda kullanılamıyor',
			'settings.routing.appPicker.loadFailed' => 'Yüklü uygulamalar yüklenemedi',
			'settings.routing.entityHint' => 'değer',
			'settings.routing.textView.block' => 'block',
			'settings.routing.textView.unknownType' => ({required Object line}) => '“${line}” bir kural türü değil',
			'settings.routing.textView.unknownAction' => ({required Object line}) => '“${line}” bir eylem değil',
			'settings.routing.textView.malformed' => ({required Object line}) => '“${line}” geçerli bir kural değil',
			'settings.routing.textView.appCannotBlock' => ({required Object line}) => '“${line}” bir uygulama kuralıdır ve trafiği engelleyemez',
			'settings.routing.geo.geoip' => 'Geoip.dat',
			'settings.routing.geo.geosite' => 'Geosite.dat',
			'settings.routing.geo.updated' => ({required Object date}) => 'Güncellendi ${date}',
			'settings.routing.geo.never' => 'Henüz indirilmedi',
			'settings.routing.geo.downloading' => 'İndiriliyor…',
			'settings.routing.geo.title' => 'Geo dosyaları',
			'settings.routing.geo.progress' => ({required Object done, required Object total}) => '${done} MB / ${total} MB',
			'settings.routing.viewMode.table' => 'Tablo',
			'settings.routing.viewMode.text' => 'Metin',
			'settings.routing.scope.provider' => ({required Object provider}) => '${provider} sunucuları',
			'settings.routing.scope.all' => 'Tüm sunucular',
			'settings.routing.scope.selected' => 'Seçili sunucular',
			'settings.routing.scope.none' => 'Sunucu yok',
			'settings.routing.scope.appliesToNone' => 'Hiçbir sunucuya uygulanmaz',
			'settings.routing.appliesTo' => 'Kapsam',
			'settings.routing.orderNote' => 'Uygulanabilen ilk grup geçerlidir',
			'settings.routing.fakeIp.title' => 'FakeIp\'yi etkinleştir',
			'settings.routing.fakeIp.description' => 'Alan adlarını Yönlendirme inceleyicisi\'nde gösterir',
			'settings.routing.fakeIp.dnsLeak' => 'DNS sızıntısı: İnternet sağlayıcınız seçili uygulamaların eriştiği siteleri görecek',
			'settings.routing.dns.title' => 'DNS',
			'settings.routing.dns.servers' => 'VPN üzerinden DNS',
			'settings.routing.dns.directServers' => 'VPN\'i atlayan DNS',
			'settings.routing.dns.dotNote' => 'DoT: yalnızca Mihomo',
			'settings.routing.dns.hosts.title' => 'Özel DNS kayıtları',
			'settings.routing.dns.hosts.add' => 'Kayıt ekle',
			'settings.routing.dns.hosts.removed' => 'Kayıt kaldırıldı',
			'settings.routing.domainStrategy.label' => 'Alan Adı Stratejisi',
			'settings.routing.domainStrategy.engineNote' => 'Yalnızca Xray-Core',
			'settings.routing.domainStrategy.warning' => 'IpIfNonMatch ve IpOnDemand DNS sızıntısına yol açabilir',
			'settings.routing.domainStrategy.asis' => 'AsIs',
			'settings.routing.domainStrategy.ifNonMatch' => 'IpIfNonMatch',
			'settings.routing.domainStrategy.onDemand' => 'IpOnDemand',
			'settings.routing.dnsServer.title' => 'DNS sunucusu',
			'settings.routing.dnsServer.automatic' => 'Otomatik',
			'settings.routing.dnsServer.provider' => 'Sağlayıcı',
			'settings.routing.dnsServer.custom' => 'Özel',
			'settings.routing.dnsServer.notSetByProvider' => 'Sağlayıcı tarafından ayarlanmadı',
			'settings.routing.dnsServer.outOfForce.everyProviderAuto' => _root.settings.routing.outOfForce.everyProviderAuto,
			'settings.routing.dnsServer.outOfForce.chosenServers' => _root.settings.routing.outOfForce.chosenServers,
			'settings.routing.dnsServer.outOfForce.instead' => 'Sağlayıcı yerine',
			'settings.routing.group.kNew' => 'Yeni grup',
			'settings.routing.group.rename' => 'Yeniden adlandır',
			'settings.routing.group.export' => 'Dışa aktar',
			'settings.routing.group.delete' => 'Sil',
			'settings.routing.group.deleteTitle' => ({required Object name}) => '“${name}” silinsin mi?',
			'settings.routing.group.deleteBody' => 'Kuralları da birlikte silinir.',
			'settings.routing.group.providerReset' => 'Abonelik güncellendiğinde değişiklikler sıfırlanır',
			'settings.routing.group.exportWithout' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} kural olmadan dışa aktarılsın mı?', other: '${n} kural olmadan dışa aktarılsın mı?', ), 
			'settings.routing.group.notInFile' => 'Sunuculara, Otomatik seçeneğine ve zincirlere giden kurallar dosyada olmayacak',
			'settings.routing.newGroup.name' => 'Ad',
			'settings.routing.newGroup.rules' => 'Kurallar',
			'settings.routing.newGroup.empty' => 'Boş',
			'settings.routing.newGroup.fromGroup' => 'Kuralları başka bir gruptan kopyala',
			'settings.routing.newGroup.fromFile' => 'Dosyadan içe aktar',
			'settings.routing.newGroup.fromLink' => 'Bağlantıdan içe aktar',
			'settings.routing.newGroup.create' => 'Oluştur',
			'settings.routing.newGroup.createdOff' => 'Grup kapalı olacak',
			'settings.routing.profile.leftOut' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${n} kayıt hariç tutuldu', ), 
			'settings.routing.preview.action' => 'Sunucuya uygulananları gör',
			'settings.routing.preview.title' => 'Neler uygulanır',
			'settings.routing.preview.groups' => 'Gruplar',
			'settings.routing.preview.from' => ({required Object group}) => 'Kaynak: ${group}',
			'settings.routing.preview.throughVpn' => 'VPN üzerinden',
			'settings.routing.preview.bypassVpn' => 'VPN dışında',
			'settings.routing.preview.block' => 'Engelle',
			'settings.routing.preview.direct' => 'Doğrudan',
			'settings.routing.preview.proxy' => 'Proxy',
			'settings.routing.preview.everythingElse' => 'Geri kalan her şey',
			'settings.routing.chooseApps' => 'Uygulama seç',
			'settings.routing.chooseProcesses' => 'İşlem seç',
			'settings.routing.mode.title' => 'Yönlendirme modu',
			'settings.routing.mode.proxy' => 'Tümü VPN üzerinden',
			'settings.routing.mode.direct' => 'Yalnızca seçilenler',
			'settings.routing.list.bypass' => 'VPN dışında',
			'settings.routing.list.through' => 'VPN üzerinden',
			'settings.routing.list.block' => 'Engelle',
			'settings.routing.outcome.direct' => 'Doğrudan',
			'settings.routing.outcome.proxy' => 'Proxy',
			'settings.routing.outcome.block' => 'Engelle',
			'settings.routing.route.title' => 'Yönlendirme hedefi',
			'settings.routing.route.server' => 'Sunucu',
			'settings.routing.route.chain' => 'Zincir',
			'settings.routing.route.discardChain' => 'Zincir kaydedilmeyecek.',
			'settings.routing.route.chooseServer' => 'Sunucu seç',
			'settings.routing.route.choose' => 'Seç',
			'settings.routing.route.addServer' => 'Sunucu ekle',
			'settings.routing.route.inChain' => 'Zaten zincirde',
			_ => null,
		} ?? switch (path) {
			'settings.routing.route.exitNote' => 'Trafik sunucuların içinden sırayla geçer ve sonuncudan çıkar',
			'settings.routing.route.group' => ({required Object provider}) => '${provider} Otomatik',
			'settings.routing.route.missing.server' => 'Sunucu bulunamadı, trafik engellendi',
			'settings.routing.route.missing.chain' => 'Zincirdeki sunucu bulunamadı, trafik engellendi',
			'settings.routing.entryKind.site' => 'Site',
			'settings.routing.entryKind.app' => 'Uygulama',
			'settings.routing.entryKind.country' => 'Ülke',
			'settings.routing.entryKind.ip' => 'IP adresi',
			'settings.routing.entryStatus.ipOnly' => 'Yalnızca IP',
			'settings.routing.entryStatus.overrides' => ({required Object provider}) => '${provider} kuralını geçersiz kılar',
			'settings.routing.entryStatus.progress' => ({required Object done, required Object total}) => '${done} / ${total} MB',
			'settings.routing.entryLeftOut.android' => 'Android\'de desteklenmiyor',
			'settings.routing.entryLeftOut.proxy' => 'Proxy modunda desteklenmiyor',
			'settings.routing.entryLeftOut.engine' => ({required Object engine}) => 'Desteklenmiyor: ${engine}',
			'settings.routing.entryLeftOut.chainEngine' => ({required Object engine}) => 'Zincir ${engine} tarafından desteklenmiyor',
			'settings.routing.entryLeftOut.geoMissing' => 'Geo dosyası yok',
			'settings.routing.moreRules' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'Gelişmiş modda ${n} kural daha', ), 
			'settings.routing.namedInTable' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'Sunucuya yönlendiren ${n} kural Tablo görünümünde', ), 
			'settings.routing.adsPreset' => 'Reklamlar ve izleyiciler',
			'settings.routing.ownServers' => 'Yalnızca kendi sunucuları',
			'settings.routing.outOfForce.everyProviderAuto' => 'Genel Otomatik\'te geçerli değil',
			'settings.routing.outOfForce.chosenServers' => 'Seçilen sunucularda geçerli değil',
			'settings.routing.outOfForce.providerAuto' => 'Bu sağlayıcının Otomatik\'i',
			'settings.routing.priority' => 'Öncelik',
			'settings.routing.removed' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${n} kural kaldırıldı', ), 
			'settings.routing.splitTunneling' => 'Bölünmüş tünelleme',
			'settings.routing.appCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} uygulama', other: '${n} uygulama', ), 
			'settings.routing.wizard.step' => ({required Object step, required Object steps}) => 'Adım ${step} / ${steps}',
			'settings.routing.wizard.domain' => 'Alan adı',
			'settings.routing.wizard.ipRange' => 'IP adresi veya aralığı',
			'settings.routing.wizard.appsNotBlocked' => 'Uygulamalar engellenemez',
			'settings.routing.wizard.addCount' => ({required Object count}) => '${count} ekle',
			'settings.routing.wizard.browse' => 'Gözat…',
			'settings.routing.wizard.ruleType' => 'Kural türü',
			'settings.routing.wizard.movesHere.bypass' => '“VPN dışında” listesinden taşınır',
			'settings.routing.wizard.movesHere.through' => '“VPN üzerinden” listesinden taşınır',
			'settings.routing.wizard.movesHere.block' => '“Engelle” listesinden taşınır',
			'settings.routing.form.type' => 'Tür',
			'settings.routing.form.value' => 'Değer',
			'settings.routing.form.action' => 'Eylem',
			'settings.routing.form.editTitle' => 'Kuralı düzenle',
			'settings.routing.selected' => ({required Object count}) => '${count} seçili',
			'settings.routing.filter.all' => 'Tümü',
			'settings.routing.filter.errors' => 'Hatalar',
			'settings.routing.filter.unsupported' => 'Desteklenmeyen',
			'settings.dns.serverPlaceholder' => '1.1.1.1',
			'settings.dns.serverFormats' => 'Desteklenen biçimler: ip (port isteğe bağlı), https://, quic://, tls://, tcp://',
			'settings.disableIpv6.title' => 'IPv6\'yı devre dışı bırak',
			'settings.disableIpv6.description' => 'IPv6 sızıntılarını önler',
			'settings.disableUdp.title' => 'UDP\'yi devre dışı bırak',
			'settings.disableUdp.warning' => 'QUIC, DoH ve WebRTC\'yi bozar',
			'settings.tlsFingerprint.title' => 'TLS parmak izi',
			'settings.tlsFingerprint.description' => 'Sunucunun parmak izini değiştirir',
			'settings.tlsFingerprint.fromServer' => 'Sunucudan',
			'settings.pingAddress.title' => 'Ping adresi',
			'settings.pingAddress.description' => 'Bağlantıyı kontrol etmek için de kullanılır',
			'settings.pingAddress.kDefault' => 'Varsayılan',
			'settings.pingAddress.custom' => 'Özel',
			'settings.connectOnLaunch' => 'Açılışta bağlan',
			'settings.autostart.title' => 'Otomatik başlat',
			'settings.autostart.description' => 'Cihazla birlikte başlar',
			'settings.autostart.vpnAccess.title' => 'VPN erişimi',
			'settings.autostart.vpnAccess.allowed' => 'İzin verildi',
			'settings.autostart.vpnAccess.notAllowed' => 'İzin verilmedi',
			'settings.autostart.batteryUsage.title' => 'Pil kullanımı',
			'settings.autostart.batteryUsage.unrestricted' => 'Kısıtlanmamış',
			'settings.autostart.batteryUsage.optimized' => 'Optimize edilmiş',
			'settings.autostart.batteryUsage.restricted' => 'Kısıtlı',
			'settings.autostart.xiaomiAutostart' => 'Otomatik başlatma',
			'settings.autostart.unreadable' => 'Kontrol edilemiyor',
			'settings.autostart.on' => 'Açık',
			'settings.autostart.off' => 'Kapalı',
			'settings.tab.general' => 'Genel',
			'settings.tab.connection' => 'Bağlantı',
			'settings.tab.about' => 'Hakkında',
			'settings.aboutSection' => 'Hakkında',
			'settings.engine.title' => 'Motor',
			'settings.engine.auto' => 'OTOMATİK',
			'settings.engine.unavailable' => 'Bu derlemede yok',
			'settings.mimic.title' => 'Başka uygulama gibi göster',
			'settings.mimic.description' => 'Ana ekrandaki ad ve simge',
			'settings.mimic.weather' => 'Fast Weather',
			'settings.mimic.camera' => 'Easy Cam',
			'settings.mimic.glitch' => _root.appName,
			'settings.mimic.confirm.title' => ({required Object identity}) => '${identity} görünümüne geçilsin mi?',
			'settings.mimic.confirm.body' => 'Uygulama kapanır. VPN açık kalır.',
			'settings.mimic.confirm.action' => 'Geç',
			'settings.mimic.confirm.proxyBody' => 'Uygulama kapanır. Proxy açık kalır.',
			'settings.mimic.confirm.offBody' => 'Uygulama kapanır.',
			'settings.mimic.confirm.disclosure' => ({required Object status}) => '${status} Android, bildirimlerde ve uygulama listesinde ${_root.appName} adını göstermeye devam eder.',
			'settings.updates.title' => 'Güncellemeleri indir',
			'settings.updates.description' => 'Abonelikler ve geo dosyaları',
			'settings.updates.direct' => 'Doğrudan',
			'settings.updates.proxy' => 'Kendi proxy\'m üzerinden',
			'settings.updates.server' => 'Bir sunucu üzerinden',
			'settings.updates.providerReset' => ({required Object provider}) => 'Güncellemeler artık ${provider} Otomatik üzerinden gidiyor',
			'settings.updates.ownReset' => 'Güncellemeler artık doğrudan gidiyor',
			'settings.updates.proxyInvalid' => 'Proxy adresi değil',
			'settings.backgroundWifiOnly' => 'Arka plan indirmeleri yalnızca Wi-Fi\'de',
			'settings.about.core' => 'Çekirdek',
			'settings.about.support' => 'Destek',
			'settings.about.collectDiagnostics' => 'Tanılama topla',
			'settings.about.telegramGroup' => 'Telegram grubu',
			'settings.about.licences.title' => 'Açık kaynak lisansları',
			'settings.about.licences.backLabel' => 'Lisanslar',
			'settings.about.licences.note' => 'Uygulama bütünüyle GPL-3.0 lisansı altındadır',
			'settings.about.licences.sourceCode' => 'Kaynak kodu',
			'settings.about.licences.goModules' => 'Go modülleri',
			'settings.about.licences.groups.app' => 'Uygulama',
			'settings.about.licences.groups.core' => 'Çekirdek ve motorlar',
			'settings.about.licences.groups.fonts' => 'Yazı tipleri ve simgeler',
			'settings.about.licences.groups.packages' => 'Flutter paketleri',
			'settings.about.update.checkNow' => 'Şimdi denetle',
			'settings.about.update.check' => 'Güncellemeleri denetle',
			'settings.about.update.upToDate' => 'Güncel',
			'settings.about.update.checking' => 'Denetleniyor…',
			'settings.about.update.available' => ({required Object version}) => '${version} sürümü hazır',
			'settings.about.update.securityFix' => ({required Object version}) => '${version} güvenlik açığını kapatıyor',
			'settings.about.update.whatsNew' => 'Yenilikler',
			'settings.about.update.failed' => 'GitHub\'a ulaşılamadı',
			'settings.about.update.off' => 'Otomatik denetim kapalı',
			'settings.killSwitch.title' => 'Kill switch',
			'settings.killSwitch.description' => 'Android VPN ayarlarında belirlenir',
			'settings.killSwitch.on' => 'Açık',
			'settings.killSwitch.off' => 'Kapalı',
			'settings.killSwitch.windowsDescription' => 'VPN kapalıyken internet yok',
			'settings.killSwitch.unavailable' => 'VPN hizmeti çalışmıyor',
			'settings.killSwitch.needsRestart' => 'VPN hizmetinin yeniden başlatılması gerekiyor',
			'settings.killSwitch.serviceNotAutomatic' => 'VPN hizmeti otomatik olarak başlamıyor',
			'settings.killSwitch.confirm.title' => 'Kill switch açılsın mı?',
			'settings.killSwitch.confirm.body' => 'Uygulamalar, bağlantıyı kestiğinizde veya yeniden başlattığınızda bile internete yalnızca VPN üzerinden erişir. ${_root.appName} oturum açınca da başlar. Uygulama açılmazsa Başlat menüsünde Kill switch arayın.',
			'settings.killSwitch.confirm.action' => 'Aç',
			'settings.killSwitch.launchOff.title' => 'Kill switch yeniden başlatmadan sonra da açık kalır',
			'settings.killSwitch.connectFirst' => 'Kill switch açık. Önce bağlanın.',
			'settings.killSwitch.keep.title' => 'Kill switch açık kalsın mı?',
			'settings.killSwitch.keep.body' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'Açık tutmazsanız ${n} saniye sonra kapanır.', ), 
			'settings.killSwitch.keep.turnOff' => 'Kapat',
			'settings.killSwitch.keep.keep' => 'Açık tut',
			'settings.killSwitch.notKept' => 'Kill switch kapalı. Açık tutulmadı.',
			'settings.notifications.announcementsOn' => ({required Object on, required Object total}) => '${on} / ${total} açık',
			'settings.notifications.off' => 'Kapalı',
			'settings.notifications.testVersions' => 'Test sürümleri',
			'settings.notifications.systemSection' => 'Sistem bildirimleri',
			'settings.notifications.sound' => 'Sesli',
			'settings.notifications.silent' => 'Sessiz',
			'routingImport.title' => 'Yönlendirme profilini içe aktar',
			'routingImport.name' => 'Ad',
			'routingImport.rules' => 'Kurallar',
			'routingImport.dnsThroughVpn' => 'VPN üzerinden DNS',
			'routingImport.dnsBypassVpn' => 'VPN\'i atlayan DNS',
			'routingImport.nameTaken' => 'Bu adda bir grup zaten var',
			'routingImport.outsideVpn' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${n} kural trafiği VPN dışına gönderiyor', ), 
			'routingLink.refused.geoAddress' => 'Geo dosyası adresi reddedildi',
			'routingLink.refused.resolvers' => 'DNS sunucu listesi reddedildi',
			'routingLink.refused.domainStrategy' => 'Alan Adı Stratejisi reddedildi',
			'routingLink.refused.profile' => 'Profil reddedildi',
			'diagnostics.title' => 'Tanılama',
			'diagnostics.reportTitle' => 'Tanılama raporu',
			'diagnostics.checkAddresses' => 'Kontrol adresleri',
			'diagnostics.addAddress' => 'Adres ekle',
			'diagnostics.addressRemoved' => 'Adres kaldırıldı',
			'diagnostics.run' => 'Çalıştır',
			'diagnostics.stop' => 'Durdur',
			'diagnostics.waiting' => 'Bekliyor',
			'diagnostics.connect' => 'Bağlantı',
			'diagnostics.checks' => 'Test',
			'diagnostics.progress' => ({required num n, required Object done}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${done} / ${n} sunucu', ), 
			'diagnostics.serversToCheck' => ({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${n} sunucu, ${checked} tanesi denetlenecek', ), 
			'diagnostics.answering' => ({required num n, required Object answering}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${answering} / ${n} sunucu yanıt veriyor', ), 
			'diagnostics.stoppedAt' => ({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'Durduruldu: ${checked} / ${n} sunucu', ), 
			'diagnostics.openProviderSupport' => 'Sağlayıcı desteğini aç',
			'diagnostics.saveFailed' => 'Rapor kaydedilemedi',
			'diagnostics.failure.refused' => 'Bağlantı reddedildi',
			'diagnostics.failure.unreachable' => 'Erişilemiyor',
			'diagnostics.failure.tlsHandshake' => 'TLS el sıkışması başarısız',
			'diagnostics.failure.nameNotResolved' => 'DNS sorgusu başarısız',
			'diagnostics.failure.closed' => 'Bağlantı kapatıldı',
			'diagnostics.failure.notCarried' => 'Protokol desteklenmiyor',
			'diagnostics.failure.engineRefused' => 'Motor reddetti',
			'diagnostics.failure.other' => 'Bağlanılamadı',
			'diagnostics.discard.title' => 'Rapor silinsin mi?',
			'diagnostics.discard.body' => 'Henüz kaydedilmedi veya paylaşılmadı.',
			'diagnostics.discard.verb' => 'Sil',
			'accessibility.addFavourite' => 'Favorilere ekle',
			'accessibility.removeFavourite' => 'Favorilerden kaldır',
			'accessibility.pingServer' => 'Sunucunun ping\'ini ölç',
			'accessibility.add' => 'Yapılandırma ekle',
			'accessibility.scanQr' => 'QR kodunu tara',
			'accessibility.notifications' => 'Bildirimler',
			'accessibility.back' => 'Geri',
			'accessibility.backToTop' => 'Başa dön',
			'accessibility.close' => 'Kapat',
			'accessibility.minimize' => 'Küçült',
			'accessibility.paste' => 'Yapıştır',
			'accessibility.update' => 'Güncelle',
			'accessibility.copy' => 'Kopyala',
			'accessibility.share' => 'Paylaş',
			'accessibility.showAddress' => 'Adresi göster',
			'accessibility.hideAddress' => 'Adresi gizle',
			'accessibility.moreOptions' => 'Diğer seçenekler',
			'accessibility.connect' => 'Bağlan',
			'accessibility.disconnect' => 'Bağlantıyı kes',
			'accessibility.cancelConnection' => 'Bağlanmayı iptal et',
			'accessibility.retry' => 'Yeniden dene',
			'accessibility.connecting' => 'Bağlanıyor',
			'tray.status.notConnected' => 'Bağlı değil',
			'tray.status.connecting' => ({required Object server}) => 'Bağlanılıyor: ${server}…',
			'tray.status.switching' => ({required Object server}) => '${server} sunucusuna geçiliyor',
			'tray.status.connected' => ({required Object server}) => 'Bağlı: ${server}',
			'tray.status.failed' => 'Bağlanılamadı',
			'tray.connect' => 'Bağlan',
			'tray.disconnect' => 'Bağlantıyı kes',
			'tray.showWindow' => 'Pencereyi göster',
			'tray.quit' => '${_root.appName}\'ten çık',
			'tray.tooltip' => ({required Object status}) => '${_root.appName}\n${status}',
			'tray.firstClose.title' => 'Tepside çalışmaya devam ediyor',
			'tray.firstClose.body' => 'Çıkmak için tepsi simgesinin menüsünü kullanın.',
			'tray.proxy' => ({required Object address}) => 'Proxy ${address}',
			'tray.systemProxy' => ({required Object address}) => 'Sistem proxy\'si ${address}',
			'tray.signInNeedsAdministrator' => 'VPN bağlı değil. Yönetici izni gerekiyor',
			'tray.signInKillSwitch' => 'Kill switch interneti engelliyor',
			'notification.title' => _root.appName,
			'notification.channel' => 'VPN durumu',
			'notification.connecting' => 'Bağlanıyor…',
			'notification.connected' => 'Bağlandı',
			'notification.disconnecting' => 'Bağlantı kesiliyor…',
			'notification.disconnectAction' => 'Bağlantıyı kes',
			'notification.units.bytes' => 'B',
			'notification.units.kilobytes' => 'KB',
			'notification.units.megabytes' => 'MB',
			'notification.units.gigabytes' => 'GB',
			'notification.units.terabytes' => 'TB',
			'notification.channelUpdates' => 'Uygulama güncellemeleri',
			'notification.channelAnnouncements' => 'Duyurular',
			'notification.proxy' => ({required Object address}) => 'Proxy ${address}',
			'notificationCentre.title' => 'Bildirimler',
			'notificationCentre.empty' => 'Bildirim yok',
			'notificationCentre.time.now' => 'Az önce',
			'notificationCentre.time.minutes' => ({required Object n}) => '${n} dk önce',
			'notificationCentre.time.hours' => ({required Object n}) => '${n} sa önce',
			'notificationCentre.time.days' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${n} gün önce', ), 
			'notificationCentre.time.yesterday' => 'Dün',
			'notificationCentre.markAllRead' => 'Tümünü okundu işaretle',
			'notificationCentre.settings' => 'Bildirim ayarları',
			'notificationCentre.clearAll' => 'Tümünü temizle',
			'notificationCentre.cleared' => 'Bildirimler silindi',
			'notificationCentre.dismiss' => 'Kaldır',
			'notificationCentre.unread' => 'Okunmadı',
			'notificationCentre.group.today' => 'Bugün',
			'notificationCentre.group.thisWeek' => 'Bu hafta',
			'notificationCentre.kind.version.title' => 'Yeni sürüm',
			'notificationCentre.kind.version.text' => ({required Object version}) => '${_root.appName} ${version} sürümü kullanıma hazır',
			'notificationCentre.kind.security.title' => 'Güvenlik güncellemesi',
			'notificationCentre.kind.security.text' => ({required Object version}) => '${_root.appName} ${version} bir güvenlik açığını kapatıyor',
			'notificationCentre.kind.refused.text' => 'Abonelik güncellenemedi',
			'notificationCentre.kind.refused.code' => ({required Object code}) => 'HTTP ${code}',
			'notificationCentre.several' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${n} yeni bildirim', ), 
			'notificationCentre.private' => 'Yeni bildirim',
			'subscriptionDetails.title' => 'Abonelik ayrıntıları',
			'subscriptionDetails.section.subscription' => 'Abonelik',
			'subscriptionDetails.section.updates' => 'Güncellemeler',
			'subscriptionDetails.section.routingProfile' => 'Yönlendirme profili',
			'subscriptionDetails.section.connection' => 'Bağlantı',
			'subscriptionDetails.row.address' => 'Adres',
			'subscriptionDetails.row.updated' => 'Güncellendi',
			'subscriptionDetails.row.interval' => 'Aralık',
			'subscriptionDetails.row.throughVpn' => 'VPN üzerinden',
			'subscriptionDetails.row.bypassVpn' => 'VPN dışında',
			'subscriptionDetails.row.tlsFingerprint' => 'TLS parmak izi',
			'subscriptionDetails.intervalAuto' => 'Otomatik',
			'subscriptionDetails.fromSettings' => 'Ayarlardan',
			'linkConfirm.section.server' => 'Sunucu',
			'linkConfirm.row.name' => 'Ad',
			'linkConfirm.row.sni' => 'SNI',
			'linkConfirm.row.path' => 'Yol',
			'hotspot.title' => 'Wi-Fi erişim noktası',
			'hotspot.state.running' => 'Çalışıyor',
			'hotspot.state.runningNoInternet' => 'İnternet olmadan çalışıyor',
			'hotspot.state.runningNoVpn' => 'VPN olmadan çalışıyor',
			'hotspot.state.starting' => 'Başlatılıyor…',
			'hotspot.state.failed' => 'Başlatılamadı',
			'hotspot.state.failedWith' => ({required Object reason}) => 'Başlatılamadı: ${reason}',
			'hotspot.reason.wifiOff' => 'Wi-Fi kapalı',
			'hotspot.reason.busy' => 'Wi-Fi bağdaştırıcısı meşgul',
			'hotspot.reason.noAdapter' => 'Wi-Fi bağdaştırıcısı yok',
			'hotspot.reason.noConnection' => 'İnternet bağlantısı yok',
			'hotspot.reason.cannotHost' => 'Bağdaştırıcı erişim noktası barındıramıyor',
			'hotspot.reason.bandUnavailable' => 'Bant, Wi-Fi bağlantınızın yanında kullanılamıyor',
			'hotspot.reason.sharingBroken' => 'Windows paylaşım hizmeti bozuk',
			'hotspot.reason.serviceUnavailable' => 'VPN hizmeti yanıt vermiyor',
			'hotspot.reason.needsAdmin' => 'Yönetici izni gerekli',
			'hotspot.unavailable.noAdapter' => 'Wi-Fi bağdaştırıcısı yok',
			'hotspot.unavailable.hardware' => 'Wi-Fi bağdaştırıcısı desteklemiyor',
			'hotspot.unavailable.noConnection' => 'İnternet bağlantısı yok',
			'hotspot.retry' => 'Yeniden dene',
			'hotspot.share' => 'Wi-Fi\'yi paylaş',
			'hotspot.network' => 'Wi-Fi ağı',
			'hotspot.name' => 'Ağ adı',
			'hotspot.password' => 'Parola',
			'hotspot.passwordShort' => ({required Object min}) => 'En az ${min} karakter',
			'hotspot.passwordLong' => ({required Object max}) => 'En fazla ${max} karakter',
			'hotspot.passwordChars' => 'Yalnızca Latin harfleri, rakamlar ve simgeler',
			'hotspot.blockLimit' => ({required Object max}) => 'En fazla ${max} cihaz engellenebilir',
			'hotspot.band' => 'Bant',
			'hotspot.bandAuto' => 'Otomatik',
			'hotspot.band24' => '2,4 GHz',
			'hotspot.band5' => '5 GHz',
			'hotspot.blockWithoutVpn' => 'VPN olmadan bağlantıları engelle',
			'hotspot.blockLockedByKillSwitch' => 'Kill switch açık',
			'hotspot.devices' => 'Cihazlar',
			'hotspot.deviceCount' => ({required Object count, required Object max}) => '${count} / ${max}',
			'hotspot.noDevices' => 'Bağlı cihaz yok',
			'hotspot.unnamedDevice' => 'Adsız cihaz',
			'hotspot.block' => 'Engelle',
			'hotspot.unblock' => 'Engeli kaldır',
			'hotspot.blocked' => 'Engellendi',
			'hotspot.showPassword' => 'Parolayı göster',
			'hotspot.hidePassword' => 'Parolayı gizle',
			'hotspot.newPassword' => 'Yeni parola',
			'proxy.mode.title' => 'Bağlantı modu',
			'proxy.mode.vpn' => 'VPN',
			'proxy.mode.proxy' => 'Proxy',
			'proxy.mode.systemProxy' => 'Sistem proxy\'si',
			'proxy.scope' => 'Proxy kullanmayan uygulamalar doğrudan bağlanır',
			'proxy.auth' => 'Kimlik doğrulama',
			'proxy.noAuth' => 'Kimlik doğrulama yok',
			'proxy.login' => 'Kullanıcı adı',
			'proxy.characters' => 'Latin harfleri, rakamlar ve - . _ ~',
			'proxy.warning.blockWithoutVpn' => '“VPN\'si olmayan bağlantıları engelle” açık',
			'proxy.warning.killSwitch' => 'Kill switch proxy\'yi engelliyor',
			'proxy.port.inUse' => 'Port başka uygulamada kullanımda',
			'proxy.port.range' => '1024 ile 65535 arası',
			'proxy.disableAuth.title' => 'Kimlik doğrulama kapatılsın mı?',
			'proxy.disableAuth.body' => 'Bu cihazdaki herhangi bir uygulama proxy\'yi kullanabilir.',
			'proxy.notRunning' => 'Proxy çalışmıyor',
			'proxy.systemNotRunning' => 'Sistem proxy\'si çalışmıyor',
			'proxy.copyAsUrl' => 'URL olarak kopyala',
			'deviceLink.sendToTv' => 'TV\'ye gönder',
			'deviceLink.receiveFromTv' => 'TV\'den al',
			'deviceLink.sendToAnotherDevice' => 'Başka cihaza gönder',
			'deviceLink.chooseSendToTv' => 'Diğer cihazdaki ${_root.appName}\'te “TV\'ye gönder” seçin, ardından adresi ve kodu girin',
			'deviceLink.chooseReceiveFromTv' => 'Diğer cihazdaki ${_root.appName}\'te “TV\'den al” seçin, ardından adresi ve kodu girin',
			'deviceLink.scanWithCamera' => 'Telefonunuzun kamerasıyla tarayın',
			'deviceLink.sameNetwork' => 'İki cihaz da aynı ağda',
			'deviceLink.address' => 'Adres',
			'deviceLink.code' => 'Kod',
			'deviceLink.closesIn' => ({required Object time}) => '${time} içinde kapanır',
			'deviceLink.codeExpired' => 'Kodun süresi doldu',
			'deviceLink.newCode' => 'Yeni kod',
			'deviceLink.send' => 'Gönder',
			'deviceLink.records' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${n} kayıt', ), 
			'deviceLink.sentTo' => ({required Object name}) => '${name} cihazına gönderildi',
			'deviceLink.pressAddOnTv' => 'TV\'de Ekle düğmesine basın',
			'deviceLink.codeSource' => 'TV\'de QR kodunun altında gösterilir',
			'deviceLink.connect' => 'Bağlan',
			'deviceLink.wrongCode' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'Yanlış kod, ${n} deneme hakkı kaldı', ), 
			'deviceLink.codeExpiredHint' => 'Kodun süresi doldu. TV\'de Yeni kod düğmesine basın',
			'deviceLink.pressNewCode' => 'TV\'de Yeni kod düğmesine basın',
			'deviceLink.tvNotReached' => 'TV\'ye ulaşılamadı',
			'deviceLink.scanAgain' => 'Yeniden tara',
			'deviceLink.tooLarge' => 'Aktarılamayacak kadar büyük',
			'deviceLink.connectionLost' => 'Bağlantı kesildi. Yeniden deneyin',
			'deviceLink.unreadableData' => 'Veriler okunamıyor',
			'deviceLink.closed' => 'Bağlantı kapatıldı',
			'deviceLink.to' => ({required Object name}) => 'Alıcı: ${name}',
			'deviceLink.from' => ({required Object name}) => 'Gönderen: ${name}',
			'deviceLink.receivingFrom' => ({required Object name}) => '${name} cihazından alınıyor',
			'deviceLink.receivingFromAnotherDevice' => 'Başka cihazdan alınıyor',
			'deviceLink.tvName' => 'TV',
			'deviceLink.noNetwork' => 'Ağ bağlantısı yok',
			'deviceLink.noNetworkHint' => 'TV\'yi Wi-Fi\'ye veya Ethernet\'e bağlayın',
			'deviceLink.sendingTo' => ({required Object name}) => '${name} cihazına gönderiliyor',
			'deviceLink.sendingToAnotherDevice' => 'Başka cihaza gönderiliyor',
			'scanner.title' => 'QR kodunu tara',
			'scanner.notGlitchCode' => '${_root.appName} kodu değil',
			'scanner.connecting' => 'Bağlanıyor',
			'onboarding.addServers.title' => 'Sunucu ekle',
			'onboarding.addServers.pasteLink' => 'Bağlantı veya yapılandırma yapıştır',
			'onboarding.addServers.scanDescription' => 'Sağlayıcıdan veya başka bir cihazdan',
			'onboarding.changeLater' => 'Daha sonra Ayarlar\'dan değiştirilebilir',
			'onboarding.homeStyle.captionButton' => 'Büyük bağlan düğmesi',
			'onboarding.homeStyle.captionList' => 'Ana sayfada sunucular',
			'onboarding.homeStyle.captionTable' => 'Tabloda sunucular',
			'onboarding.mode.title' => 'Ayar modu',
			'onboarding.mode.standard' => 'Standart',
			'onboarding.mode.standardDescription' => 'Bağlanma ve sunucu seçimi',
			'onboarding.mode.advanced' => 'Gelişmiş',
			'onboarding.otherWays' => 'Diğer yollar',
			'onboarding.vpnDisclosure.title' => 'VPN bağlantısı',
			'onboarding.vpnDisclosure.line' => '${_root.appName}, Android\'in VPN hizmeti üzerinden bağlanır.',
			'onboarding.vpnDisclosure.routeTitle' => 'Trafik seçilen sunucu üzerinden geçer',
			'onboarding.vpnDisclosure.routeDescription' => 'Hangi trafiğin geçeceğine yönlendirme kuralları karar verir.',
			'onboarding.vpnDisclosure.telemetryTitle' => 'Telemetri yok',
			'onboarding.vpnDisclosure.telemetryDescription' => '${_root.appName} hakkınızda hiçbir şey göndermez. Trafiği, sunucuyu işleten kişi görebilir.',
			'onboarding.vpnDisclosure.next' => 'Ardından Android bağlantıya izin vermenizi isteyecek.',
			'onboarding.vpnDisclosure.killSwitchLine' => '${_root.appName}, Android\'in VPN hizmeti üzerinden bağlanır. Kill switch yalnızca bu hizmete izin verilen uygulamalar için çalışır.',
			'onboarding.vpnDisclosure.killSwitchNext' => 'Ardından Android bağlantıya izin vermenizi isteyecek, sonra VPN ayarları açılacak.',
			'onboarding.notifications.title' => 'Bildirimler',
			'onboarding.notifications.line' => 'Bağlantı durumu, duyurular ve uygulama güncellemeleri.',
			'onboarding.notifications.next' => 'Ardından Android bildirimlere izin vermenizi isteyecek.',
			'onboarding.notifications.dontAskAgain' => 'Bir daha sorma',
			'vpnConsent.alwaysOnElsewhere' => 'Başka bir uygulama her zaman açık VPN olarak ayarlı',
			'vpnConsent.vpnSettings' => 'VPN ayarları',
			'vpnConsent.taken' => 'Başka bir VPN uygulaması bağlantıyı devraldı',
			'batteryRequest.stoppedBySystem' => 'Sistem VPN\'i arka planda durdurdu',
			'linkWarning.title' => 'Bu bağlantı açılsın mı?',
			'linkWarning.line' => 'Bu bir ${_root.appName} bağlantısı değil. Kendi sorumluluğunuzda açın.',
			'linkWarning.open' => 'Aç',
			'appUpdate.title' => ({required Object version}) => '${_root.appName} ${version}',
			'appUpdate.installed' => 'Yüklü',
			'appUpdate.securityNote' => 'Bu sürüm bir güvenlik açığını kapatıyor.',
			'appUpdate.later' => 'Sonra',
			'appUpdate.update' => 'Güncelle',
			'appUpdate.opens.play' => 'Google Play açılır.',
			'appUpdate.opens.release' => 'GitHub\'daki sürüm sayfası açılır.',
			'appUpdate.opens.download' => ({required Object size}) => '${size} MB indirilir, ardından Android yüklemeyi önerir.',
			'appUpdate.install' => 'Yükle',
			'appUpdate.disconnects' => 'VPN kurulum sırasında kesilir, sonra kendiliğinden yeniden bağlanır.',
			'appUpdate.stopsDuringInstall' => 'VPN kurulum sırasında durur. Yeniden bağlanmak için uygulamayı açın.',
			'appUpdate.connectsAfterInstall' => 'VPN kurulumdan sonra kendiliğinden bağlanır.',
			'appUpdate.autostartPath' => 'Ayarlar › Bağlantı › Otomatik başlat',
			'appUpdate.failed.network' => 'Bağlantı yok. İndirme durdu.',
			'appUpdate.failed.damaged' => 'Dosya bozuk geldi ve silindi.',
			'appUpdate.failed.refused' => 'Android güncellemeyi yüklemedi.',
			'appUpdate.tryAgain' => 'Yeniden dene',
			'appUpdate.openRelease' => 'Sürümü aç',
			'appUpdate.allow.title' => '${_root.appName}\'ten yüklemeye izin ver',
			'appUpdate.allow.line' => 'Android bir kez soracak. “Bu kaynaktan izin ver” seçeneğini açıp geri dönün.',
			'appUpdate.openSettings' => 'Ayarları aç',
			'appUpdate.tvAllow.line' => 'Android yalnızca izin verdiğiniz uygulamalardan güncelleme yükler.',
			'appUpdate.tvAllow.steps' => 'Ayarları açın, ${_root.appName}\'i etkinleştirin ve Geri\'ye basın.',
			'appUpdate.tvAllow.where' => 'Ayarlar açılmıyorsa',
			'appUpdate.tvAllow.path' => 'Ayarlar › Cihaz Tercihleri › Güvenlik ve kısıtlamalar › Bilinmeyen kaynaklar',
			_ => null,
		};
	}
}
