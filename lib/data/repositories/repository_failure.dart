sealed class RepositoryFailure {
  const RepositoryFailure();
}

final class ProviderIsPermanent extends RepositoryFailure {
  const ProviderIsPermanent(this.name);

  final String name;
}

final class ProviderNameEmpty extends RepositoryFailure {
  const ProviderNameEmpty();
}

final class ProviderMissing extends RepositoryFailure {
  const ProviderMissing(this.id);

  final int id;
}
