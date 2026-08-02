///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'translations.g.dart';

// Path: <root>
typedef TranslationsEn = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	dynamic operator[](String key) => $meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations
	late final Translations$configImport$en configImport = Translations$configImport$en.internal(_root);
	late final Translations$providerGroup$en providerGroup = Translations$providerGroup$en.internal(_root);
}

// Path: configImport
class Translations$configImport$en {
	Translations$configImport$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Unsupported scheme "$scheme"'
	String unsupportedScheme({required Object scheme}) => 'Unsupported scheme "${scheme}"';

	/// en: 'Not a config link'
	String get notAConfigLink => 'Not a config link';

	/// en: 'This link could not be read'
	String get malformedLink => 'This link could not be read';

	/// en: 'This link has no server address'
	String get missingEndpoint => 'This link has no server address';
}

// Path: providerGroup
class Translations$providerGroup$en {
	Translations$providerGroup$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '"$name" cannot be deleted'
	String permanent({required Object name}) => '"${name}" cannot be deleted';

	/// en: 'Name cannot be empty'
	String get nameEmpty => 'Name cannot be empty';

	/// en: 'This group no longer exists'
	String get missing => 'This group no longer exists';
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'configImport.unsupportedScheme' => ({required Object scheme}) => 'Unsupported scheme "${scheme}"',
			'configImport.notAConfigLink' => 'Not a config link',
			'configImport.malformedLink' => 'This link could not be read',
			'configImport.missingEndpoint' => 'This link has no server address',
			'providerGroup.permanent' => ({required Object name}) => '"${name}" cannot be deleted',
			'providerGroup.nameEmpty' => 'Name cannot be empty',
			'providerGroup.missing' => 'This group no longer exists',
			_ => null,
		};
	}
}
