sealed class ApiException implements Exception {
  const ApiException();
}

final class NoConnectionException extends ApiException {
  const NoConnectionException();
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException();
}

final class NotFoundException extends ApiException {
  const NotFoundException();
}

final class ServerException extends ApiException {
  const ServerException(this.status);
  final int status;
}

final class RequestException extends ApiException {
  const RequestException(this.status);
  final int status;
}

final class BadResponseException extends ApiException {
  const BadResponseException(this.field);
  final String field;
}

final class BackendConfigurationException extends ApiException {
  const BackendConfigurationException();
}
