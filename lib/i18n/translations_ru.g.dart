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
	@override late final _Translations$configImport$ru configImport = _Translations$configImport$ru._(_root);
	@override late final _Translations$providerGroup$ru providerGroup = _Translations$providerGroup$ru._(_root);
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

// Path: providerGroup
class _Translations$providerGroup$ru extends Translations$providerGroup$en {
	_Translations$providerGroup$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String permanent({required Object name}) => '«${name}» нельзя удалить';
	@override String get nameEmpty => 'Название не может быть пустым';
	@override String get missing => 'Этой группы больше нет';
}

/// The flat map containing all translations for locale <ru>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsRu {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'configImport.unsupportedScheme' => ({required Object scheme}) => 'Схема "${scheme}" не поддерживается',
			'configImport.notAConfigLink' => 'Это не ссылка на конфигурацию',
			'configImport.malformedLink' => 'Не удалось разобрать ссылку',
			'configImport.missingEndpoint' => 'В ссылке нет адреса сервера',
			'providerGroup.permanent' => ({required Object name}) => '«${name}» нельзя удалить',
			'providerGroup.nameEmpty' => 'Название не может быть пустым',
			'providerGroup.missing' => 'Этой группы больше нет',
			_ => null,
		};
	}
}
