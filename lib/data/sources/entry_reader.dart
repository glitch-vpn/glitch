// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'link_parser.dart';
import 'parse_failure.dart';
import 'parsed_server.dart';
import 'payload_limit.dart';

/// Collects what the entries of a list give. Every importer reads its entries
/// through [read], the one place that holds an entry to itself: whatever is
/// wrong with it, an error thrown by its reader included, it is counted as
/// refused and the rest of the list is read. A list of broken entries is
/// therefore never one without servers, which would empty the saved list.
class EntryReader {
  final servers = <ParsedServer>[];
  final failures = <ParseFailure>[];
  final _budget = ImportExpansionBudget();

  BlobParseResult get result =>
      BlobParseResult(servers: servers, failures: failures);

  /// Adds what [entry] gives, or [refusal] when it throws or gives nothing.
  /// Returns the servers added.
  List<ParsedServer> read(
    Iterable<LinkParseResult> Function() entry,
    ParseFailure refusal,
  ) {
    final before = (servers.length, failures.length);
    try {
      for (final result in entry()) {
        switch (result) {
          case LinkParsed(:final server):
            _budget.take(utf8.encode(server.rawLink).length);
            servers.add(server);
          case LinkFailed(:final failure):
            failures.add(failure);
        }
      }
    } on FormatException catch (error) {
      failures.add(
        error.message == 'too long'
            ? MalformedLink(refusal.entry, 'too long')
            : refusal,
      );
    } on Object {
      failures.add(refusal);
    }
    if (before == (servers.length, failures.length)) failures.add(refusal);
    return servers.sublist(before.$1);
  }
}
