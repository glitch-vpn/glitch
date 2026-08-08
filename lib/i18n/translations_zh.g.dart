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
	@override late final _Translations$navigation$zh navigation = _Translations$navigation$zh._(_root);
	@override late final _Translations$connect$zh connect = _Translations$connect$zh._(_root);
	@override late final _Translations$connectFailure$zh connectFailure = _Translations$connectFailure$zh._(_root);
	@override late final _Translations$connectionInfo$zh connectionInfo = _Translations$connectionInfo$zh._(_root);
	@override late final _Translations$home$zh home = _Translations$home$zh._(_root);
	@override late final _Translations$addConfig$zh addConfig = _Translations$addConfig$zh._(_root);
	@override late final _Translations$configImport$zh configImport = _Translations$configImport$zh._(_root);
	@override late final _Translations$storeFailure$zh storeFailure = _Translations$storeFailure$zh._(_root);
	@override late final _Translations$providerGroup$zh providerGroup = _Translations$providerGroup$zh._(_root);
	@override late final _Translations$subscription$zh subscription = _Translations$subscription$zh._(_root);
	@override late final _Translations$url$zh url = _Translations$url$zh._(_root);
	@override late final _Translations$geo$zh geo = _Translations$geo$zh._(_root);
	@override late final _Translations$routingRules$zh routingRules = _Translations$routingRules$zh._(_root);
	@override late final _Translations$balancer$zh balancer = _Translations$balancer$zh._(_root);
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

// Path: connect
class _Translations$connect$zh extends Translations$connect$en {
	_Translations$connect$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get connect => '连接';
	@override String get disconnect => '断开';
	@override String get error => '错误';
}

// Path: connectFailure
class _Translations$connectFailure$zh extends Translations$connectFailure$en {
	_Translations$connectFailure$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get nothingSelected => '没有可连接的服务器';
	@override String noEngineCarriesGroup({required Object protocols, required Object engines}) => '没有单个内核能同时支持 ${protocols}，此版本仅包含 ${engines}';
	@override String get permissionDenied => 'VPN 权限被拒绝 — 请允许后再连接';
	@override String get notificationPermissionDenied => '通知权限被拒绝 — 请允许后再连接';
	@override String get tunnelSetupFailed => '无法创建隧道接口';
	@override String engineStartFailed({required Object engine}) => '${engine} 内核未能启动';
	@override String get coreUnavailable => '无法加载 VPN 内核';
	@override String get configsUnreadable => '无法读取已保存的服务器，未启动连接';
	@override String get selectionNotSaved => '无法保存所选项，下次启动时将丢失';
}

// Path: connectionInfo
class _Translations$connectionInfo$zh extends Translations$connectionInfo$en {
	_Translations$connectionInfo$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get provider => '提供方';
	@override String get serverName => '服务器名称';
	@override String get country => '国家';
	@override String get protocol => '协议';
	@override String get ipv4 => 'IPv4:';
	@override String get ipv6 => 'IPv6:';
	@override late final _Translations$connectionInfo$address$zh address = _Translations$connectionInfo$address$zh._(_root);
	@override String get downloaded => '已下载';
	@override String get uploaded => '已上传';
	@override String get duration => '时长';
	@override String get notSelected => '未选择服务器';
	@override late final _Translations$connectionInfo$live$zh live = _Translations$connectionInfo$live$zh._(_root);
	@override late final _Translations$connectionInfo$state$zh state = _Translations$connectionInfo$state$zh._(_root);
}

// Path: home
class _Translations$home$zh extends Translations$home$en {
	_Translations$home$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get balancer => '负载均衡';
	@override String updated({required Object date}) => '更新于：${date}';
	@override String get noServers => '没有已保存的服务器';
	@override String get addConfiguration => '添加配置';
	@override String get delete => '删除';
	@override String get rename => '重命名';
	@override late final _Translations$home$deleteServer$zh deleteServer = _Translations$home$deleteServer$zh._(_root);
}

// Path: addConfig
class _Translations$addConfig$zh extends Translations$addConfig$en {
	_Translations$addConfig$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '添加配置';
	@override String get subtitle => 'VPN 服务器配置或订阅：';
	@override String get hint => '支持的链接及其格式详见文档';
	@override String get placeholder => 'vless:// ...\nhysteria2:// ...\nawg:// ...\n\n或 AmneziaWG INI 配置\n\n[Interface]\n...';
	@override String get submit => '添加';
	@override String get qrPrompt => '请将摄像头对准二维码';
	@override String added({required Object count}) => '已添加 ${count} 个';
	@override String duplicates({required Object count}) => '已在分组中 ${count} 个';
	@override String rejected({required Object count}) => '${count} 个无法解析';
	@override String unstored({required Object count}) => '${count} 个无法保存';
}

// Path: configImport
class _Translations$configImport$zh extends Translations$configImport$en {
	_Translations$configImport$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String unsupportedScheme({required Object scheme}) => '不支持的协议 "${scheme}"';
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
	@override String get keyUnavailable => '系统密钥链没有响应，加密数据库仍处于锁定状态。';
	@override String get unreadable => '无法打开本地数据库。';
	@override String get notSaved => '无法写入本地数据库，此更改未保存。';
	@override String get retry => '重试';
}

// Path: providerGroup
class _Translations$providerGroup$zh extends Translations$providerGroup$en {
	_Translations$providerGroup$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String permanent({required Object name}) => '无法删除「${name}」';
	@override String get nameEmpty => '名称不能为空';
	@override String get missing => '该分组已不存在';
	@override String get serverNameEmpty => '名称不能为空';
	@override String get serverMissing => '该服务器已不存在';
	@override String serverManaged({required Object name}) => '“${name}”中的服务器会在每次更新时被覆盖';
	@override String serverConnected({required Object name}) => '当前正通过「${name}」连接，断开连接后即可删除';
	@override String groupConnected({required Object name}) => '当前正通过「${name}」中的服务器连接，断开连接后即可删除该分组';
	@override String serverGroupMissing({required Object name}) => '「${name}」无法恢复，它所属的分组已不存在';
	@override String serverAlreadyInGroup({required Object name}) => '「${name}」无法恢复，相同的链接已再次存在于该分组中';
}

// Path: subscription
class _Translations$subscription$zh extends Translations$subscription$en {
	_Translations$subscription$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get urlInvalid => '这不是订阅地址';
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
}

// Path: routingRules
class _Translations$routingRules$zh extends Translations$routingRules$en {
	_Translations$routingRules$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get groupMissing => '该规则分组已不存在';
	@override String groupManaged({required Object name}) => '「${name}」的规则会在每次更新时被替换';
	@override String get ruleMissing => '该规则已不存在';
	@override String get valueEmpty => '值不能为空';
	@override String get appCannotReject => '应用规则只能分流流量，不能拦截';
	@override String entryInvalid({required Object value}) => '「${value}」不是本应用可以使用的规则';
}

// Path: balancer
class _Translations$balancer$zh extends Translations$balancer$en {
	_Translations$balancer$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '负载策略';
	@override String get kDefault => '默认';
	@override String get leastping => '最低延迟';
	@override String get random => '随机';
	@override String get roundrobin => '轮询';
	@override String get urlTest => 'URL 测试';
	@override String get fallback => '故障转移';
	@override String get loadBalance => '负载均衡';
	@override String get loadBalanceHash => '负载均衡（哈希）';
}

// Path: connectionInfo.address
class _Translations$connectionInfo$address$zh extends Translations$connectionInfo$address$en {
	_Translations$connectionInfo$address$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get pending => '尚未获取';
	@override String get unsupported => '此内核不支持';
	@override String get disabled => '本次会话已关闭';
	@override String get failed => '无法获取';
}

// Path: connectionInfo.live
class _Translations$connectionInfo$live$zh extends Translations$connectionInfo$live$en {
	_Translations$connectionInfo$live$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String balancing({required Object count}) => '正在 ${count} 个服务器之间均衡';
}

// Path: connectionInfo.state
class _Translations$connectionInfo$state$zh extends Translations$connectionInfo$state$en {
	_Translations$connectionInfo$state$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get connected => '已连接';
	@override String get connecting => '连接中';
	@override String get disconnecting => '断开中';
	@override String get disconnected => '未连接';
	@override String get error => '错误';
}

// Path: home.deleteServer
class _Translations$home$deleteServer$zh extends Translations$home$deleteServer$en {
	_Translations$home$deleteServer$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String get title => '正在删除服务器';
	@override String countdown({required num n, required Object name}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n,
		other: '服务器 ${name} 将在 ${n} 秒后删除',
	);
	@override String get undo => '撤销';
}

/// The flat map containing all translations for locale <zh>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsZh {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'navigation.home' => '主页',
			'navigation.info' => '信息',
			'navigation.settings' => '设置',
			'connect.connect' => '连接',
			'connect.disconnect' => '断开',
			'connect.error' => '错误',
			'connectFailure.nothingSelected' => '没有可连接的服务器',
			'connectFailure.noEngineCarriesGroup' => ({required Object protocols, required Object engines}) => '没有单个内核能同时支持 ${protocols}，此版本仅包含 ${engines}',
			'connectFailure.permissionDenied' => 'VPN 权限被拒绝 — 请允许后再连接',
			'connectFailure.notificationPermissionDenied' => '通知权限被拒绝 — 请允许后再连接',
			'connectFailure.tunnelSetupFailed' => '无法创建隧道接口',
			'connectFailure.engineStartFailed' => ({required Object engine}) => '${engine} 内核未能启动',
			'connectFailure.coreUnavailable' => '无法加载 VPN 内核',
			'connectFailure.configsUnreadable' => '无法读取已保存的服务器，未启动连接',
			'connectFailure.selectionNotSaved' => '无法保存所选项，下次启动时将丢失',
			'connectionInfo.provider' => '提供方',
			'connectionInfo.serverName' => '服务器名称',
			'connectionInfo.country' => '国家',
			'connectionInfo.protocol' => '协议',
			'connectionInfo.ipv4' => 'IPv4:',
			'connectionInfo.ipv6' => 'IPv6:',
			'connectionInfo.address.pending' => '尚未获取',
			'connectionInfo.address.unsupported' => '此内核不支持',
			'connectionInfo.address.disabled' => '本次会话已关闭',
			'connectionInfo.address.failed' => '无法获取',
			'connectionInfo.downloaded' => '已下载',
			'connectionInfo.uploaded' => '已上传',
			'connectionInfo.duration' => '时长',
			'connectionInfo.notSelected' => '未选择服务器',
			'connectionInfo.live.balancing' => ({required Object count}) => '正在 ${count} 个服务器之间均衡',
			'connectionInfo.state.connected' => '已连接',
			'connectionInfo.state.connecting' => '连接中',
			'connectionInfo.state.disconnecting' => '断开中',
			'connectionInfo.state.disconnected' => '未连接',
			'connectionInfo.state.error' => '错误',
			'home.balancer' => '负载均衡',
			'home.updated' => ({required Object date}) => '更新于：${date}',
			'home.noServers' => '没有已保存的服务器',
			'home.addConfiguration' => '添加配置',
			'home.delete' => '删除',
			'home.rename' => '重命名',
			'home.deleteServer.title' => '正在删除服务器',
			'home.deleteServer.countdown' => ({required num n, required Object name}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('zh'))(n, other: '服务器 ${name} 将在 ${n} 秒后删除', ), 
			'home.deleteServer.undo' => '撤销',
			'addConfig.title' => '添加配置',
			'addConfig.subtitle' => 'VPN 服务器配置或订阅：',
			'addConfig.hint' => '支持的链接及其格式详见文档',
			'addConfig.placeholder' => 'vless:// ...\nhysteria2:// ...\nawg:// ...\n\n或 AmneziaWG INI 配置\n\n[Interface]\n...',
			'addConfig.submit' => '添加',
			'addConfig.qrPrompt' => '请将摄像头对准二维码',
			'addConfig.added' => ({required Object count}) => '已添加 ${count} 个',
			'addConfig.duplicates' => ({required Object count}) => '已在分组中 ${count} 个',
			'addConfig.rejected' => ({required Object count}) => '${count} 个无法解析',
			'addConfig.unstored' => ({required Object count}) => '${count} 个无法保存',
			'configImport.unsupportedScheme' => ({required Object scheme}) => '不支持的协议 "${scheme}"',
			'configImport.notAConfigLink' => '这不是配置链接',
			'configImport.malformedLink' => '无法解析该链接',
			'configImport.missingEndpoint' => '该链接没有服务器地址',
			'storeFailure.title' => '无法加载已保存的服务器',
			'storeFailure.keyUnavailable' => '系统密钥链没有响应，加密数据库仍处于锁定状态。',
			'storeFailure.unreadable' => '无法打开本地数据库。',
			'storeFailure.notSaved' => '无法写入本地数据库，此更改未保存。',
			'storeFailure.retry' => '重试',
			'providerGroup.permanent' => ({required Object name}) => '无法删除「${name}」',
			'providerGroup.nameEmpty' => '名称不能为空',
			'providerGroup.missing' => '该分组已不存在',
			'providerGroup.serverNameEmpty' => '名称不能为空',
			'providerGroup.serverMissing' => '该服务器已不存在',
			'providerGroup.serverManaged' => ({required Object name}) => '“${name}”中的服务器会在每次更新时被覆盖',
			'providerGroup.serverConnected' => ({required Object name}) => '当前正通过「${name}」连接，断开连接后即可删除',
			'providerGroup.groupConnected' => ({required Object name}) => '当前正通过「${name}」中的服务器连接，断开连接后即可删除该分组',
			'providerGroup.serverGroupMissing' => ({required Object name}) => '「${name}」无法恢复，它所属的分组已不存在',
			'providerGroup.serverAlreadyInGroup' => ({required Object name}) => '「${name}」无法恢复，相同的链接已再次存在于该分组中',
			'subscription.urlInvalid' => '这不是订阅地址',
			'url.schemeUnsupported' => '仅支持 http 和 https 地址',
			'geo.sourceMissing' => '该 geo 数据库已不存在',
			'routingRules.groupMissing' => '该规则分组已不存在',
			'routingRules.groupManaged' => ({required Object name}) => '「${name}」的规则会在每次更新时被替换',
			'routingRules.ruleMissing' => '该规则已不存在',
			'routingRules.valueEmpty' => '值不能为空',
			'routingRules.appCannotReject' => '应用规则只能分流流量，不能拦截',
			'routingRules.entryInvalid' => ({required Object value}) => '「${value}」不是本应用可以使用的规则',
			'balancer.title' => '负载策略',
			'balancer.kDefault' => '默认',
			'balancer.leastping' => '最低延迟',
			'balancer.random' => '随机',
			'balancer.roundrobin' => '轮询',
			'balancer.urlTest' => 'URL 测试',
			'balancer.fallback' => '故障转移',
			'balancer.loadBalance' => '负载均衡',
			'balancer.loadBalanceHash' => '负载均衡（哈希）',
			_ => null,
		};
	}
}
