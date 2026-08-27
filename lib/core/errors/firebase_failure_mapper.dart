import 'package:firebase_auth/firebase_auth.dart';
import 'app_failure.dart';

abstract final class FirebaseFailureMapper {
  static AppFailure map(Object error) {
    if (error is FirebaseAuthException) {
      return mapCode(error.code);
    }
    if (error is AppFailure) {
      return error;
    }
    return const UnknownAuthFailure();
  }

  static AppFailure mapCode(String code) {
    switch (code) {
      case 'invalid-phone-number':
        return const InvalidPhoneFailure();
      case 'invalid-verification-code':
      case 'invalid-verification-id':
        return const InvalidOtpFailure();
      case 'session-expired':
      case 'code-expired':
        return const SessionExpiredFailure();
      case 'quota-exceeded':
      case 'too-many-requests':
        return const TooManyRequestsFailure();
      case 'network-request-failed':
        return const NetworkFailure();
      default:
        return const UnknownAuthFailure();
    }
  }
}
