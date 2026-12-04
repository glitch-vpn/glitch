// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';

/// The rows of `notices` as stored, oldest first, optionally of one kind or
/// one provider.
Future<List<Notice>> storedNotices(
  AppDatabase db, {
  NoticeKind? kind,
  int? providerId,
}) =>
    (db.select(db.notices)
          ..where(
            (n) =>
                (kind == null
                    ? const Constant(true)
                    : n.kind.equals(kind.name)) &
                (providerId == null
                    ? const Constant(true)
                    : n.providerId.equals(providerId)),
          )
          ..orderBy([(n) => OrderingTerm.asc(n.id)]))
        .get();
