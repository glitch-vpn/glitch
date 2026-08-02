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
class TranslationsEs extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsEs({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.es,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <es>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final TranslationsEs _root = this; // ignore: unused_field

	@override 
	TranslationsEs $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsEs(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$configImport$es configImport = _Translations$configImport$es._(_root);
	@override late final _Translations$providerGroup$es providerGroup = _Translations$providerGroup$es._(_root);
}

// Path: configImport
class _Translations$configImport$es extends Translations$configImport$en {
	_Translations$configImport$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String unsupportedScheme({required Object scheme}) => 'Esquema "${scheme}" no admitido';
	@override String get notAConfigLink => 'Esto no es un enlace de configuración';
	@override String get malformedLink => 'No se pudo leer el enlace';
	@override String get missingEndpoint => 'El enlace no tiene dirección de servidor';
}

// Path: providerGroup
class _Translations$providerGroup$es extends Translations$providerGroup$en {
	_Translations$providerGroup$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String permanent({required Object name}) => 'No se puede eliminar «${name}»';
	@override String get nameEmpty => 'El nombre no puede estar vacío';
	@override String get missing => 'Este grupo ya no existe';
}

/// The flat map containing all translations for locale <es>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsEs {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'configImport.unsupportedScheme' => ({required Object scheme}) => 'Esquema "${scheme}" no admitido',
			'configImport.notAConfigLink' => 'Esto no es un enlace de configuración',
			'configImport.malformedLink' => 'No se pudo leer el enlace',
			'configImport.missingEndpoint' => 'El enlace no tiene dirección de servidor',
			'providerGroup.permanent' => ({required Object name}) => 'No se puede eliminar «${name}»',
			'providerGroup.nameEmpty' => 'El nombre no puede estar vacío',
			'providerGroup.missing' => 'Este grupo ya no existe',
			_ => null,
		};
	}
}
