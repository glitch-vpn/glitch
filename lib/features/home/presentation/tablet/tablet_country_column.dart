// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/layout/tablet_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/country_flag.dart';
import '../../../../core/ui/glitch_surface.dart';
import '../country_on_its_way.dart';
import '../country_server_list.dart';

/// The countries column: a flag and a name, a tap on one scrolls the list to it. The country in view is `surface3`.
class TabletCountryColumn extends StatelessWidget {
  const TabletCountryColumn({
    required this.countries,
    required this.inView,
    required this.firstCode,
    required this.onTap,
    required this.width,
    required this.controller,
    this.bottomRoom = 0,
    super.key,
  });

  final List<CountryServers> countries;

  /// What the column keeps clear under its last country, where a bar floats
  /// over the page's foot.
  final double bottomRoom;

  /// The country the list shows, or null while none is chosen, when
  /// [firstCode] stands in.
  final ValueListenable<String?> inView;
  final String? firstCode;
  final ValueChanged<String> onTap;
  final double width;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final tablet = TabletLayout.of(context);

    return SizedBox(
      width: width,
      child: ListenableBuilder(
        listenable: inView,
        builder:
            (context, _) => SingleChildScrollView(
              controller: controller,
              child: Column(
                spacing: tablet.countryGap,
                children: [
                  for (final country in countries)
                    if (country.code.isNotEmpty)
                      CountryOnItsWay(
                        key: ValueKey(country.code),
                        countries: countries,
                        child: CountryColumnItem(
                          country: country,
                          height: tablet.countryRow,
                          inView: (inView.value ?? firstCode) == country.code,
                          onTap: () => onTap(country.code),
                        ),
                      ),
                  SizedBox(height: bottomRoom),
                ],
              ),
            ),
      ),
    );
  }
}

/// One country of a column: its flag and name, `surface3` while it is the one
/// in view. The tablet's column and the desktop's tree draw it at their own
/// heights.
class CountryColumnItem extends StatelessWidget {
  const CountryColumnItem({
    required this.country,
    required this.height,
    required this.inView,
    required this.onTap,
    super.key,
  });

  final CountryServers country;
  final double height;
  final bool inView;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    return GlitchSurface(
      calm: colors.bg,
      hovered: colors.surface2,
      pressed: colors.surface3,
      selected: inView,
      onTap: onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(metrics.roundCard),
          ),
      child: Container(
        height: height,
        padding: EdgeInsets.symmetric(horizontal: metrics.spacingSm),
        child: Row(
          spacing: metrics.spacingXs,
          children: [
            CountryFlag.row(countryCode: country.code),
            Expanded(
              child: Text(
                country.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                style: tokens.typography.body.copyWith(
                  color: inView ? colors.fg : colors.strongMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
