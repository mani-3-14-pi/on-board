import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/firebase_failure_mapper.dart';
import '../../data/auth_repository_impl.dart';
import '../../domain/auth_repository.dart';
import '../../../user/data/user_profile_repository.dart';
import '../state/auth_controller_state.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(firebaseAuthProvider));
});

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});

final userProfileRepositoryProvider = Provider<UserProfileRepository>((ref) {
  return UserProfileRepository();
});

class AuthController extends Notifier<AuthControllerState> {
  Timer? _countdownTimer;

  @override
  AuthControllerState build() {
    ref.onDispose(() {
      _countdownTimer?.cancel();
    });
    return const AuthControllerState();
  }

  void _startCountdown([int seconds = 60]) {
    _countdownTimer?.cancel();
    state = state.copyWith(resendCountdown: seconds);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.resendCountdown <= 1) {
        timer.cancel();
        state = state.copyWith(resendCountdown: 0);
      } else {
        state = state.copyWith(resendCountdown: state.resendCountdown - 1);
      }
    });
  }

  Future<void> sendOtp(String phoneNumber) async {
    if (state.isLoading) return;

    state = state.copyWith(
      isLoading: true,
      phoneNumber: phoneNumber,
      clearError: true,
      isCodeSent: false,
    );

    try {
      final repository = ref.read(authRepositoryProvider);

      await repository.sendOtp(
        phoneNumber: phoneNumber,
        forceResendingToken: state.resendToken,
        onCodeSent: (verificationId, resendToken) {
          debugPrint(
            '[Auth] Code sent successfully! verificationId: $verificationId, resendToken: $resendToken',
          );
          state = state.copyWith(
            isLoading: false,
            verificationId: verificationId,
            resendToken: resendToken,
            isCodeSent: true,
            clearError: true,
          );
          _startCountdown(60);
        },
        onVerificationCompleted: (credential) async {
          debugPrint(
            '[Auth] Verification completed automatically with credential',
          );
          try {
            await repository.signInWithCredential(credential);
            final user = repository.currentUser;
            if (user != null) {
              await ref
                  .read(userProfileRepositoryProvider)
                  .upsertFromFirebaseUser(user);
            }
            state = state.copyWith(
              isLoading: false,
              isVerified: true,
              clearError: true,
            );
          } catch (e) {
            debugPrint('[Auth] Error signing in with auto credential: $e');
            final failure = FirebaseFailureMapper.map(e);
            state = state.copyWith(
              isLoading: false,
              errorMessage: failure.message,
            );
          }
        },
        onVerificationFailed: (error) {
          debugPrint(
            '[Auth] Verification failed: [${error.code}] ${error.message}',
          );
          final failure = FirebaseFailureMapper.map(error);
          state = state.copyWith(
            isLoading: false,
            errorMessage: failure.message,
          );
        },
        onTimeout: (verificationId) {
          debugPrint(
            '[Auth] Code auto-retrieval timed out for verificationId: $verificationId',
          );
          state = state.copyWith(
            verificationId: verificationId,
            isLoading: false,
          );
        },
      );
    } catch (e) {
      debugPrint('[Auth] Unexpected error in sendOtp: $e');
      final failure = FirebaseFailureMapper.map(e);
      state = state.copyWith(isLoading: false, errorMessage: failure.message);
    }
  }

  Future<bool> verifyOtp(String smsCode) async {
    if (state.isLoading) return false;
    final verificationId = state.verificationId;
    if (verificationId == null || verificationId.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Verification session expired. Please resend the code.',
      );
      return false;
    }

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final repository = ref.read(authRepositoryProvider);
      final credential = await repository.verifyOtp(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      final user = credential.user ?? repository.currentUser;
      if (user != null) {
        await ref
            .read(userProfileRepositoryProvider)
            .upsertFromFirebaseUser(user);
      }
      state = state.copyWith(
        isLoading: false,
        isVerified: true,
        clearError: true,
      );
      return true;
    } catch (e) {
      final failure = FirebaseFailureMapper.map(e);
      state = state.copyWith(isLoading: false, errorMessage: failure.message);
      return false;
    }
  }

  Future<void> resendOtp() async {
    if (!state.canResend || state.phoneNumber == null) return;
    await sendOtp(state.phoneNumber!);
  }

  void changePhoneNumber() {
    _countdownTimer?.cancel();
    state = const AuthControllerState();
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  Future<void> signOut() async {
    _countdownTimer?.cancel();
    await ref.read(authRepositoryProvider).signOut();
    state = const AuthControllerState();
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthControllerState>(AuthController.new);
