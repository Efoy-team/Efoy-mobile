import '../../data/models/auth_session.dart';
import '../../data/models/auth_user.dart';
import '../../data/models/login_request.dart';
import '../../data/models/register_request.dart';

/// Contract for authentication operations.
abstract interface class AuthRepository {
  Future<AuthSession> login(LoginRequest request);
  Future<AuthSession> register(RegisterRequest request);
  Future<AuthUser> fetchCurrentUser();
}
