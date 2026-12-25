// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch/data/net/fetch_leave.dart';

final _ends = Expando<LetThroughEnd>();

/// [answer], not a constant, as a fake gives it where the leave it was asked
/// with ended on [end]: the fake tells the leave so ([endLeave]).
T endedBy<T extends Object>(T answer, LetThroughEnd end) {
  _ends[answer] = end;
  return answer;
}

/// Writes on [leave] what [endedBy] says of [answer].
void endLeave(FetchLeave? leave, Object answer) {
  if (_ends[answer] case final end?) leave!.end = end;
}
