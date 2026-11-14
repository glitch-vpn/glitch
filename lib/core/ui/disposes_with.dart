// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

/// Disposes [notifier] with this widget. A panel puts it on its footer, which
/// leaves the tree after the container has finished closing: the body still
/// reads the draft while it fades out.
class DisposesWith extends StatefulWidget {
  const DisposesWith({required this.notifier, required this.child, super.key});

  final ChangeNotifier notifier;
  final Widget child;

  @override
  State<DisposesWith> createState() => _DisposesWithState();
}

class _DisposesWithState extends State<DisposesWith> {
  @override
  void dispose() {
    widget.notifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
