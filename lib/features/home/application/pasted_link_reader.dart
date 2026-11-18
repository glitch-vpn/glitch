// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'add_config_flow.dart';

part 'pasted_link_reader.g.dart';

/// What reads the text put in the add stepper's field. The real one works on a
/// worker isolate, which a widget test's clock never completes, so a test
/// overrides it with one that answers at once.
@Riverpod(keepAlive: true)
PastedLinkReader pastedLinkReader(Ref ref) => readPastedLink;
