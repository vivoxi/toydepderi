class LicenseExpiredException implements Exception {
  const LicenseExpiredException();
  @override
  String toString() => 'LicenseExpiredException';
}

class LicenseDeviceMismatchException implements Exception {
  const LicenseDeviceMismatchException();
  @override
  String toString() => 'LicenseDeviceMismatchException';
}

class LicenseTamperedTokenException implements Exception {
  const LicenseTamperedTokenException();
  @override
  String toString() => 'LicenseTamperedTokenException';
}

class InvalidActivationCodeException implements Exception {
  const InvalidActivationCodeException();
  @override
  String toString() => 'InvalidActivationCodeException';
}

class LicenseNetworkException implements Exception {
  final String message;
  const LicenseNetworkException(this.message);
  @override
  String toString() => 'LicenseNetworkException: $message';
}
