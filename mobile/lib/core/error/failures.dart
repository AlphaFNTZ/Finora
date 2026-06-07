sealed class Failure {
  const Failure(this.message);
  final String message;
}

final class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

final class ExportFailure extends Failure {
  const ExportFailure(super.message);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
