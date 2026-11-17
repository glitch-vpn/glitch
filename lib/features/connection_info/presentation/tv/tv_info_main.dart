// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../application/connection_info.dart';
import '../connection_summary_card.dart';

/// K35's Info main column (TV31): K22's connection card from the top of the
/// safe area. It holds no focus; the page's controls are the lead's rows.
class TvInfoMain extends StatelessWidget {
  const TvInfoMain({required this.selection, super.key});

  final ConnectionSelection selection;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.all(TvLayout.focusRoom * context.tokens.metrics.scale),
    child: ConnectionSummaryCard(selection: selection),
  );
}
