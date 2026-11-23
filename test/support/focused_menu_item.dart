// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:glitch_vpn/core/ui/glitch_options_menu.dart';

/// The label of the menu item that holds the focus, or null where the focus is
/// not on one.
String? menuItemInFocus() =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<GlitchMenuRow>()
        ?.label;
