// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// Slice size for SQL `IN` clauses, well below SQLite's bind-parameter limit.
const sqlInClauseChunkSize = 400;

Iterable<List<T>> chunksOf<T>(
  List<T> items, {
  int size = sqlInClauseChunkSize,
}) sync* {
  for (var start = 0; start < items.length; start += size) {
    yield items.sublist(start, (start + size).clamp(0, items.length));
  }
}
