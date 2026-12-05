/// App-wide constants shared across features.
abstract final class AppConstants {
  static const String appName = 'Efoy';
  static const String appNameAmharic = 'እፎይ';

  /// Safety notice shown on Welcome and companion surfaces.
  static const String emergencyDisclaimer = 'Efoy is not an emergency service.';

  /// Default role for mobile registration. Always PATIENT.
  static const String patientRole = 'PATIENT';

  /// Plain-text privacy notice shown under the registration CTA.
  static const String registerPrivacyNote =
      'By continuing, you agree to Efoy\'s privacy information.';
}
