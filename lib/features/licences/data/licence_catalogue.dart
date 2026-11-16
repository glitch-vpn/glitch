// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';

import 'component_licences.dart';

/// One row of the list: a component or a package, and every licence text the
/// registry holds for it.
@immutable
class LicenceItem {
  const LicenceItem({
    required this.name,
    required this.licence,
    required this.entries,
  });

  final String name;

  /// Null where the text is none this code can name.
  final String? licence;

  final List<LicenseEntry> entries;

  /// The text's paragraphs, the entries' one after another.
  List<String> get paragraphs => [
    for (final entry in entries)
      for (final paragraph in entry.paragraphs) paragraph.text,
  ];
}

/// The registry as the list draws it: the four groups, each sorted for the
/// reader.
@immutable
class LicenceCatalogue {
  const LicenceCatalogue(this.groups);

  final Map<LicenceGroup, List<LicenceItem>> groups;
}

/// Reads [entries] and groups them. A component of [licensedComponents] keeps
/// its place and its licence name; every other package is a Flutter package,
/// named by its text, and the packages are sorted by name.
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
      LicenceItem(
        name: component.name,
        licence: component.licence,
        entries: held,
      ),
    );
  }

  final packages = byPackage.keys.where((name) => !known.containsKey(name));
  for (final name in packages) {
    final held = byPackage[name]!;
    final names =
        {
            for (final entry in held)
              identifyLicence(entry.paragraphs.map((p) => p.text).join(' ')),
          }.whereType<String>().toList()
          ..sort();
    groups[LicenceGroup.packages]!.add(
      LicenceItem(
        name: name,
        licence: names.isEmpty ? null : names.join(', '),
        entries: held,
      ),
    );
  }
  groups[LicenceGroup.packages]!.sort(
    (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
  );

  return LicenceCatalogue(groups);
}

/// Names a licence from its text, as an SPDX identifier, or null where the
/// text is none of those below. The registry carries the text and no name.
String? identifyLicence(String text) {
  final plain = text.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  if (plain.contains('mozilla public license')) {
    return plain.contains('version 2.0') ? 'MPL-2.0' : null;
  }
  if (plain.contains('apache license') && plain.contains('version 2.0')) {
    return 'Apache-2.0';
  }
  // The GPL's closing paragraph names the LGPL, so only a text that opens with
  // its name is one.
  if (plain.trimLeft().startsWith('gnu lesser general public license')) {
    return plain.contains('version 3') ? 'LGPL-3.0' : 'LGPL-2.1';
  }
  if (plain.contains('gnu general public license')) {
    return plain.contains('version 3') ? 'GPL-3.0' : 'GPL-2.0';
  }
  if (plain.contains('sil open font license')) return 'OFL-1.1';
  if (plain.contains('permission is hereby granted, free of charge')) {
    return 'MIT';
  }
  if (plain.contains('permission to use, copy, modify, and/or distribute')) {
    return 'ISC';
  }
  if (plain.contains('this is free and unencumbered software')) {
    return 'Unlicense';
  }
  if (plain.contains('redistribution and use in source and binary forms')) {
    return plain.contains('neither the name') ? 'BSD-3-Clause' : 'BSD-2-Clause';
  }
  return null;
}
