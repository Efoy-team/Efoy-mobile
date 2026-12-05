# Efoy Mobile (`efoy_mobile`)

Patient mobile application for **Efoy (እፎይ)**, built with Flutter, Riverpod, GoRouter, and Dio.

## Requirements

- **Flutter SDK** compatible with **Dart SDK `^3.12.2`** (see `pubspec.yaml`)
- Android Studio / Xcode / platform tooling for your target device

## Setup

```bash
flutter pub get
```

## Running the App

By default (`AppConfig.useMockApi = true` in `lib/core/config/app_config.dart`), the app runs against in-memory mock repositories so UI flows can be tested without a live backend.

- **Mock mode (default):**

  ```bash
  flutter run
  ```

- **Real API mode:**

  ```bash
  flutter run --dart-define=USE_MOCK_API=false --dart-define=API_BASE_URL=http://<LAN_IP>:3000/api/v1
  ```

> **Networking note:** A physical phone cannot reach `localhost` on your development machine; pass your machine's LAN IP or hosted URL via `API_BASE_URL`. Android blocks plain `http://` traffic in release builds, so production/release deployments must use an `https://` URL.

### Mock Test Accounts (`lib/mock/mock_auth_repository.dart`)

- `demo@efoy.test` / `Efoy1234` — signs in as `PATIENT` (`Demo Patient`)
- `offline@efoy.test` (any password) — simulates a network/offline failure
- Newly registered emails — stored in memory and usable on subsequent logins

## Verification & Testing

```bash
flutter analyze
flutter test
```

## Project Structure

```text
lib/
  main.dart        # ProviderScope entry point
  app/             # EfoyApp, GoRouter configuration, theme & design tokens
  core/            # AppConfig, AppFailure, Dio client/interceptor, TokenStorage, validators, shared widgets
  features/        # authentication, profile, home, therapists, appointments, journal, chat, zemede, concern
  mock/            # Temporary in-memory repositories (delete when real API is wired)
  shared/          # Shared placeholder structure
```

## Removing the Mock

When connecting permanently to the live backend:

1. Delete `lib/mock/` and `test/mock/`.
2. Remove the lines marked `// MOCK-ONLY` in:
   - `lib/core/config/app_config.dart` (`useMockApi`)
   - `lib/features/authentication/presentation/providers/auth_provider.dart`
   - `lib/features/profile/presentation/providers/profile_provider.dart`
3. **Keep `test/support/`** — its hand-written fakes (`FakeAuthRepository`, `FakeProfileRepository`, `InMemoryTokenStorage`, `FakeHttpClientAdapter`) are used by the unit and widget tests.
