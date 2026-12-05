/// Confirmed REST API endpoint paths relative to `AppConfig.apiBaseUrl`.
abstract final class ApiEndpoints {
  static const String authLogin = '/auth/login';
  static const String authRegister = '/auth/register';
  static const String usersMe = '/users/me';
  static const String patientsMe = '/patients/me';

  static const Set<String> publicAuthEndpoints = {authLogin, authRegister};
}
