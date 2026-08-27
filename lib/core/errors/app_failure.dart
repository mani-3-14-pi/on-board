sealed class AppFailure {
  const AppFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

final class InvalidPhoneFailure extends AppFailure {
  const InvalidPhoneFailure([
    super.message = 'Please enter a valid phone number with country code.',
  ]);
}

final class InvalidOtpFailure extends AppFailure {
  const InvalidOtpFailure([
    super.message = 'That code is incorrect or has expired. Please try again.',
  ]);
}

final class TooManyRequestsFailure extends AppFailure {
  const TooManyRequestsFailure([
    super.message = 'Too many attempts. Please wait a moment and try again.',
  ]);
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure([
    super.message = 'Network error. Please check your internet connection.',
  ]);
}

final class SessionExpiredFailure extends AppFailure {
  const SessionExpiredFailure([
    super.message =
        'Your verification session has expired. Please request a new code.',
  ]);
}

final class UnknownAuthFailure extends AppFailure {
  const UnknownAuthFailure([
    super.message = 'We could not complete sign-in. Please try again.',
  ]);
}
