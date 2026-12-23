// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';

/// `CHANNEL` in `DatabaseKeyPlugin`: seals and opens the database's key. An
/// error's code is the exception's type.
const databaseKeyChannel = MethodChannel('io.github.glitchvpn/database_key');
