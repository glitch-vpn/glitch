// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart' show Text;
import 'package:flutter_test/flutter_test.dart';

/// The framework reports each layout overflow as an exception, and a test
/// stops at the first; this keeps every one a walk raises, with where it was.
class OverflowCollector {
  final overflows = <String>[];

  void _collect(FlutterErrorDetails details) {
    final message = details.exceptionAsString();
    if (!message.contains('overflowed')) {
      FlutterError.presentError(details);
      return;
    }
    final where =
        details.context?.toDescription() ??
        details.informationCollector
            ?.call()
            .map((node) => node.toDescription())
            .take(2)
            .join(' | ');
    overflows.add('${message.split('\n').first} ($where)');
  }

  /// Runs [body] with every overflow it raises kept, and the handler the
  /// binding installed put back before the test ends, as the binding requires.
  Future<void> collecting(Future<void> Function() body) async {
    final previous = FlutterError.onError;
    FlutterError.onError = _collect;
    try {
      await body();
    } finally {
      FlutterError.onError = previous;
    }
  }

  /// The text of every label on screen that ran past its line limit.
  static List<String> cutLabels() => [
    for (final element in find.byType(Text).evaluate())
      if (element.renderObject case final RenderParagraph paragraph
          when paragraph.didExceedMaxLines)
        paragraph.text.toPlainText(),
  ];
}
