import 'package:efoy_mobile/features/authentication/data/models/auth_session.dart';
import 'package:efoy_mobile/features/authentication/data/models/auth_user.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/in_memory_token_storage.dart';

void main() {
  test(
    'InMemoryTokenStorage returns null and clears expired session',
    () async {
      var currentTime = DateTime.utc(2026, 12, 5, 10, 0, 0);
      final storage = InMemoryTokenStorage(now: () => currentTime);

      final session = AuthSession(
        accessToken: 'tok-1',
        expiresAt: currentTime.add(const Duration(seconds: 60)),
        user: const AuthUser(
          id: 'u-1',
          email: 'selam@example.com',
          role: UserRole.patient,
          status: 'ACTIVE',
          fullName: 'Selam',
        ),
      );

      await storage.saveSession(session);
      expect(await storage.readSession(), isNotNull);

      // Advance past expiration.
      currentTime = currentTime.add(const Duration(seconds: 61));
      expect(await storage.readSession(), isNull);
      expect(storage.clearCallCount, 1);
    },
  );
}
