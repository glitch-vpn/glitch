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
class TranslationsZh extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsZh({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.zh,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <zh>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final TranslationsZh _root = this; // ignore: unused_field

	@override 
	TranslationsZh $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsZh(meta: meta ?? this.$meta);

	// Translations
	@override String get appName => 'Glitch';
	@override late final _Translations$navigation$zh navigation = _Translations$navigation$zh._(_root);
	@override late final _Translations$common$zh common = _Translations$common$zh._(_root);
	@override late final _Translations$connect$zh connect = _Translations$connect$zh._(_root);
	@override late final _Translations$connectFailure$zh connectFailure = _Translations$connectFailure$zh._(_root);
	@override late final _Translations$connectionInfo$zh connectionInfo = _Translations$connectionInfo$zh._(_root);
	@override late final _Translations$logs$zh logs = _Translations$logs$zh._(_root);
	@override late final _Translations$inspector$zh inspector = _Translations$inspector$zh._(_root);
	@override late final _Translations$stream$zh stream = _Translations$stream$zh._(_root);
	@override late final _Translations$shareSheet$zh shareSheet = _Translations$shareSheet$zh._(_root);
	@override late final _Translations$record$zh record = _Translations$record$zh._(_root);
	@override late final _Translations$home$zh home = _Translations$home$zh._(_root);
	@override late final _Translations$addConfig$zh addConfig = _Translations$addConfig$zh._(_root);
	@override late final _Translations$editConfig$zh editConfig = _Translations$editConfig$zh._(_root);
	@override late final _Translations$configImport$zh configImport = _Translations$configImport$zh._(_root);
	@override late final _Translations$storeFailure$zh storeFailure = _Translations$storeFailure$zh._(_root);
	@override late final _Translations$providerGroup$zh providerGroup = _Translations$providerGroup$zh._(_root);
	@override late final _Translations$subscription$zh subscription = _Translations$subscription$zh._(_root);
	@override late final _Translations$serverSelection$zh serverSelection = _Translations$serverSelection$zh._(_root);
	@override late final _Translations$ping$zh ping = _Translations$ping$zh._(_root);
	@override late final _Translations$statusBar$zh statusBar = _Translations$statusBar$zh._(_root);
	@override late final _Translations$duration$zh duration = _Translations$duration$zh._(_root);
	@override late final _Translations$url$zh url = _Translations$url$zh._(_root);
	@override late final _Translations$geo$zh geo = _Translations$geo$zh._(_root);
	@override late final _Translations$routingRules$zh routingRules = _Translations$routingRules$zh._(_root);
	@override late final _Translations$balancer$zh balancer = _Translations$balancer$zh._(_root);
	@override late final _Translations$settings$zh settings = _Translations$settings$zh._(_root);
	@override late final _Translations$routingImport$zh routingImport = _Translations$routingImport$zh._(_root);
	@override late final _Translations$routingLink$zh routingLink = _Translations$routingLink$zh._(_root);
	@override late final _Translations$diagnostics$zh diagnostics = _Translations$diagnostics$zh._(_root);
	@override late final _Translations$accessibility$zh accessibility = _Translations$accessibility$zh._(_root);
	@override late final _Translations$tray$zh tray = _Translations$tray$zh._(_root);
	@override late final _Translations$notification$zh notification = _Translations$notification$zh._(_root);
	@override late final _Translations$notificationCentre$zh notificationCentre = _Translations$notificationCentre$zh._(_root);
	@override late final _Translations$subscriptionDetails$zh subscriptionDetails = _Translations$subscriptionDetails$zh._(_root);
	@override late final _Translations$linkConfirm$zh linkConfirm = _Translations$linkConfirm$zh._(_root);
	@override late final _Translations$hotspot$zh hotspot = _Translations$hotspot$zh._(_root);
	@override late final _Translations$proxy$zh proxy = _Translations$proxy$zh._(_root);
	@override late final _Translations$deviceLink$zh deviceLink = _Translations$deviceLink$zh._(_root);
	@override late final _Translations$scanner$zh scanner = _Translations$scanner$zh._(_root);
	@override late final _Translations$onboarding$zh onboarding = _Translations$onboarding$zh._(_root);
	@override late final _Translations$vpnConsent$zh vpnConsent = _Translations$vpnConsent$zh._(_root);
	@override late final _Translations$batteryRequest$zh batteryRequest = _Translations$batteryRequest$zh._(_root);
	@override late final _Translations$linkWarning$zh linkWarning = _Translations$linkWarning$zh._(_root);
	@override late final _Translations$appUpdate$zh appUpdate = _Translations$appUpdate$zh._(_root);
}

// Path: navigation
class _Translations$navigation$zh extends Translations$navigation$en {
	_Translations$navigation$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get home => '主页';
	@override String get info => '信息';
	@override String get settings => '设置';
}

// Path: common
class _Translations$common$zh extends Translations$common$en {
	_Translations$common$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get cancel => '取消';
	@override String get add => '添加';
	@override String get edit => '编辑';
	@override String get done => '完成';
	@override String get save => '保存';
	@override String get delete => '删除';
	@override String get undo => '撤销';
	@override String get refresh => '刷新';
	@override String get search => '搜索';
	@override String get fold => '折叠';
	@override String get unfold => '展开';
	@override String get skip => '跳过';
	@override String get next => '下一步';
	@override String get back => '返回';
	@override String get kContinue => '继续';
	@override String get notNow => '以后再说';
	@override String get scanWithPhone => '用手机相机扫描';
	@override String get close => '关闭';
	@override String get show => '显示';
	@override String get noInternet => '无互联网连接';
}

// Path: connect
class _Translations$connect$zh extends Translations$connect$en {
	_Translations$connect$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get connect => '连接';
	@override String get disconnect => '断开';
	@override String get error => '重试';
}

// Path: connectFailure
class _Translations$connectFailure$zh extends Translations$connectFailure$en {
	_Translations$connectFailure$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get nothingSelected => '没有可连接的服务器';
	@override String get permissionDenied => 'VPN 权限被拒绝';
	@override String get selectionNotSaved => '无法保存所选项，下次启动时将丢失';
	@override String get coreConflict => '另一个 VPN 正在运行';
	@override String get tunnelLost => 'VPN 已被系统断开';
	@override String get other => 'VPN 启动失败';
	@override String couldNotSwitch({required Object server}) => '无法切换。仍连接 ${server}。';
	@override String get changeNotApplied => '无法应用更改';
	@override String get switchUnconfirmed => '无法确认是否已切换服务器';
	@override String portInUse({required Object port}) => '端口 ${port} 已被占用';
	@override String get notEnoughStorage => '存储空间不足';
	@override String get systemProxyRefused => 'Windows 拒绝了系统代理';
	@override String get serverNotSupported => '不支持此服务器';
	@override String notSupportedInEngine({required Object engine}) => '${engine} 不支持此服务器';
	@override String get serviceNotRunning => 'VPN 服务未运行';
	@override String get alwaysOnElsewhere => '始终开启的 VPN：其他应用';
	@override String get alwaysOnBlocksProxy => '始终开启的 VPN 会阻止代理';
	@override String get appAlreadyRunning => '${_root.appName} 已在运行';
	@override String get invalidRule => '规则无效';
}

// Path: connectionInfo
class _Translations$connectionInfo$zh extends Translations$connectionInfo$en {
	_Translations$connectionInfo$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '连接信息';
	@override String get provider => '提供商';
	@override String get serverName => '服务器名称';
	@override String get country => '国家/地区';
	@override String get protocol => '协议';
	@override String get ipv4 => 'IPv4';
	@override String get ipv6 => 'IPv6';
	@override late final _Translations$connectionInfo$address$zh address = _Translations$connectionInfo$address$zh._(_root);
	@override String get downloaded => '已下载';
	@override String get uploaded => '已上传';
	@override String get duration => '时长';
	@override String get notSelected => '未选择服务器';
	@override late final _Translations$connectionInfo$live$zh live = _Translations$connectionInfo$live$zh._(_root);
	@override late final _Translations$connectionInfo$state$zh state = _Translations$connectionInfo$state$zh._(_root);
}

// Path: logs
class _Translations$logs$zh extends Translations$logs$en {
	_Translations$logs$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '日志';
	@override String get level => '日志级别';
	@override String get levelHead => '级别';
	@override late final _Translations$logs$levels$zh levels = _Translations$logs$levels$zh._(_root);
	@override String get search => '搜索日志';
}

// Path: inspector
class _Translations$inspector$zh extends Translations$inspector$en {
	_Translations$inspector$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '路由检查器';
	@override String get search => '搜索主机';
	@override String get networkHead => '网络';
	@override String get hostHead => '主机';
	@override String get startRecording => '开始记录';
	@override String get stopRecording => '停止';
	@override String timeLeft({required Object time}) => '剩余 ${time}';
	@override String get nothingRecorded => '无记录';
	@override String get noRoutes => '无路由';
	@override String get routes => '路由';
	@override String routeCount({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '${count} 条路由',
	);
}

// Path: stream
class _Translations$stream$zh extends Translations$stream$en {
	_Translations$stream$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get pause => '暂停';
	@override String get resume => '继续';
	@override String get clear => '清除';
}

// Path: shareSheet
class _Translations$shareSheet$zh extends Translations$shareSheet$en {
	_Translations$shareSheet$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get hideAppNames => '隐藏应用名称';
	@override String get copy => '复制';
}

// Path: record
class _Translations$record$zh extends Translations$record$en {
	_Translations$record$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get time => '时间';
	@override String get level => '级别';
	@override String get component => '组件';
	@override String get message => '消息';
	@override String get network => '网络';
	@override String get source => '来源';
	@override String get inbound => '入站';
	@override String get outbound => '出站';
	@override String get rule => '规则';
	@override String get port => '端口';
	@override String get engine => '引擎';
	@override String get copyJson => '复制 JSON';
	@override String notReported({required Object engine}) => '${engine} 未提供';
}

// Path: home
class _Translations$home$zh extends Translations$home$en {
	_Translations$home$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override late final _Translations$home$exit$zh exit = _Translations$home$exit$zh._(_root);
	@override String get balancer => '负载均衡';
	@override String updated({required Object date}) => '更新于：${date}';
	@override late final _Translations$home$empty$zh empty = _Translations$home$empty$zh._(_root);
	@override String get delete => '删除';
	@override late final _Translations$home$confirmDelete$zh confirmDelete = _Translations$home$confirmDelete$zh._(_root);
	@override String get rename => '重命名';
	@override late final _Translations$home$deleteServer$zh deleteServer = _Translations$home$deleteServer$zh._(_root);
	@override late final _Translations$home$status$zh status = _Translations$home$status$zh._(_root);
	@override String get killSwitchHolds => '断网保护已阻止联网';
	@override late final _Translations$home$action$zh action = _Translations$home$action$zh._(_root);
}

// Path: addConfig
class _Translations$addConfig$zh extends Translations$addConfig$en {
	_Translations$addConfig$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '添加配置';
	@override String get titleShort => '添加配置';
	@override String get submit => '添加';
	@override String added({required Object count}) => '已添加 ${count} 个';
	@override String duplicates({required Object count}) => '已在分组中 ${count} 个';
	@override String rejected({required Object count}) => '${count} 个无法解析';
	@override String unstored({required Object count}) => '${count} 个无法保存';
	@override String get unsupportedFormat => '不支持的格式';
	@override String rejectedEntry({required Object entry, required Object reason}) => '${entry}：${reason}';
	@override String get addedTitle => '订阅已添加';
	@override String get fieldPlaceholder => '粘贴配置或订阅链接';
	@override String get tvReceiveFromPhone => '从手机或电脑接收';
	@override String get tvReceiveTitle => '从其他设备接收';
	@override String get tvTypeLink => '输入链接';
	@override String get tvImportFromFile => '从文件导入';
	@override String get tvFileUnreadable => '无法读取该文件';
	@override String get tvFieldPlaceholder => '配置或订阅链接';
	@override String get insecureLink => '不安全的 http 链接';
	@override String get localLink => '指向本地地址的链接';
	@override String get fetching => '正在获取服务器…';
	@override String get subscriptionKind => '订阅';
	@override String get valid => '有效';
	@override String get done => '完成';
	@override late final _Translations$addConfig$camera$zh camera = _Translations$addConfig$camera$zh._(_root);
	@override late final _Translations$addConfig$formats$zh formats = _Translations$addConfig$formats$zh._(_root);
	@override late final _Translations$addConfig$facts$zh facts = _Translations$addConfig$facts$zh._(_root);
	@override late final _Translations$addConfig$failure$zh failure = _Translations$addConfig$failure$zh._(_root);
	@override late final _Translations$addConfig$exit$zh exit = _Translations$addConfig$exit$zh._(_root);
	@override String appLinks({required Object app}) => '不支持 ${app} 链接';
	@override String get oneLinkOnly => '只能输入一个链接';
	@override String get noLinkOrConfig => '未找到链接或配置';
}

// Path: editConfig
class _Translations$editConfig$zh extends Translations$editConfig$en {
	_Translations$editConfig$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '编辑配置';
	@override String severalServers({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '找到 ${n} 个服务器，请只保留一个',
	);
	@override String get duplicate => '已在“${_root.serverSelection.myOwnServers}”中';
	@override late final _Translations$editConfig$discard$zh discard = _Translations$editConfig$discard$zh._(_root);
}

// Path: configImport
class _Translations$configImport$zh extends Translations$configImport$en {
	_Translations$configImport$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get openLosesInput => '打开链接？已输入的内容将丢失';
	@override String get openStopsDiagnostics => '打开链接？诊断将停止';
	@override String get openDropsPrevious => '打开链接？上一个链接将不会添加';
	@override String get openEndsTvLink => '打开链接？与电视的连接将断开';
	@override String get openLosesReport => '打开链接？报告将丢失';
	@override String get openLosesReceived => '打开链接？收到的配置将丢失';
	@override String get fullAccessAmneziaKey => '具有完全访问权限的 AmneziaVPN 密钥';
	@override String unsupportedScheme({required Object scheme}) => '不支持的协议“${scheme}”';
	@override String get notAConfigLink => '这不是配置链接';
	@override String get malformedLink => '无法解析该链接';
	@override String get missingEndpoint => '该链接没有服务器地址';
}

// Path: storeFailure
class _Translations$storeFailure$zh extends Translations$storeFailure$en {
	_Translations$storeFailure$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '无法加载已保存的服务器';
	@override String get keyUnavailable => '系统密钥链无响应';
	@override String get unavailableHere => '无法在此设备上访问已保存的数据';
	@override String get startOver => '重新开始';
	@override String get windowsPassword => '如果 Windows 密码已被重置，改回原密码后或许可以恢复访问。';
	@override String get confirm => '要重新开始吗？';
	@override String get loss => '此设备上的所有 ${_root.appName} 数据都将被删除，包括订阅、服务器、规则和设置。';
	@override String get deleteData => '删除数据';
	@override String get unreadable => '无法打开本地数据库。';
	@override String get notSaved => '无法写入本地数据库，此更改未保存。';
	@override String get retry => '重试';
}

// Path: providerGroup
class _Translations$providerGroup$zh extends Translations$providerGroup$en {
	_Translations$providerGroup$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String permanent({required Object name}) => '无法删除“${name}”';
	@override String get nameEmpty => '名称不能为空';
	@override String get missing => '该分组已不存在';
	@override String get serverNameEmpty => '名称不能为空';
	@override String get serverMissing => '该服务器已不存在';
	@override String serverManaged({required Object name}) => '服务器由“${name}”管理';
	@override String serverConnected({required Object name}) => '当前正通过“${name}”连接，断开连接后即可删除';
	@override String groupConnected({required Object name}) => '当前正通过“${name}”中的服务器连接，断开连接后即可删除该分组';
	@override String serverGroupMissing({required Object name}) => '“${name}”无法恢复，它所属的分组已不存在';
	@override String serverAlreadyInGroup({required Object name}) => '“${name}”无法恢复，相同的链接已再次存在于该分组中';
}

// Path: subscription
class _Translations$subscription$zh extends Translations$subscription$en {
	_Translations$subscription$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get updating => '正在更新…';
	@override String get urlInvalid => '这不是订阅地址';
	@override String limit({required Object value}) => '限额：${value}';
	@override String limitReached({required Object value}) => '限额（已用尽）：${value}';
	@override String expires({required Object date}) => '到期：${date}';
	@override String get expired => '已到期';
	@override String get insecure => '警告：提供商使用不安全的连接（http）';
	@override String get paymentRequired => '需要付款。请联系提供商';
	@override String get updateFailed => '更新失败，将重试';
	@override String get updateRejected => '提供商拒绝了此次更新';
	@override late final _Translations$subscription$expiresIn$zh expiresIn = _Translations$subscription$expiresIn$zh._(_root);
	@override String refill({required Object date}) => '${date} 重置';
	@override String resetsOn({required Object date}) => '重置于：${date}';
	@override String updatedAt({required Object date}) => '更新于 ${date}';
	@override String get geoFilesNotDownloaded => '尚未下载';
	@override late final _Translations$subscription$noServers$zh noServers = _Translations$subscription$noServers$zh._(_root);
	@override late final _Translations$subscription$bypassKillSwitch$zh bypassKillSwitch = _Translations$subscription$bypassKillSwitch$zh._(_root);
	@override String triedAtNext({required Object time, required Object next}) => '上次尝试 ${time}，下次 ${next}';
	@override String triedAt({required Object time}) => '上次尝试 ${time}';
	@override String get pasteLink => '粘贴链接';
}

// Path: serverSelection
class _Translations$serverSelection$zh extends Translations$serverSelection$en {
	_Translations$serverSelection$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get favourites => '收藏';
	@override String get noResults => '未找到服务器';
	@override late final _Translations$serverSelection$serverMenu$zh serverMenu = _Translations$serverSelection$serverMenu$zh._(_root);
	@override String get update => '更新';
	@override String get myOwnServers => '我的服务器';
	@override String get chooseProvider => '选择提供商';
	@override late final _Translations$serverSelection$search$zh search = _Translations$serverSelection$search$zh._(_root);
	@override late final _Translations$serverSelection$auto$zh auto = _Translations$serverSelection$auto$zh._(_root);
	@override late final _Translations$serverSelection$meta$zh meta = _Translations$serverSelection$meta$zh._(_root);
	@override String serverCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '${n} 个服务器',
	);
	@override String get pingAll => '全部测试延迟';
	@override String get stop => '停止';
	@override String stopPing({required Object measured, required Object total}) => '停止测试延迟，${measured}/${total}';
	@override String get updateAll => '全部更新';
	@override String updateAllFailed({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '${n} 个订阅更新失败',
	);
	@override late final _Translations$serverSelection$summary$zh summary = _Translations$serverSelection$summary$zh._(_root);
	@override String get account => '账户';
	@override String get renew => '续订';
	@override String get support => '支持';
	@override String get details => '详情';
	@override String get share => '分享';
	@override late final _Translations$serverSelection$shareRows$zh shareRows = _Translations$serverSelection$shareRows$zh._(_root);
	@override String get change => '更改';
	@override String get unencrypted => '未加密';
	@override String get tlsUnverified => 'TLS 未验证';
	@override late final _Translations$serverSelection$table$zh table = _Translations$serverSelection$table$zh._(_root);
}

// Path: ping
class _Translations$ping$zh extends Translations$ping$en {
	_Translations$ping$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get unit => 'ms';
	@override String get unavailable => '无';
}

// Path: statusBar
class _Translations$statusBar$zh extends Translations$statusBar$en {
	_Translations$statusBar$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get subscriptions => '订阅';
	@override String get none => '暂无';
	@override String get manageAll => '全部管理';
	@override String more({required Object n}) => '还有 ${n} 个';
	@override String get nothingRunningLow => '没有即将用尽的';
}

// Path: duration
class _Translations$duration$zh extends Translations$duration$en {
	_Translations$duration$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get hours => '时';
}

// Path: url
class _Translations$url$zh extends Translations$url$en {
	_Translations$url$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get schemeUnsupported => '仅支持 http 和 https 地址';
}

// Path: geo
class _Translations$geo$zh extends Translations$geo$en {
	_Translations$geo$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get sourceMissing => '该 geo 数据库已不存在';
	@override String get prepFailed => '无法准备 geo 数据库';
	@override String get filesDamaged => 'Geo 文件已损坏';
	@override String get sitesBypassVpn => '部分流量绕过 VPN';
	@override String get sitesBypassProxy => '部分流量绕过代理';
	@override late final _Translations$geo$refresh$zh refresh = _Translations$geo$refresh$zh._(_root);
}

// Path: routingRules
class _Translations$routingRules$zh extends Translations$routingRules$en {
	_Translations$routingRules$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get groupMissing => '该分组已不存在';
	@override String groupManaged({required Object name}) => '“${name}”的规则会在每次更新时被替换';
	@override String get ruleMissing => '该规则已不存在';
	@override String get valueEmpty => '值不能为空';
	@override String get appCannotReject => '应用规则只能分流流量，不能拦截';
	@override String entryInvalid({required Object value}) => '“${value}”不是本应用可以使用的规则';
}

// Path: balancer
class _Translations$balancer$zh extends Translations$balancer$en {
	_Translations$balancer$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get xrayTitle => 'Xray 负载均衡';
	@override String get mihomoTitle => 'Mihomo 负载均衡';
	@override String get kDefault => '默认';
	@override String get leastping => '最低延迟';
	@override String get random => '随机';
	@override String get roundrobin => '轮询';
	@override String get urlTest => 'URL 测试';
	@override String get fallback => '故障转移';
	@override String get loadBalance => '负载均衡';
	@override String get loadBalanceHash => '负载均衡（哈希）';
}

// Path: settings
class _Translations$settings$zh extends Translations$settings$en {
	_Translations$settings$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '设置';
	@override String get interfaceSection => '界面';
	@override String get connectionSection => '连接';
	@override String get announcementsSection => '公告';
	@override late final _Translations$settings$reduceMotion$zh reduceMotion = _Translations$settings$reduceMotion$zh._(_root);
	@override String get minimizeToTrayOnClose => '关闭时最小化到托盘';
	@override String get launchAtSignIn => '登录时启动';
	@override late final _Translations$settings$homeStyle$zh homeStyle = _Translations$settings$homeStyle$zh._(_root);
	@override late final _Translations$settings$connectButton$zh connectButton = _Translations$settings$connectButton$zh._(_root);
	@override late final _Translations$settings$advancedSettings$zh advancedSettings = _Translations$settings$advancedSettings$zh._(_root);
	@override late final _Translations$settings$language$zh language = _Translations$settings$language$zh._(_root);
	@override late final _Translations$settings$theme$zh theme = _Translations$settings$theme$zh._(_root);
	@override late final _Translations$settings$scale$zh scale = _Translations$settings$scale$zh._(_root);
	@override late final _Translations$settings$hwid$zh hwid = _Translations$settings$hwid$zh._(_root);
	@override late final _Translations$settings$routing$zh routing = _Translations$settings$routing$zh._(_root);
	@override late final _Translations$settings$dns$zh dns = _Translations$settings$dns$zh._(_root);
	@override late final _Translations$settings$disableIpv6$zh disableIpv6 = _Translations$settings$disableIpv6$zh._(_root);
	@override late final _Translations$settings$disableUdp$zh disableUdp = _Translations$settings$disableUdp$zh._(_root);
	@override late final _Translations$settings$tlsFingerprint$zh tlsFingerprint = _Translations$settings$tlsFingerprint$zh._(_root);
	@override late final _Translations$settings$pingAddress$zh pingAddress = _Translations$settings$pingAddress$zh._(_root);
	@override String get connectOnLaunch => '启动时连接';
	@override late final _Translations$settings$autostart$zh autostart = _Translations$settings$autostart$zh._(_root);
	@override late final _Translations$settings$tab$zh tab = _Translations$settings$tab$zh._(_root);
	@override String get aboutSection => '关于';
	@override late final _Translations$settings$engine$zh engine = _Translations$settings$engine$zh._(_root);
	@override late final _Translations$settings$mimic$zh mimic = _Translations$settings$mimic$zh._(_root);
	@override late final _Translations$settings$updates$zh updates = _Translations$settings$updates$zh._(_root);
	@override String get backgroundWifiOnly => '仅在 Wi-Fi 下后台下载';
	@override late final _Translations$settings$about$zh about = _Translations$settings$about$zh._(_root);
	@override late final _Translations$settings$killSwitch$zh killSwitch = _Translations$settings$killSwitch$zh._(_root);
	@override late final _Translations$settings$notifications$zh notifications = _Translations$settings$notifications$zh._(_root);
}

// Path: routingImport
class _Translations$routingImport$zh extends Translations$routingImport$en {
	_Translations$routingImport$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '导入路由配置';
	@override String get name => '名称';
	@override String get rules => '规则';
	@override String get dnsThroughVpn => '通过 VPN 的 DNS';
	@override String get dnsBypassVpn => '绕过 VPN 的 DNS';
	@override String get nameTaken => '已存在同名分组';
	@override String outsideVpn({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '${n} 条规则会让流量绕过 VPN',
	);
}

// Path: routingLink
class _Translations$routingLink$zh extends Translations$routingLink$en {
	_Translations$routingLink$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override late final _Translations$routingLink$refused$zh refused = _Translations$routingLink$refused$zh._(_root);
}

// Path: diagnostics
class _Translations$diagnostics$zh extends Translations$diagnostics$en {
	_Translations$diagnostics$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '诊断';
	@override String get reportTitle => '诊断报告';
	@override String get checkAddresses => '检测地址';
	@override String get addAddress => '添加地址';
	@override String get addressRemoved => '地址已移除';
	@override String get run => '运行';
	@override String get stop => '停止';
	@override String get waiting => '等待中';
	@override String get connect => '连接';
	@override String get checks => '检测';
	@override String progress({required num n, required Object done}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '${done} / ${n} 个服务器',
	);
	@override String serversToCheck({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '${n} 个服务器，将检查 ${checked} 个',
	);
	@override String answering({required num n, required Object answering}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '${answering} / ${n} 个服务器有响应',
	);
	@override String stoppedAt({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '已停止：${checked} / ${n} 个服务器',
	);
	@override String get openProviderSupport => '打开提供商支持页';
	@override String get saveFailed => '无法保存报告';
	@override late final _Translations$diagnostics$failure$zh failure = _Translations$diagnostics$failure$zh._(_root);
	@override late final _Translations$diagnostics$discard$zh discard = _Translations$diagnostics$discard$zh._(_root);
}

// Path: accessibility
class _Translations$accessibility$zh extends Translations$accessibility$en {
	_Translations$accessibility$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get addFavourite => '添加到收藏';
	@override String get removeFavourite => '从收藏中移除';
	@override String get pingServer => '测试服务器延迟';
	@override String get add => '添加配置';
	@override String get scanQr => '扫描二维码';
	@override String get notifications => '通知';
	@override String get back => '返回';
	@override String get backToTop => '返回顶部';
	@override String get close => '关闭';
	@override String get minimize => '最小化';
	@override String get paste => '粘贴';
	@override String get update => '更新';
	@override String get copy => '复制';
	@override String get share => '分享';
	@override String get showAddress => '显示地址';
	@override String get hideAddress => '隐藏地址';
	@override String get moreOptions => '更多选项';
	@override String get connect => '连接';
	@override String get disconnect => '断开';
	@override String get cancelConnection => '取消连接';
	@override String get retry => '重试';
	@override String get connecting => '正在连接';
}

// Path: tray
class _Translations$tray$zh extends Translations$tray$en {
	_Translations$tray$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override late final _Translations$tray$status$zh status = _Translations$tray$status$zh._(_root);
	@override String get connect => '连接';
	@override String get disconnect => '断开';
	@override String get showWindow => '显示窗口';
	@override String get quit => '退出 ${_root.appName}';
	@override String tooltip({required Object status}) => '${_root.appName}\n${status}';
	@override late final _Translations$tray$firstClose$zh firstClose = _Translations$tray$firstClose$zh._(_root);
	@override String proxy({required Object address}) => '代理 ${address}';
	@override String systemProxy({required Object address}) => '系统代理 ${address}';
	@override String get signInNeedsAdministrator => 'VPN 未连接。需要管理员权限';
	@override String get signInKillSwitch => '断网保护已阻止联网';
}

// Path: notification
class _Translations$notification$zh extends Translations$notification$en {
	_Translations$notification$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => _root.appName;
	@override String get channel => 'VPN 状态';
	@override String get connecting => '正在连接…';
	@override String get connected => '已连接';
	@override String get disconnecting => '正在断开…';
	@override String get disconnectAction => '断开';
	@override late final _Translations$notification$units$zh units = _Translations$notification$units$zh._(_root);
	@override String get channelUpdates => '应用更新';
	@override String get channelAnnouncements => '公告';
	@override String proxy({required Object address}) => '代理 ${address}';
}

// Path: notificationCentre
class _Translations$notificationCentre$zh extends Translations$notificationCentre$en {
	_Translations$notificationCentre$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '通知';
	@override String get empty => '没有通知';
	@override late final _Translations$notificationCentre$time$zh time = _Translations$notificationCentre$time$zh._(_root);
	@override String get markAllRead => '全部标为已读';
	@override String get settings => '通知设置';
	@override String get clearAll => '全部清除';
	@override String get cleared => '通知已清除';
	@override String get dismiss => '移除';
	@override String get unread => '未读';
	@override late final _Translations$notificationCentre$group$zh group = _Translations$notificationCentre$group$zh._(_root);
	@override late final _Translations$notificationCentre$kind$zh kind = _Translations$notificationCentre$kind$zh._(_root);
	@override String several({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '${n} 条新通知',
	);
	@override String get private => '新通知';
}

// Path: subscriptionDetails
class _Translations$subscriptionDetails$zh extends Translations$subscriptionDetails$en {
	_Translations$subscriptionDetails$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '订阅详情';
	@override late final _Translations$subscriptionDetails$section$zh section = _Translations$subscriptionDetails$section$zh._(_root);
	@override late final _Translations$subscriptionDetails$row$zh row = _Translations$subscriptionDetails$row$zh._(_root);
	@override String get intervalAuto => '自动';
	@override String get fromSettings => '来自设置';
}

// Path: linkConfirm
class _Translations$linkConfirm$zh extends Translations$linkConfirm$en {
	_Translations$linkConfirm$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override late final _Translations$linkConfirm$section$zh section = _Translations$linkConfirm$section$zh._(_root);
	@override late final _Translations$linkConfirm$row$zh row = _Translations$linkConfirm$row$zh._(_root);
}

// Path: hotspot
class _Translations$hotspot$zh extends Translations$hotspot$en {
	_Translations$hotspot$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => 'Wi-Fi 热点';
	@override late final _Translations$hotspot$state$zh state = _Translations$hotspot$state$zh._(_root);
	@override late final _Translations$hotspot$reason$zh reason = _Translations$hotspot$reason$zh._(_root);
	@override late final _Translations$hotspot$unavailable$zh unavailable = _Translations$hotspot$unavailable$zh._(_root);
	@override String get retry => '重试';
	@override String get share => '分享 Wi-Fi';
	@override String get network => 'Wi-Fi 网络';
	@override String get name => '网络名称';
	@override String get password => '密码';
	@override String passwordShort({required Object min}) => '至少 ${min} 个字符';
	@override String passwordLong({required Object max}) => '最多 ${max} 个字符';
	@override String get passwordChars => '仅限拉丁字母、数字和符号';
	@override String blockLimit({required Object max}) => '最多可阻止 ${max} 台设备';
	@override String get band => '频段';
	@override String get bandAuto => '自动';
	@override String get band24 => '2.4 GHz';
	@override String get band5 => '5 GHz';
	@override String get blockWithoutVpn => '无 VPN 时阻止连接';
	@override String get blockLockedByKillSwitch => '断网保护已开启';
	@override String get devices => '设备';
	@override String deviceCount({required Object count, required Object max}) => '${count} / ${max}';
	@override String get noDevices => '没有已连接的设备';
	@override String get unnamedDevice => '未命名设备';
	@override String get block => '阻止';
	@override String get unblock => '取消阻止';
	@override String get blocked => '已阻止';
	@override String get showPassword => '显示密码';
	@override String get hidePassword => '隐藏密码';
	@override String get newPassword => '新密码';
}

// Path: proxy
class _Translations$proxy$zh extends Translations$proxy$en {
	_Translations$proxy$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override late final _Translations$proxy$mode$zh mode = _Translations$proxy$mode$zh._(_root);
	@override String get scope => '未使用代理的应用将直连';
	@override String get auth => '身份验证';
	@override String get noAuth => '无身份验证';
	@override String get login => '用户名';
	@override String get characters => '拉丁字母、数字和 - . _ ~';
	@override late final _Translations$proxy$warning$zh warning = _Translations$proxy$warning$zh._(_root);
	@override late final _Translations$proxy$port$zh port = _Translations$proxy$port$zh._(_root);
	@override late final _Translations$proxy$disableAuth$zh disableAuth = _Translations$proxy$disableAuth$zh._(_root);
	@override String get notRunning => '代理未运行';
	@override String get systemNotRunning => '系统代理未运行';
	@override String get copyAsUrl => '复制为 URL';
}

// Path: deviceLink
class _Translations$deviceLink$zh extends Translations$deviceLink$en {
	_Translations$deviceLink$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get sendToTv => '发送到电视';
	@override String get receiveFromTv => '从电视接收';
	@override String get sendToAnotherDevice => '发送到其他设备';
	@override String get chooseSendToTv => '在另一台设备上的 ${_root.appName} 中选择“发送到电视”，然后输入地址和配对码';
	@override String get chooseReceiveFromTv => '在另一台设备上的 ${_root.appName} 中选择“从电视接收”，然后输入地址和配对码';
	@override String get scanWithCamera => '用手机相机扫描';
	@override String get sameNetwork => '两台设备在同一网络';
	@override String get address => '地址';
	@override String get code => '配对码';
	@override String closesIn({required Object time}) => '${time} 后关闭';
	@override String get codeExpired => '配对码已过期';
	@override String get newCode => '新配对码';
	@override String get send => '发送';
	@override String records({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '${n} 条记录',
	);
	@override String sentTo({required Object name}) => '已发送到 ${name}';
	@override String get pressAddOnTv => '在电视上按“添加”';
	@override String get codeSource => '显示在电视上二维码下方';
	@override String get connect => '连接';
	@override String wrongCode({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '配对码错误，还剩 ${n} 次机会',
	);
	@override String get codeExpiredHint => '配对码已过期。请在电视上按“新配对码”';
	@override String get pressNewCode => '请在电视上按“新配对码”';
	@override String get tvNotReached => '无法连接电视';
	@override String get scanAgain => '重新扫描';
	@override String get tooLarge => '内容过大，无法传输';
	@override String get connectionLost => '连接中断，请重试';
	@override String get unreadableData => '无法读取数据';
	@override String get closed => '连接已关闭';
	@override String to({required Object name}) => '发送至：${name}';
	@override String from({required Object name}) => '来自：${name}';
	@override String receivingFrom({required Object name}) => '正在从 ${name} 接收';
	@override String get receivingFromAnotherDevice => '正在从其他设备接收';
	@override String get tvName => '电视';
	@override String get noNetwork => '无网络连接';
	@override String get noNetworkHint => '将电视连接到 Wi-Fi 或以太网';
	@override String sendingTo({required Object name}) => '正在发送到 ${name}';
	@override String get sendingToAnotherDevice => '正在发送到其他设备';
}

// Path: scanner
class _Translations$scanner$zh extends Translations$scanner$en {
	_Translations$scanner$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '扫描二维码';
	@override String get notGlitchCode => '不是 ${_root.appName} 二维码';
	@override String get connecting => '正在连接';
}

// Path: onboarding
class _Translations$onboarding$zh extends Translations$onboarding$en {
	_Translations$onboarding$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override late final _Translations$onboarding$addServers$zh addServers = _Translations$onboarding$addServers$zh._(_root);
	@override String get changeLater => '之后可在设置中更改';
	@override late final _Translations$onboarding$homeStyle$zh homeStyle = _Translations$onboarding$homeStyle$zh._(_root);
	@override late final _Translations$onboarding$mode$zh mode = _Translations$onboarding$mode$zh._(_root);
	@override String get otherWays => '其他方式';
	@override late final _Translations$onboarding$vpnDisclosure$zh vpnDisclosure = _Translations$onboarding$vpnDisclosure$zh._(_root);
	@override late final _Translations$onboarding$notifications$zh notifications = _Translations$onboarding$notifications$zh._(_root);
}

// Path: vpnConsent
class _Translations$vpnConsent$zh extends Translations$vpnConsent$en {
	_Translations$vpnConsent$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get alwaysOnElsewhere => '另一个应用已设为始终开启的 VPN';
	@override String get vpnSettings => 'VPN 设置';
	@override String get taken => '另一个 VPN 应用接管了连接';
}

// Path: batteryRequest
class _Translations$batteryRequest$zh extends Translations$batteryRequest$en {
	_Translations$batteryRequest$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get stoppedBySystem => '系统已在后台停止 VPN';
}

// Path: linkWarning
class _Translations$linkWarning$zh extends Translations$linkWarning$en {
	_Translations$linkWarning$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '打开此链接？';
	@override String get line => '这不是 ${_root.appName} 的链接。打开风险自负。';
	@override String get open => '打开';
}

// Path: appUpdate
class _Translations$appUpdate$zh extends Translations$appUpdate$en {
	_Translations$appUpdate$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String title({required Object version}) => '${_root.appName} ${version}';
	@override String get installed => '已安装';
	@override String get securityNote => '此版本修复了一个安全漏洞。';
	@override String get later => '稍后';
	@override String get update => '更新';
	@override late final _Translations$appUpdate$opens$zh opens = _Translations$appUpdate$opens$zh._(_root);
	@override String get install => '安装';
	@override String get disconnects => '安装期间 VPN 会断开，之后自动重新连接。';
	@override String get stopsDuringInstall => '安装期间 VPN 会停止。打开应用即可重新连接。';
	@override String get connectsAfterInstall => '安装后 VPN 会自动连接。';
	@override String get autostartPath => '设置 › 连接 › 自动启动';
	@override late final _Translations$appUpdate$failed$zh failed = _Translations$appUpdate$failed$zh._(_root);
	@override String get tryAgain => '重试';
	@override String get openRelease => '打开发布页';
	@override late final _Translations$appUpdate$allow$zh allow = _Translations$appUpdate$allow$zh._(_root);
	@override String get openSettings => '打开设置';
	@override late final _Translations$appUpdate$tvAllow$zh tvAllow = _Translations$appUpdate$tvAllow$zh._(_root);
}

// Path: connectionInfo.address
class _Translations$connectionInfo$address$zh extends Translations$connectionInfo$address$en {
	_Translations$connectionInfo$address$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get pending => '尚未获取';
	@override String get disabled => '本次会话已关闭';
	@override String get failed => '无法获取';
	@override String get absent => '不可用';
}

// Path: connectionInfo.live
class _Translations$connectionInfo$live$zh extends Translations$connectionInfo$live$en {
	_Translations$connectionInfo$live$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String balancing({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '正在 ${n} 个服务器之间均衡',
	);
}

// Path: connectionInfo.state
class _Translations$connectionInfo$state$zh extends Translations$connectionInfo$state$en {
	_Translations$connectionInfo$state$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get connected => '已连接';
	@override String get connecting => '正在连接';
	@override String get tunnelGone => 'VPN 已断开，正在连接';
	@override String get reconnecting => '正在重新连接';
	@override String get disconnecting => '正在断开';
	@override String get disconnected => '未连接';
	@override String get error => '错误';
}

// Path: logs.levels
class _Translations$logs$levels$zh extends Translations$logs$levels$en {
	_Translations$logs$levels$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get off => '关闭';
	@override String get errors => 'Error';
	@override String get info => 'Info';
	@override String get debug => 'Debug';
}

// Path: home.exit
class _Translations$home$exit$zh extends Translations$home$exit$en {
	_Translations$home$exit$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '退出 ${_root.appName}？';
	@override String get body => 'VPN 保持开启。';
	@override String get verb => '退出';
}

// Path: home.empty
class _Translations$home$empty$zh extends Translations$home$empty$en {
	_Translations$home$empty$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '没有服务器';
	@override String get description => '添加你的 VPN 订阅或自己的配置';
	@override String get action => '添加配置';
}

// Path: home.confirmDelete
class _Translations$home$confirmDelete$zh extends Translations$home$confirmDelete$en {
	_Translations$home$confirmDelete$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get providerTitle => '删除提供商？';
	@override String get providerBody => '其服务器和路由分组也会一并删除。';
	@override String get providerInUseBody => 'VPN 将断开连接。该提供商的服务器和规则将被删除';
	@override String get serverInUseBody => 'VPN 将断开连接';
	@override String get providerInUseKillSwitchBody => 'VPN 将断开连接，断网保护将阻止联网。该提供商的服务器和规则将被删除';
	@override String get serverInUseKillSwitchBody => 'VPN 将断开连接，断网保护将阻止联网';
	@override String get providerInUseProxyBody => '代理将断开连接。该提供商的服务器和规则将被删除';
	@override String get serverInUseProxyBody => '代理将断开连接';
	@override String get serverTitle => '删除服务器？';
}

// Path: home.deleteServer
class _Translations$home$deleteServer$zh extends Translations$home$deleteServer$en {
	_Translations$home$deleteServer$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get message => '服务器已删除';
	@override String get undo => '撤销';
}

// Path: home.status
class _Translations$home$status$zh extends Translations$home$status$en {
	_Translations$home$status$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get notConnected => '未连接';
	@override String get noServer => '无服务器';
	@override String get collecting => '正在收集信息';
	@override String get switching => '正在切换';
	@override String switchingTo({required Object server}) => '正在切换到 ${server}';
	@override String get waitingForNetwork => '正在等待网络';
}

// Path: home.action
class _Translations$home$action$zh extends Translations$home$action$en {
	_Translations$home$action$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get changeServer => '更换服务器';
	@override String get changePort => '更换端口';
	@override String get vpnMode => 'VPN 模式';
	@override String get proxyMode => '代理模式';
	@override String get connect => '连接';
}

// Path: addConfig.camera
class _Translations$addConfig$camera$zh extends Translations$addConfig$camera$en {
	_Translations$addConfig$camera$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get off => '相机访问已关闭';
	@override String get allow => '允许访问';
	@override String get unavailable => '相机不可用';
}

// Path: addConfig.formats
class _Translations$addConfig$formats$zh extends Translations$addConfig$formats$en {
	_Translations$addConfig$formats$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get toggle => '支持的格式';
	@override String get deepLinks => 'Deep links';
	@override String get serverLinks => '服务器链接';
	@override String get configFiles => '配置文件';
	@override String docs({required Object host}) => '详见 ${host}';
}

// Path: addConfig.facts
class _Translations$addConfig$facts$zh extends Translations$addConfig$facts$en {
	_Translations$addConfig$facts$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get servers => '服务器';
	@override String get trafficLimit => '流量限额';
	@override String get trafficReset => '限额重置';
	@override String get expires => '到期';
}

// Path: addConfig.failure
class _Translations$addConfig$failure$zh extends Translations$addConfig$failure$en {
	_Translations$addConfig$failure$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String serverUnavailable({required Object status}) => '服务器不可用（${status}）';
	@override String tooManyRequests({required Object status}) => '请求过多（${status}）';
	@override String get timeout => '超时';
	@override String get tls => 'TLS 握手失败';
	@override String notFound({required Object status}) => '未找到（${status}）';
	@override String rejected({required Object status}) => '提供商已拒绝（${status}）';
	@override String get other => '无法获取';
}

// Path: addConfig.exit
class _Translations$addConfig$exit$zh extends Translations$addConfig$exit$en {
	_Translations$addConfig$exit$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '停止添加？';
	@override String get body => '不会保存任何内容。';
	@override String get verb => '停止';
}

// Path: editConfig.discard
class _Translations$editConfig$discard$zh extends Translations$editConfig$discard$en {
	_Translations$editConfig$discard$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '放弃更改？';
	@override String get body => '服务器将保留原有配置。';
	@override String get verb => '放弃';
}

// Path: subscription.expiresIn
class _Translations$subscription$expiresIn$zh extends Translations$subscription$expiresIn$en {
	_Translations$subscription$expiresIn$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String days({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '${n} 天后到期',
	);
	@override String hours({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '${n} 小时后到期',
	);
	@override String minutes({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '${n} 分钟后到期',
	);
}

// Path: subscription.noServers
class _Translations$subscription$noServers$zh extends Translations$subscription$noServers$en {
	_Translations$subscription$noServers$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get unreachable => '地址无法访问';
	@override String hostTimedOut({required Object host}) => '${host}，超时';
	@override String get deviceLimit => '设备数量已达上限';
	@override String get expired => '订阅已到期';
	@override String get trafficUsed => '流量已用完';
	@override String resets({required Object date}) => '${date} 重置';
	@override String get noSubscription => '此链接下没有订阅';
	@override String get tooLarge => '订阅过大';
	@override String get insecureRedirect => '链接指向不安全的 http';
	@override String get unsupportedFormat => '不支持的服务器格式';
	@override String get killSwitch => '断网保护阻止了下载';
	@override String get connectOrTurnOff => '请连接 VPN 或关闭断网保护';
	@override String get restartComputer => '请重启电脑';
	@override late final _Translations$subscription$noServers$letThrough$zh letThrough = _Translations$subscription$noServers$letThrough$zh._(_root);
}

// Path: subscription.bypassKillSwitch
class _Translations$subscription$bypassKillSwitch$zh extends Translations$subscription$bypassKillSwitch$en {
	_Translations$subscription$bypassKillSwitch$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String update({required Object name}) => '绕过断网保护更新“${name}”？';
	@override String get updateAll => '绕过断网保护更新所有订阅？';
	@override String get add => '绕过断网保护添加订阅？';
	@override String request({required Object host}) => '对 ${host} 的请求将不经过 VPN。';
	@override String requestUnencrypted({required Object host}) => '对 ${host} 的请求将不经过 VPN，也不加密。';
	@override String get requests => '对各提供商的请求将不经过 VPN。';
	@override String get requestsPartlyUnencrypted => '对各提供商的请求将不经过 VPN，且并非全部加密。';
	@override String connectToUpdate({required Object request}) => '${request}如需通过 VPN 更新，请先连接。';
	@override String connectToLoad({required Object request}) => '${request}如需通过 VPN 加载，请先连接。';
}

// Path: serverSelection.serverMenu
class _Translations$serverSelection$serverMenu$zh extends Translations$serverSelection$serverMenu$en {
	_Translations$serverSelection$serverMenu$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get addFavourite => '添加到收藏';
	@override String get removeFavourite => '从收藏中移除';
	@override String get checkPing => '测试延迟';
	@override String get editConfig => '编辑配置';
}

// Path: serverSelection.search
class _Translations$serverSelection$search$zh extends Translations$serverSelection$search$en {
	_Translations$serverSelection$search$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get all => '按名称、协议或国家/地区搜索';
	@override String get allServers => '搜索所有服务器';
	@override String inProvider({required Object provider}) => '在 ${provider} 中搜索';
}

// Path: serverSelection.auto
class _Translations$serverSelection$auto$zh extends Translations$serverSelection$auto$en {
	_Translations$serverSelection$auto$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '自动';
	@override String get chip => '自动';
	@override String get allProviders => '所有提供商';
}

// Path: serverSelection.meta
class _Translations$serverSelection$meta$zh extends Translations$serverSelection$meta$en {
	_Translations$serverSelection$meta$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get paymentRequired => '需要付款';
	@override String get trafficEnded => '流量已用尽';
	@override String traffic({required Object used, required Object limit, required Object unit}) => '${used} / ${limit} ${unit}';
}

// Path: serverSelection.summary
class _Translations$serverSelection$summary$zh extends Translations$serverSelection$summary$en {
	_Translations$serverSelection$summary$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get limitReached => '限额（已用尽）';
	@override String get checkPing => '测试延迟';
}

// Path: serverSelection.shareRows
class _Translations$serverSelection$shareRows$zh extends Translations$serverSelection$shareRows$en {
	_Translations$serverSelection$shareRows$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get server => '服务器';
	@override String get link => '链接';
	@override String get config => '配置';
}

// Path: serverSelection.table
class _Translations$serverSelection$table$zh extends Translations$serverSelection$table$en {
	_Translations$serverSelection$table$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get server => '服务器';
	@override String get ping => '延迟';
	@override String get updated => '更新';
}

// Path: geo.refresh
class _Translations$geo$refresh$zh extends Translations$geo$refresh$en {
	_Translations$geo$refresh$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get tooLarge => 'geo 数据库太大，无法下载';
	@override String get unreachable => '无法下载 geo 数据库';
	@override String get unparseable => '下载的文件不是有效的 geo 数据库';
}

// Path: settings.reduceMotion
class _Translations$settings$reduceMotion$zh extends Translations$settings$reduceMotion$en {
	_Translations$settings$reduceMotion$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '减弱动态效果';
	@override String get description => '静态徽标和连接按钮';
}

// Path: settings.homeStyle
class _Translations$settings$homeStyle$zh extends Translations$settings$homeStyle$en {
	_Translations$settings$homeStyle$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '主页样式';
	@override String get button => '按钮';
	@override String get list => '列表';
	@override String get table => '表格';
}

// Path: settings.connectButton
class _Translations$settings$connectButton$zh extends Translations$settings$connectButton$en {
	_Translations$settings$connectButton$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '连接按钮';
	@override String get glitchDog => 'Glitch Dog';
	@override String get powerComet => 'Power Comet';
}

// Path: settings.advancedSettings
class _Translations$settings$advancedSettings$zh extends Translations$settings$advancedSettings$en {
	_Translations$settings$advancedSettings$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '高级设置';
	@override String get description => '完整的路由、DNS 和连接选项';
}

// Path: settings.language
class _Translations$settings$language$zh extends Translations$settings$language$en {
	_Translations$settings$language$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '语言';
	@override String get en => 'English';
	@override String get ru => 'Русский';
	@override String get de => 'Deutsch';
	@override String get es => 'Español';
	@override String get tr => 'Türkçe';
	@override String get zh => '中文';
}

// Path: settings.theme
class _Translations$settings$theme$zh extends Translations$settings$theme$en {
	_Translations$settings$theme$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '应用主题';
	@override String get dark => '深色';
	@override String get lightNeutral => '浅色中性';
	@override String get lightRose => '浅色玫瑰';
	@override String get lightCyan => '浅色青';
}

// Path: settings.scale
class _Translations$settings$scale$zh extends Translations$settings$scale$en {
	_Translations$settings$scale$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '界面缩放';
}

// Path: settings.hwid
class _Translations$settings$hwid$zh extends Translations$settings$hwid$en {
	_Translations$settings$hwid$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '向提供商共享 HWID';
	@override String get description => '让提供商能够执行设备数量限制';
	@override late final _Translations$settings$hwid$change$zh change = _Translations$settings$hwid$change$zh._(_root);
	@override late final _Translations$settings$hwid$turnOff$zh turnOff = _Translations$settings$hwid$turnOff$zh._(_root);
}

// Path: settings.routing
class _Translations$settings$routing$zh extends Translations$settings$routing$en {
	_Translations$settings$routing$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '路由';
	@override late final _Translations$settings$routing$catchAll$zh catchAll = _Translations$settings$routing$catchAll$zh._(_root);
	@override String get userRules => '我的规则';
	@override String get providerRules => '提供商规则';
	@override String get rulesLabel => '规则';
	@override String get noRules => '无规则';
	@override String get noRulesAllDirect => '无规则，所有流量直连';
	@override String get addRule => '添加规则';
	@override String get openRule => '打开规则';
	@override late final _Translations$settings$routing$invalid$zh invalid = _Translations$settings$routing$invalid$zh._(_root);
	@override late final _Translations$settings$routing$ruleKind$zh ruleKind = _Translations$settings$routing$ruleKind$zh._(_root);
	@override late final _Translations$settings$routing$ruleOutcome$zh ruleOutcome = _Translations$settings$routing$ruleOutcome$zh._(_root);
	@override late final _Translations$settings$routing$appPicker$zh appPicker = _Translations$settings$routing$appPicker$zh._(_root);
	@override String get entityHint => '值';
	@override late final _Translations$settings$routing$textView$zh textView = _Translations$settings$routing$textView$zh._(_root);
	@override late final _Translations$settings$routing$geo$zh geo = _Translations$settings$routing$geo$zh._(_root);
	@override late final _Translations$settings$routing$viewMode$zh viewMode = _Translations$settings$routing$viewMode$zh._(_root);
	@override late final _Translations$settings$routing$scope$zh scope = _Translations$settings$routing$scope$zh._(_root);
	@override String get appliesTo => '适用于';
	@override String get orderNote => '采用第一个适用的分组';
	@override late final _Translations$settings$routing$fakeIp$zh fakeIp = _Translations$settings$routing$fakeIp$zh._(_root);
	@override late final _Translations$settings$routing$dns$zh dns = _Translations$settings$routing$dns$zh._(_root);
	@override late final _Translations$settings$routing$domainStrategy$zh domainStrategy = _Translations$settings$routing$domainStrategy$zh._(_root);
	@override late final _Translations$settings$routing$dnsServer$zh dnsServer = _Translations$settings$routing$dnsServer$zh._(_root);
	@override late final _Translations$settings$routing$group$zh group = _Translations$settings$routing$group$zh._(_root);
	@override late final _Translations$settings$routing$newGroup$zh newGroup = _Translations$settings$routing$newGroup$zh._(_root);
	@override late final _Translations$settings$routing$profile$zh profile = _Translations$settings$routing$profile$zh._(_root);
	@override late final _Translations$settings$routing$preview$zh preview = _Translations$settings$routing$preview$zh._(_root);
	@override String get chooseApps => '选择应用';
	@override String get chooseProcesses => '选择进程';
	@override late final _Translations$settings$routing$mode$zh mode = _Translations$settings$routing$mode$zh._(_root);
	@override late final _Translations$settings$routing$list$zh list = _Translations$settings$routing$list$zh._(_root);
	@override late final _Translations$settings$routing$outcome$zh outcome = _Translations$settings$routing$outcome$zh._(_root);
	@override late final _Translations$settings$routing$route$zh route = _Translations$settings$routing$route$zh._(_root);
	@override late final _Translations$settings$routing$entryKind$zh entryKind = _Translations$settings$routing$entryKind$zh._(_root);
	@override late final _Translations$settings$routing$entryStatus$zh entryStatus = _Translations$settings$routing$entryStatus$zh._(_root);
	@override late final _Translations$settings$routing$entryLeftOut$zh entryLeftOut = _Translations$settings$routing$entryLeftOut$zh._(_root);
	@override String moreRules({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '高级模式中还有 ${n} 条规则',
	);
	@override String namedInTable({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '${n} 条指向服务器的规则在“表格”中',
	);
	@override String get adsPreset => '广告和跟踪器';
	@override String get ownServers => '仅其服务器';
	@override late final _Translations$settings$routing$outOfForce$zh outOfForce = _Translations$settings$routing$outOfForce$zh._(_root);
	@override String get priority => '优先级';
	@override String removed({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '已移除 ${n} 条规则',
	);
	@override String get splitTunneling => '分流';
	@override String appCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '${n} 个应用',
	);
	@override late final _Translations$settings$routing$wizard$zh wizard = _Translations$settings$routing$wizard$zh._(_root);
	@override late final _Translations$settings$routing$form$zh form = _Translations$settings$routing$form$zh._(_root);
	@override String selected({required Object count}) => '已选 ${count} 项';
	@override late final _Translations$settings$routing$filter$zh filter = _Translations$settings$routing$filter$zh._(_root);
}

// Path: settings.dns
class _Translations$settings$dns$zh extends Translations$settings$dns$en {
	_Translations$settings$dns$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get serverPlaceholder => '1.1.1.1';
	@override String get serverFormats => '支持的格式：ip（端口可选）、https://、quic://、tls://、tcp://';
}

// Path: settings.disableIpv6
class _Translations$settings$disableIpv6$zh extends Translations$settings$disableIpv6$en {
	_Translations$settings$disableIpv6$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '禁用 IPv6';
	@override String get description => '防止 IPv6 泄露';
}

// Path: settings.disableUdp
class _Translations$settings$disableUdp$zh extends Translations$settings$disableUdp$en {
	_Translations$settings$disableUdp$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '禁用 UDP';
	@override String get warning => '会导致 QUIC、DoH 和 WebRTC 无法使用';
}

// Path: settings.tlsFingerprint
class _Translations$settings$tlsFingerprint$zh extends Translations$settings$tlsFingerprint$en {
	_Translations$settings$tlsFingerprint$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => 'TLS 指纹';
	@override String get description => '替换服务器的指纹';
	@override String get fromServer => '来自服务器';
}

// Path: settings.pingAddress
class _Translations$settings$pingAddress$zh extends Translations$settings$pingAddress$en {
	_Translations$settings$pingAddress$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '延迟测试地址';
	@override String get description => '同时用于检测连接';
	@override String get kDefault => '默认';
	@override String get custom => '自定义';
}

// Path: settings.autostart
class _Translations$settings$autostart$zh extends Translations$settings$autostart$en {
	_Translations$settings$autostart$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '自动启动';
	@override String get description => '随设备启动';
	@override late final _Translations$settings$autostart$vpnAccess$zh vpnAccess = _Translations$settings$autostart$vpnAccess$zh._(_root);
	@override late final _Translations$settings$autostart$batteryUsage$zh batteryUsage = _Translations$settings$autostart$batteryUsage$zh._(_root);
	@override String get xiaomiAutostart => '自启动';
	@override String get unreadable => '无法检查';
	@override String get on => '开启';
	@override String get off => '关闭';
}

// Path: settings.tab
class _Translations$settings$tab$zh extends Translations$settings$tab$en {
	_Translations$settings$tab$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get general => '常规';
	@override String get connection => '连接';
	@override String get about => '关于';
}

// Path: settings.engine
class _Translations$settings$engine$zh extends Translations$settings$engine$en {
	_Translations$settings$engine$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '引擎';
	@override String get auto => '自动';
	@override String get unavailable => '此版本未包含';
}

// Path: settings.mimic
class _Translations$settings$mimic$zh extends Translations$settings$mimic$en {
	_Translations$settings$mimic$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '伪装成其他应用';
	@override String get description => '主屏幕上的名称和图标';
	@override String get weather => 'Fast Weather';
	@override String get camera => 'Easy Cam';
	@override String get glitch => _root.appName;
	@override late final _Translations$settings$mimic$confirm$zh confirm = _Translations$settings$mimic$confirm$zh._(_root);
}

// Path: settings.updates
class _Translations$settings$updates$zh extends Translations$settings$updates$en {
	_Translations$settings$updates$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '下载更新';
	@override String get description => '订阅和 geo 文件';
	@override String get direct => '直连';
	@override String get proxy => '通过我的代理';
	@override String get server => '通过服务器';
	@override String providerReset({required Object provider}) => '更新现在通过“${provider} 自动”进行';
	@override String get ownReset => '更新现在直连';
	@override String get proxyInvalid => '不是代理地址';
}

// Path: settings.about
class _Translations$settings$about$zh extends Translations$settings$about$en {
	_Translations$settings$about$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get core => '内核';
	@override String get support => '支持';
	@override String get collectDiagnostics => '收集诊断信息';
	@override String get telegramGroup => 'Telegram 群组';
	@override late final _Translations$settings$about$licences$zh licences = _Translations$settings$about$licences$zh._(_root);
	@override late final _Translations$settings$about$update$zh update = _Translations$settings$about$update$zh._(_root);
}

// Path: settings.killSwitch
class _Translations$settings$killSwitch$zh extends Translations$settings$killSwitch$en {
	_Translations$settings$killSwitch$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '断网保护';
	@override String get description => '在 Android VPN 设置中设置';
	@override String get on => '开启';
	@override String get off => '关闭';
	@override String get windowsDescription => 'VPN 关闭时无法上网';
	@override String get unavailable => 'VPN 服务未运行';
	@override String get needsRestart => 'VPN 服务需要重启';
	@override String get serviceNotAutomatic => 'VPN 服务不会自动启动';
	@override late final _Translations$settings$killSwitch$confirm$zh confirm = _Translations$settings$killSwitch$confirm$zh._(_root);
	@override late final _Translations$settings$killSwitch$launchOff$zh launchOff = _Translations$settings$killSwitch$launchOff$zh._(_root);
	@override String get connectFirst => '断网保护已开启，请先连接。';
	@override late final _Translations$settings$killSwitch$keep$zh keep = _Translations$settings$killSwitch$keep$zh._(_root);
	@override String get notKept => '断网保护已关闭，未保留。';
}

// Path: settings.notifications
class _Translations$settings$notifications$zh extends Translations$settings$notifications$en {
	_Translations$settings$notifications$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String announcementsOn({required Object on, required Object total}) => '已开启 ${on} / ${total}';
	@override String get off => '关闭';
	@override String get testVersions => '测试版本';
	@override String get systemSection => '系统通知';
	@override String get sound => '有声音';
	@override String get silent => '静音';
}

// Path: routingLink.refused
class _Translations$routingLink$refused$zh extends Translations$routingLink$refused$en {
	_Translations$routingLink$refused$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get geoAddress => 'Geo 文件地址被拒绝';
	@override String get resolvers => 'DNS 服务器列表被拒绝';
	@override String get domainStrategy => '域名策略被拒绝';
	@override String get profile => '路由配置被拒绝';
}

// Path: diagnostics.failure
class _Translations$diagnostics$failure$zh extends Translations$diagnostics$failure$en {
	_Translations$diagnostics$failure$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get refused => '连接被拒绝';
	@override String get unreachable => '无法访问';
	@override String get tlsHandshake => 'TLS 握手失败';
	@override String get nameNotResolved => 'DNS 解析失败';
	@override String get closed => '连接已关闭';
	@override String get notCarried => '不支持该协议';
	@override String get engineRefused => '引擎拒绝启动';
	@override String get other => '连接失败';
}

// Path: diagnostics.discard
class _Translations$diagnostics$discard$zh extends Translations$diagnostics$discard$en {
	_Translations$diagnostics$discard$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '放弃报告？';
	@override String get body => '报告尚未保存或分享。';
	@override String get verb => '放弃';
}

// Path: tray.status
class _Translations$tray$status$zh extends Translations$tray$status$en {
	_Translations$tray$status$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get notConnected => '未连接';
	@override String connecting({required Object server}) => '正在连接 ${server}…';
	@override String switching({required Object server}) => '正在切换到 ${server}';
	@override String connected({required Object server}) => '已连接到 ${server}';
	@override String get failed => '连接失败';
}

// Path: tray.firstClose
class _Translations$tray$firstClose$zh extends Translations$tray$firstClose$en {
	_Translations$tray$firstClose$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '仍在托盘中运行';
	@override String get body => '要退出，请使用托盘图标的菜单。';
}

// Path: notification.units
class _Translations$notification$units$zh extends Translations$notification$units$en {
	_Translations$notification$units$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get bytes => 'B';
	@override String get kilobytes => 'KB';
	@override String get megabytes => 'MB';
	@override String get gigabytes => 'GB';
	@override String get terabytes => 'TB';
}

// Path: notificationCentre.time
class _Translations$notificationCentre$time$zh extends Translations$notificationCentre$time$en {
	_Translations$notificationCentre$time$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get now => '刚刚';
	@override String minutes({required Object n}) => '${n} 分钟前';
	@override String hours({required Object n}) => '${n} 小时前';
	@override String days({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '${n} 天前',
	);
	@override String get yesterday => '昨天';
}

// Path: notificationCentre.group
class _Translations$notificationCentre$group$zh extends Translations$notificationCentre$group$en {
	_Translations$notificationCentre$group$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get today => '今天';
	@override String get thisWeek => '本周';
}

// Path: notificationCentre.kind
class _Translations$notificationCentre$kind$zh extends Translations$notificationCentre$kind$en {
	_Translations$notificationCentre$kind$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override late final _Translations$notificationCentre$kind$version$zh version = _Translations$notificationCentre$kind$version$zh._(_root);
	@override late final _Translations$notificationCentre$kind$security$zh security = _Translations$notificationCentre$kind$security$zh._(_root);
	@override late final _Translations$notificationCentre$kind$refused$zh refused = _Translations$notificationCentre$kind$refused$zh._(_root);
}

// Path: subscriptionDetails.section
class _Translations$subscriptionDetails$section$zh extends Translations$subscriptionDetails$section$en {
	_Translations$subscriptionDetails$section$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get subscription => '订阅';
	@override String get updates => '更新';
	@override String get routingProfile => '路由配置';
	@override String get connection => '连接';
}

// Path: subscriptionDetails.row
class _Translations$subscriptionDetails$row$zh extends Translations$subscriptionDetails$row$en {
	_Translations$subscriptionDetails$row$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get address => '地址';
	@override String get updated => '已更新';
	@override String get interval => '间隔';
	@override String get throughVpn => '通过 VPN';
	@override String get bypassVpn => '绕过 VPN';
	@override String get tlsFingerprint => 'TLS 指纹';
}

// Path: linkConfirm.section
class _Translations$linkConfirm$section$zh extends Translations$linkConfirm$section$en {
	_Translations$linkConfirm$section$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get server => '服务器';
}

// Path: linkConfirm.row
class _Translations$linkConfirm$row$zh extends Translations$linkConfirm$row$en {
	_Translations$linkConfirm$row$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name => '名称';
	@override String get sni => 'SNI';
	@override String get path => '路径';
}

// Path: hotspot.state
class _Translations$hotspot$state$zh extends Translations$hotspot$state$en {
	_Translations$hotspot$state$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get running => '运行中';
	@override String get runningNoInternet => '运行中，无网络';
	@override String get runningNoVpn => '运行中，未使用 VPN';
	@override String get starting => '正在启动…';
	@override String get failed => '无法启动';
	@override String failedWith({required Object reason}) => '无法启动：${reason}';
}

// Path: hotspot.reason
class _Translations$hotspot$reason$zh extends Translations$hotspot$reason$en {
	_Translations$hotspot$reason$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get wifiOff => 'Wi-Fi 已关闭';
	@override String get busy => 'Wi-Fi 适配器正忙';
	@override String get noAdapter => '没有 Wi-Fi 适配器';
	@override String get noConnection => '没有网络连接';
	@override String get cannotHost => '适配器不支持热点';
	@override String get bandUnavailable => '该频段无法与当前 Wi-Fi 同时使用';
	@override String get sharingBroken => 'Windows 共享服务已损坏';
	@override String get serviceUnavailable => 'VPN 服务无响应';
	@override String get needsAdmin => '需要管理员权限';
}

// Path: hotspot.unavailable
class _Translations$hotspot$unavailable$zh extends Translations$hotspot$unavailable$en {
	_Translations$hotspot$unavailable$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get noAdapter => '没有 Wi-Fi 适配器';
	@override String get hardware => 'Wi-Fi 适配器不支持';
	@override String get noConnection => '没有网络连接';
}

// Path: proxy.mode
class _Translations$proxy$mode$zh extends Translations$proxy$mode$en {
	_Translations$proxy$mode$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '连接模式';
	@override String get vpn => 'VPN';
	@override String get proxy => '代理';
	@override String get systemProxy => '系统代理';
}

// Path: proxy.warning
class _Translations$proxy$warning$zh extends Translations$proxy$warning$en {
	_Translations$proxy$warning$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get blockWithoutVpn => '已开启“屏蔽未使用 VPN 的所有连接”';
	@override String get killSwitch => '断网保护会阻止代理';
}

// Path: proxy.port
class _Translations$proxy$port$zh extends Translations$proxy$port$en {
	_Translations$proxy$port$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get inUse => '端口已被其他应用占用';
	@override String get range => '1024 至 65535';
}

// Path: proxy.disableAuth
class _Translations$proxy$disableAuth$zh extends Translations$proxy$disableAuth$en {
	_Translations$proxy$disableAuth$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '关闭身份验证？';
	@override String get body => '此设备上的任何应用都可以使用代理。';
}

// Path: onboarding.addServers
class _Translations$onboarding$addServers$zh extends Translations$onboarding$addServers$en {
	_Translations$onboarding$addServers$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '添加服务器';
	@override String get pasteLink => '粘贴链接或配置';
	@override String get scanDescription => '来自提供商或其他设备';
}

// Path: onboarding.homeStyle
class _Translations$onboarding$homeStyle$zh extends Translations$onboarding$homeStyle$en {
	_Translations$onboarding$homeStyle$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get captionButton => '大号连接按钮';
	@override String get captionList => '主页上的服务器';
	@override String get captionTable => '表格中的服务器';
}

// Path: onboarding.mode
class _Translations$onboarding$mode$zh extends Translations$onboarding$mode$en {
	_Translations$onboarding$mode$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '设置模式';
	@override String get standard => '标准';
	@override String get standardDescription => '连接并选择服务器';
	@override String get advanced => '高级';
}

// Path: onboarding.vpnDisclosure
class _Translations$onboarding$vpnDisclosure$zh extends Translations$onboarding$vpnDisclosure$en {
	_Translations$onboarding$vpnDisclosure$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => 'VPN 连接';
	@override String get line => '${_root.appName} 通过 Android 的 VPN 服务连接。';
	@override String get routeTitle => '流量通过所选服务器';
	@override String get routeDescription => '具体哪些流量，由路由规则决定。';
	@override String get telemetryTitle => '无遥测';
	@override String get telemetryDescription => '${_root.appName} 不会上报任何关于你的信息。运营服务器的一方可以看到其承载的流量。';
	@override String get next => '接下来 Android 会请求你允许连接。';
	@override String get killSwitchLine => '${_root.appName} 通过 Android 的 VPN 服务连接。断网保护仅适用于获准使用该服务的应用。';
	@override String get killSwitchNext => '接下来 Android 会请求你允许连接，然后打开 VPN 设置。';
}

// Path: onboarding.notifications
class _Translations$onboarding$notifications$zh extends Translations$onboarding$notifications$en {
	_Translations$onboarding$notifications$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '通知';
	@override String get line => '连接状态、公告和应用更新。';
	@override String get next => '接下来 Android 会请求你允许通知。';
	@override String get dontAskAgain => '不再询问';
}

// Path: appUpdate.opens
class _Translations$appUpdate$opens$zh extends Translations$appUpdate$opens$en {
	_Translations$appUpdate$opens$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get play => '将打开 Google Play。';
	@override String get release => '将打开 GitHub 上的发布页。';
	@override String download({required Object size}) => '将下载 ${size} MB，随后 Android 会提示安装。';
}

// Path: appUpdate.failed
class _Translations$appUpdate$failed$zh extends Translations$appUpdate$failed$en {
	_Translations$appUpdate$failed$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get network => '无网络连接。下载已中断。';
	@override String get damaged => '文件已损坏，已删除。';
	@override String get refused => 'Android 未安装此更新。';
}

// Path: appUpdate.allow
class _Translations$appUpdate$allow$zh extends Translations$appUpdate$allow$en {
	_Translations$appUpdate$allow$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '允许从 ${_root.appName} 安装';
	@override String get line => 'Android 只会询问一次。打开“允许来自此来源的应用”后返回即可。';
}

// Path: appUpdate.tvAllow
class _Translations$appUpdate$tvAllow$zh extends Translations$appUpdate$tvAllow$en {
	_Translations$appUpdate$tvAllow$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get line => 'Android 只会安装来自已允许应用的更新。';
	@override String get steps => '打开设置，开启 ${_root.appName}，然后按“返回”键。';
	@override String get where => '如果设置未打开';
	@override String get path => '设置 › 设备偏好设置 › 安全和限制 › 未知来源';
}

// Path: subscription.noServers.letThrough
class _Translations$subscription$noServers$letThrough$zh extends Translations$subscription$noServers$letThrough$en {
	_Translations$subscription$noServers$letThrough$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get notLetThrough => '断网保护未放行下载';
	@override String get interrupted => '下载已中断';
}

// Path: settings.hwid.change
class _Translations$settings$hwid$change$zh extends Translations$settings$hwid$change$en {
	_Translations$settings$hwid$change$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '更换 HWID';
	@override late final _Translations$settings$hwid$change$confirm$zh confirm = _Translations$settings$hwid$change$confirm$zh._(_root);
}

// Path: settings.hwid.turnOff
class _Translations$settings$hwid$turnOff$zh extends Translations$settings$hwid$turnOff$en {
	_Translations$settings$hwid$turnOff$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '关闭 HWID 共享？';
	@override String get body => '有设备数量限制的提供商会发送通知，而不是服务器。';
}

// Path: settings.routing.catchAll
class _Translations$settings$routing$catchAll$zh extends Translations$settings$routing$catchAll$en {
	_Translations$settings$routing$catchAll$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '默认去向';
	@override String get description => '没有任何规则匹配时流量的去向';
}

// Path: settings.routing.invalid
class _Translations$settings$routing$invalid$zh extends Translations$settings$routing$invalid$en {
	_Translations$settings$routing$invalid$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get geosite => '在 geosite 文件中未找到该类别';
	@override String get geoip => '在 geoip 文件中未找到该国家/地区';
	@override String get comma => '不能包含以下字符：,';
	@override String get regexpSpace => '逗号旁不能有空格';
	@override String get other => '无法应用此规则';
	@override String get domain => '不是域名';
	@override String get ipAddress => '不是 IP 地址';
	@override String get dnsServer => '不是 DNS 服务器地址';
}

// Path: settings.routing.ruleKind
class _Translations$settings$routing$ruleKind$zh extends Translations$settings$routing$ruleKind$en {
	_Translations$settings$routing$ruleKind$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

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
class _Translations$settings$routing$ruleOutcome$zh extends Translations$settings$routing$ruleOutcome$en {
	_Translations$settings$routing$ruleOutcome$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get proxy => 'proxy';
	@override String get direct => 'direct';
	@override String get reject => 'reject';
	@override String get route => '服务器';
}

// Path: settings.routing.appPicker
class _Translations$settings$routing$appPicker$zh extends Translations$settings$routing$appPicker$en {
	_Translations$settings$routing$appPicker$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get search => '搜索';
	@override String get hideSystemApps => '隐藏系统应用';
	@override String get installed => '已安装';
	@override String get running => '正在运行';
	@override String useName({required Object name}) => '使用 ${name}';
	@override String get empty => '未找到应用';
	@override String get unsupported => '此设备不支持选择应用';
	@override String get loadFailed => '无法加载已安装的应用';
}

// Path: settings.routing.textView
class _Translations$settings$routing$textView$zh extends Translations$settings$routing$textView$en {
	_Translations$settings$routing$textView$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get block => 'block';
	@override String unknownType({required Object line}) => '“${line}”不是规则类型';
	@override String unknownAction({required Object line}) => '“${line}”不是操作';
	@override String malformed({required Object line}) => '“${line}”不是有效规则';
	@override String appCannotBlock({required Object line}) => '“${line}”是应用规则，无法拦截流量';
}

// Path: settings.routing.geo
class _Translations$settings$routing$geo$zh extends Translations$settings$routing$geo$en {
	_Translations$settings$routing$geo$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get geoip => 'Geoip.dat';
	@override String get geosite => 'Geosite.dat';
	@override String updated({required Object date}) => '更新于 ${date}';
	@override String get never => '尚未下载';
	@override String get downloading => '下载中…';
	@override String get title => 'Geo 文件';
	@override String progress({required Object done, required Object total}) => '${done} MB / ${total} MB';
}

// Path: settings.routing.viewMode
class _Translations$settings$routing$viewMode$zh extends Translations$settings$routing$viewMode$en {
	_Translations$settings$routing$viewMode$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get table => '表格';
	@override String get text => '文本';
}

// Path: settings.routing.scope
class _Translations$settings$routing$scope$zh extends Translations$settings$routing$scope$en {
	_Translations$settings$routing$scope$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String provider({required Object provider}) => '${provider} 服务器';
	@override String get all => '所有服务器';
	@override String get selected => '所选服务器';
	@override String get none => '无服务器';
	@override String get appliesToNone => '不适用于任何服务器';
}

// Path: settings.routing.fakeIp
class _Translations$settings$routing$fakeIp$zh extends Translations$settings$routing$fakeIp$en {
	_Translations$settings$routing$fakeIp$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '启用 FakeIp';
	@override String get description => '在路由检查器中显示域名';
	@override String get dnsLeak => 'DNS 泄漏：网络运营商将看到所选应用访问的网站';
}

// Path: settings.routing.dns
class _Translations$settings$routing$dns$zh extends Translations$settings$routing$dns$en {
	_Translations$settings$routing$dns$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => 'DNS';
	@override String get servers => '通过 VPN 的 DNS';
	@override String get directServers => '绕过 VPN 的 DNS';
	@override String get dotNote => 'DoT：仅 Mihomo';
	@override late final _Translations$settings$routing$dns$hosts$zh hosts = _Translations$settings$routing$dns$hosts$zh._(_root);
}

// Path: settings.routing.domainStrategy
class _Translations$settings$routing$domainStrategy$zh extends Translations$settings$routing$domainStrategy$en {
	_Translations$settings$routing$domainStrategy$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get label => '域名策略';
	@override String get engineNote => '仅限 Xray-Core';
	@override String get warning => 'IpIfNonMatch 和 IpOnDemand 可能导致 DNS 泄露';
	@override String get asis => 'AsIs';
	@override String get ifNonMatch => 'IpIfNonMatch';
	@override String get onDemand => 'IpOnDemand';
}

// Path: settings.routing.dnsServer
class _Translations$settings$routing$dnsServer$zh extends Translations$settings$routing$dnsServer$en {
	_Translations$settings$routing$dnsServer$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => 'DNS 服务器';
	@override String get automatic => '自动';
	@override String get provider => '提供商';
	@override String get custom => '自定义';
	@override String get notSetByProvider => '提供商未设置';
	@override late final _Translations$settings$routing$dnsServer$outOfForce$zh outOfForce = _Translations$settings$routing$dnsServer$outOfForce$zh._(_root);
}

// Path: settings.routing.group
class _Translations$settings$routing$group$zh extends Translations$settings$routing$group$en {
	_Translations$settings$routing$group$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get kNew => '新建分组';
	@override String get rename => '重命名';
	@override String get export => '导出';
	@override String get delete => '删除';
	@override String deleteTitle({required Object name}) => '删除“${name}”？';
	@override String get deleteBody => '其规则会一并删除。';
	@override String get providerReset => '订阅更新时，更改会被重置';
	@override String exportWithout({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '导出时不包含 ${n} 条规则？',
	);
	@override String get notInFile => '文件中不会包含指向服务器、“自动”和代理链的规则';
}

// Path: settings.routing.newGroup
class _Translations$settings$routing$newGroup$zh extends Translations$settings$routing$newGroup$en {
	_Translations$settings$routing$newGroup$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get name => '名称';
	@override String get rules => '规则';
	@override String get empty => '空';
	@override String get fromGroup => '从其他分组复制规则';
	@override String get fromFile => '从文件导入';
	@override String get fromLink => '从链接导入';
	@override String get create => '创建';
	@override String get createdOff => '分组将处于关闭状态';
}

// Path: settings.routing.profile
class _Translations$settings$routing$profile$zh extends Translations$settings$routing$profile$en {
	_Translations$settings$routing$profile$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String leftOut({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '已排除 ${n} 个条目',
	);
}

// Path: settings.routing.preview
class _Translations$settings$routing$preview$zh extends Translations$settings$routing$preview$en {
	_Translations$settings$routing$preview$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get action => '查看适用于服务器的规则';
	@override String get title => '生效内容';
	@override String get groups => '分组';
	@override String from({required Object group}) => '来自 ${group}';
	@override String get throughVpn => '通过 VPN';
	@override String get bypassVpn => '绕过 VPN';
	@override String get block => '拦截';
	@override String get direct => '直连';
	@override String get proxy => '代理';
	@override String get everythingElse => '其余全部';
}

// Path: settings.routing.mode
class _Translations$settings$routing$mode$zh extends Translations$settings$routing$mode$en {
	_Translations$settings$routing$mode$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '路由模式';
	@override String get proxy => '全部走 VPN';
	@override String get direct => '仅所选';
}

// Path: settings.routing.list
class _Translations$settings$routing$list$zh extends Translations$settings$routing$list$en {
	_Translations$settings$routing$list$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get bypass => '绕过 VPN';
	@override String get through => '通过 VPN';
	@override String get block => '拦截';
}

// Path: settings.routing.outcome
class _Translations$settings$routing$outcome$zh extends Translations$settings$routing$outcome$en {
	_Translations$settings$routing$outcome$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get direct => '直连';
	@override String get proxy => '代理';
	@override String get block => '拦截';
}

// Path: settings.routing.route
class _Translations$settings$routing$route$zh extends Translations$settings$routing$route$en {
	_Translations$settings$routing$route$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '路由至';
	@override String get server => '服务器';
	@override String get chain => '代理链';
	@override String get discardChain => '代理链将不会保存。';
	@override String get chooseServer => '选择服务器';
	@override String get choose => '选择';
	@override String get addServer => '添加服务器';
	@override String get inChain => '已在代理链中';
	@override String get exitNote => '流量按顺序经过各服务器，从最后一个流出';
	@override String group({required Object provider}) => '${provider} 自动';
	@override late final _Translations$settings$routing$route$missing$zh missing = _Translations$settings$routing$route$missing$zh._(_root);
}

// Path: settings.routing.entryKind
class _Translations$settings$routing$entryKind$zh extends Translations$settings$routing$entryKind$en {
	_Translations$settings$routing$entryKind$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get site => '网站';
	@override String get app => '应用';
	@override String get country => '国家/地区';
	@override String get ip => 'IP 地址';
}

// Path: settings.routing.entryStatus
class _Translations$settings$routing$entryStatus$zh extends Translations$settings$routing$entryStatus$en {
	_Translations$settings$routing$entryStatus$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get ipOnly => '仅 IP';
	@override String overrides({required Object provider}) => '覆盖 ${provider} 的规则';
	@override String progress({required Object done, required Object total}) => '${done} / ${total} MB';
}

// Path: settings.routing.entryLeftOut
class _Translations$settings$routing$entryLeftOut$zh extends Translations$settings$routing$entryLeftOut$en {
	_Translations$settings$routing$entryLeftOut$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get android => 'Android 不支持';
	@override String get proxy => '代理模式下不支持';
	@override String engine({required Object engine}) => '${engine} 不支持';
	@override String chainEngine({required Object engine}) => '${engine} 不支持代理链';
	@override String get geoMissing => '缺少 geo 文件';
}

// Path: settings.routing.outOfForce
class _Translations$settings$routing$outOfForce$zh extends Translations$settings$routing$outOfForce$en {
	_Translations$settings$routing$outOfForce$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get everyProviderAuto => '在通用“自动”下不生效';
	@override String get chosenServers => '对所选服务器不生效';
	@override String get providerAuto => '此提供商的自动';
}

// Path: settings.routing.wizard
class _Translations$settings$routing$wizard$zh extends Translations$settings$routing$wizard$en {
	_Translations$settings$routing$wizard$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String step({required Object step, required Object steps}) => '第 ${step} 步，共 ${steps} 步';
	@override String get domain => '域名';
	@override String get ipRange => 'IP 地址或范围';
	@override String get appsNotBlocked => '无法拦截应用';
	@override String addCount({required Object count}) => '添加 ${count} 项';
	@override String get browse => '浏览…';
	@override String get ruleType => '规则类型';
	@override late final _Translations$settings$routing$wizard$movesHere$zh movesHere = _Translations$settings$routing$wizard$movesHere$zh._(_root);
}

// Path: settings.routing.form
class _Translations$settings$routing$form$zh extends Translations$settings$routing$form$en {
	_Translations$settings$routing$form$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get type => '类型';
	@override String get value => '值';
	@override String get action => '操作';
	@override String get editTitle => '编辑规则';
}

// Path: settings.routing.filter
class _Translations$settings$routing$filter$zh extends Translations$settings$routing$filter$en {
	_Translations$settings$routing$filter$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get all => '全部';
	@override String get errors => '错误';
	@override String get unsupported => '不支持';
}

// Path: settings.autostart.vpnAccess
class _Translations$settings$autostart$vpnAccess$zh extends Translations$settings$autostart$vpnAccess$en {
	_Translations$settings$autostart$vpnAccess$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => 'VPN 权限';
	@override String get allowed => '已允许';
	@override String get notAllowed => '未允许';
}

// Path: settings.autostart.batteryUsage
class _Translations$settings$autostart$batteryUsage$zh extends Translations$settings$autostart$batteryUsage$en {
	_Translations$settings$autostart$batteryUsage$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '电池用量';
	@override String get unrestricted => '无限制';
	@override String get optimized => '优化';
	@override String get restricted => '受限';
}

// Path: settings.mimic.confirm
class _Translations$settings$mimic$confirm$zh extends Translations$settings$mimic$confirm$en {
	_Translations$settings$mimic$confirm$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String title({required Object identity}) => '切换为 ${identity}？';
	@override String get body => '应用将关闭，VPN 保持开启。';
	@override String get action => '切换';
	@override String get proxyBody => '应用将关闭，代理保持开启。';
	@override String get offBody => '应用将关闭。';
	@override String disclosure({required Object status}) => '${status}Android 仍会在通知和应用列表中显示 ${_root.appName}。';
}

// Path: settings.about.licences
class _Translations$settings$about$licences$zh extends Translations$settings$about$licences$en {
	_Translations$settings$about$licences$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '开源许可';
	@override String get backLabel => '许可';
	@override String get note => '本应用整体采用 GPL-3.0 许可';
	@override String get sourceCode => '源代码';
	@override String get goModules => 'Go 模块';
	@override late final _Translations$settings$about$licences$groups$zh groups = _Translations$settings$about$licences$groups$zh._(_root);
}

// Path: settings.about.update
class _Translations$settings$about$update$zh extends Translations$settings$about$update$en {
	_Translations$settings$about$update$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get checkNow => '立即检查';
	@override String get check => '检查更新';
	@override String get upToDate => '已是最新';
	@override String get checking => '检查中…';
	@override String available({required Object version}) => '${version} 可用';
	@override String securityFix({required Object version}) => '${version} 修复了安全漏洞';
	@override String get whatsNew => '更新内容';
	@override String get failed => '无法连接 GitHub';
	@override String get off => '自动检查已关闭';
}

// Path: settings.killSwitch.confirm
class _Translations$settings$killSwitch$confirm$zh extends Translations$settings$killSwitch$confirm$en {
	_Translations$settings$killSwitch$confirm$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '开启断网保护？';
	@override String get body => '即使断开连接或重启，应用也只能通过 VPN 访问互联网。${_root.appName} 也会在登录时启动。如果应用没有打开，请在“开始”菜单中搜索“断网保护”。';
	@override String get action => '开启';
}

// Path: settings.killSwitch.launchOff
class _Translations$settings$killSwitch$launchOff$zh extends Translations$settings$killSwitch$launchOff$en {
	_Translations$settings$killSwitch$launchOff$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '重启后断网保护仍保持开启';
}

// Path: settings.killSwitch.keep
class _Translations$settings$killSwitch$keep$zh extends Translations$settings$killSwitch$keep$en {
	_Translations$settings$killSwitch$keep$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '保留断网保护吗？';
	@override String body({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '若不保留，将在 ${n} 秒后关闭。',
	);
	@override String get turnOff => '关闭';
	@override String get keep => '保留';
}

// Path: notificationCentre.kind.version
class _Translations$notificationCentre$kind$version$zh extends Translations$notificationCentre$kind$version$en {
	_Translations$notificationCentre$kind$version$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '新版本';
	@override String text({required Object version}) => '${_root.appName} ${version} 已推出';
}

// Path: notificationCentre.kind.security
class _Translations$notificationCentre$kind$security$zh extends Translations$notificationCentre$kind$security$en {
	_Translations$notificationCentre$kind$security$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '安全更新';
	@override String text({required Object version}) => '${_root.appName} ${version} 修复了一个安全漏洞';
}

// Path: notificationCentre.kind.refused
class _Translations$notificationCentre$kind$refused$zh extends Translations$notificationCentre$kind$refused$en {
	_Translations$notificationCentre$kind$refused$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get text => '无法更新订阅';
	@override String code({required Object code}) => 'HTTP ${code}';
}

// Path: settings.hwid.change.confirm
class _Translations$settings$hwid$change$confirm$zh extends Translations$settings$hwid$change$confirm$en {
	_Translations$settings$hwid$change$confirm$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '更换 HWID？';
	@override String get body => '提供商会多计一台设备；若已达设备数量上限，请在账户中移除旧设备，以继续获取服务器。';
	@override String get action => '更换';
}

// Path: settings.routing.dns.hosts
class _Translations$settings$routing$dns$hosts$zh extends Translations$settings$routing$dns$hosts$en {
	_Translations$settings$routing$dns$hosts$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '自定义 DNS 记录';
	@override String get add => '添加记录';
	@override String get removed => '记录已移除';
}

// Path: settings.routing.dnsServer.outOfForce
class _Translations$settings$routing$dnsServer$outOfForce$zh extends Translations$settings$routing$dnsServer$outOfForce$en {
	_Translations$settings$routing$dnsServer$outOfForce$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get everyProviderAuto => _root.settings.routing.outOfForce.everyProviderAuto;
	@override String get chosenServers => _root.settings.routing.outOfForce.chosenServers;
	@override String get instead => '代替提供商';
}

// Path: settings.routing.route.missing
class _Translations$settings$routing$route$missing$zh extends Translations$settings$routing$route$missing$en {
	_Translations$settings$routing$route$missing$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get server => '未找到服务器，流量已拦截';
	@override String get chain => '未找到代理链中的服务器，流量已拦截';
}

// Path: settings.routing.wizard.movesHere
class _Translations$settings$routing$wizard$movesHere$zh extends Translations$settings$routing$wizard$movesHere$en {
	_Translations$settings$routing$wizard$movesHere$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get bypass => '将从“绕过 VPN”移入';
	@override String get through => '将从“通过 VPN”移入';
	@override String get block => '将从“拦截”移入';
}

// Path: settings.about.licences.groups
class _Translations$settings$about$licences$groups$zh extends Translations$settings$about$licences$groups$en {
	_Translations$settings$about$licences$groups$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get app => '应用';
	@override String get core => '内核与引擎';
	@override String get fonts => '字体与图标';
	@override String get packages => 'Flutter 软件包';
}

/// The flat map containing all translations for locale <zh>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsZh {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'appName' => 'Glitch',
			'navigation.home' => '主页',
			'navigation.info' => '信息',
			'navigation.settings' => '设置',
			'common.cancel' => '取消',
			'common.add' => '添加',
			'common.edit' => '编辑',
			'common.done' => '完成',
			'common.save' => '保存',
			'common.delete' => '删除',
			'common.undo' => '撤销',
			'common.refresh' => '刷新',
			'common.search' => '搜索',
			'common.fold' => '折叠',
			'common.unfold' => '展开',
			'common.skip' => '跳过',
			'common.next' => '下一步',
			'common.back' => '返回',
			'common.kContinue' => '继续',
			'common.notNow' => '以后再说',
			'common.scanWithPhone' => '用手机相机扫描',
			'common.close' => '关闭',
			'common.show' => '显示',
			'common.noInternet' => '无互联网连接',
			'connect.connect' => '连接',
			'connect.disconnect' => '断开',
			'connect.error' => '重试',
			'connectFailure.nothingSelected' => '没有可连接的服务器',
			'connectFailure.permissionDenied' => 'VPN 权限被拒绝',
			'connectFailure.selectionNotSaved' => '无法保存所选项，下次启动时将丢失',
			'connectFailure.coreConflict' => '另一个 VPN 正在运行',
			'connectFailure.tunnelLost' => 'VPN 已被系统断开',
			'connectFailure.other' => 'VPN 启动失败',
			'connectFailure.couldNotSwitch' => ({required Object server}) => '无法切换。仍连接 ${server}。',
			'connectFailure.changeNotApplied' => '无法应用更改',
			'connectFailure.switchUnconfirmed' => '无法确认是否已切换服务器',
			'connectFailure.portInUse' => ({required Object port}) => '端口 ${port} 已被占用',
			'connectFailure.notEnoughStorage' => '存储空间不足',
			'connectFailure.systemProxyRefused' => 'Windows 拒绝了系统代理',
			'connectFailure.serverNotSupported' => '不支持此服务器',
			'connectFailure.notSupportedInEngine' => ({required Object engine}) => '${engine} 不支持此服务器',
			'connectFailure.serviceNotRunning' => 'VPN 服务未运行',
			'connectFailure.alwaysOnElsewhere' => '始终开启的 VPN：其他应用',
			'connectFailure.alwaysOnBlocksProxy' => '始终开启的 VPN 会阻止代理',
			'connectFailure.appAlreadyRunning' => '${_root.appName} 已在运行',
			'connectFailure.invalidRule' => '规则无效',
			'connectionInfo.title' => '连接信息',
			'connectionInfo.provider' => '提供商',
			'connectionInfo.serverName' => '服务器名称',
			'connectionInfo.country' => '国家/地区',
			'connectionInfo.protocol' => '协议',
			'connectionInfo.ipv4' => 'IPv4',
			'connectionInfo.ipv6' => 'IPv6',
			'connectionInfo.address.pending' => '尚未获取',
			'connectionInfo.address.disabled' => '本次会话已关闭',
			'connectionInfo.address.failed' => '无法获取',
			'connectionInfo.address.absent' => '不可用',
			'connectionInfo.downloaded' => '已下载',
			'connectionInfo.uploaded' => '已上传',
			'connectionInfo.duration' => '时长',
			'connectionInfo.notSelected' => '未选择服务器',
			'connectionInfo.live.balancing' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '正在 ${n} 个服务器之间均衡', ), 
			'connectionInfo.state.connected' => '已连接',
			'connectionInfo.state.connecting' => '正在连接',
			'connectionInfo.state.tunnelGone' => 'VPN 已断开，正在连接',
			'connectionInfo.state.reconnecting' => '正在重新连接',
			'connectionInfo.state.disconnecting' => '正在断开',
			'connectionInfo.state.disconnected' => '未连接',
			'connectionInfo.state.error' => '错误',
			'logs.title' => '日志',
			'logs.level' => '日志级别',
			'logs.levelHead' => '级别',
			'logs.levels.off' => '关闭',
			'logs.levels.errors' => 'Error',
			'logs.levels.info' => 'Info',
			'logs.levels.debug' => 'Debug',
			'logs.search' => '搜索日志',
			'inspector.title' => '路由检查器',
			'inspector.search' => '搜索主机',
			'inspector.networkHead' => '网络',
			'inspector.hostHead' => '主机',
			'inspector.startRecording' => '开始记录',
			'inspector.stopRecording' => '停止',
			'inspector.timeLeft' => ({required Object time}) => '剩余 ${time}',
			'inspector.nothingRecorded' => '无记录',
			'inspector.noRoutes' => '无路由',
			'inspector.routes' => '路由',
			'inspector.routeCount' => ({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '${count} 条路由', ), 
			'stream.pause' => '暂停',
			'stream.resume' => '继续',
			'stream.clear' => '清除',
			'shareSheet.hideAppNames' => '隐藏应用名称',
			'shareSheet.copy' => '复制',
			'record.time' => '时间',
			'record.level' => '级别',
			'record.component' => '组件',
			'record.message' => '消息',
			'record.network' => '网络',
			'record.source' => '来源',
			'record.inbound' => '入站',
			'record.outbound' => '出站',
			'record.rule' => '规则',
			'record.port' => '端口',
			'record.engine' => '引擎',
			'record.copyJson' => '复制 JSON',
			'record.notReported' => ({required Object engine}) => '${engine} 未提供',
			'home.exit.title' => '退出 ${_root.appName}？',
			'home.exit.body' => 'VPN 保持开启。',
			'home.exit.verb' => '退出',
			'home.balancer' => '负载均衡',
			'home.updated' => ({required Object date}) => '更新于：${date}',
			'home.empty.title' => '没有服务器',
			'home.empty.description' => '添加你的 VPN 订阅或自己的配置',
			'home.empty.action' => '添加配置',
			'home.delete' => '删除',
			'home.confirmDelete.providerTitle' => '删除提供商？',
			'home.confirmDelete.providerBody' => '其服务器和路由分组也会一并删除。',
			'home.confirmDelete.providerInUseBody' => 'VPN 将断开连接。该提供商的服务器和规则将被删除',
			'home.confirmDelete.serverInUseBody' => 'VPN 将断开连接',
			'home.confirmDelete.providerInUseKillSwitchBody' => 'VPN 将断开连接，断网保护将阻止联网。该提供商的服务器和规则将被删除',
			'home.confirmDelete.serverInUseKillSwitchBody' => 'VPN 将断开连接，断网保护将阻止联网',
			'home.confirmDelete.providerInUseProxyBody' => '代理将断开连接。该提供商的服务器和规则将被删除',
			'home.confirmDelete.serverInUseProxyBody' => '代理将断开连接',
			'home.confirmDelete.serverTitle' => '删除服务器？',
			'home.rename' => '重命名',
			'home.deleteServer.message' => '服务器已删除',
			'home.deleteServer.undo' => '撤销',
			'home.status.notConnected' => '未连接',
			'home.status.noServer' => '无服务器',
			'home.status.collecting' => '正在收集信息',
			'home.status.switching' => '正在切换',
			'home.status.switchingTo' => ({required Object server}) => '正在切换到 ${server}',
			'home.status.waitingForNetwork' => '正在等待网络',
			'home.killSwitchHolds' => '断网保护已阻止联网',
			'home.action.changeServer' => '更换服务器',
			'home.action.changePort' => '更换端口',
			'home.action.vpnMode' => 'VPN 模式',
			'home.action.proxyMode' => '代理模式',
			'home.action.connect' => '连接',
			'addConfig.title' => '添加配置',
			'addConfig.titleShort' => '添加配置',
			'addConfig.submit' => '添加',
			'addConfig.added' => ({required Object count}) => '已添加 ${count} 个',
			'addConfig.duplicates' => ({required Object count}) => '已在分组中 ${count} 个',
			'addConfig.rejected' => ({required Object count}) => '${count} 个无法解析',
			'addConfig.unstored' => ({required Object count}) => '${count} 个无法保存',
			'addConfig.unsupportedFormat' => '不支持的格式',
			'addConfig.rejectedEntry' => ({required Object entry, required Object reason}) => '${entry}：${reason}',
			'addConfig.addedTitle' => '订阅已添加',
			'addConfig.fieldPlaceholder' => '粘贴配置或订阅链接',
			'addConfig.tvReceiveFromPhone' => '从手机或电脑接收',
			'addConfig.tvReceiveTitle' => '从其他设备接收',
			'addConfig.tvTypeLink' => '输入链接',
			'addConfig.tvImportFromFile' => '从文件导入',
			'addConfig.tvFileUnreadable' => '无法读取该文件',
			'addConfig.tvFieldPlaceholder' => '配置或订阅链接',
			'addConfig.insecureLink' => '不安全的 http 链接',
			'addConfig.localLink' => '指向本地地址的链接',
			'addConfig.fetching' => '正在获取服务器…',
			'addConfig.subscriptionKind' => '订阅',
			'addConfig.valid' => '有效',
			'addConfig.done' => '完成',
			'addConfig.camera.off' => '相机访问已关闭',
			'addConfig.camera.allow' => '允许访问',
			'addConfig.camera.unavailable' => '相机不可用',
			'addConfig.formats.toggle' => '支持的格式',
			'addConfig.formats.deepLinks' => 'Deep links',
			'addConfig.formats.serverLinks' => '服务器链接',
			'addConfig.formats.configFiles' => '配置文件',
			'addConfig.formats.docs' => ({required Object host}) => '详见 ${host}',
			'addConfig.facts.servers' => '服务器',
			'addConfig.facts.trafficLimit' => '流量限额',
			'addConfig.facts.trafficReset' => '限额重置',
			'addConfig.facts.expires' => '到期',
			'addConfig.failure.serverUnavailable' => ({required Object status}) => '服务器不可用（${status}）',
			'addConfig.failure.tooManyRequests' => ({required Object status}) => '请求过多（${status}）',
			'addConfig.failure.timeout' => '超时',
			'addConfig.failure.tls' => 'TLS 握手失败',
			'addConfig.failure.notFound' => ({required Object status}) => '未找到（${status}）',
			'addConfig.failure.rejected' => ({required Object status}) => '提供商已拒绝（${status}）',
			'addConfig.failure.other' => '无法获取',
			'addConfig.exit.title' => '停止添加？',
			'addConfig.exit.body' => '不会保存任何内容。',
			'addConfig.exit.verb' => '停止',
			'addConfig.appLinks' => ({required Object app}) => '不支持 ${app} 链接',
			'addConfig.oneLinkOnly' => '只能输入一个链接',
			'addConfig.noLinkOrConfig' => '未找到链接或配置',
			'editConfig.title' => '编辑配置',
			'editConfig.severalServers' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '找到 ${n} 个服务器，请只保留一个', ), 
			'editConfig.duplicate' => '已在“${_root.serverSelection.myOwnServers}”中',
			'editConfig.discard.title' => '放弃更改？',
			'editConfig.discard.body' => '服务器将保留原有配置。',
			'editConfig.discard.verb' => '放弃',
			'configImport.openLosesInput' => '打开链接？已输入的内容将丢失',
			'configImport.openStopsDiagnostics' => '打开链接？诊断将停止',
			'configImport.openDropsPrevious' => '打开链接？上一个链接将不会添加',
			'configImport.openEndsTvLink' => '打开链接？与电视的连接将断开',
			'configImport.openLosesReport' => '打开链接？报告将丢失',
			'configImport.openLosesReceived' => '打开链接？收到的配置将丢失',
			'configImport.fullAccessAmneziaKey' => '具有完全访问权限的 AmneziaVPN 密钥',
			'configImport.unsupportedScheme' => ({required Object scheme}) => '不支持的协议“${scheme}”',
			'configImport.notAConfigLink' => '这不是配置链接',
			'configImport.malformedLink' => '无法解析该链接',
			'configImport.missingEndpoint' => '该链接没有服务器地址',
			'storeFailure.title' => '无法加载已保存的服务器',
			'storeFailure.keyUnavailable' => '系统密钥链无响应',
			'storeFailure.unavailableHere' => '无法在此设备上访问已保存的数据',
			'storeFailure.startOver' => '重新开始',
			'storeFailure.windowsPassword' => '如果 Windows 密码已被重置，改回原密码后或许可以恢复访问。',
			'storeFailure.confirm' => '要重新开始吗？',
			'storeFailure.loss' => '此设备上的所有 ${_root.appName} 数据都将被删除，包括订阅、服务器、规则和设置。',
			'storeFailure.deleteData' => '删除数据',
			'storeFailure.unreadable' => '无法打开本地数据库。',
			'storeFailure.notSaved' => '无法写入本地数据库，此更改未保存。',
			'storeFailure.retry' => '重试',
			'providerGroup.permanent' => ({required Object name}) => '无法删除“${name}”',
			'providerGroup.nameEmpty' => '名称不能为空',
			'providerGroup.missing' => '该分组已不存在',
			'providerGroup.serverNameEmpty' => '名称不能为空',
			'providerGroup.serverMissing' => '该服务器已不存在',
			'providerGroup.serverManaged' => ({required Object name}) => '服务器由“${name}”管理',
			'providerGroup.serverConnected' => ({required Object name}) => '当前正通过“${name}”连接，断开连接后即可删除',
			'providerGroup.groupConnected' => ({required Object name}) => '当前正通过“${name}”中的服务器连接，断开连接后即可删除该分组',
			'providerGroup.serverGroupMissing' => ({required Object name}) => '“${name}”无法恢复，它所属的分组已不存在',
			'providerGroup.serverAlreadyInGroup' => ({required Object name}) => '“${name}”无法恢复，相同的链接已再次存在于该分组中',
			'subscription.updating' => '正在更新…',
			'subscription.urlInvalid' => '这不是订阅地址',
			'subscription.limit' => ({required Object value}) => '限额：${value}',
			'subscription.limitReached' => ({required Object value}) => '限额（已用尽）：${value}',
			'subscription.expires' => ({required Object date}) => '到期：${date}',
			'subscription.expired' => '已到期',
			'subscription.insecure' => '警告：提供商使用不安全的连接（http）',
			'subscription.paymentRequired' => '需要付款。请联系提供商',
			'subscription.updateFailed' => '更新失败，将重试',
			'subscription.updateRejected' => '提供商拒绝了此次更新',
			'subscription.expiresIn.days' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '${n} 天后到期', ), 
			'subscription.expiresIn.hours' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '${n} 小时后到期', ), 
			'subscription.expiresIn.minutes' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '${n} 分钟后到期', ), 
			'subscription.refill' => ({required Object date}) => '${date} 重置',
			'subscription.resetsOn' => ({required Object date}) => '重置于：${date}',
			'subscription.updatedAt' => ({required Object date}) => '更新于 ${date}',
			'subscription.geoFilesNotDownloaded' => '尚未下载',
			'subscription.noServers.unreachable' => '地址无法访问',
			'subscription.noServers.hostTimedOut' => ({required Object host}) => '${host}，超时',
			'subscription.noServers.deviceLimit' => '设备数量已达上限',
			'subscription.noServers.expired' => '订阅已到期',
			'subscription.noServers.trafficUsed' => '流量已用完',
			'subscription.noServers.resets' => ({required Object date}) => '${date} 重置',
			'subscription.noServers.noSubscription' => '此链接下没有订阅',
			'subscription.noServers.tooLarge' => '订阅过大',
			'subscription.noServers.insecureRedirect' => '链接指向不安全的 http',
			'subscription.noServers.unsupportedFormat' => '不支持的服务器格式',
			'subscription.noServers.killSwitch' => '断网保护阻止了下载',
			'subscription.noServers.connectOrTurnOff' => '请连接 VPN 或关闭断网保护',
			'subscription.noServers.restartComputer' => '请重启电脑',
			'subscription.noServers.letThrough.notLetThrough' => '断网保护未放行下载',
			'subscription.noServers.letThrough.interrupted' => '下载已中断',
			'subscription.bypassKillSwitch.update' => ({required Object name}) => '绕过断网保护更新“${name}”？',
			'subscription.bypassKillSwitch.updateAll' => '绕过断网保护更新所有订阅？',
			'subscription.bypassKillSwitch.add' => '绕过断网保护添加订阅？',
			'subscription.bypassKillSwitch.request' => ({required Object host}) => '对 ${host} 的请求将不经过 VPN。',
			'subscription.bypassKillSwitch.requestUnencrypted' => ({required Object host}) => '对 ${host} 的请求将不经过 VPN，也不加密。',
			'subscription.bypassKillSwitch.requests' => '对各提供商的请求将不经过 VPN。',
			'subscription.bypassKillSwitch.requestsPartlyUnencrypted' => '对各提供商的请求将不经过 VPN，且并非全部加密。',
			'subscription.bypassKillSwitch.connectToUpdate' => ({required Object request}) => '${request}如需通过 VPN 更新，请先连接。',
			'subscription.bypassKillSwitch.connectToLoad' => ({required Object request}) => '${request}如需通过 VPN 加载，请先连接。',
			'subscription.triedAtNext' => ({required Object time, required Object next}) => '上次尝试 ${time}，下次 ${next}',
			'subscription.triedAt' => ({required Object time}) => '上次尝试 ${time}',
			'subscription.pasteLink' => '粘贴链接',
			'serverSelection.favourites' => '收藏',
			'serverSelection.noResults' => '未找到服务器',
			'serverSelection.serverMenu.addFavourite' => '添加到收藏',
			'serverSelection.serverMenu.removeFavourite' => '从收藏中移除',
			'serverSelection.serverMenu.checkPing' => '测试延迟',
			'serverSelection.serverMenu.editConfig' => '编辑配置',
			'serverSelection.update' => '更新',
			'serverSelection.myOwnServers' => '我的服务器',
			'serverSelection.chooseProvider' => '选择提供商',
			'serverSelection.search.all' => '按名称、协议或国家/地区搜索',
			'serverSelection.search.allServers' => '搜索所有服务器',
			'serverSelection.search.inProvider' => ({required Object provider}) => '在 ${provider} 中搜索',
			'serverSelection.auto.title' => '自动',
			'serverSelection.auto.chip' => '自动',
			'serverSelection.auto.allProviders' => '所有提供商',
			'serverSelection.meta.paymentRequired' => '需要付款',
			'serverSelection.meta.trafficEnded' => '流量已用尽',
			'serverSelection.meta.traffic' => ({required Object used, required Object limit, required Object unit}) => '${used} / ${limit} ${unit}',
			'serverSelection.serverCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '${n} 个服务器', ), 
			'serverSelection.pingAll' => '全部测试延迟',
			'serverSelection.stop' => '停止',
			'serverSelection.stopPing' => ({required Object measured, required Object total}) => '停止测试延迟，${measured}/${total}',
			'serverSelection.updateAll' => '全部更新',
			'serverSelection.updateAllFailed' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '${n} 个订阅更新失败', ), 
			'serverSelection.summary.limitReached' => '限额（已用尽）',
			'serverSelection.summary.checkPing' => '测试延迟',
			'serverSelection.account' => '账户',
			'serverSelection.renew' => '续订',
			'serverSelection.support' => '支持',
			'serverSelection.details' => '详情',
			'serverSelection.share' => '分享',
			'serverSelection.shareRows.server' => '服务器',
			'serverSelection.shareRows.link' => '链接',
			'serverSelection.shareRows.config' => '配置',
			'serverSelection.change' => '更改',
			'serverSelection.unencrypted' => '未加密',
			'serverSelection.tlsUnverified' => 'TLS 未验证',
			'serverSelection.table.server' => '服务器',
			'serverSelection.table.ping' => '延迟',
			'serverSelection.table.updated' => '更新',
			'ping.unit' => 'ms',
			'ping.unavailable' => '无',
			'statusBar.subscriptions' => '订阅',
			'statusBar.none' => '暂无',
			'statusBar.manageAll' => '全部管理',
			'statusBar.more' => ({required Object n}) => '还有 ${n} 个',
			'statusBar.nothingRunningLow' => '没有即将用尽的',
			'duration.hours' => '时',
			'url.schemeUnsupported' => '仅支持 http 和 https 地址',
			'geo.sourceMissing' => '该 geo 数据库已不存在',
			'geo.prepFailed' => '无法准备 geo 数据库',
			'geo.filesDamaged' => 'Geo 文件已损坏',
			'geo.sitesBypassVpn' => '部分流量绕过 VPN',
			'geo.sitesBypassProxy' => '部分流量绕过代理',
			'geo.refresh.tooLarge' => 'geo 数据库太大，无法下载',
			'geo.refresh.unreachable' => '无法下载 geo 数据库',
			'geo.refresh.unparseable' => '下载的文件不是有效的 geo 数据库',
			'routingRules.groupMissing' => '该分组已不存在',
			'routingRules.groupManaged' => ({required Object name}) => '“${name}”的规则会在每次更新时被替换',
			'routingRules.ruleMissing' => '该规则已不存在',
			'routingRules.valueEmpty' => '值不能为空',
			'routingRules.appCannotReject' => '应用规则只能分流流量，不能拦截',
			'routingRules.entryInvalid' => ({required Object value}) => '“${value}”不是本应用可以使用的规则',
			'balancer.xrayTitle' => 'Xray 负载均衡',
			'balancer.mihomoTitle' => 'Mihomo 负载均衡',
			'balancer.kDefault' => '默认',
			'balancer.leastping' => '最低延迟',
			'balancer.random' => '随机',
			'balancer.roundrobin' => '轮询',
			'balancer.urlTest' => 'URL 测试',
			'balancer.fallback' => '故障转移',
			'balancer.loadBalance' => '负载均衡',
			'balancer.loadBalanceHash' => '负载均衡（哈希）',
			'settings.title' => '设置',
			'settings.interfaceSection' => '界面',
			'settings.connectionSection' => '连接',
			'settings.announcementsSection' => '公告',
			'settings.reduceMotion.title' => '减弱动态效果',
			'settings.reduceMotion.description' => '静态徽标和连接按钮',
			'settings.minimizeToTrayOnClose' => '关闭时最小化到托盘',
			'settings.launchAtSignIn' => '登录时启动',
			'settings.homeStyle.title' => '主页样式',
			'settings.homeStyle.button' => '按钮',
			'settings.homeStyle.list' => '列表',
			'settings.homeStyle.table' => '表格',
			'settings.connectButton.title' => '连接按钮',
			'settings.connectButton.glitchDog' => 'Glitch Dog',
			'settings.connectButton.powerComet' => 'Power Comet',
			'settings.advancedSettings.title' => '高级设置',
			'settings.advancedSettings.description' => '完整的路由、DNS 和连接选项',
			'settings.language.title' => '语言',
			'settings.language.en' => 'English',
			'settings.language.ru' => 'Русский',
			'settings.language.de' => 'Deutsch',
			'settings.language.es' => 'Español',
			'settings.language.tr' => 'Türkçe',
			'settings.language.zh' => '中文',
			'settings.theme.title' => '应用主题',
			'settings.theme.dark' => '深色',
			'settings.theme.lightNeutral' => '浅色中性',
			'settings.theme.lightRose' => '浅色玫瑰',
			'settings.theme.lightCyan' => '浅色青',
			'settings.scale.title' => '界面缩放',
			'settings.hwid.title' => '向提供商共享 HWID',
			'settings.hwid.description' => '让提供商能够执行设备数量限制',
			'settings.hwid.change.title' => '更换 HWID',
			'settings.hwid.change.confirm.title' => '更换 HWID？',
			'settings.hwid.change.confirm.body' => '提供商会多计一台设备；若已达设备数量上限，请在账户中移除旧设备，以继续获取服务器。',
			'settings.hwid.change.confirm.action' => '更换',
			'settings.hwid.turnOff.title' => '关闭 HWID 共享？',
			'settings.hwid.turnOff.body' => '有设备数量限制的提供商会发送通知，而不是服务器。',
			'settings.routing.title' => '路由',
			'settings.routing.catchAll.title' => '默认去向',
			'settings.routing.catchAll.description' => '没有任何规则匹配时流量的去向',
			'settings.routing.userRules' => '我的规则',
			'settings.routing.providerRules' => '提供商规则',
			'settings.routing.rulesLabel' => '规则',
			'settings.routing.noRules' => '无规则',
			'settings.routing.noRulesAllDirect' => '无规则，所有流量直连',
			'settings.routing.addRule' => '添加规则',
			'settings.routing.openRule' => '打开规则',
			'settings.routing.invalid.geosite' => '在 geosite 文件中未找到该类别',
			'settings.routing.invalid.geoip' => '在 geoip 文件中未找到该国家/地区',
			'settings.routing.invalid.comma' => '不能包含以下字符：,',
			'settings.routing.invalid.regexpSpace' => '逗号旁不能有空格',
			'settings.routing.invalid.other' => '无法应用此规则',
			'settings.routing.invalid.domain' => '不是域名',
			'settings.routing.invalid.ipAddress' => '不是 IP 地址',
			'settings.routing.invalid.dnsServer' => '不是 DNS 服务器地址',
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
			'settings.routing.ruleOutcome.route' => '服务器',
			'settings.routing.appPicker.search' => '搜索',
			'settings.routing.appPicker.hideSystemApps' => '隐藏系统应用',
			'settings.routing.appPicker.installed' => '已安装',
			'settings.routing.appPicker.running' => '正在运行',
			'settings.routing.appPicker.useName' => ({required Object name}) => '使用 ${name}',
			'settings.routing.appPicker.empty' => '未找到应用',
			'settings.routing.appPicker.unsupported' => '此设备不支持选择应用',
			'settings.routing.appPicker.loadFailed' => '无法加载已安装的应用',
			'settings.routing.entityHint' => '值',
			'settings.routing.textView.block' => 'block',
			'settings.routing.textView.unknownType' => ({required Object line}) => '“${line}”不是规则类型',
			'settings.routing.textView.unknownAction' => ({required Object line}) => '“${line}”不是操作',
			'settings.routing.textView.malformed' => ({required Object line}) => '“${line}”不是有效规则',
			'settings.routing.textView.appCannotBlock' => ({required Object line}) => '“${line}”是应用规则，无法拦截流量',
			'settings.routing.geo.geoip' => 'Geoip.dat',
			'settings.routing.geo.geosite' => 'Geosite.dat',
			'settings.routing.geo.updated' => ({required Object date}) => '更新于 ${date}',
			'settings.routing.geo.never' => '尚未下载',
			'settings.routing.geo.downloading' => '下载中…',
			'settings.routing.geo.title' => 'Geo 文件',
			'settings.routing.geo.progress' => ({required Object done, required Object total}) => '${done} MB / ${total} MB',
			'settings.routing.viewMode.table' => '表格',
			'settings.routing.viewMode.text' => '文本',
			'settings.routing.scope.provider' => ({required Object provider}) => '${provider} 服务器',
			'settings.routing.scope.all' => '所有服务器',
			'settings.routing.scope.selected' => '所选服务器',
			'settings.routing.scope.none' => '无服务器',
			'settings.routing.scope.appliesToNone' => '不适用于任何服务器',
			'settings.routing.appliesTo' => '适用于',
			'settings.routing.orderNote' => '采用第一个适用的分组',
			'settings.routing.fakeIp.title' => '启用 FakeIp',
			'settings.routing.fakeIp.description' => '在路由检查器中显示域名',
			'settings.routing.fakeIp.dnsLeak' => 'DNS 泄漏：网络运营商将看到所选应用访问的网站',
			'settings.routing.dns.title' => 'DNS',
			'settings.routing.dns.servers' => '通过 VPN 的 DNS',
			'settings.routing.dns.directServers' => '绕过 VPN 的 DNS',
			'settings.routing.dns.dotNote' => 'DoT：仅 Mihomo',
			'settings.routing.dns.hosts.title' => '自定义 DNS 记录',
			'settings.routing.dns.hosts.add' => '添加记录',
			'settings.routing.dns.hosts.removed' => '记录已移除',
			'settings.routing.domainStrategy.label' => '域名策略',
			'settings.routing.domainStrategy.engineNote' => '仅限 Xray-Core',
			'settings.routing.domainStrategy.warning' => 'IpIfNonMatch 和 IpOnDemand 可能导致 DNS 泄露',
			'settings.routing.domainStrategy.asis' => 'AsIs',
			'settings.routing.domainStrategy.ifNonMatch' => 'IpIfNonMatch',
			'settings.routing.domainStrategy.onDemand' => 'IpOnDemand',
			'settings.routing.dnsServer.title' => 'DNS 服务器',
			'settings.routing.dnsServer.automatic' => '自动',
			'settings.routing.dnsServer.provider' => '提供商',
			'settings.routing.dnsServer.custom' => '自定义',
			'settings.routing.dnsServer.notSetByProvider' => '提供商未设置',
			'settings.routing.dnsServer.outOfForce.everyProviderAuto' => _root.settings.routing.outOfForce.everyProviderAuto,
			'settings.routing.dnsServer.outOfForce.chosenServers' => _root.settings.routing.outOfForce.chosenServers,
			'settings.routing.dnsServer.outOfForce.instead' => '代替提供商',
			'settings.routing.group.kNew' => '新建分组',
			'settings.routing.group.rename' => '重命名',
			'settings.routing.group.export' => '导出',
			'settings.routing.group.delete' => '删除',
			'settings.routing.group.deleteTitle' => ({required Object name}) => '删除“${name}”？',
			'settings.routing.group.deleteBody' => '其规则会一并删除。',
			'settings.routing.group.providerReset' => '订阅更新时，更改会被重置',
			'settings.routing.group.exportWithout' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '导出时不包含 ${n} 条规则？', ), 
			'settings.routing.group.notInFile' => '文件中不会包含指向服务器、“自动”和代理链的规则',
			'settings.routing.newGroup.name' => '名称',
			'settings.routing.newGroup.rules' => '规则',
			'settings.routing.newGroup.empty' => '空',
			'settings.routing.newGroup.fromGroup' => '从其他分组复制规则',
			'settings.routing.newGroup.fromFile' => '从文件导入',
			'settings.routing.newGroup.fromLink' => '从链接导入',
			'settings.routing.newGroup.create' => '创建',
			'settings.routing.newGroup.createdOff' => '分组将处于关闭状态',
			'settings.routing.profile.leftOut' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '已排除 ${n} 个条目', ), 
			'settings.routing.preview.action' => '查看适用于服务器的规则',
			'settings.routing.preview.title' => '生效内容',
			'settings.routing.preview.groups' => '分组',
			'settings.routing.preview.from' => ({required Object group}) => '来自 ${group}',
			'settings.routing.preview.throughVpn' => '通过 VPN',
			'settings.routing.preview.bypassVpn' => '绕过 VPN',
			'settings.routing.preview.block' => '拦截',
			'settings.routing.preview.direct' => '直连',
			'settings.routing.preview.proxy' => '代理',
			'settings.routing.preview.everythingElse' => '其余全部',
			'settings.routing.chooseApps' => '选择应用',
			'settings.routing.chooseProcesses' => '选择进程',
			'settings.routing.mode.title' => '路由模式',
			'settings.routing.mode.proxy' => '全部走 VPN',
			'settings.routing.mode.direct' => '仅所选',
			'settings.routing.list.bypass' => '绕过 VPN',
			'settings.routing.list.through' => '通过 VPN',
			'settings.routing.list.block' => '拦截',
			'settings.routing.outcome.direct' => '直连',
			'settings.routing.outcome.proxy' => '代理',
			'settings.routing.outcome.block' => '拦截',
			'settings.routing.route.title' => '路由至',
			'settings.routing.route.server' => '服务器',
			'settings.routing.route.chain' => '代理链',
			'settings.routing.route.discardChain' => '代理链将不会保存。',
			'settings.routing.route.chooseServer' => '选择服务器',
			'settings.routing.route.choose' => '选择',
			'settings.routing.route.addServer' => '添加服务器',
			'settings.routing.route.inChain' => '已在代理链中',
			_ => null,
		} ?? switch (path) {
			'settings.routing.route.exitNote' => '流量按顺序经过各服务器，从最后一个流出',
			'settings.routing.route.group' => ({required Object provider}) => '${provider} 自动',
			'settings.routing.route.missing.server' => '未找到服务器，流量已拦截',
			'settings.routing.route.missing.chain' => '未找到代理链中的服务器，流量已拦截',
			'settings.routing.entryKind.site' => '网站',
			'settings.routing.entryKind.app' => '应用',
			'settings.routing.entryKind.country' => '国家/地区',
			'settings.routing.entryKind.ip' => 'IP 地址',
			'settings.routing.entryStatus.ipOnly' => '仅 IP',
			'settings.routing.entryStatus.overrides' => ({required Object provider}) => '覆盖 ${provider} 的规则',
			'settings.routing.entryStatus.progress' => ({required Object done, required Object total}) => '${done} / ${total} MB',
			'settings.routing.entryLeftOut.android' => 'Android 不支持',
			'settings.routing.entryLeftOut.proxy' => '代理模式下不支持',
			'settings.routing.entryLeftOut.engine' => ({required Object engine}) => '${engine} 不支持',
			'settings.routing.entryLeftOut.chainEngine' => ({required Object engine}) => '${engine} 不支持代理链',
			'settings.routing.entryLeftOut.geoMissing' => '缺少 geo 文件',
			'settings.routing.moreRules' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '高级模式中还有 ${n} 条规则', ), 
			'settings.routing.namedInTable' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '${n} 条指向服务器的规则在“表格”中', ), 
			'settings.routing.adsPreset' => '广告和跟踪器',
			'settings.routing.ownServers' => '仅其服务器',
			'settings.routing.outOfForce.everyProviderAuto' => '在通用“自动”下不生效',
			'settings.routing.outOfForce.chosenServers' => '对所选服务器不生效',
			'settings.routing.outOfForce.providerAuto' => '此提供商的自动',
			'settings.routing.priority' => '优先级',
			'settings.routing.removed' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '已移除 ${n} 条规则', ), 
			'settings.routing.splitTunneling' => '分流',
			'settings.routing.appCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '${n} 个应用', ), 
			'settings.routing.wizard.step' => ({required Object step, required Object steps}) => '第 ${step} 步，共 ${steps} 步',
			'settings.routing.wizard.domain' => '域名',
			'settings.routing.wizard.ipRange' => 'IP 地址或范围',
			'settings.routing.wizard.appsNotBlocked' => '无法拦截应用',
			'settings.routing.wizard.addCount' => ({required Object count}) => '添加 ${count} 项',
			'settings.routing.wizard.browse' => '浏览…',
			'settings.routing.wizard.ruleType' => '规则类型',
			'settings.routing.wizard.movesHere.bypass' => '将从“绕过 VPN”移入',
			'settings.routing.wizard.movesHere.through' => '将从“通过 VPN”移入',
			'settings.routing.wizard.movesHere.block' => '将从“拦截”移入',
			'settings.routing.form.type' => '类型',
			'settings.routing.form.value' => '值',
			'settings.routing.form.action' => '操作',
			'settings.routing.form.editTitle' => '编辑规则',
			'settings.routing.selected' => ({required Object count}) => '已选 ${count} 项',
			'settings.routing.filter.all' => '全部',
			'settings.routing.filter.errors' => '错误',
			'settings.routing.filter.unsupported' => '不支持',
			'settings.dns.serverPlaceholder' => '1.1.1.1',
			'settings.dns.serverFormats' => '支持的格式：ip（端口可选）、https://、quic://、tls://、tcp://',
			'settings.disableIpv6.title' => '禁用 IPv6',
			'settings.disableIpv6.description' => '防止 IPv6 泄露',
			'settings.disableUdp.title' => '禁用 UDP',
			'settings.disableUdp.warning' => '会导致 QUIC、DoH 和 WebRTC 无法使用',
			'settings.tlsFingerprint.title' => 'TLS 指纹',
			'settings.tlsFingerprint.description' => '替换服务器的指纹',
			'settings.tlsFingerprint.fromServer' => '来自服务器',
			'settings.pingAddress.title' => '延迟测试地址',
			'settings.pingAddress.description' => '同时用于检测连接',
			'settings.pingAddress.kDefault' => '默认',
			'settings.pingAddress.custom' => '自定义',
			'settings.connectOnLaunch' => '启动时连接',
			'settings.autostart.title' => '自动启动',
			'settings.autostart.description' => '随设备启动',
			'settings.autostart.vpnAccess.title' => 'VPN 权限',
			'settings.autostart.vpnAccess.allowed' => '已允许',
			'settings.autostart.vpnAccess.notAllowed' => '未允许',
			'settings.autostart.batteryUsage.title' => '电池用量',
			'settings.autostart.batteryUsage.unrestricted' => '无限制',
			'settings.autostart.batteryUsage.optimized' => '优化',
			'settings.autostart.batteryUsage.restricted' => '受限',
			'settings.autostart.xiaomiAutostart' => '自启动',
			'settings.autostart.unreadable' => '无法检查',
			'settings.autostart.on' => '开启',
			'settings.autostart.off' => '关闭',
			'settings.tab.general' => '常规',
			'settings.tab.connection' => '连接',
			'settings.tab.about' => '关于',
			'settings.aboutSection' => '关于',
			'settings.engine.title' => '引擎',
			'settings.engine.auto' => '自动',
			'settings.engine.unavailable' => '此版本未包含',
			'settings.mimic.title' => '伪装成其他应用',
			'settings.mimic.description' => '主屏幕上的名称和图标',
			'settings.mimic.weather' => 'Fast Weather',
			'settings.mimic.camera' => 'Easy Cam',
			'settings.mimic.glitch' => _root.appName,
			'settings.mimic.confirm.title' => ({required Object identity}) => '切换为 ${identity}？',
			'settings.mimic.confirm.body' => '应用将关闭，VPN 保持开启。',
			'settings.mimic.confirm.action' => '切换',
			'settings.mimic.confirm.proxyBody' => '应用将关闭，代理保持开启。',
			'settings.mimic.confirm.offBody' => '应用将关闭。',
			'settings.mimic.confirm.disclosure' => ({required Object status}) => '${status}Android 仍会在通知和应用列表中显示 ${_root.appName}。',
			'settings.updates.title' => '下载更新',
			'settings.updates.description' => '订阅和 geo 文件',
			'settings.updates.direct' => '直连',
			'settings.updates.proxy' => '通过我的代理',
			'settings.updates.server' => '通过服务器',
			'settings.updates.providerReset' => ({required Object provider}) => '更新现在通过“${provider} 自动”进行',
			'settings.updates.ownReset' => '更新现在直连',
			'settings.updates.proxyInvalid' => '不是代理地址',
			'settings.backgroundWifiOnly' => '仅在 Wi-Fi 下后台下载',
			'settings.about.core' => '内核',
			'settings.about.support' => '支持',
			'settings.about.collectDiagnostics' => '收集诊断信息',
			'settings.about.telegramGroup' => 'Telegram 群组',
			'settings.about.licences.title' => '开源许可',
			'settings.about.licences.backLabel' => '许可',
			'settings.about.licences.note' => '本应用整体采用 GPL-3.0 许可',
			'settings.about.licences.sourceCode' => '源代码',
			'settings.about.licences.goModules' => 'Go 模块',
			'settings.about.licences.groups.app' => '应用',
			'settings.about.licences.groups.core' => '内核与引擎',
			'settings.about.licences.groups.fonts' => '字体与图标',
			'settings.about.licences.groups.packages' => 'Flutter 软件包',
			'settings.about.update.checkNow' => '立即检查',
			'settings.about.update.check' => '检查更新',
			'settings.about.update.upToDate' => '已是最新',
			'settings.about.update.checking' => '检查中…',
			'settings.about.update.available' => ({required Object version}) => '${version} 可用',
			'settings.about.update.securityFix' => ({required Object version}) => '${version} 修复了安全漏洞',
			'settings.about.update.whatsNew' => '更新内容',
			'settings.about.update.failed' => '无法连接 GitHub',
			'settings.about.update.off' => '自动检查已关闭',
			'settings.killSwitch.title' => '断网保护',
			'settings.killSwitch.description' => '在 Android VPN 设置中设置',
			'settings.killSwitch.on' => '开启',
			'settings.killSwitch.off' => '关闭',
			'settings.killSwitch.windowsDescription' => 'VPN 关闭时无法上网',
			'settings.killSwitch.unavailable' => 'VPN 服务未运行',
			'settings.killSwitch.needsRestart' => 'VPN 服务需要重启',
			'settings.killSwitch.serviceNotAutomatic' => 'VPN 服务不会自动启动',
			'settings.killSwitch.confirm.title' => '开启断网保护？',
			'settings.killSwitch.confirm.body' => '即使断开连接或重启，应用也只能通过 VPN 访问互联网。${_root.appName} 也会在登录时启动。如果应用没有打开，请在“开始”菜单中搜索“断网保护”。',
			'settings.killSwitch.confirm.action' => '开启',
			'settings.killSwitch.launchOff.title' => '重启后断网保护仍保持开启',
			'settings.killSwitch.connectFirst' => '断网保护已开启，请先连接。',
			'settings.killSwitch.keep.title' => '保留断网保护吗？',
			'settings.killSwitch.keep.body' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '若不保留，将在 ${n} 秒后关闭。', ), 
			'settings.killSwitch.keep.turnOff' => '关闭',
			'settings.killSwitch.keep.keep' => '保留',
			'settings.killSwitch.notKept' => '断网保护已关闭，未保留。',
			'settings.notifications.announcementsOn' => ({required Object on, required Object total}) => '已开启 ${on} / ${total}',
			'settings.notifications.off' => '关闭',
			'settings.notifications.testVersions' => '测试版本',
			'settings.notifications.systemSection' => '系统通知',
			'settings.notifications.sound' => '有声音',
			'settings.notifications.silent' => '静音',
			'routingImport.title' => '导入路由配置',
			'routingImport.name' => '名称',
			'routingImport.rules' => '规则',
			'routingImport.dnsThroughVpn' => '通过 VPN 的 DNS',
			'routingImport.dnsBypassVpn' => '绕过 VPN 的 DNS',
			'routingImport.nameTaken' => '已存在同名分组',
			'routingImport.outsideVpn' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '${n} 条规则会让流量绕过 VPN', ), 
			'routingLink.refused.geoAddress' => 'Geo 文件地址被拒绝',
			'routingLink.refused.resolvers' => 'DNS 服务器列表被拒绝',
			'routingLink.refused.domainStrategy' => '域名策略被拒绝',
			'routingLink.refused.profile' => '路由配置被拒绝',
			'diagnostics.title' => '诊断',
			'diagnostics.reportTitle' => '诊断报告',
			'diagnostics.checkAddresses' => '检测地址',
			'diagnostics.addAddress' => '添加地址',
			'diagnostics.addressRemoved' => '地址已移除',
			'diagnostics.run' => '运行',
			'diagnostics.stop' => '停止',
			'diagnostics.waiting' => '等待中',
			'diagnostics.connect' => '连接',
			'diagnostics.checks' => '检测',
			'diagnostics.progress' => ({required num n, required Object done}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '${done} / ${n} 个服务器', ), 
			'diagnostics.serversToCheck' => ({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '${n} 个服务器，将检查 ${checked} 个', ), 
			'diagnostics.answering' => ({required num n, required Object answering}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '${answering} / ${n} 个服务器有响应', ), 
			'diagnostics.stoppedAt' => ({required num n, required Object checked}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '已停止：${checked} / ${n} 个服务器', ), 
			'diagnostics.openProviderSupport' => '打开提供商支持页',
			'diagnostics.saveFailed' => '无法保存报告',
			'diagnostics.failure.refused' => '连接被拒绝',
			'diagnostics.failure.unreachable' => '无法访问',
			'diagnostics.failure.tlsHandshake' => 'TLS 握手失败',
			'diagnostics.failure.nameNotResolved' => 'DNS 解析失败',
			'diagnostics.failure.closed' => '连接已关闭',
			'diagnostics.failure.notCarried' => '不支持该协议',
			'diagnostics.failure.engineRefused' => '引擎拒绝启动',
			'diagnostics.failure.other' => '连接失败',
			'diagnostics.discard.title' => '放弃报告？',
			'diagnostics.discard.body' => '报告尚未保存或分享。',
			'diagnostics.discard.verb' => '放弃',
			'accessibility.addFavourite' => '添加到收藏',
			'accessibility.removeFavourite' => '从收藏中移除',
			'accessibility.pingServer' => '测试服务器延迟',
			'accessibility.add' => '添加配置',
			'accessibility.scanQr' => '扫描二维码',
			'accessibility.notifications' => '通知',
			'accessibility.back' => '返回',
			'accessibility.backToTop' => '返回顶部',
			'accessibility.close' => '关闭',
			'accessibility.minimize' => '最小化',
			'accessibility.paste' => '粘贴',
			'accessibility.update' => '更新',
			'accessibility.copy' => '复制',
			'accessibility.share' => '分享',
			'accessibility.showAddress' => '显示地址',
			'accessibility.hideAddress' => '隐藏地址',
			'accessibility.moreOptions' => '更多选项',
			'accessibility.connect' => '连接',
			'accessibility.disconnect' => '断开',
			'accessibility.cancelConnection' => '取消连接',
			'accessibility.retry' => '重试',
			'accessibility.connecting' => '正在连接',
			'tray.status.notConnected' => '未连接',
			'tray.status.connecting' => ({required Object server}) => '正在连接 ${server}…',
			'tray.status.switching' => ({required Object server}) => '正在切换到 ${server}',
			'tray.status.connected' => ({required Object server}) => '已连接到 ${server}',
			'tray.status.failed' => '连接失败',
			'tray.connect' => '连接',
			'tray.disconnect' => '断开',
			'tray.showWindow' => '显示窗口',
			'tray.quit' => '退出 ${_root.appName}',
			'tray.tooltip' => ({required Object status}) => '${_root.appName}\n${status}',
			'tray.firstClose.title' => '仍在托盘中运行',
			'tray.firstClose.body' => '要退出，请使用托盘图标的菜单。',
			'tray.proxy' => ({required Object address}) => '代理 ${address}',
			'tray.systemProxy' => ({required Object address}) => '系统代理 ${address}',
			'tray.signInNeedsAdministrator' => 'VPN 未连接。需要管理员权限',
			'tray.signInKillSwitch' => '断网保护已阻止联网',
			'notification.title' => _root.appName,
			'notification.channel' => 'VPN 状态',
			'notification.connecting' => '正在连接…',
			'notification.connected' => '已连接',
			'notification.disconnecting' => '正在断开…',
			'notification.disconnectAction' => '断开',
			'notification.units.bytes' => 'B',
			'notification.units.kilobytes' => 'KB',
			'notification.units.megabytes' => 'MB',
			'notification.units.gigabytes' => 'GB',
			'notification.units.terabytes' => 'TB',
			'notification.channelUpdates' => '应用更新',
			'notification.channelAnnouncements' => '公告',
			'notification.proxy' => ({required Object address}) => '代理 ${address}',
			'notificationCentre.title' => '通知',
			'notificationCentre.empty' => '没有通知',
			'notificationCentre.time.now' => '刚刚',
			'notificationCentre.time.minutes' => ({required Object n}) => '${n} 分钟前',
			'notificationCentre.time.hours' => ({required Object n}) => '${n} 小时前',
			'notificationCentre.time.days' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '${n} 天前', ), 
			'notificationCentre.time.yesterday' => '昨天',
			'notificationCentre.markAllRead' => '全部标为已读',
			'notificationCentre.settings' => '通知设置',
			'notificationCentre.clearAll' => '全部清除',
			'notificationCentre.cleared' => '通知已清除',
			'notificationCentre.dismiss' => '移除',
			'notificationCentre.unread' => '未读',
			'notificationCentre.group.today' => '今天',
			'notificationCentre.group.thisWeek' => '本周',
			'notificationCentre.kind.version.title' => '新版本',
			'notificationCentre.kind.version.text' => ({required Object version}) => '${_root.appName} ${version} 已推出',
			'notificationCentre.kind.security.title' => '安全更新',
			'notificationCentre.kind.security.text' => ({required Object version}) => '${_root.appName} ${version} 修复了一个安全漏洞',
			'notificationCentre.kind.refused.text' => '无法更新订阅',
			'notificationCentre.kind.refused.code' => ({required Object code}) => 'HTTP ${code}',
			'notificationCentre.several' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '${n} 条新通知', ), 
			'notificationCentre.private' => '新通知',
			'subscriptionDetails.title' => '订阅详情',
			'subscriptionDetails.section.subscription' => '订阅',
			'subscriptionDetails.section.updates' => '更新',
			'subscriptionDetails.section.routingProfile' => '路由配置',
			'subscriptionDetails.section.connection' => '连接',
			'subscriptionDetails.row.address' => '地址',
			'subscriptionDetails.row.updated' => '已更新',
			'subscriptionDetails.row.interval' => '间隔',
			'subscriptionDetails.row.throughVpn' => '通过 VPN',
			'subscriptionDetails.row.bypassVpn' => '绕过 VPN',
			'subscriptionDetails.row.tlsFingerprint' => 'TLS 指纹',
			'subscriptionDetails.intervalAuto' => '自动',
			'subscriptionDetails.fromSettings' => '来自设置',
			'linkConfirm.section.server' => '服务器',
			'linkConfirm.row.name' => '名称',
			'linkConfirm.row.sni' => 'SNI',
			'linkConfirm.row.path' => '路径',
			'hotspot.title' => 'Wi-Fi 热点',
			'hotspot.state.running' => '运行中',
			'hotspot.state.runningNoInternet' => '运行中，无网络',
			'hotspot.state.runningNoVpn' => '运行中，未使用 VPN',
			'hotspot.state.starting' => '正在启动…',
			'hotspot.state.failed' => '无法启动',
			'hotspot.state.failedWith' => ({required Object reason}) => '无法启动：${reason}',
			'hotspot.reason.wifiOff' => 'Wi-Fi 已关闭',
			'hotspot.reason.busy' => 'Wi-Fi 适配器正忙',
			'hotspot.reason.noAdapter' => '没有 Wi-Fi 适配器',
			'hotspot.reason.noConnection' => '没有网络连接',
			'hotspot.reason.cannotHost' => '适配器不支持热点',
			'hotspot.reason.bandUnavailable' => '该频段无法与当前 Wi-Fi 同时使用',
			'hotspot.reason.sharingBroken' => 'Windows 共享服务已损坏',
			'hotspot.reason.serviceUnavailable' => 'VPN 服务无响应',
			'hotspot.reason.needsAdmin' => '需要管理员权限',
			'hotspot.unavailable.noAdapter' => '没有 Wi-Fi 适配器',
			'hotspot.unavailable.hardware' => 'Wi-Fi 适配器不支持',
			'hotspot.unavailable.noConnection' => '没有网络连接',
			'hotspot.retry' => '重试',
			'hotspot.share' => '分享 Wi-Fi',
			'hotspot.network' => 'Wi-Fi 网络',
			'hotspot.name' => '网络名称',
			'hotspot.password' => '密码',
			'hotspot.passwordShort' => ({required Object min}) => '至少 ${min} 个字符',
			'hotspot.passwordLong' => ({required Object max}) => '最多 ${max} 个字符',
			'hotspot.passwordChars' => '仅限拉丁字母、数字和符号',
			'hotspot.blockLimit' => ({required Object max}) => '最多可阻止 ${max} 台设备',
			'hotspot.band' => '频段',
			'hotspot.bandAuto' => '自动',
			'hotspot.band24' => '2.4 GHz',
			'hotspot.band5' => '5 GHz',
			'hotspot.blockWithoutVpn' => '无 VPN 时阻止连接',
			'hotspot.blockLockedByKillSwitch' => '断网保护已开启',
			'hotspot.devices' => '设备',
			'hotspot.deviceCount' => ({required Object count, required Object max}) => '${count} / ${max}',
			'hotspot.noDevices' => '没有已连接的设备',
			'hotspot.unnamedDevice' => '未命名设备',
			'hotspot.block' => '阻止',
			'hotspot.unblock' => '取消阻止',
			'hotspot.blocked' => '已阻止',
			'hotspot.showPassword' => '显示密码',
			'hotspot.hidePassword' => '隐藏密码',
			'hotspot.newPassword' => '新密码',
			'proxy.mode.title' => '连接模式',
			'proxy.mode.vpn' => 'VPN',
			'proxy.mode.proxy' => '代理',
			'proxy.mode.systemProxy' => '系统代理',
			'proxy.scope' => '未使用代理的应用将直连',
			'proxy.auth' => '身份验证',
			'proxy.noAuth' => '无身份验证',
			'proxy.login' => '用户名',
			'proxy.characters' => '拉丁字母、数字和 - . _ ~',
			'proxy.warning.blockWithoutVpn' => '已开启“屏蔽未使用 VPN 的所有连接”',
			'proxy.warning.killSwitch' => '断网保护会阻止代理',
			'proxy.port.inUse' => '端口已被其他应用占用',
			'proxy.port.range' => '1024 至 65535',
			'proxy.disableAuth.title' => '关闭身份验证？',
			'proxy.disableAuth.body' => '此设备上的任何应用都可以使用代理。',
			'proxy.notRunning' => '代理未运行',
			'proxy.systemNotRunning' => '系统代理未运行',
			'proxy.copyAsUrl' => '复制为 URL',
			'deviceLink.sendToTv' => '发送到电视',
			'deviceLink.receiveFromTv' => '从电视接收',
			'deviceLink.sendToAnotherDevice' => '发送到其他设备',
			'deviceLink.chooseSendToTv' => '在另一台设备上的 ${_root.appName} 中选择“发送到电视”，然后输入地址和配对码',
			'deviceLink.chooseReceiveFromTv' => '在另一台设备上的 ${_root.appName} 中选择“从电视接收”，然后输入地址和配对码',
			'deviceLink.scanWithCamera' => '用手机相机扫描',
			'deviceLink.sameNetwork' => '两台设备在同一网络',
			'deviceLink.address' => '地址',
			'deviceLink.code' => '配对码',
			'deviceLink.closesIn' => ({required Object time}) => '${time} 后关闭',
			'deviceLink.codeExpired' => '配对码已过期',
			'deviceLink.newCode' => '新配对码',
			'deviceLink.send' => '发送',
			'deviceLink.records' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '${n} 条记录', ), 
			'deviceLink.sentTo' => ({required Object name}) => '已发送到 ${name}',
			'deviceLink.pressAddOnTv' => '在电视上按“添加”',
			'deviceLink.codeSource' => '显示在电视上二维码下方',
			'deviceLink.connect' => '连接',
			'deviceLink.wrongCode' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '配对码错误，还剩 ${n} 次机会', ), 
			'deviceLink.codeExpiredHint' => '配对码已过期。请在电视上按“新配对码”',
			'deviceLink.pressNewCode' => '请在电视上按“新配对码”',
			'deviceLink.tvNotReached' => '无法连接电视',
			'deviceLink.scanAgain' => '重新扫描',
			'deviceLink.tooLarge' => '内容过大，无法传输',
			'deviceLink.connectionLost' => '连接中断，请重试',
			'deviceLink.unreadableData' => '无法读取数据',
			'deviceLink.closed' => '连接已关闭',
			'deviceLink.to' => ({required Object name}) => '发送至：${name}',
			'deviceLink.from' => ({required Object name}) => '来自：${name}',
			'deviceLink.receivingFrom' => ({required Object name}) => '正在从 ${name} 接收',
			'deviceLink.receivingFromAnotherDevice' => '正在从其他设备接收',
			'deviceLink.tvName' => '电视',
			'deviceLink.noNetwork' => '无网络连接',
			'deviceLink.noNetworkHint' => '将电视连接到 Wi-Fi 或以太网',
			'deviceLink.sendingTo' => ({required Object name}) => '正在发送到 ${name}',
			'deviceLink.sendingToAnotherDevice' => '正在发送到其他设备',
			'scanner.title' => '扫描二维码',
			'scanner.notGlitchCode' => '不是 ${_root.appName} 二维码',
			'scanner.connecting' => '正在连接',
			'onboarding.addServers.title' => '添加服务器',
			'onboarding.addServers.pasteLink' => '粘贴链接或配置',
			'onboarding.addServers.scanDescription' => '来自提供商或其他设备',
			'onboarding.changeLater' => '之后可在设置中更改',
			'onboarding.homeStyle.captionButton' => '大号连接按钮',
			'onboarding.homeStyle.captionList' => '主页上的服务器',
			'onboarding.homeStyle.captionTable' => '表格中的服务器',
			'onboarding.mode.title' => '设置模式',
			'onboarding.mode.standard' => '标准',
			'onboarding.mode.standardDescription' => '连接并选择服务器',
			'onboarding.mode.advanced' => '高级',
			'onboarding.otherWays' => '其他方式',
			'onboarding.vpnDisclosure.title' => 'VPN 连接',
			'onboarding.vpnDisclosure.line' => '${_root.appName} 通过 Android 的 VPN 服务连接。',
			'onboarding.vpnDisclosure.routeTitle' => '流量通过所选服务器',
			'onboarding.vpnDisclosure.routeDescription' => '具体哪些流量，由路由规则决定。',
			'onboarding.vpnDisclosure.telemetryTitle' => '无遥测',
			'onboarding.vpnDisclosure.telemetryDescription' => '${_root.appName} 不会上报任何关于你的信息。运营服务器的一方可以看到其承载的流量。',
			'onboarding.vpnDisclosure.next' => '接下来 Android 会请求你允许连接。',
			'onboarding.vpnDisclosure.killSwitchLine' => '${_root.appName} 通过 Android 的 VPN 服务连接。断网保护仅适用于获准使用该服务的应用。',
			'onboarding.vpnDisclosure.killSwitchNext' => '接下来 Android 会请求你允许连接，然后打开 VPN 设置。',
			'onboarding.notifications.title' => '通知',
			'onboarding.notifications.line' => '连接状态、公告和应用更新。',
			'onboarding.notifications.next' => '接下来 Android 会请求你允许通知。',
			'onboarding.notifications.dontAskAgain' => '不再询问',
			'vpnConsent.alwaysOnElsewhere' => '另一个应用已设为始终开启的 VPN',
			'vpnConsent.vpnSettings' => 'VPN 设置',
			'vpnConsent.taken' => '另一个 VPN 应用接管了连接',
			'batteryRequest.stoppedBySystem' => '系统已在后台停止 VPN',
			'linkWarning.title' => '打开此链接？',
			'linkWarning.line' => '这不是 ${_root.appName} 的链接。打开风险自负。',
			'linkWarning.open' => '打开',
			'appUpdate.title' => ({required Object version}) => '${_root.appName} ${version}',
			'appUpdate.installed' => '已安装',
			'appUpdate.securityNote' => '此版本修复了一个安全漏洞。',
			'appUpdate.later' => '稍后',
			'appUpdate.update' => '更新',
			'appUpdate.opens.play' => '将打开 Google Play。',
			'appUpdate.opens.release' => '将打开 GitHub 上的发布页。',
			'appUpdate.opens.download' => ({required Object size}) => '将下载 ${size} MB，随后 Android 会提示安装。',
			'appUpdate.install' => '安装',
			'appUpdate.disconnects' => '安装期间 VPN 会断开，之后自动重新连接。',
			'appUpdate.stopsDuringInstall' => '安装期间 VPN 会停止。打开应用即可重新连接。',
			'appUpdate.connectsAfterInstall' => '安装后 VPN 会自动连接。',
			'appUpdate.autostartPath' => '设置 › 连接 › 自动启动',
			'appUpdate.failed.network' => '无网络连接。下载已中断。',
			'appUpdate.failed.damaged' => '文件已损坏，已删除。',
			'appUpdate.failed.refused' => 'Android 未安装此更新。',
			'appUpdate.tryAgain' => '重试',
			'appUpdate.openRelease' => '打开发布页',
			'appUpdate.allow.title' => '允许从 ${_root.appName} 安装',
			'appUpdate.allow.line' => 'Android 只会询问一次。打开“允许来自此来源的应用”后返回即可。',
			'appUpdate.openSettings' => '打开设置',
			'appUpdate.tvAllow.line' => 'Android 只会安装来自已允许应用的更新。',
			'appUpdate.tvAllow.steps' => '打开设置，开启 ${_root.appName}，然后按“返回”键。',
			'appUpdate.tvAllow.where' => '如果设置未打开',
			'appUpdate.tvAllow.path' => '设置 › 设备偏好设置 › 安全和限制 › 未知来源',
			_ => null,
		};
	}
}
