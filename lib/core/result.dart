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
