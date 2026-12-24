// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';

import '../../../i18n/translations.g.dart';
import 'component_licences.dart';

/// One paragraph of a licence's text and how far the registry's parser found
/// it indented, in levels.
@immutable
class LicenceParagraph {
  const LicenceParagraph(this.text, {this.indent = 0});

  final String text;
  final int indent;
}

/// One row of the list: a component or a package, and every licence text the
/// registry holds for it.
class LicenceItem {
  /// A Flutter package, whose licence is read from its text.
  LicenceItem({required this.name, required this.entries})
    : declaredLicence = null,
      translatedName = null,
      _readFromText = true;

  /// A [LicensedComponent], which names its licence itself, or none where its
  /// text holds several.
  LicenceItem.component({
    required this.name,
    required this.entries,
    required this.declaredLicence,
    this.translatedName,
  }) : _readFromText = false;

  /// The registry's name for the entry, which keys the row.
  final String name;

  final TranslatedComponentName? translatedName;

  final List<LicenseEntry> entries;

  /// The licence a [LicensedComponent] names for itself.
  final String? declaredLicence;

  final bool _readFromText;

  /// The name under the row: declared, or for a package read from the head of
  /// each text. Null where there is none, or the text is none this code can
  /// name with confidence, and the row then carries no licence line. Read when
  /// the row is built, not when the registry is.
  late final String? licence =
      _readFromText ? _nameOfEntries(entries.map(_headOf)) : declaredLicence;

  /// The texts, one per registry entry, as paragraphs.
  late final List<List<LicenceParagraph>> texts = [
    for (final entry in entries) joinWrappedLines(entry.paragraphs),
  ];

  String displayName(Translations t) => translatedName?.localized(t) ?? name;

  static String _headOf(LicenseEntry entry) {
    final head = StringBuffer();
    for (final paragraph in entry.paragraphs) {
      head
        ..write(paragraph.text)
        ..write(' ');
      if (head.length >= _headLength) break;
    }
    return head.toString();
  }

  static String? _nameOfEntries(Iterable<String> heads) {
    final named = {for (final head in heads) identifyLicence(head)};
    if (named.length != 1) return null;
    return named.single;
  }
}

/// The registry's parser starts a paragraph at every deeper indent, so a bullet
/// that wraps over two lines arrives as three paragraphs. A paragraph indented
/// deeper than an indented one before it belongs to that one and joins it.
List<LicenceParagraph> joinWrappedLines(Iterable<LicenseParagraph> parsed) {
  final joined = <LicenceParagraph>[];
  for (final paragraph in parsed) {
    final indent = paragraph.indent < 0 ? 0 : paragraph.indent;
    if (joined.isNotEmpty &&
        joined.last.indent > 0 &&
        indent > joined.last.indent) {
      final last = joined.removeLast();
      joined.add(
        LicenceParagraph('${last.text} ${paragraph.text}', indent: last.indent),
      );
    } else {
      joined.add(LicenceParagraph(paragraph.text, indent: indent));
    }
  }
  return joined;
}

/// The registry as the list draws it: the four groups, each sorted for the
/// reader.
@immutable
class LicenceCatalogue {
  const LicenceCatalogue(this.groups);

  final Map<LicenceGroup, List<LicenceItem>> groups;
}

/// The pubspec `name:` (`pubspec.yaml`). Flutter's licence registry files the
/// root `LICENSE` under it, and the App row already holds that text. The
/// catalogue test reads the pubspec line.
const licenceRegistryPackage = 'glitch';

/// Reads [entries] and groups them. A component of [licensedComponents] keeps
/// its place and its licence name; every other package is a Flutter package and
/// the packages are sorted by name.
Future<LicenceCatalogue> readLicenceCatalogue(
  Stream<LicenseEntry> entries,
) async {
  final byPackage = <String, List<LicenseEntry>>{};
  await for (final entry in entries) {
    for (final package in entry.packages) {
      byPackage.putIfAbsent(package, () => []).add(entry);
    }
  }

  final known = {
    for (final component in licensedComponents) component.name: component,
  };
  final groups = {
    for (final group in LicenceGroup.values) group: <LicenceItem>[],
  };

  for (final component in licensedComponents) {
    final held = byPackage[component.name];
    if (held == null) continue;
    groups[component.group]!.add(
      LicenceItem.component(
        name: component.name,
        entries: held,
        declaredLicence: component.licence,
        translatedName: component.translatedName,
      ),
    );
  }

  for (final MapEntry(key: name, value: held) in byPackage.entries) {
    if (known.containsKey(name) || name == licenceRegistryPackage) continue;
    groups[LicenceGroup.packages]!.add(LicenceItem(name: name, entries: held));
  }
  groups[LicenceGroup.packages]!.sort(
    (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
  );

  return LicenceCatalogue(groups);
}

/// How much of a text's start names its licence: past it, a text is quoting
/// another licence, not stating its own.
const _headLength = 1200;

/// How far after a licence's name its version may stand.
const _versionReach = 120;

/// A GNU licence's title and, within reach after it, the version it states.
RegExp _gnu(String kind) => RegExp(
  'gnu $kind public license.{0,$_versionReach}?version (\\d(?:\\.\\d)?)',
);

final _licenceMarkers = <(RegExp, String? Function(Match match, String head))>[
  (_gnu('lesser general'), (match, _) => 'LGPL-${_withMinor(match.group(1)!)}'),
  (_gnu('affero general'), (match, _) => 'AGPL-${_withMinor(match.group(1)!)}'),
  (_gnu('general'), (match, _) => 'GPL-${_withMinor(match.group(1)!)}'),
  (RegExp(r'mozilla public license,? version 2\.0'), (_, _) => 'MPL-2.0'),
  (RegExp(r'apache license,? (?:version )?2\.0'), (_, _) => 'Apache-2.0'),
  (RegExp(r'sil open font license,? version 1\.1'), (_, _) => 'OFL-1.1'),
  (
    RegExp(r'creative commons attribution-sharealike 4\.0'),
    (_, _) => 'CC-BY-SA-4.0',
  ),
  (
    RegExp(r'\bmit license\b|permission is hereby granted, free of charge'),
    (_, head) => _isDualLicensed(head) ? null : 'MIT',
  ),
  (
    RegExp(r'permission to use, copy, modify, and/or distribute'),
    (_, head) => _isDualLicensed(head) ? null : 'ISC',
  ),
  (RegExp(r'this is free and unencumbered software'), (_, _) => 'Unlicense'),
  (
    RegExp(r'redistribution and use in source and binary forms'),
    (_, head) =>
        _isDualLicensed(head)
            ? null
            : head.contains('neither the name')
            ? 'BSD-3-Clause'
            : 'BSD-2-Clause',
  ),
];

String _withMinor(String version) =>
    version.contains('.') ? version : '$version.0';

/// A text that offers another licence as an alternative is not one licence.
bool _isDualLicensed(String head) =>
    head.contains('alternatively') && head.contains('general public license');

/// Names a licence as an SPDX identifier from the start of its text, by the
/// first licence it names or states, or null where that is none this code
/// knows or the text offers more than one. A text that quotes another licence
/// further in (an MIT text naming the Apache licence for one file) is still the
/// first. The registry carries the text and no name.
String? identifyLicence(String text) {
  final head = text.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
  final window =
      head.length > _headLength ? head.substring(0, _headLength) : head;

  Match? earliest;
  String? Function(Match, String)? resolve;
  for (final (pattern, name) in _licenceMarkers) {
    final match = pattern.firstMatch(window);
    if (match != null && (earliest == null || match.start < earliest.start)) {
      earliest = match;
      resolve = name;
    }
  }
  if (earliest == null || resolve == null) return null;
  return resolve(earliest, window);
}
