// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

part 'link_sharer.g.dart';

/// Hands a link to the system's share sheet as text.
typedef LinkSharer = Future<void> Function(String link);

@riverpod
LinkSharer linkSharer(Ref ref) =>
    (link) => SharePlus.instance.share(ShareParams(text: link));
