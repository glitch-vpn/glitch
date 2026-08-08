// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

sealed class Result<T, F extends Object> {
  const Result();
}

final class Ok<T, F extends Object> extends Result<T, F> {
  const Ok(this.value);

  final T value;
}

final class Err<T, F extends Object> extends Result<T, F> {
  const Err(this.failure);

  final F failure;
}
