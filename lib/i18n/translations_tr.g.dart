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
	@override late final _Translations$navigation$tr navigation = _Translations$navigation$tr._(_root);
	@override late final _Translations$common$tr common = _Translations$common$tr._(_root);
	@override late final _Translations$connect$tr connect = _Translations$connect$tr._(_root);
	@override late final _Translations$connectFailure$tr connectFailure = _Translations$connectFailure$tr._(_root);
	@override late final _Translations$connectionInfo$tr connectionInfo = _Translations$connectionInfo$tr._(_root);
	@override late final _Translations$home$tr home = _Translations$home$tr._(_root);
	@override late final _Translations$addConfig$tr addConfig = _Translations$addConfig$tr._(_root);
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
	@override late final _Translations$accessibility$tr accessibility = _Translations$accessibility$tr._(_root);
	@override late final _Translations$notification$tr notification = _Translations$notification$tr._(_root);
	@override late final _Translations$notificationCentre$tr notificationCentre = _Translations$notificationCentre$tr._(_root);
	@override late final _Translations$subscriptionDetails$tr subscriptionDetails = _Translations$subscriptionDetails$tr._(_root);
	@override late final _Translations$linkConfirm$tr linkConfirm = _Translations$linkConfirm$tr._(_root);
	@override late final _Translations$subscriptionMove$tr subscriptionMove = _Translations$subscriptionMove$tr._(_root);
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
}

// Path: connect
class _Translations$connect$tr extends Translations$connect$en {
	_Translations$connect$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get connect => 'BAĞLAN';
	@override String get disconnect => 'KES';
	@override String get error => 'HATA';
}

// Path: connectFailure
class _Translations$connectFailure$tr extends Translations$connectFailure$en {
	_Translations$connectFailure$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get nothingSelected => 'Bağlanılacak bir şey yok';
	@override String noEngineCarriesGroup({required Object protocols, required Object engines}) => 'Tek bir motor ${protocols} protokollerini birlikte taşıyamıyor — bu sürümde yalnızca ${engines} var';
	@override String get permissionDenied => 'VPN izni reddedildi — bağlanmak için izin verin';
	@override String get notificationPermissionDenied => 'Bildirim izni reddedildi — bağlanmak için izin verin';
	@override String get tunnelSetupFailed => 'Tünel arayüzü oluşturulamadı';
	@override String engineStartFailed({required Object engine}) => '${engine} motoru başlamadı';
	@override String get coreUnavailable => 'VPN çekirdeği yüklenemedi';
	@override String get configsUnreadable => 'Kayıtlı sunucular okunamadı, bağlantı başlatılmadı';
	@override String get selectionNotSaved => 'Seçim kaydedilemedi — bir sonraki açılışta kaybolacak';
}

// Path: connectionInfo
class _Translations$connectionInfo$tr extends Translations$connectionInfo$en {
	_Translations$connectionInfo$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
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

// Path: home
class _Translations$home$tr extends Translations$home$en {
	_Translations$home$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get balancer => 'Dengeleyici';
	@override String updated({required Object date}) => 'Güncellendi: ${date}';
	@override late final _Translations$home$empty$tr empty = _Translations$home$empty$tr._(_root);
	@override String get delete => 'Sil';
	@override late final _Translations$home$confirmDelete$tr confirmDelete = _Translations$home$confirmDelete$tr._(_root);
	@override String get rename => 'Yeniden adlandır';
	@override late final _Translations$home$deleteServer$tr deleteServer = _Translations$home$deleteServer$tr._(_root);
	@override late final _Translations$home$status$tr status = _Translations$home$status$tr._(_root);
}

// Path: addConfig
class _Translations$addConfig$tr extends Translations$addConfig$en {
	_Translations$addConfig$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Yapılandırma ekle';
	@override String get submit => 'Ekle';
	@override String added({required Object count}) => '${count} eklendi';
	@override String duplicates({required Object count}) => '${count} zaten grupta';
	@override String rejected({required Object count}) => '${count} okunamadı';
	@override String unstored({required Object count}) => '${count} kaydedilemedi';
	@override String get cryptUnsupported => 'crypt bağlantıları desteklenmiyor';
	@override String rejectedEntry({required Object entry, required Object reason}) => '${entry}: ${reason}';
	@override String get addedTitle => 'Abonelik eklendi';
	@override String get fieldPlaceholder => 'Yapılandırma veya abonelik bağlantısı yapıştırın';
	@override String get insecureLink => 'güvensiz http bağlantısı';
	@override String get localLink => 'yerel adrese bağlantı';
	@override String get fetching => 'Sunucular getiriliyor…';
	@override String get subscriptionKind => 'Abonelik';
	@override String get valid => 'geçerli';
	@override String get done => 'Bitti';
	@override String get enterManually => 'Elle gir';
	@override late final _Translations$addConfig$camera$tr camera = _Translations$addConfig$camera$tr._(_root);
	@override late final _Translations$addConfig$formats$tr formats = _Translations$addConfig$formats$tr._(_root);
	@override late final _Translations$addConfig$facts$tr facts = _Translations$addConfig$facts$tr._(_root);
	@override late final _Translations$addConfig$failure$tr failure = _Translations$addConfig$failure$tr._(_root);
	@override late final _Translations$addConfig$exitFailed$tr exitFailed = _Translations$addConfig$exitFailed$tr._(_root);
	@override late final _Translations$addConfig$exit$tr exit = _Translations$addConfig$exit$tr._(_root);
}

// Path: configImport
class _Translations$configImport$tr extends Translations$configImport$en {
	_Translations$configImport$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String unsupportedScheme({required Object scheme}) => '"${scheme}" şeması desteklenmiyor';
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
	@override String get keyUnavailable => 'Sistem anahtar zinciri yanıt vermedi, bu yüzden şifreli veritabanı kilitli kaldı.';
	@override String get unreadable => 'Yerel veritabanı açılamadı.';
	@override String get notSaved => 'Yerel veritabanına yazılamadı, bu yüzden bu değişiklik kaydedilmedi.';
	@override String get retry => 'Yeniden dene';
}

// Path: providerGroup
class _Translations$providerGroup$tr extends Translations$providerGroup$en {
	_Translations$providerGroup$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String permanent({required Object name}) => '"${name}" silinemez';
	@override String get nameEmpty => 'Ad boş olamaz';
	@override String get missing => 'Bu grup artık mevcut değil';
	@override String get serverNameEmpty => 'Ad boş olamaz';
	@override String get serverMissing => 'Bu sunucu artık yok';
	@override String serverManaged({required Object name}) => 'Sunucuları "${name}" yönetir';
	@override String serverConnected({required Object name}) => 'Şu anda "${name}" üzerinden bağlısınız — silmek için bağlantıyı kesin';
	@override String groupConnected({required Object name}) => 'Şu anda "${name}" içindeki bir sunucu üzerinden bağlısınız — grubu silmek için bağlantıyı kesin';
	@override String serverGroupMissing({required Object name}) => '"${name}" geri getirilemiyor — ait olduğu grup artık yok';
	@override String serverAlreadyInGroup({required Object name}) => '"${name}" geri getirilemiyor — aynı bağlantı grupta yeniden var';
	@override String get nameManaged => 'Sağlayıcının adını değiştiremezsiniz';
}

// Path: subscription
class _Translations$subscription$tr extends Translations$subscription$en {
	_Translations$subscription$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get urlInvalid => 'Bu bir abonelik adresi değil';
	@override String limit({required Object value}) => 'Sınır: ${value}';
	@override String limitReached({required Object value}) => 'Sınır (doldu): ${value}';
	@override String limitResets({required Object date}) => 'Sınır sıfırlanır: ${date}';
	@override String get unlimited => '∞';
	@override String expires({required Object date}) => 'Bitiş: ${date}';
	@override String get expired => 'Süresi doldu';
	@override String get insecure => 'Uyarı: sağlayıcı güvensiz bağlantı (http) kullanıyor';
	@override String get paymentRequired => 'Ödeme gerekli. Sağlayıcıyla iletişime geçin';
	@override String get updateFailed => 'Güncellenemedi — yeniden denenecek';
	@override String get updateRejected => 'Sağlayıcı güncellemeyi reddetti';
	@override String get ended => 'Bu abonelik sona erdi';
	@override String expiresIn({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: '${n} gün kaldı',
	);
	@override String expiresOn({required Object date}) => '${date} tarihinde bitiyor';
	@override String refill({required Object date}) => 'sıfırlanır ${date}';
	@override String resetsOn({required Object date}) => 'sıfırlanma: ${date}';
	@override String updatedAt({required Object date}) => '${date} tarihinde güncellendi';
}

// Path: serverSelection
class _Translations$serverSelection$tr extends Translations$serverSelection$en {
	_Translations$serverSelection$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get myOwnServers => 'Kendi sunucularım';
	@override String get chooseProvider => 'Sağlayıcı seç';
	@override late final _Translations$serverSelection$search$tr search = _Translations$serverSelection$search$tr._(_root);
	@override late final _Translations$serverSelection$auto$tr auto = _Translations$serverSelection$auto$tr._(_root);
	@override late final _Translations$serverSelection$meta$tr meta = _Translations$serverSelection$meta$tr._(_root);
	@override String serverCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: '${n} sunucu',
	);
	@override late final _Translations$serverSelection$summary$tr summary = _Translations$serverSelection$summary$tr._(_root);
	@override String get account => 'Hesap';
	@override String get support => 'Destek';
	@override String get details => 'Ayrıntılar';
	@override String get share => 'Paylaş';
	@override late final _Translations$serverSelection$shareRows$tr shareRows = _Translations$serverSelection$shareRows$tr._(_root);
	@override String get change => 'Değiştir';
	@override String get unencrypted => 'şifresiz';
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
	@override String get minutes => 'dk';
	@override String get seconds => 'sn';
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
	@override String get prepFailed => 'Geo veritabanları hazırlanamadı — ayarlarınızı kontrol edin';
	@override late final _Translations$geo$refresh$tr refresh = _Translations$geo$refresh$tr._(_root);
}

// Path: routingRules
class _Translations$routingRules$tr extends Translations$routingRules$en {
	_Translations$routingRules$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get groupMissing => 'Bu kural grubu artık yok';
	@override String groupManaged({required Object name}) => '"${name}" kuralları her güncellemede değiştirilir';
	@override String get ruleMissing => 'Bu kural artık yok';
	@override String get valueEmpty => 'Değer boş olamaz';
	@override String get appCannotReject => 'Uygulama kuralı trafiği yönlendirir, engelleyemez';
	@override String entryInvalid({required Object value}) => '"${value}" bu uygulamanın uygulayabileceği bir kural değil';
}

// Path: balancer
class _Translations$balancer$tr extends Translations$balancer$en {
	_Translations$balancer$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get xrayTitle => 'Xray dengeleyici stratejisi';
	@override String get mihomoTitle => 'Mihomo dengeleyici stratejisi';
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
	@override String get notificationsSection => 'Bildirimler';
	@override late final _Translations$settings$language$tr language = _Translations$settings$language$tr._(_root);
	@override late final _Translations$settings$theme$tr theme = _Translations$settings$theme$tr._(_root);
	@override late final _Translations$settings$scale$tr scale = _Translations$settings$scale$tr._(_root);
	@override late final _Translations$settings$hwid$tr hwid = _Translations$settings$hwid$tr._(_root);
	@override late final _Translations$settings$routing$tr routing = _Translations$settings$routing$tr._(_root);
	@override late final _Translations$settings$dns$tr dns = _Translations$settings$dns$tr._(_root);
	@override late final _Translations$settings$disableIpv6$tr disableIpv6 = _Translations$settings$disableIpv6$tr._(_root);
	@override late final _Translations$settings$disableUdp$tr disableUdp = _Translations$settings$disableUdp$tr._(_root);
	@override late final _Translations$settings$tlsFingerprint$tr tlsFingerprint = _Translations$settings$tlsFingerprint$tr._(_root);
	@override String get comingSoon => 'Henüz kullanılamıyor';
	@override late final _Translations$settings$tab$tr tab = _Translations$settings$tab$tr._(_root);
	@override String get aboutSection => 'Hakkında';
	@override late final _Translations$settings$mode$tr mode = _Translations$settings$mode$tr._(_root);
	@override late final _Translations$settings$engine$tr engine = _Translations$settings$engine$tr._(_root);
	@override late final _Translations$settings$mimic$tr mimic = _Translations$settings$mimic$tr._(_root);
	@override late final _Translations$settings$updates$tr updates = _Translations$settings$updates$tr._(_root);
	@override String get backgroundWifiOnly => 'Arka plan indirmeleri yalnızca Wi-Fi\'de';
	@override late final _Translations$settings$about$tr about = _Translations$settings$about$tr._(_root);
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

// Path: accessibility
class _Translations$accessibility$tr extends Translations$accessibility$en {
	_Translations$accessibility$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get add => 'Yapılandırma ekle';
	@override String get scanQr => 'QR kodunu tara';
	@override String get notifications => 'Bildirimler';
	@override String get back => 'Geri';
	@override String get close => 'Kapat';
	@override String get paste => 'Yapıştır';
	@override String get update => 'Güncelle';
	@override String get copy => 'Kopyala';
	@override String get share => 'Paylaş';
	@override String get showAddress => 'Adresi göster';
	@override String get hideAddress => 'Adresi gizle';
	@override String get moreOptions => 'Diğer seçenekler';
	@override String get removeServer => 'Sunucuyu kaldır';
}

// Path: notification
class _Translations$notification$tr extends Translations$notification$en {
	_Translations$notification$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Glitch VPN';
	@override String get channel => 'VPN durumu';
	@override String get connecting => 'Bağlanıyor…';
	@override String get connected => 'Bağlandı';
	@override String get disconnecting => 'Bağlantı kesiliyor…';
	@override String get disconnectAction => 'Bağlantıyı kes';
	@override late final _Translations$notification$units$tr units = _Translations$notification$units$tr._(_root);
}

// Path: notificationCentre
class _Translations$notificationCentre$tr extends Translations$notificationCentre$en {
	_Translations$notificationCentre$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Bildirimler';
	@override String get empty => 'Bildirim yok';
	@override late final _Translations$notificationCentre$time$tr time = _Translations$notificationCentre$time$tr._(_root);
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

// Path: subscriptionMove
class _Translations$subscriptionMove$tr extends Translations$subscriptionMove$en {
	_Translations$subscriptionMove$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Yeni abonelik adresi';
	@override late final _Translations$subscriptionMove$row$tr row = _Translations$subscriptionMove$row$tr._(_root);
	@override String get move => 'Taşı';
	@override String get keep => 'Mevcut adresi koru';
	@override String get refused => 'Yerel adrese taşınamaz';
	@override String get insecureOffer => 'güvensiz bir http bağlantısı üzerinden sunuldu';
}

// Path: connectionInfo.address
class _Translations$connectionInfo$address$tr extends Translations$connectionInfo$address$en {
	_Translations$connectionInfo$address$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get pending => 'Henüz bildirilmedi';
	@override String get disabled => 'Bu oturum için kapalı';
	@override String get failed => 'Belirlenemedi';
}

// Path: connectionInfo.live
class _Translations$connectionInfo$live$tr extends Translations$connectionInfo$live$en {
	_Translations$connectionInfo$live$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String balancing({required Object count}) => '${count} sunucu arasında dengeleniyor';
}

// Path: connectionInfo.state
class _Translations$connectionInfo$state$tr extends Translations$connectionInfo$state$en {
	_Translations$connectionInfo$state$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get connected => 'Bağlandı';
	@override String get connecting => 'Bağlanıyor';
	@override String get disconnecting => 'Kesiliyor';
	@override String get disconnected => 'Bağlı değil';
	@override String get error => 'Hata';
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
	@override String get title => 'Abonelik alınamadı';
	@override String serverUnavailable({required Object status}) => 'Sunucu kullanılamıyor (${status})';
	@override String tooManyRequests({required Object status}) => 'Çok fazla istek (${status})';
	@override String get timeout => 'Zaman aşımı';
	@override String get tls => 'TLS el sıkışması başarısız';
	@override String notFound({required Object status}) => 'Bulunamadı (${status})';
	@override String rejected({required Object status}) => 'Sağlayıcı reddetti (${status})';
	@override String get other => 'Alınamadı';
	@override String get retriedHourly => 'Saklanırsa her saat yeniden denenir';
	@override String get keep => 'Sakla';
}

// Path: addConfig.exitFailed
class _Translations$addConfig$exitFailed$tr extends Translations$addConfig$exitFailed$en {
	_Translations$addConfig$exitFailed$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Abonelik silinsin mi?';
	@override String get body => 'Alınamadı.';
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

// Path: serverSelection.search
class _Translations$serverSelection$search$tr extends Translations$serverSelection$search$en {
	_Translations$serverSelection$search$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get all => 'Ad, protokol veya ülkeye göre ara';
	@override String inProvider({required Object provider}) => '${provider} içinde ara';
}

// Path: serverSelection.auto
class _Translations$serverSelection$auto$tr extends Translations$serverSelection$auto$en {
	_Translations$serverSelection$auto$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Otomatik';
	@override String get chip => 'Otomatik';
	@override String strategyAllProviders({required Object strategy}) => '${strategy}, tüm sağlayıcılarda';
	@override String strategyInProvider({required Object strategy, required Object provider}) => '${strategy}, ${provider} içinde';
	@override String leftOut({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: '${n} sunucu hariç tutuldu',
	);
}

// Path: serverSelection.meta
class _Translations$serverSelection$meta$tr extends Translations$serverSelection$meta$en {
	_Translations$serverSelection$meta$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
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
	@override String get notFetched => 'Geo veritabanı henüz indirilmedi';
	@override String get blobMissing => 'İndirilen geo veritabanı eksik — tekrar indirin';
	@override String get unparseable => 'İndirilen dosya geçerli bir geo veritabanı değil';
	@override String get sliceUnsound => 'Geo veritabanı bu bağlantı için hazırlanamadı';
	@override String get unwritable => 'Geo veritabanı kaydedilemedi';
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
	@override String get description => 'Sağlayıcıların cihaz sınırını uygulamasına izin verir';
}

// Path: settings.routing
class _Translations$settings$routing$tr extends Translations$settings$routing$en {
	_Translations$settings$routing$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Yönlendirme';
	@override late final _Translations$settings$routing$catchAll$tr catchAll = _Translations$settings$routing$catchAll$tr._(_root);
	@override late final _Translations$settings$routing$overrideGroup$tr overrideGroup = _Translations$settings$routing$overrideGroup$tr._(_root);
	@override String get userRules => 'Kurallarım';
	@override String get providerRules => 'Sağlayıcı kuralları';
	@override String get rulesLabel => 'Kurallar';
	@override String get noRules => 'Kural yok';
	@override String get deleteGroupTitle => 'Kural grubu silinsin mi?';
	@override String get addRule => 'Kural ekle';
	@override late final _Translations$settings$routing$invalid$tr invalid = _Translations$settings$routing$invalid$tr._(_root);
	@override late final _Translations$settings$routing$ruleKind$tr ruleKind = _Translations$settings$routing$ruleKind$tr._(_root);
	@override late final _Translations$settings$routing$ruleOutcome$tr ruleOutcome = _Translations$settings$routing$ruleOutcome$tr._(_root);
	@override late final _Translations$settings$routing$appPicker$tr appPicker = _Translations$settings$routing$appPicker$tr._(_root);
	@override String get entityHint => 'değer';
	@override late final _Translations$settings$routing$textView$tr textView = _Translations$settings$routing$textView$tr._(_root);
	@override late final _Translations$settings$routing$geo$tr geo = _Translations$settings$routing$geo$tr._(_root);
	@override late final _Translations$settings$routing$viewMode$tr viewMode = _Translations$settings$routing$viewMode$tr._(_root);
	@override late final _Translations$settings$routing$scope$tr scope = _Translations$settings$routing$scope$tr._(_root);
	@override String get appliesTo => 'Uygulandığı yer';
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
	@override String get appliesOnNextConnection => 'Sonraki bağlantıda uygulanır';
	@override String get reconnect => 'Yeniden bağlan';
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
	@override String get priority => 'Öncelik';
	@override String get removed => 'Kural kaldırıldı';
	@override String get dragToReorder => 'Sıralamak için sürükleyin';
	@override String get splitTunneling => 'Bölünmüş tünelleme';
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
	@override String get title => 'DNS';
	@override late final _Translations$settings$dns$allowProviders$tr allowProviders = _Translations$settings$dns$allowProviders$tr._(_root);
	@override String get userRules => 'Kullanıcı kuralları';
	@override late final _Translations$settings$dns$fakeIp$tr fakeIp = _Translations$settings$dns$fakeIp$tr._(_root);
	@override late final _Translations$settings$dns$domainStrategy$tr domainStrategy = _Translations$settings$dns$domainStrategy$tr._(_root);
	@override late final _Translations$settings$dns$servers$tr servers = _Translations$settings$dns$servers$tr._(_root);
	@override late final _Translations$settings$dns$directServers$tr directServers = _Translations$settings$dns$directServers$tr._(_root);
	@override late final _Translations$settings$dns$hosts$tr hosts = _Translations$settings$dns$hosts$tr._(_root);
	@override String get serverPlaceholder => '1.1.1.1';
	@override String get serverFormats => 'Desteklenen biçimler: ip (bağlantı noktası isteğe bağlı), https://, quic://, tls://, tcp://';
	@override String get dotNote => 'DoT (tls://) - yalnızca mihomo motoruyla çalışır';
	@override String get providerRules => 'Sağlayıcı kuralları';
	@override String get providerRule => 'Sağlayıcı kuralı';
	@override String get notSet => 'Ayarlanmadı';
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
	@override String get description => 'Her sunucunun belirlediğini değiştirir';
	@override String get awg => 'AmneziaWG tarafından kullanılmaz';
	@override String get fromServer => 'Sunucudan';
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

// Path: settings.mode
class _Translations$settings$mode$tr extends Translations$settings$mode$en {
	_Translations$settings$mode$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Mod';
	@override String get standard => 'Standart';
	@override String get advanced => 'Gelişmiş';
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
	@override String get title => 'Uygulama olarak gizle';
	@override String get description => 'Uygulamanın adını ve simgesini değiştirir';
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
}

// Path: settings.about
class _Translations$settings$about$tr extends Translations$settings$about$en {
	_Translations$settings$about$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String version({required Object version}) => 'sürüm ${version}';
	@override String get versionUnknown => 'sürüm —';
	@override String get copied => 'Kopyalandı';
	@override String get support => 'Destek';
	@override String get collectDiagnostics => 'Tanılama topla';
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
	@override String get security => 'Güvenlik';
	@override String get sni => 'SNI';
	@override String get path => 'Yol';
}

// Path: subscriptionMove.row
class _Translations$subscriptionMove$row$tr extends Translations$subscriptionMove$row$en {
	_Translations$subscriptionMove$row$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get current => 'Mevcut';
	@override String get proposed => 'Yeni';
}

// Path: settings.routing.catchAll
class _Translations$settings$routing$catchAll$tr extends Translations$settings$routing$catchAll$en {
	_Translations$settings$routing$catchAll$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Varsayılan yönlendirme';
	@override String get description => 'Hiçbir kural eşleşmediğinde trafiğin nereye gideceği';
}

// Path: settings.routing.overrideGroup
class _Translations$settings$routing$overrideGroup$tr extends Translations$settings$routing$overrideGroup$en {
	_Translations$settings$routing$overrideGroup$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kurallarıma öncelik ver';
	@override String get description => 'Her iki kural kümesi de her zaman uygulanır. Bu, çakışmada hangisinin kazanacağını belirler.';
	@override String get exception => 'İstisna: öncelik, bir sağlayıcının süreç kuralları için geçerli değildir.';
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
	@override String get route => 'server';
}

// Path: settings.routing.appPicker
class _Translations$settings$routing$appPicker$tr extends Translations$settings$routing$appPicker$en {
	_Translations$settings$routing$appPicker$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get search => 'Ara';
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
	@override String unknownType({required Object line}) => '"${line}" bir kural türü değil';
	@override String malformed({required Object line}) => '"${line}" geçerli bir kural değil';
	@override String appCannotBlock({required Object line}) => '"${line}" — bir uygulama kuralı trafiği engelleyemez';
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
	@override String providerOnly({required Object provider}) => 'Yalnızca ${provider} sunucuları';
}

// Path: settings.routing.fakeIp
class _Translations$settings$routing$fakeIp$tr extends Translations$settings$routing$fakeIp$en {
	_Translations$settings$routing$fakeIp$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'FakeIp\'i etkinleştir';
	@override String get description => 'Alan adlarını Yönlendirme Denetleyicisi\'nde gösterir';
}

// Path: settings.routing.dns
class _Translations$settings$routing$dns$tr extends Translations$settings$routing$dns$en {
	_Translations$settings$routing$dns$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'DNS';
	@override String get servers => 'VPN üzerinden geçen trafik için DNS';
	@override String get directServers => 'VPN\'i atlayan trafik için DNS';
	@override String get dotNote => 'DoT: yalnızca mihomo';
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
	@override String deleteTitle({required Object name}) => '"${name}" silinsin mi?';
	@override String get deleteBody => 'Kuralları da birlikte silinir.';
	@override String get providerReset => 'Abonelik güncellendiğinde değişiklikler sıfırlanır';
}

// Path: settings.routing.newGroup
class _Translations$settings$routing$newGroup$tr extends Translations$settings$routing$newGroup$en {
	_Translations$settings$routing$newGroup$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get name => 'Ad';
	@override String get rules => 'Kurallar';
	@override String get empty => 'Boş';
	@override String get fromFile => 'Dosyadan içe aktar';
	@override String get fromLink => 'Bağlantıdan içe aktar';
	@override String get create => 'Oluştur';
}

// Path: settings.routing.profile
class _Translations$settings$routing$profile$tr extends Translations$settings$routing$profile$en {
	_Translations$settings$routing$profile$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get pending => 'Yönlendirme profili uygulanmadı';
	@override String get apply => 'Uygula';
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
	@override String get chooseServer => 'Sunucu seç';
	@override String get choose => 'Seç';
	@override String get addServer => 'Sunucu ekle';
	@override String get exitNote => 'Trafik son sunucudan çıkar';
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
	@override String get geoMissing => 'Geo dosyası yok';
	@override String get awg => 'AmneziaWG desteklemiyor';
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
	@override late final _Translations$settings$routing$wizard$country$tr country = _Translations$settings$routing$wizard$country$tr._(_root);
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

// Path: settings.dns.allowProviders
class _Translations$settings$dns$allowProviders$tr extends Translations$settings$dns$allowProviders$en {
	_Translations$settings$dns$allowProviders$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sağlayıcıların kendi ayarlarını kullanmasına izin ver';
	@override String get description => 'Sağlayıcının kurallarını doğru yapılandırdığından emin olun. Yanlış ayarlar DNS sızıntılarına yol açabilir.';
}

// Path: settings.dns.fakeIp
class _Translations$settings$dns$fakeIp$tr extends Translations$settings$dns$fakeIp$en {
	_Translations$settings$dns$fakeIp$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'FakeIp\'i etkinleştir';
	@override String get description => 'Devre dışı bırakıldığında Yönlendirme Denetleyicisi alan adlarını gösteremez';
}

// Path: settings.dns.domainStrategy
class _Translations$settings$dns$domainStrategy$tr extends Translations$settings$dns$domainStrategy$en {
	_Translations$settings$dns$domainStrategy$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get label => 'Alan Adı Stratejisi';
	@override String get engineNote => 'Yalnızca Xray-Core motoru';
	@override String get warning => 'IpIfNonMatch ve IpOnDemand DNS sızıntılarına yol açabilir';
	@override String get asis => 'AsIs';
	@override String get ifNonMatch => 'IpIfNonMatch';
	@override String get onDemand => 'IpOnDemand';
}

// Path: settings.dns.servers
class _Translations$settings$dns$servers$tr extends Translations$settings$dns$servers$en {
	_Translations$settings$dns$servers$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get label => 'VPN üzerinden geçen trafik için DNS';
}

// Path: settings.dns.directServers
class _Translations$settings$dns$directServers$tr extends Translations$settings$dns$directServers$en {
	_Translations$settings$dns$directServers$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get label => 'VPN\'i atlayan trafik için DNS';
}

// Path: settings.dns.hosts
class _Translations$settings$dns$hosts$tr extends Translations$settings$dns$hosts$en {
	_Translations$settings$dns$hosts$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get label => 'Özel DNS kayıtları';
	@override String get invalid => 'Özel DNS kayıtları, her alan adını bir veya daha fazla IP adresine eşleyen geçerli bir JSON nesnesi olmalıdır';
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
	@override String get bypass => 'VPN dışında listesinde var, buraya taşınır';
	@override String get through => 'VPN üzerinden listesinde var, buraya taşınır';
	@override String get block => 'Engelle listesinde var, buraya taşınır';
}

// Path: settings.routing.wizard.country
class _Translations$settings$routing$wizard$country$tr extends Translations$settings$routing$wizard$country$en {
	_Translations$settings$routing$wizard$country$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get de => 'Almanya';
	@override String get ru => 'Rusya';
	@override String get cn => 'Çin';
	@override String get ir => 'İran';
	@override String get tr => 'Türkiye';
	@override String get by => 'Belarus';
	@override String get kz => 'Kazakistan';
	@override String get uz => 'Özbekistan';
	@override String get tm => 'Türkmenistan';
	@override String get ae => 'BAE';
	@override String get sa => 'Suudi Arabistan';
	@override String get pk => 'Pakistan';
	@override String get eg => 'Mısır';
	@override String get vn => 'Vietnam';
	@override String get mm => 'Myanmar';
}

/// The flat map containing all translations for locale <tr>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsTr {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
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
			'connect.connect' => 'BAĞLAN',
			'connect.disconnect' => 'KES',
			'connect.error' => 'HATA',
			'connectFailure.nothingSelected' => 'Bağlanılacak bir şey yok',
			'connectFailure.noEngineCarriesGroup' => ({required Object protocols, required Object engines}) => 'Tek bir motor ${protocols} protokollerini birlikte taşıyamıyor — bu sürümde yalnızca ${engines} var',
			'connectFailure.permissionDenied' => 'VPN izni reddedildi — bağlanmak için izin verin',
			'connectFailure.notificationPermissionDenied' => 'Bildirim izni reddedildi — bağlanmak için izin verin',
			'connectFailure.tunnelSetupFailed' => 'Tünel arayüzü oluşturulamadı',
			'connectFailure.engineStartFailed' => ({required Object engine}) => '${engine} motoru başlamadı',
			'connectFailure.coreUnavailable' => 'VPN çekirdeği yüklenemedi',
			'connectFailure.configsUnreadable' => 'Kayıtlı sunucular okunamadı, bağlantı başlatılmadı',
			'connectFailure.selectionNotSaved' => 'Seçim kaydedilemedi — bir sonraki açılışta kaybolacak',
			'connectionInfo.provider' => 'Sağlayıcı',
			'connectionInfo.serverName' => 'Sunucu Adı',
			'connectionInfo.country' => 'Ülke',
			'connectionInfo.protocol' => 'Protokol',
			'connectionInfo.ipv4' => 'IPv4',
			'connectionInfo.ipv6' => 'IPv6',
			'connectionInfo.address.pending' => 'Henüz bildirilmedi',
			'connectionInfo.address.disabled' => 'Bu oturum için kapalı',
			'connectionInfo.address.failed' => 'Belirlenemedi',
			'connectionInfo.downloaded' => 'İndirilen',
			'connectionInfo.uploaded' => 'Yüklenen',
			'connectionInfo.duration' => 'Süre',
			'connectionInfo.notSelected' => 'Sunucu seçilmedi',
			'connectionInfo.live.balancing' => ({required Object count}) => '${count} sunucu arasında dengeleniyor',
			'connectionInfo.state.connected' => 'Bağlandı',
			'connectionInfo.state.connecting' => 'Bağlanıyor',
			'connectionInfo.state.disconnecting' => 'Kesiliyor',
			'connectionInfo.state.disconnected' => 'Bağlı değil',
			'connectionInfo.state.error' => 'Hata',
			'home.balancer' => 'Dengeleyici',
			'home.updated' => ({required Object date}) => 'Güncellendi: ${date}',
			'home.empty.title' => 'Sunucu yok',
			'home.empty.description' => 'VPN aboneliğinizi veya kendi yapılandırmanızı ekleyin',
			'home.empty.action' => 'Yapılandırma ekle',
			'home.delete' => 'Sil',
			'home.confirmDelete.providerTitle' => 'Sağlayıcı silinsin mi?',
			'home.confirmDelete.providerBody' => 'Sunucuları ve yönlendirme grubu da silinir.',
			'home.confirmDelete.serverTitle' => 'Sunucu silinsin mi?',
			'home.rename' => 'Yeniden adlandır',
			'home.deleteServer.message' => 'Sunucu silindi',
			'home.deleteServer.undo' => 'Geri al',
			'home.status.notConnected' => 'Bağlı değil',
			'addConfig.title' => 'Yapılandırma ekle',
			'addConfig.submit' => 'Ekle',
			'addConfig.added' => ({required Object count}) => '${count} eklendi',
			'addConfig.duplicates' => ({required Object count}) => '${count} zaten grupta',
			'addConfig.rejected' => ({required Object count}) => '${count} okunamadı',
			'addConfig.unstored' => ({required Object count}) => '${count} kaydedilemedi',
			'addConfig.cryptUnsupported' => 'crypt bağlantıları desteklenmiyor',
			'addConfig.rejectedEntry' => ({required Object entry, required Object reason}) => '${entry}: ${reason}',
			'addConfig.addedTitle' => 'Abonelik eklendi',
			'addConfig.fieldPlaceholder' => 'Yapılandırma veya abonelik bağlantısı yapıştırın',
			'addConfig.insecureLink' => 'güvensiz http bağlantısı',
			'addConfig.localLink' => 'yerel adrese bağlantı',
			'addConfig.fetching' => 'Sunucular getiriliyor…',
			'addConfig.subscriptionKind' => 'Abonelik',
			'addConfig.valid' => 'geçerli',
			'addConfig.done' => 'Bitti',
			'addConfig.enterManually' => 'Elle gir',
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
			'addConfig.failure.title' => 'Abonelik alınamadı',
			'addConfig.failure.serverUnavailable' => ({required Object status}) => 'Sunucu kullanılamıyor (${status})',
			'addConfig.failure.tooManyRequests' => ({required Object status}) => 'Çok fazla istek (${status})',
			'addConfig.failure.timeout' => 'Zaman aşımı',
			'addConfig.failure.tls' => 'TLS el sıkışması başarısız',
			'addConfig.failure.notFound' => ({required Object status}) => 'Bulunamadı (${status})',
			'addConfig.failure.rejected' => ({required Object status}) => 'Sağlayıcı reddetti (${status})',
			'addConfig.failure.other' => 'Alınamadı',
			'addConfig.failure.retriedHourly' => 'Saklanırsa her saat yeniden denenir',
			'addConfig.failure.keep' => 'Sakla',
			'addConfig.exitFailed.title' => 'Abonelik silinsin mi?',
			'addConfig.exitFailed.body' => 'Alınamadı.',
			'addConfig.exit.title' => 'Ekleme durdurulsun mu?',
			'addConfig.exit.body' => 'Hiçbir şey kaydedilmeyecek.',
			'addConfig.exit.verb' => 'Durdur',
			'configImport.unsupportedScheme' => ({required Object scheme}) => '"${scheme}" şeması desteklenmiyor',
			'configImport.notAConfigLink' => 'Bu bir yapılandırma bağlantısı değil',
			'configImport.malformedLink' => 'Bağlantı okunamadı',
			'configImport.missingEndpoint' => 'Bağlantıda sunucu adresi yok',
			'storeFailure.title' => 'Kayıtlı sunucular yüklenemedi',
			'storeFailure.keyUnavailable' => 'Sistem anahtar zinciri yanıt vermedi, bu yüzden şifreli veritabanı kilitli kaldı.',
			'storeFailure.unreadable' => 'Yerel veritabanı açılamadı.',
			'storeFailure.notSaved' => 'Yerel veritabanına yazılamadı, bu yüzden bu değişiklik kaydedilmedi.',
			'storeFailure.retry' => 'Yeniden dene',
			'providerGroup.permanent' => ({required Object name}) => '"${name}" silinemez',
			'providerGroup.nameEmpty' => 'Ad boş olamaz',
			'providerGroup.missing' => 'Bu grup artık mevcut değil',
			'providerGroup.serverNameEmpty' => 'Ad boş olamaz',
			'providerGroup.serverMissing' => 'Bu sunucu artık yok',
			'providerGroup.serverManaged' => ({required Object name}) => 'Sunucuları "${name}" yönetir',
			'providerGroup.serverConnected' => ({required Object name}) => 'Şu anda "${name}" üzerinden bağlısınız — silmek için bağlantıyı kesin',
			'providerGroup.groupConnected' => ({required Object name}) => 'Şu anda "${name}" içindeki bir sunucu üzerinden bağlısınız — grubu silmek için bağlantıyı kesin',
			'providerGroup.serverGroupMissing' => ({required Object name}) => '"${name}" geri getirilemiyor — ait olduğu grup artık yok',
			'providerGroup.serverAlreadyInGroup' => ({required Object name}) => '"${name}" geri getirilemiyor — aynı bağlantı grupta yeniden var',
			'providerGroup.nameManaged' => 'Sağlayıcının adını değiştiremezsiniz',
			'subscription.urlInvalid' => 'Bu bir abonelik adresi değil',
			'subscription.limit' => ({required Object value}) => 'Sınır: ${value}',
			'subscription.limitReached' => ({required Object value}) => 'Sınır (doldu): ${value}',
			'subscription.limitResets' => ({required Object date}) => 'Sınır sıfırlanır: ${date}',
			'subscription.unlimited' => '∞',
			'subscription.expires' => ({required Object date}) => 'Bitiş: ${date}',
			'subscription.expired' => 'Süresi doldu',
			'subscription.insecure' => 'Uyarı: sağlayıcı güvensiz bağlantı (http) kullanıyor',
			'subscription.paymentRequired' => 'Ödeme gerekli. Sağlayıcıyla iletişime geçin',
			'subscription.updateFailed' => 'Güncellenemedi — yeniden denenecek',
			'subscription.updateRejected' => 'Sağlayıcı güncellemeyi reddetti',
			'subscription.ended' => 'Bu abonelik sona erdi',
			'subscription.expiresIn' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${n} gün kaldı', ), 
			'subscription.expiresOn' => ({required Object date}) => '${date} tarihinde bitiyor',
			'subscription.refill' => ({required Object date}) => 'sıfırlanır ${date}',
			'subscription.resetsOn' => ({required Object date}) => 'sıfırlanma: ${date}',
			'subscription.updatedAt' => ({required Object date}) => '${date} tarihinde güncellendi',
			'serverSelection.myOwnServers' => 'Kendi sunucularım',
			'serverSelection.chooseProvider' => 'Sağlayıcı seç',
			'serverSelection.search.all' => 'Ad, protokol veya ülkeye göre ara',
			'serverSelection.search.inProvider' => ({required Object provider}) => '${provider} içinde ara',
			'serverSelection.auto.title' => 'Otomatik',
			'serverSelection.auto.chip' => 'Otomatik',
			'serverSelection.auto.strategyAllProviders' => ({required Object strategy}) => '${strategy}, tüm sağlayıcılarda',
			'serverSelection.auto.strategyInProvider' => ({required Object strategy, required Object provider}) => '${strategy}, ${provider} içinde',
			'serverSelection.auto.leftOut' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${n} sunucu hariç tutuldu', ), 
			'serverSelection.meta.trafficEnded' => 'trafik bitti',
			'serverSelection.meta.traffic' => ({required Object used, required Object limit, required Object unit}) => '${used} / ${limit} ${unit}',
			'serverSelection.serverCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${n} sunucu', ), 
			'serverSelection.summary.limitReached' => 'Sınır (doldu)',
			'serverSelection.summary.checkPing' => 'Ping\'i ölç',
			'serverSelection.account' => 'Hesap',
			'serverSelection.support' => 'Destek',
			'serverSelection.details' => 'Ayrıntılar',
			'serverSelection.share' => 'Paylaş',
			'serverSelection.shareRows.server' => 'Sunucu',
			'serverSelection.shareRows.link' => 'Bağlantı',
			'serverSelection.change' => 'Değiştir',
			'serverSelection.unencrypted' => 'şifresiz',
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
			'duration.minutes' => 'dk',
			'duration.seconds' => 'sn',
			'url.schemeUnsupported' => 'Yalnızca http ve https adresleri desteklenir',
			'geo.sourceMissing' => 'Bu geo veritabanı artık yok',
			'geo.prepFailed' => 'Geo veritabanları hazırlanamadı — ayarlarınızı kontrol edin',
			'geo.refresh.tooLarge' => 'Geo veritabanı indirilemeyecek kadar büyük',
			'geo.refresh.unreachable' => 'Geo veritabanı indirilemedi',
			'geo.refresh.notFetched' => 'Geo veritabanı henüz indirilmedi',
			'geo.refresh.blobMissing' => 'İndirilen geo veritabanı eksik — tekrar indirin',
			'geo.refresh.unparseable' => 'İndirilen dosya geçerli bir geo veritabanı değil',
			'geo.refresh.sliceUnsound' => 'Geo veritabanı bu bağlantı için hazırlanamadı',
			'geo.refresh.unwritable' => 'Geo veritabanı kaydedilemedi',
			'routingRules.groupMissing' => 'Bu kural grubu artık yok',
			'routingRules.groupManaged' => ({required Object name}) => '"${name}" kuralları her güncellemede değiştirilir',
			'routingRules.ruleMissing' => 'Bu kural artık yok',
			'routingRules.valueEmpty' => 'Değer boş olamaz',
			'routingRules.appCannotReject' => 'Uygulama kuralı trafiği yönlendirir, engelleyemez',
			'routingRules.entryInvalid' => ({required Object value}) => '"${value}" bu uygulamanın uygulayabileceği bir kural değil',
			'balancer.xrayTitle' => 'Xray dengeleyici stratejisi',
			'balancer.mihomoTitle' => 'Mihomo dengeleyici stratejisi',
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
			'settings.notificationsSection' => 'Bildirimler',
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
			'settings.hwid.description' => 'Sağlayıcıların cihaz sınırını uygulamasına izin verir',
			'settings.routing.title' => 'Yönlendirme',
			'settings.routing.catchAll.title' => 'Varsayılan yönlendirme',
			'settings.routing.catchAll.description' => 'Hiçbir kural eşleşmediğinde trafiğin nereye gideceği',
			'settings.routing.overrideGroup.title' => 'Kurallarıma öncelik ver',
			'settings.routing.overrideGroup.description' => 'Her iki kural kümesi de her zaman uygulanır. Bu, çakışmada hangisinin kazanacağını belirler.',
			'settings.routing.overrideGroup.exception' => 'İstisna: öncelik, bir sağlayıcının süreç kuralları için geçerli değildir.',
			'settings.routing.userRules' => 'Kurallarım',
			'settings.routing.providerRules' => 'Sağlayıcı kuralları',
			'settings.routing.rulesLabel' => 'Kurallar',
			'settings.routing.noRules' => 'Kural yok',
			'settings.routing.deleteGroupTitle' => 'Kural grubu silinsin mi?',
			'settings.routing.addRule' => 'Kural ekle',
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
			'settings.routing.ruleOutcome.route' => 'server',
			'settings.routing.appPicker.search' => 'Ara',
			'settings.routing.appPicker.empty' => 'Uygulama bulunamadı',
			'settings.routing.appPicker.unsupported' => 'Uygulama seçimi bu cihazda kullanılamıyor',
			'settings.routing.appPicker.loadFailed' => 'Yüklü uygulamalar yüklenemedi',
			'settings.routing.entityHint' => 'değer',
			'settings.routing.textView.block' => 'block',
			'settings.routing.textView.unknownType' => ({required Object line}) => '"${line}" bir kural türü değil',
			'settings.routing.textView.malformed' => ({required Object line}) => '"${line}" geçerli bir kural değil',
			'settings.routing.textView.appCannotBlock' => ({required Object line}) => '"${line}" — bir uygulama kuralı trafiği engelleyemez',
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
			'settings.routing.scope.providerOnly' => ({required Object provider}) => 'Yalnızca ${provider} sunucuları',
			'settings.routing.appliesTo' => 'Uygulandığı yer',
			'settings.routing.orderNote' => 'Uygulanabilen ilk grup geçerlidir',
			'settings.routing.fakeIp.title' => 'FakeIp\'i etkinleştir',
			'settings.routing.fakeIp.description' => 'Alan adlarını Yönlendirme Denetleyicisi\'nde gösterir',
			'settings.routing.dns.title' => 'DNS',
			'settings.routing.dns.servers' => 'VPN üzerinden geçen trafik için DNS',
			'settings.routing.dns.directServers' => 'VPN\'i atlayan trafik için DNS',
			'settings.routing.dns.dotNote' => 'DoT: yalnızca mihomo',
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
			'settings.routing.group.kNew' => 'Yeni grup',
			'settings.routing.group.rename' => 'Yeniden adlandır',
			'settings.routing.group.export' => 'Dışa aktar',
			'settings.routing.group.delete' => 'Sil',
			'settings.routing.group.deleteTitle' => ({required Object name}) => '"${name}" silinsin mi?',
			'settings.routing.group.deleteBody' => 'Kuralları da birlikte silinir.',
			'settings.routing.group.providerReset' => 'Abonelik güncellendiğinde değişiklikler sıfırlanır',
			'settings.routing.newGroup.name' => 'Ad',
			'settings.routing.newGroup.rules' => 'Kurallar',
			'settings.routing.newGroup.empty' => 'Boş',
			'settings.routing.newGroup.fromFile' => 'Dosyadan içe aktar',
			'settings.routing.newGroup.fromLink' => 'Bağlantıdan içe aktar',
			'settings.routing.newGroup.create' => 'Oluştur',
			'settings.routing.profile.pending' => 'Yönlendirme profili uygulanmadı',
			'settings.routing.profile.apply' => 'Uygula',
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
			'settings.routing.appliesOnNextConnection' => 'Sonraki bağlantıda uygulanır',
			'settings.routing.reconnect' => 'Yeniden bağlan',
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
			'settings.routing.route.chooseServer' => 'Sunucu seç',
			'settings.routing.route.choose' => 'Seç',
			'settings.routing.route.addServer' => 'Sunucu ekle',
			'settings.routing.route.exitNote' => 'Trafik son sunucudan çıkar',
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
			'settings.routing.entryLeftOut.geoMissing' => 'Geo dosyası yok',
			'settings.routing.entryLeftOut.awg' => 'AmneziaWG desteklemiyor',
			'settings.routing.moreRules' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'Gelişmiş modda ${n} kural daha', ), 
			'settings.routing.namedInTable' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'Sunucuya yönlendiren ${n} kural Tablo görünümünde', ), 
			'settings.routing.adsPreset' => 'Reklamlar ve izleyiciler',
			'settings.routing.ownServers' => 'Yalnızca kendi sunucuları',
			'settings.routing.priority' => 'Öncelik',
			'settings.routing.removed' => 'Kural kaldırıldı',
			'settings.routing.dragToReorder' => 'Sıralamak için sürükleyin',
			'settings.routing.splitTunneling' => 'Bölünmüş tünelleme',
			'settings.routing.wizard.step' => ({required Object step, required Object steps}) => 'Adım ${step} / ${steps}',
			'settings.routing.wizard.domain' => 'Alan adı',
			'settings.routing.wizard.ipRange' => 'IP adresi veya aralığı',
			'settings.routing.wizard.appsNotBlocked' => 'Uygulamalar engellenemez',
			'settings.routing.wizard.addCount' => ({required Object count}) => '${count} ekle',
			'settings.routing.wizard.browse' => 'Gözat…',
			'settings.routing.wizard.ruleType' => 'Kural türü',
			'settings.routing.wizard.movesHere.bypass' => 'VPN dışında listesinde var, buraya taşınır',
			'settings.routing.wizard.movesHere.through' => 'VPN üzerinden listesinde var, buraya taşınır',
			'settings.routing.wizard.movesHere.block' => 'Engelle listesinde var, buraya taşınır',
			'settings.routing.wizard.country.de' => 'Almanya',
			'settings.routing.wizard.country.ru' => 'Rusya',
			'settings.routing.wizard.country.cn' => 'Çin',
			'settings.routing.wizard.country.ir' => 'İran',
			'settings.routing.wizard.country.tr' => 'Türkiye',
			'settings.routing.wizard.country.by' => 'Belarus',
			'settings.routing.wizard.country.kz' => 'Kazakistan',
			'settings.routing.wizard.country.uz' => 'Özbekistan',
			'settings.routing.wizard.country.tm' => 'Türkmenistan',
			'settings.routing.wizard.country.ae' => 'BAE',
			'settings.routing.wizard.country.sa' => 'Suudi Arabistan',
			'settings.routing.wizard.country.pk' => 'Pakistan',
			'settings.routing.wizard.country.eg' => 'Mısır',
			'settings.routing.wizard.country.vn' => 'Vietnam',
			'settings.routing.wizard.country.mm' => 'Myanmar',
			'settings.routing.form.type' => 'Tür',
			'settings.routing.form.value' => 'Değer',
			'settings.routing.form.action' => 'Eylem',
			'settings.routing.form.editTitle' => 'Kuralı düzenle',
			'settings.routing.selected' => ({required Object count}) => '${count} seçili',
			'settings.routing.filter.all' => 'Tümü',
			'settings.routing.filter.errors' => 'Hatalar',
			'settings.routing.filter.unsupported' => 'Desteklenmeyen',
			'settings.dns.title' => 'DNS',
			'settings.dns.allowProviders.title' => 'Sağlayıcıların kendi ayarlarını kullanmasına izin ver',
			'settings.dns.allowProviders.description' => 'Sağlayıcının kurallarını doğru yapılandırdığından emin olun. Yanlış ayarlar DNS sızıntılarına yol açabilir.',
			'settings.dns.userRules' => 'Kullanıcı kuralları',
			'settings.dns.fakeIp.title' => 'FakeIp\'i etkinleştir',
			'settings.dns.fakeIp.description' => 'Devre dışı bırakıldığında Yönlendirme Denetleyicisi alan adlarını gösteremez',
			'settings.dns.domainStrategy.label' => 'Alan Adı Stratejisi',
			'settings.dns.domainStrategy.engineNote' => 'Yalnızca Xray-Core motoru',
			'settings.dns.domainStrategy.warning' => 'IpIfNonMatch ve IpOnDemand DNS sızıntılarına yol açabilir',
			'settings.dns.domainStrategy.asis' => 'AsIs',
			'settings.dns.domainStrategy.ifNonMatch' => 'IpIfNonMatch',
			'settings.dns.domainStrategy.onDemand' => 'IpOnDemand',
			'settings.dns.servers.label' => 'VPN üzerinden geçen trafik için DNS',
			'settings.dns.directServers.label' => 'VPN\'i atlayan trafik için DNS',
			'settings.dns.hosts.label' => 'Özel DNS kayıtları',
			'settings.dns.hosts.invalid' => 'Özel DNS kayıtları, her alan adını bir veya daha fazla IP adresine eşleyen geçerli bir JSON nesnesi olmalıdır',
			'settings.dns.serverPlaceholder' => '1.1.1.1',
			'settings.dns.serverFormats' => 'Desteklenen biçimler: ip (bağlantı noktası isteğe bağlı), https://, quic://, tls://, tcp://',
			'settings.dns.dotNote' => 'DoT (tls://) - yalnızca mihomo motoruyla çalışır',
			'settings.dns.providerRules' => 'Sağlayıcı kuralları',
			'settings.dns.providerRule' => 'Sağlayıcı kuralı',
			'settings.dns.notSet' => 'Ayarlanmadı',
			'settings.disableIpv6.title' => 'IPv6\'yı devre dışı bırak',
			'settings.disableIpv6.description' => 'IPv6 sızıntılarını önler',
			'settings.disableUdp.title' => 'UDP\'yi devre dışı bırak',
			'settings.disableUdp.warning' => 'QUIC, DoH ve WebRTC\'yi bozar',
			'settings.tlsFingerprint.title' => 'TLS parmak izi',
			'settings.tlsFingerprint.description' => 'Her sunucunun belirlediğini değiştirir',
			'settings.tlsFingerprint.awg' => 'AmneziaWG tarafından kullanılmaz',
			'settings.tlsFingerprint.fromServer' => 'Sunucudan',
			'settings.comingSoon' => 'Henüz kullanılamıyor',
			'settings.tab.general' => 'Genel',
			'settings.tab.connection' => 'Bağlantı',
			'settings.tab.about' => 'Hakkında',
			'settings.aboutSection' => 'Hakkında',
			'settings.mode.title' => 'Mod',
			'settings.mode.standard' => 'Standart',
			'settings.mode.advanced' => 'Gelişmiş',
			'settings.engine.title' => 'Motor',
			'settings.engine.auto' => 'OTOMATİK',
			'settings.engine.unavailable' => 'Bu derlemede yok',
			'settings.mimic.title' => 'Uygulama olarak gizle',
			'settings.mimic.description' => 'Uygulamanın adını ve simgesini değiştirir',
			'settings.updates.title' => 'Güncellemeleri indir',
			'settings.updates.description' => 'Abonelikler ve geo dosyaları',
			'settings.updates.direct' => 'Doğrudan',
			'settings.updates.proxy' => 'Kendi proxy\'m üzerinden',
			'settings.updates.server' => 'Bir sunucu üzerinden',
			'settings.updates.providerReset' => ({required Object provider}) => 'Güncellemeler artık ${provider} Otomatik üzerinden gidiyor',
			'settings.updates.ownReset' => 'Güncellemeler artık doğrudan gidiyor',
			'settings.backgroundWifiOnly' => 'Arka plan indirmeleri yalnızca Wi-Fi\'de',
			'settings.about.version' => ({required Object version}) => 'sürüm ${version}',
			'settings.about.versionUnknown' => 'sürüm —',
			'settings.about.copied' => 'Kopyalandı',
			'settings.about.support' => 'Destek',
			'settings.about.collectDiagnostics' => 'Tanılama topla',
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
			'accessibility.add' => 'Yapılandırma ekle',
			'accessibility.scanQr' => 'QR kodunu tara',
			'accessibility.notifications' => 'Bildirimler',
			'accessibility.back' => 'Geri',
			'accessibility.close' => 'Kapat',
			'accessibility.paste' => 'Yapıştır',
			'accessibility.update' => 'Güncelle',
			'accessibility.copy' => 'Kopyala',
			'accessibility.share' => 'Paylaş',
			'accessibility.showAddress' => 'Adresi göster',
			'accessibility.hideAddress' => 'Adresi gizle',
			'accessibility.moreOptions' => 'Diğer seçenekler',
			'accessibility.removeServer' => 'Sunucuyu kaldır',
			'notification.title' => 'Glitch VPN',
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
			'notificationCentre.title' => 'Bildirimler',
			'notificationCentre.empty' => 'Bildirim yok',
			'notificationCentre.time.now' => 'Az önce',
			'notificationCentre.time.minutes' => ({required Object n}) => '${n} dk önce',
			'notificationCentre.time.hours' => ({required Object n}) => '${n} sa önce',
			'notificationCentre.time.days' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${n} gün önce', ), 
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
			'linkConfirm.row.security' => 'Güvenlik',
			'linkConfirm.row.sni' => 'SNI',
			'linkConfirm.row.path' => 'Yol',
			'subscriptionMove.title' => 'Yeni abonelik adresi',
			'subscriptionMove.row.current' => 'Mevcut',
			'subscriptionMove.row.proposed' => 'Yeni',
			'subscriptionMove.move' => 'Taşı',
			'subscriptionMove.keep' => 'Mevcut adresi koru',
			_ => null,
		} ?? switch (path) {
			'subscriptionMove.refused' => 'Yerel adrese taşınamaz',
			'subscriptionMove.insecureOffer' => 'güvensiz bir http bağlantısı üzerinden sunuldu',
			_ => null,
		};
	}
}
