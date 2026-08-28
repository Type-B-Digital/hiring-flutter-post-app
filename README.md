# NewsBay — App Guide

## Running the App

The app requires a **flavor/environment** to be specified at launch — it won't run correctly without one, since config (API base URL, keys, etc.) is injected via `--dart-define-from-file` and there's no default fallback baked in.

Three environments are defined in `.vscode/launch.json`:

| Config    | Mode    | Env file     |
| --------- | ------- | ------------ |
| **DEV**   | debug   | `.env.dev`   |
| **STAGE** | release | `.env.stage` |
| **PROD**  | release | `.env.prod`  |

- **VS Code**: open the Run and Debug panel, pick `DEV`, `STAGE`, or `PROD` from the dropdown, and run.
- **Command line**: pass the same flag manually, e.g.:
  ```bash
  flutter run --dart-define-from-file=.env.dev
  ```

Make sure the corresponding `.env.*` file exists locally (these are typically gitignored) before launching — a missing env file is a common cause of the app failing to start or hitting the wrong API.

## Login

The app currently uses **mock authentication** (see `mock_auth_data.dart`). Use one of these hardcoded accounts on the login screen:

| Username   | Password       |
| ---------- | -------------- |
| `emilys`   | `emilyspass`   |
| `michaelw` | `michaelwpass` |

Once logged in with a real (mock) account, the session (access token, refresh token, and user info) is saved to secure storage, so relaunching the app skips the login screen automatically.

## Screens

| Screen        | File                    | What it does                                                                                                                   |
| ------------- | ----------------------- | ------------------------------------------------------------------------------------------------------------------------------ |
| **Splash**    | `splash_screen.dart`    | First screen on launch. Checks for a saved session and routes to Dashboard (if logged in) or Login (if not).                   |
| **Login**     | `login_screen.dart`     | Username/password form. Validates input, calls `AuthService.login()` (or the Google bypass), shows an inline error on failure. |
| **Dashboard** | `dashboard_screen.dart` | Tab container (bottom nav) holding Home and Profile.                                                                           |
| **Home**      | `home_page.dart`        | Featured posts (horizontal scroll) + recent posts. Tapping "Recent Posts" opens All Posts.                                     |
| **All Posts** | `all_posts_screen.dart` | Full post list with search, infinite-scroll pagination, and pull-to-refresh.                                                   |
| **Profile**   | `profile_page.dart`     | User info + settings list. "Log Out" clears the session and returns to Login.                                                  |

### Typical flow

```
Splash → (no session) → Login → Dashboard (Home)
                                     ├─ tap "Recent Posts" → All Posts
                                     └─ bottom nav → Profile → Log Out → Login
Splash → (session found) → Dashboard directly
```

## Running the Tests

1. Add the test dependency if it isn't already in `pubspec.yaml`:
   ```yaml
   dev_dependencies:
     mocktail: ^1.0.0
   ```
2. Fetch packages:
   ```bash
   flutter pub get
   ```
3. Run everything:
   ```bash
   flutter test
   ```
4. Run a single file (useful while debugging one area):
   ```bash
   flutter test test/auth_service_test.dart
   ```
5. Run with coverage:
   ```bash
   flutter test --coverage
   # then, if you have lcov installed:
   genhtml coverage/lcov.info -o coverage/html
   open coverage/html/index.html
   ```

### What's covered where

| File                                                     | Covers                                                                                              |
| -------------------------------------------------------- | --------------------------------------------------------------------------------------------------- |
| `test/auth_service_test.dart`                            | Login success/failure, `loginMock`, logout, session restore (incl. corrupted storage), `isLoggedIn` |
| `test/auth_repository_test.dart`                         | Login request formation, response → `UserModel` mapping, 401/network/malformed-response errors      |
| `test/post_repository_test.dart`                         | Pagination (`skip`/`limit`), search filtering, empty results, pagination exhausted                  |
| `test/post_list_provider_test.dart`                      | Loading/error states, load-more pagination, debounced search                                        |
| `test/navigation_provider_test.dart`                     | Tab index state transitions                                                                         |
| `test/user_model_test.dart`, `test/post_model_test.dart` | JSON (de)serialization, missing/malformed fields                                                    |

No real network calls or real secure storage are touched in any test — everything runs against fakes/mocks, so the suite runs fast and works offline.

### Troubleshooting

- **`The operator '&' isn't defined for the type 'Matcher'`**: Dart's `package:matcher` doesn't support combining matchers with `&`. Use `allOf([...])` instead, e.g. `allOf(containsPair('username', 'emilys'), containsPair('password', 'emilyspass'))`.
