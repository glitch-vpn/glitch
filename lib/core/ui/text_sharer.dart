// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

part 'text_sharer.g.dart';

/// Hands text to the system's share sheet. A caller passes only text it has
/// already made safe to leave the device; an empty text is not handed over.
typedef TextSharer = Future<void> Function(String text);

@riverpod
TextSharer textSharer(Ref ref) =>
    (text) async {
      if (text.isEmpty) return;
      await SharePlus.instance.share(ShareParams(text: text));
    };
