// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch/core/result.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/features/home/application/home_notifier.dart';

final _ends = Expando<LetThroughEnd>();

/// [answer], not a constant, as a fake gives it where the leave it was asked
/// with ended on [end]: the fake tells the leave so ([endLeave]).
T endedBy<T extends Object>(T answer, LetThroughEnd end) {
  _ends[answer] = end;
  return answer;
}

/// An update that was let through and failed because its leave ended on [end].
Result<RefreshRefusals, RepositoryFailure> failedUpdateEndedBy(
  LetThroughEnd end,
) {
  // ignore: prefer_const_constructors, the end is told of this one alone
  return endedBy(Ok(RefreshRefusals(fetchFailed: true)), end);
}

/// Writes on [leave] what [endedBy] says of [answer].
void endLeave(FetchLeave? leave, Object answer) {
  if (_ends[answer] case final end?) leave!.end = end;
}
