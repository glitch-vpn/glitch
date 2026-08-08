// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn/core/result.dart';

T valueOf<T, F extends Object>(Result<T, F> result) =>
    (result as Ok<T, F>).value;

F failureOf<T, F extends Object>(Result<T, F> result) =>
    (result as Err<T, F>).failure;
