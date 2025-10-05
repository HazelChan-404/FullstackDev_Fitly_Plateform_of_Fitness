import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Authentication error handler for user-friendly error messages
class AuthErrorHandler {
  /// Convert Firebase Auth exceptions to user-friendly messages
  static String getErrorMessage(FirebaseAuthException exception) {
    debugPrint('🔐 Auth Error: ${exception.code} - ${exception.message}');

    switch (exception.code) {
      // Google Sign-In Errors
      case 'web-sign-in-failed':
        return 'Google sign-in failed. Please try again.';
      case 'web-context-canceled':
        return 'Sign-in was cancelled. Please try again.';
      case 'web-operation-cancelled':
        return 'Operation was cancelled. Please try again.';

      // General Authentication Errors
      case 'user-not-found':
        return 'No account found with this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-email':
        return 'Invalid email address format.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This sign-in method is not available. Please contact support.';

      // Registration Errors
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Password is too weak. Please choose a stronger password.';
      case 'invalid-credential':
        return 'Invalid credentials provided. Please check and try again.';

      // Session and Token Errors
      case 'session-expired':
        return 'Your session has expired. Please sign in again.';
      case 'id-token-expired':
        return 'Your session has expired. Please sign in again.';
      case 'id-token-revoked':
        return 'Your session has been revoked. Please sign in again.';
      case 'invalid-id-token':
        return 'Invalid authentication token. Please sign in again.';
      case 'invalid-session-cookie':
        return 'Invalid session. Please sign in again.';

      // Network Errors
      case 'network-request-failed':
        return 'Network error. Please check your internet connection and try again.';
      case 'timeout':
        return 'Request timed out. Please check your connection and try again.';
      case 'unavailable':
        return 'Service temporarily unavailable. Please try again later.';

      // Permission Errors
      case 'insufficient-permission':
        return 'Insufficient permissions to perform this operation.';
      case 'permission-denied':
        return 'Permission denied. Please check your account settings.';

      // Account Management Errors
      case 'account-exists-with-different-credential':
        return 'An account with this email already exists with a different sign-in method.';
      case 'credential-already-in-use':
        return 'This credential is already associated with another account.';
      case 'auth-domain-config-required':
        return 'Authentication domain configuration is missing.';
      case 'auth-domain-config-invalid':
        return 'Invalid authentication domain configuration.';
      case 'app-deleted':
        return 'This application has been deleted.';
      case 'app-not-authorized':
        return 'This application is not authorized to use Firebase Authentication.';
      case 'invalid-api-key':
        return 'Invalid API key configured for this application.';
      case 'invalid-app-id':
        return 'Invalid application ID.';
      case 'invalid-user-token':
        return 'Invalid user token.';
      case 'invalid-tenant-id':
        return 'Invalid tenant ID.';
      case 'tenant-id-mismatch':
        return 'Tenant ID mismatch.';
      case 'requires-recent-login':
        return 'This operation requires recent authentication. Please sign in again.';
      case 'cancelled-popup-request':
        return 'Sign-in popup was cancelled before completion.';
      case 'popup-blocked':
        return 'Sign-in popup was blocked by the browser. Please allow popups and try again.';
      case 'popup-closed-by-user':
        return 'Sign-in popup was closed before completion.';
      case 'unauthorized-continue-uri':
        return 'Unauthorized continue URI.';
      case 'invalid-continue-uri':
        return 'Invalid continue URI.';
      case 'missing-continue-uri':
        return 'Missing continue URI.';
      case 'missing-ios-bundle-id':
        return 'Missing iOS bundle ID for OAuth operations.';
      case 'missing-android-pkg-name':
        return 'Missing Android package name for OAuth operations.';
      case 'unauthorized-domain':
        return 'Unauthorized domain for OAuth operations.';
      case 'invalid-dynamic-link-domain':
        return 'Invalid dynamic link domain.';
      case 'invalid-sha-1':
        return 'Invalid SHA-1 certificate fingerprint.';
      case 'invalid-projects-credentials':
        return 'Invalid project credentials.';
      case 'project-not-found':
        return 'Firebase project not found.';
      case 'quota-exceeded':
        return 'Quota exceeded. Please try again later.';
      case 'invalid-argument':
        return 'Invalid argument provided.';
      case 'invalid-configuration':
        return 'Invalid Firebase configuration.';
      case 'invalid-provider-id':
        return 'Invalid authentication provider ID.';
      case 'invalid-oauth-client-id':
        return 'Invalid OAuth client ID.';
      case 'unverified-email':
        return 'Email address not verified. Please check your email.';
      case 'missing-client-type':
        return 'Missing client type for OAuth operations.';
      case 'missing-email':
        return 'Email address is required.';
      case 'missing-verification-code':
        return 'Email verification code is required.';
      case 'invalid-verification-code':
        return 'Invalid email verification code.';
      case 'invalid-verification-id':
        return 'Invalid email verification ID.';
      case 'expired-verification-code':
        return 'Email verification code has expired.';
      case 'session-cookie-revoked':
        return 'Session cookie has been revoked.';
      case 'invalid-idp-response':
        return 'Invalid identity provider response.';
      case 'expired-oauth-token':
        return 'OAuth token has expired.';
      case 'invalid-oauth-token':
        return 'Invalid OAuth token.';
      case 'invalid-auth-provider-argument':
        return 'Invalid authentication provider argument.';
      case 'invalid-action-code':
        return 'Invalid action code.';
      case 'missing-action-code':
        return 'Missing action code.';
      case 'user-token-expired':
        return 'User token has expired.';
      case 'user-mismatch':
        return 'User mismatch for this operation.';
      case 'missing-or-invalid-nonce':
        return 'Missing or invalid nonce for OAuth operations.';
      case 'invalid-message-payload':
        return 'Invalid message payload.';
      case 'invalid-recaptcha-token':
        return 'Invalid reCAPTCHA token.';
      case 'invalid-recaptcha-action':
        return 'Invalid reCAPTCHA action.';
      case 'missing-recaptcha-token':
        return 'Missing reCAPTCHA token.';
      case 'invalid-phone-number':
        return 'Invalid phone number format.';
      case 'missing-phone-number':
        return 'Phone number is required.';
      case 'quota-exceeded-phone-sms':
        return 'SMS quota exceeded. Please try again later.';
      case 'invalid-verification-id-phone':
        return 'Invalid phone verification ID.';
      case 'missing-verification-id-phone':
        return 'Missing phone verification ID.';
      case 'invalid-verification-code-phone':
        return 'Invalid phone verification code.';
      case 'missing-verification-code-phone':
        return 'Missing phone verification code.';
      case 'session-expired-phone':
        return 'Phone verification session has expired.';
      case 'invalid-app-credential':
        return 'Invalid app credential for phone authentication.';
      case 'missing-app-credential':
        return 'Missing app credential for phone authentication.';
      case 'captcha-check-failed':
        return 'CAPTCHA verification failed.';
      case 'invalid-app-identifier':
        return 'Invalid app identifier.';
      case 'missing-multi-factor-info':
        return 'Missing multi-factor authentication info.';
      case 'invalid-multi-factor-session':
        return 'Invalid multi-factor authentication session.';
      case 'multi-factor-info-not-found':
        return 'Multi-factor authentication info not found.';
      case 'admin-restricted-operation':
        return 'This operation requires admin privileges.';
      case 'app-not-installed':
        return 'Application is not installed.';
      case 'invalid-cert-hash':
        return 'Invalid certificate hash.';
      case 'invalid-key-size':
        return 'Invalid key size.';
      case 'invalid-provider-data':
        return 'Invalid provider data.';
      case 'no-such-provider':
        return 'Authentication provider not found.';
      case 'provider-already-linked':
        return 'Provider is already linked to this account.';
      case 'federation-provider-id-mismatch':
        return 'Federation provider ID mismatch.';
      case 'expired-session-cookie':
        return 'Session cookie has expired.';
      case 'invalid-origin':
        return 'Invalid request origin.';
      case 'invalid-emulator-scheme':
        return 'Invalid emulator scheme.';
      default:
        return exception.message ?? 'An unknown authentication error occurred.';
    }
  }

  /// Get error type for analytics/tracking
  static AuthErrorType getErrorType(FirebaseAuthException exception) {
    switch (exception.code) {
      case 'network-request-failed':
      case 'timeout':
      case 'unavailable':
        return AuthErrorType.network;
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-email':
        return AuthErrorType.credentials;
      case 'user-disabled':
      case 'operation-not-allowed':
        return AuthErrorType.permission;
      case 'too-many-requests':
      case 'quota-exceeded':
        return AuthErrorType.rateLimit;
      case 'email-already-in-use':
      case 'weak-password':
        return AuthErrorType.registration;
      case 'web-context-canceled':
      case 'operation-cancelled':
      case 'cancelled-popup-request':
      case 'popup-closed-by-user':
        return AuthErrorType.cancelled;
      default:
        return AuthErrorType.unknown;
    }
  }

  /// Check if error is recoverable
  static bool isRecoverableError(FirebaseAuthException exception) {
    final errorType = getErrorType(exception);
    return errorType == AuthErrorType.network ||
        errorType == AuthErrorType.rateLimit ||
        errorType == AuthErrorType.timeout;
  }

  /// Get suggested action for error
  static String getSuggestedAction(FirebaseAuthException exception) {
    final errorType = getErrorType(exception);

    switch (errorType) {
      case AuthErrorType.network:
        return 'Check your internet connection and try again.';
      case AuthErrorType.credentials:
        return 'Please verify your email and password are correct.';
      case AuthErrorType.rateLimit:
        return 'Please wait a few minutes before trying again.';
      case AuthErrorType.registration:
        return 'Please try a different email or a stronger password.';
      case AuthErrorType.permission:
        return 'Please contact support for assistance.';
      case AuthErrorType.cancelled:
        return 'Sign-in was cancelled. Please try again if you wish to continue.';
      case AuthErrorType.timeout:
        return 'Request timed out. Please check your connection and try again.';
      default:
        return 'Please try again or contact support if the problem persists.';
    }
  }
}

/// Authentication error types
enum AuthErrorType {
  network,
  credentials,
  permission,
  rateLimit,
  registration,
  cancelled,
  timeout,
  unknown,
}