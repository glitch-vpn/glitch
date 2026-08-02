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
	@override late final _Translations$configImport$zh configImport = _Translations$configImport$zh._(_root);
	@override late final _Translations$providerGroup$zh providerGroup = _Translations$providerGroup$zh._(_root);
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

// Path: providerGroup
class _Translations$providerGroup$zh extends Translations$providerGroup$en {
	_Translations$providerGroup$zh._(TranslationsZh root) : this._root = root, super.internal(root);

	final TranslationsZh _root; // ignore: unused_field

	// Translations
	@override String permanent({required Object name}) => '无法删除「${name}」';
	@override String get nameEmpty => '名称不能为空';
	@override String get missing => '该分组已不存在';
}

/// The flat map containing all translations for locale <zh>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsZh {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'configImport.unsupportedScheme' => ({required Object scheme}) => '不支持的协议 "${scheme}"',
			'configImport.notAConfigLink' => '这不是配置链接',
			'configImport.malformedLink' => '无法解析该链接',
			'configImport.missingEndpoint' => '该链接没有服务器地址',
			'providerGroup.permanent' => ({required Object name}) => '无法删除「${name}」',
			'providerGroup.nameEmpty' => '名称不能为空',
			'providerGroup.missing' => '该分组已不存在',
			_ => null,
		};
	}
}
