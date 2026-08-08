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
	@override late final _Translations$connect$tr connect = _Translations$connect$tr._(_root);
	@override late final _Translations$connectFailure$tr connectFailure = _Translations$connectFailure$tr._(_root);
	@override late final _Translations$connectionInfo$tr connectionInfo = _Translations$connectionInfo$tr._(_root);
	@override late final _Translations$home$tr home = _Translations$home$tr._(_root);
	@override late final _Translations$addConfig$tr addConfig = _Translations$addConfig$tr._(_root);
	@override late final _Translations$configImport$tr configImport = _Translations$configImport$tr._(_root);
	@override late final _Translations$storeFailure$tr storeFailure = _Translations$storeFailure$tr._(_root);
	@override late final _Translations$providerGroup$tr providerGroup = _Translations$providerGroup$tr._(_root);
	@override late final _Translations$subscription$tr subscription = _Translations$subscription$tr._(_root);
	@override late final _Translations$url$tr url = _Translations$url$tr._(_root);
	@override late final _Translations$geo$tr geo = _Translations$geo$tr._(_root);
	@override late final _Translations$routingRules$tr routingRules = _Translations$routingRules$tr._(_root);
	@override late final _Translations$balancer$tr balancer = _Translations$balancer$tr._(_root);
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
	@override String get ipv4 => 'IPv4:';
	@override String get ipv6 => 'IPv6:';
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
	@override String get noServers => 'Kayıtlı sunucu yok';
	@override String get addConfiguration => 'Yapılandırma ekle';
	@override String get delete => 'Sil';
	@override String get rename => 'Yeniden adlandır';
	@override late final _Translations$home$deleteServer$tr deleteServer = _Translations$home$deleteServer$tr._(_root);
}

// Path: addConfig
class _Translations$addConfig$tr extends Translations$addConfig$en {
	_Translations$addConfig$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Yapılandırma ekle';
	@override String get subtitle => 'Bir VPN sunucu yapılandırması veya abonelik:';
	@override String get hint => 'Desteklenen bağlantılar ve biçimleri belgelerde';
	@override String get placeholder => 'vless:// ...\nhysteria2:// ...\nawg:// ...\n\nveya bir AmneziaWG INI\n\n[Interface]\n...';
	@override String get submit => 'Ekle';
	@override String get qrPrompt => 'Kamerayı QR koda doğrultun';
	@override String added({required Object count}) => '${count} eklendi';
	@override String duplicates({required Object count}) => '${count} zaten grupta';
	@override String rejected({required Object count}) => '${count} okunamadı';
	@override String unstored({required Object count}) => '${count} kaydedilemedi';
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
	@override String serverManaged({required Object name}) => '"${name}" içindeki sunucular her güncellemede yeniden yazılır';
	@override String serverConnected({required Object name}) => 'Şu anda "${name}" üzerinden bağlısınız — silmek için bağlantıyı kesin';
	@override String groupConnected({required Object name}) => 'Şu anda "${name}" içindeki bir sunucu üzerinden bağlısınız — grubu silmek için bağlantıyı kesin';
	@override String serverGroupMissing({required Object name}) => '"${name}" geri getirilemiyor — ait olduğu grup artık yok';
	@override String serverAlreadyInGroup({required Object name}) => '"${name}" geri getirilemiyor — aynı bağlantı grupta yeniden var';
}

// Path: subscription
class _Translations$subscription$tr extends Translations$subscription$en {
	_Translations$subscription$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get urlInvalid => 'Bu bir abonelik adresi değil';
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
	@override String get title => 'Dengeleyici stratejisi';
	@override String get kDefault => 'Varsayılan';
	@override String get leastping => 'En düşük gecikme';
	@override String get random => 'Rastgele';
	@override String get roundrobin => 'Sırayla';
	@override String get urlTest => 'URL testi';
	@override String get fallback => 'Yedek';
	@override String get loadBalance => 'Yük dengeleme';
	@override String get loadBalanceHash => 'Yük dengeleme (hash)';
}

// Path: connectionInfo.address
class _Translations$connectionInfo$address$tr extends Translations$connectionInfo$address$en {
	_Translations$connectionInfo$address$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get pending => 'Henüz bildirilmedi';
	@override String get unsupported => 'Bu motorda kullanılamıyor';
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

// Path: home.deleteServer
class _Translations$home$deleteServer$tr extends Translations$home$deleteServer$en {
	_Translations$home$deleteServer$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sunucu siliniyor';
	@override String countdown({required num n, required Object name}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: '${name} sunucusu ${n} saniye içinde silinecek',
	);
	@override String get undo => 'Geri al';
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
			'connectionInfo.ipv4' => 'IPv4:',
			'connectionInfo.ipv6' => 'IPv6:',
			'connectionInfo.address.pending' => 'Henüz bildirilmedi',
			'connectionInfo.address.unsupported' => 'Bu motorda kullanılamıyor',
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
			'home.noServers' => 'Kayıtlı sunucu yok',
			'home.addConfiguration' => 'Yapılandırma ekle',
			'home.delete' => 'Sil',
			'home.rename' => 'Yeniden adlandır',
			'home.deleteServer.title' => 'Sunucu siliniyor',
			'home.deleteServer.countdown' => ({required num n, required Object name}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${name} sunucusu ${n} saniye içinde silinecek', ), 
			'home.deleteServer.undo' => 'Geri al',
			'addConfig.title' => 'Yapılandırma ekle',
			'addConfig.subtitle' => 'Bir VPN sunucu yapılandırması veya abonelik:',
			'addConfig.hint' => 'Desteklenen bağlantılar ve biçimleri belgelerde',
			'addConfig.placeholder' => 'vless:// ...\nhysteria2:// ...\nawg:// ...\n\nveya bir AmneziaWG INI\n\n[Interface]\n...',
			'addConfig.submit' => 'Ekle',
			'addConfig.qrPrompt' => 'Kamerayı QR koda doğrultun',
			'addConfig.added' => ({required Object count}) => '${count} eklendi',
			'addConfig.duplicates' => ({required Object count}) => '${count} zaten grupta',
			'addConfig.rejected' => ({required Object count}) => '${count} okunamadı',
			'addConfig.unstored' => ({required Object count}) => '${count} kaydedilemedi',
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
			'providerGroup.serverManaged' => ({required Object name}) => '"${name}" içindeki sunucular her güncellemede yeniden yazılır',
			'providerGroup.serverConnected' => ({required Object name}) => 'Şu anda "${name}" üzerinden bağlısınız — silmek için bağlantıyı kesin',
			'providerGroup.groupConnected' => ({required Object name}) => 'Şu anda "${name}" içindeki bir sunucu üzerinden bağlısınız — grubu silmek için bağlantıyı kesin',
			'providerGroup.serverGroupMissing' => ({required Object name}) => '"${name}" geri getirilemiyor — ait olduğu grup artık yok',
			'providerGroup.serverAlreadyInGroup' => ({required Object name}) => '"${name}" geri getirilemiyor — aynı bağlantı grupta yeniden var',
			'subscription.urlInvalid' => 'Bu bir abonelik adresi değil',
			'url.schemeUnsupported' => 'Yalnızca http ve https adresleri desteklenir',
			'geo.sourceMissing' => 'Bu geo veritabanı artık yok',
			'routingRules.groupMissing' => 'Bu kural grubu artık yok',
			'routingRules.groupManaged' => ({required Object name}) => '"${name}" kuralları her güncellemede değiştirilir',
			'routingRules.ruleMissing' => 'Bu kural artık yok',
			'routingRules.valueEmpty' => 'Değer boş olamaz',
			'routingRules.appCannotReject' => 'Uygulama kuralı trafiği yönlendirir, engelleyemez',
			'routingRules.entryInvalid' => ({required Object value}) => '"${value}" bu uygulamanın uygulayabileceği bir kural değil',
			'balancer.title' => 'Dengeleyici stratejisi',
			'balancer.kDefault' => 'Varsayılan',
			'balancer.leastping' => 'En düşük gecikme',
			'balancer.random' => 'Rastgele',
			'balancer.roundrobin' => 'Sırayla',
			'balancer.urlTest' => 'URL testi',
			'balancer.fallback' => 'Yedek',
			'balancer.loadBalance' => 'Yük dengeleme',
			'balancer.loadBalanceHash' => 'Yük dengeleme (hash)',
			_ => null,
		};
	}
}
