// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/tv_layout.dart';
import 'package:glitch/features/home/presentation/country_server_list.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a row keeps the focus when the section before it goes', (
    tester,
  ) async {
    final servers = [
      for (var index = 0; index < 6; index++)
        savedServer(index + 1, 'Row$index', countryCode: 'nl'),
    ];
    final layout = CountryListLayout(
      countries: [
        CountryServers(code: 'nl', name: 'Netherlands', servers: servers),
      ],
      scale: 1,
      rowHeight: 56,
      headHeight: 24,
    );

    Widget list({required bool withSection}) => Scaffold(
      body: CustomScrollView(
        slivers: [
          if (withSection)
            const SliverPadding(
              padding: EdgeInsets.only(bottom: 8),
              sliver: SliverToBoxAdapter(child: SizedBox(height: 32)),
            ),
          CountryServerSlivers(
            key: const ValueKey('countries'),
            layout: layout,
            padding: EdgeInsets.zero,
            keysReachEveryRow: true,
            isChosen: (_) => false,
            rowBuilder:
                (context, server) => Focus(
                  child: SizedBox(height: 56, child: Text(server.name)),
                ),
          ),
        ],
      ),
    );

    await pumpScreen(tester, list(withSection: true));
    Focus.of(tester.element(find.text('Row2'))).requestFocus();
    await tester.pump();
    expect(Focus.of(tester.element(find.text('Row2'))).hasPrimaryFocus, isTrue);

    await pumpScreen(tester, list(withSection: false));
    await tester.pump();

    expect(find.text('Row2'), findsOneWidget);
    expect(Focus.of(tester.element(find.text('Row2'))).hasPrimaryFocus, isTrue);
  });

  test('the country at an offset is read in one walk', () {
    final countries = _CountedCountries([
      for (var index = 0; index < 60; index++)
        CountryServers(
          code: 'c$index',
          name: 'Country $index',
          servers: [savedServer(index + 1, 'Row$index')],
        ),
    ]);
    final layout = CountryListLayout(
      countries: countries,
      scale: 1,
      rowHeight: 56,
      headHeight: 24,
    );

    expect(layout.countryAt(59 * 96), 'c59');
    expect(countries.reads, 60);
    expect(layout.countryAt(-1), isNull);
    expect(layout.countryAt(95), 'c0');
    expect(layout.countryAt(96), 'c1');
  });

  group('where the list stands after a change', () {
    const codes = ['nl', 'de', 'fi', 'pl', 'se', 'fr'];

    /// The offset after [before], ranked by ping, has become [now].
    double placeAfter(
      List<int> before,
      List<int> now,
      double offset, {
      required String Function(int id) countryOf,
    }) {
      CountryListLayout layout(List<int> ids) => CountryListLayout(
        countries: countriesOf([
          for (final id in ids)
            savedServer(id, 'S$id', countryCode: countryOf(id)),
        ], const Locale('en')),
        scale: 1,
        rowHeight: 48,
        headHeight: 32,
      );
      return layout(
        now,
      ).offsetFrom(layout(before), offset, viewport: 600, headsHold: true);
    }

    test('the first in sight, alone in its country, ranks last', () {
      final ids = [for (var id = 0; id < 30; id++) id];
      expect(
        placeAfter(
          ids,
          [
            for (final id in ids)
              if (id != 10) id,
            10,
          ],
          920,
          countryOf: (id) => 'c$id',
        ),
        920,
      );
    });

    test('its country ranks last', () {
      final ids = [for (var id = 0; id < 60; id++) id];
      expect(
        placeAfter(
          ids,
          [...ids.skip(10), ...ids.take(10)],
          100,
          countryOf: (id) => codes[id ~/ 10],
        ),
        100,
      );
    });

    test('a country above ranks lower as its best server goes, and the first '
        'in sight stays', () {
      // Ten of the Netherlands stand over Germany until their best one goes.
      const before = [0, 10, 1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 12, 13, 14];
      final rowExtent = 48 + TvLayout.rowGap;
      final headExtent = 32 + TvLayout.rowGap;
      expect(
        placeAfter(
          before,
          before.sublist(1),
          headExtent + 10 * rowExtent + 2 * rowExtent,
          countryOf: (id) => codes[id ~/ 10],
        ),
        2 * rowExtent,
      );
    });
  });
}

class _CountedCountries extends ListBase<CountryServers> {
  _CountedCountries(this._countries);

  final List<CountryServers> _countries;
  int reads = 0;

  @override
  int get length => _countries.length;

  @override
  set length(int value) => throw UnsupportedError('fixed');

  @override
  CountryServers operator [](int index) {
    reads++;
    return _countries[index];
  }

  @override
  void operator []=(int index, CountryServers value) =>
      throw UnsupportedError('fixed');
}
