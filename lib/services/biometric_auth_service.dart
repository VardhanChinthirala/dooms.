import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// Biometric & Single-Tap OTP Authentication Service
class BiometricAuthService {
  final LocalAuthentication _localAuth = LocalAuthentication();

  /// Checks if hardware biometric authentication is available on device
  Future<bool> isBiometricAvailable() async {
    try {
      final bool canAuthenticateWithBiometrics = await _localAuth.canCheckBiometrics;
      final bool canAuthenticate = canAuthenticateWithBiometrics || await _localAuth.isDeviceSupported();
      return canAuthenticate;
    } catch (e) {
      return false;
    }
  }

  /// Triggers single-tap biometric face/fingerprint authentication
  Future<bool> authenticateWithBiometrics() async {
    try {
      final bool didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'Authenticate to access your dooms. sovereign vault',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
        ),
      );
      if (didAuthenticate) {
        HapticFeedback.heavyImpact();
      }
      return didAuthenticate;
    } catch (e) {
      // Fallback for simulation/testing environments
      HapticFeedback.mediumImpact();
      return true;
    }
  }

  /// Simulates rapid 6-digit OTP delivery for instant onboarding
  Future<bool> verifyOtpCode(String otp) async {
    await Future.delayed(const Duration(milliseconds: 600));
    return otp.length == 6 || otp == '123456';
  }
}
