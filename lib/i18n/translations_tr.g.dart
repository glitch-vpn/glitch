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
	@override late final _Translations$configImport$tr configImport = _Translations$configImport$tr._(_root);
	@override late final _Translations$providerGroup$tr providerGroup = _Translations$providerGroup$tr._(_root);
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

// Path: providerGroup
class _Translations$providerGroup$tr extends Translations$providerGroup$en {
	_Translations$providerGroup$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String permanent({required Object name}) => '"${name}" silinemez';
	@override String get nameEmpty => 'Ad boş olamaz';
	@override String get missing => 'Bu grup artık mevcut değil';
}

/// The flat map containing all translations for locale <tr>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsTr {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'configImport.unsupportedScheme' => ({required Object scheme}) => '"${scheme}" şeması desteklenmiyor',
			'configImport.notAConfigLink' => 'Bu bir yapılandırma bağlantısı değil',
			'configImport.malformedLink' => 'Bağlantı okunamadı',
			'configImport.missingEndpoint' => 'Bağlantıda sunucu adresi yok',
			'providerGroup.permanent' => ({required Object name}) => '"${name}" silinemez',
			'providerGroup.nameEmpty' => 'Ad boş olamaz',
			'providerGroup.missing' => 'Bu grup artık mevcut değil',
			_ => null,
		};
	}
}
