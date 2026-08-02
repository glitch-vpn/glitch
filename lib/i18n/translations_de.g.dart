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
class TranslationsDe extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsDe({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.de,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		super.$meta.setFlatMapFunction($meta.getTranslation); // copy base translations to super.$meta
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <de>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key) ?? super.$meta.getTranslation(key);

	late final TranslationsDe _root = this; // ignore: unused_field

	@override 
	TranslationsDe $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsDe(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$configImport$de configImport = _Translations$configImport$de._(_root);
	@override late final _Translations$providerGroup$de providerGroup = _Translations$providerGroup$de._(_root);
}

// Path: configImport
class _Translations$configImport$de extends Translations$configImport$en {
	_Translations$configImport$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String unsupportedScheme({required Object scheme}) => 'Schema "${scheme}" wird nicht unterstützt';
	@override String get notAConfigLink => 'Das ist kein Konfigurationslink';
	@override String get malformedLink => 'Der Link konnte nicht gelesen werden';
	@override String get missingEndpoint => 'Der Link enthält keine Serveradresse';
}

// Path: providerGroup
class _Translations$providerGroup$de extends Translations$providerGroup$en {
	_Translations$providerGroup$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String permanent({required Object name}) => '„${name}“ kann nicht gelöscht werden';
	@override String get nameEmpty => 'Der Name darf nicht leer sein';
	@override String get missing => 'Diese Gruppe existiert nicht mehr';
}

/// The flat map containing all translations for locale <de>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsDe {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'configImport.unsupportedScheme' => ({required Object scheme}) => 'Schema "${scheme}" wird nicht unterstützt',
			'configImport.notAConfigLink' => 'Das ist kein Konfigurationslink',
			'configImport.malformedLink' => 'Der Link konnte nicht gelesen werden',
			'configImport.missingEndpoint' => 'Der Link enthält keine Serveradresse',
			'providerGroup.permanent' => ({required Object name}) => '„${name}“ kann nicht gelöscht werden',
			'providerGroup.nameEmpty' => 'Der Name darf nicht leer sein',
			'providerGroup.missing' => 'Diese Gruppe existiert nicht mehr',
			_ => null,
		};
	}
}
