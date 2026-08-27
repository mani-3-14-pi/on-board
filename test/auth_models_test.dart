import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery/core/errors/app_failure.dart';
import 'package:food_delivery/core/errors/firebase_failure_mapper.dart';
import 'package:food_delivery/features/auth/presentation/state/auth_controller_state.dart';

void main() {
  group('FirebaseFailureMapper Tests', () {
    test('maps invalid-phone-number to InvalidPhoneFailure', () {
      final failure = FirebaseFailureMapper.mapCode('invalid-phone-number');
      expect(failure, isA<InvalidPhoneFailure>());
    });

    test('maps invalid-verification-code to InvalidOtpFailure', () {
      final failure = FirebaseFailureMapper.mapCode(
        'invalid-verification-code',
      );
      expect(failure, isA<InvalidOtpFailure>());
    });

    test('maps session-expired to SessionExpiredFailure', () {
      final failure = FirebaseFailureMapper.mapCode('session-expired');
      expect(failure, isA<SessionExpiredFailure>());
    });

    test('maps too-many-requests to TooManyRequestsFailure', () {
      final failure = FirebaseFailureMapper.mapCode('too-many-requests');
      expect(failure, isA<TooManyRequestsFailure>());
    });

    test('maps unknown codes to UnknownAuthFailure', () {
      final failure = FirebaseFailureMapper.mapCode('random-error-code');
      expect(failure, isA<UnknownAuthFailure>());
    });

    test('maps FirebaseAuthException correctly', () {
      final exception = FirebaseAuthException(
        code: 'invalid-phone-number',
        message: 'The format of the phone number provided is incorrect.',
      );
      final failure = FirebaseFailureMapper.map(exception);
      expect(failure, isA<InvalidPhoneFailure>());
    });
  });

  group('AuthControllerState Tests', () {
    test('maskedPhoneNumber masks all but the last 4 digits', () {
      const state = AuthControllerState(phoneNumber: '+15551234567');
      expect(state.maskedPhoneNumber, '+••••••• 4567');
    });

    test('maskedPhoneNumber handles short input safely', () {
      const state = AuthControllerState(phoneNumber: '123');
      expect(state.maskedPhoneNumber, '123');
    });

    test('canResend returns true when countdown is 0 and not loading', () {
      const state1 = AuthControllerState(resendCountdown: 0, isLoading: false);
      expect(state1.canResend, isTrue);

      const state2 = AuthControllerState(resendCountdown: 15, isLoading: false);
      expect(state2.canResend, isFalse);

      const state3 = AuthControllerState(resendCountdown: 0, isLoading: true);
      expect(state3.canResend, isFalse);
    });

    test('copyWith updates fields correctly', () {
      const state = AuthControllerState();
      final updated = state.copyWith(
        isLoading: true,
        phoneNumber: '+15550001111',
        isCodeSent: true,
      );

      expect(updated.isLoading, isTrue);
      expect(updated.phoneNumber, '+15550001111');
      expect(updated.isCodeSent, isTrue);
      expect(updated.resendCountdown, 0);
    });
  });
}
