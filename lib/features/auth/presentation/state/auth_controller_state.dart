class AuthControllerState {
  const AuthControllerState({
    this.isLoading = false,
    this.verificationId,
    this.phoneNumber,
    this.resendToken,
    this.resendCountdown = 0,
    this.errorMessage,
    this.isCodeSent = false,
    this.isVerified = false,
  });

  final bool isLoading;
  final String? verificationId;
  final String? phoneNumber;
  final int? resendToken;
  final int resendCountdown;
  final String? errorMessage;
  final bool isCodeSent;
  final bool isVerified;

  bool get canResend => resendCountdown <= 0 && !isLoading;

  String get maskedPhoneNumber {
    if (phoneNumber == null || phoneNumber!.isEmpty) return '';
    final raw = phoneNumber!;
    if (raw.length <= 4) return raw;
    final lastFour = raw.substring(raw.length - 4);
    final prefix = raw.substring(0, raw.length - 4);
    final maskedPrefix = prefix.replaceAll(RegExp(r'\d'), '•');
    return '$maskedPrefix $lastFour';
  }

  AuthControllerState copyWith({
    bool? isLoading,
    String? verificationId,
    String? phoneNumber,
    int? resendToken,
    int? resendCountdown,
    String? errorMessage,
    bool? isCodeSent,
    bool? isVerified,
    bool clearError = false,
  }) {
    return AuthControllerState(
      isLoading: isLoading ?? this.isLoading,
      verificationId: verificationId ?? this.verificationId,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      resendToken: resendToken ?? this.resendToken,
      resendCountdown: resendCountdown ?? this.resendCountdown,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isCodeSent: isCodeSent ?? this.isCodeSent,
      isVerified: isVerified ?? this.isVerified,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthControllerState &&
          runtimeType == other.runtimeType &&
          isLoading == other.isLoading &&
          verificationId == other.verificationId &&
          phoneNumber == other.phoneNumber &&
          resendToken == other.resendToken &&
          resendCountdown == other.resendCountdown &&
          errorMessage == other.errorMessage &&
          isCodeSent == other.isCodeSent &&
          isVerified == other.isVerified;

  @override
  int get hashCode => Object.hash(
    isLoading,
    verificationId,
    phoneNumber,
    resendToken,
    resendCountdown,
    errorMessage,
    isCodeSent,
    isVerified,
  );
}
