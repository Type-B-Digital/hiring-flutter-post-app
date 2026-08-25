# NewsBay App

Flutter app implementing login + a searchable, paginated posts dashboard against the
[DummyJSON](https://dummyjson.com/docs) API.

## Stack

- **Flutter 3.19+ / Dart 3+**
- **State management:** `flutter_bloc` — chosen over Provider for explicit, testable
  event - state transitions, first class stream transformers (used below for search
  debounce), and `bloc_test`'s scaffolding for asserting exact state sequences.
- **Networking:** `dio`, wrapped in `ApiClient` with an interceptor that attaches the
  bearer token to every request.
- **Session persistence:** `flutter_secure_storage` - the JWT is sensitive, so it's kept
  in Keychain / Keystore-backed storage rather than plaintext `shared_preferences`.
- **DI:** `get_it`, wired once in `core/di/injector.dart`. Every class is constructor-injected,
  so tests substitute mocks without touching the container.
- **Debounce:** `rxdart`'s `debounceTime` + `switchMap` as a `flutter_bloc` `EventTransformer`,
  so a stale in-flight search request is dropped when a newer keystroke arrives.

## Architecture

```
presentation (Bloc, screens, widgets)
      ↓ depends on
domain (entities, repository interfaces)
      ↑ implemented by
data (repository impl, remote/local data sources, models)
```

- `AuthBloc` / `PostsBloc` / `PostDetailBloc` depend only on the domain repository interfaces.
- Repositories catch data source exceptions (`NetworkException`, `UnauthorizedException`,
  `ServerException`, `ParsingException`, `CacheException`) and map them to typed `Failure`s
  via `Either<Failure, T>` (`dartz`) - no raw exception ever reaches the UI layer.
- Data sources are the only place that talk `dio`/`flutter_secure_storage` directly.

## Running

Three environments via `--dart-define`, one entry point each:

```bash
# Dev
flutter run -t lib/main_dev.dart \
  --dart-define=ENV=dev \
  --dart-define=API_BASE_URL=https://dummyjson.com \
  --dart-define=PAGINATION_LIMIT=10 \
  --dart-define=SEARCH_DEBOUNCE_MS=300

# Staging
flutter run -t lib/main_staging.dart \
  --dart-define=ENV=staging \
  --dart-define=API_BASE_URL=https://dummyjson.com \
  --dart-define=PAGINATION_LIMIT=15 \
  --dart-define=SEARCH_DEBOUNCE_MS=500

# Production
flutter run -t lib/main_prod.dart \
  --dart-define=ENV=prod \
  --dart-define=API_BASE_URL=https://dummyjson.com \
  --dart-define=PAGINATION_LIMIT=20 \
  --dart-define=SEARCH_DEBOUNCE_MS=800
```

Plain `flutter run` (no `-t`) uses `lib/main.dart`, which behaves like Dev with default values.
You can also use `--dart-define-from-file=config/dev.json` style files if you prefer — the
`AppConfig` class reads from `String.fromEnvironment`/`int.fromEnvironment` either way.

### Test credentials (DummyJSON)

- `emilys` / `emilyspass`
- `michaelw` / `michaelwpass`

## Testing

```bash
flutter test
```

Coverage:
- `test/data/models/` - deserialization, malformed-JSON handling
- `test/data/repositories/` - exception → `Failure` mapping, happy path, edge cases
- `test/presentation/bloc/auth/` - login success/failure, empty-field validation, session
  restore, logout
- `test/presentation/bloc/posts/` - pagination (`hasMore` transitions, skip advancement,
  exhausted-page no-op), search debounce (rapid keystrokes collapse to one request, empty
  query falls back to the default feed, no-match returns an empty success state rather
  than an error)
- `test/presentation/bloc/post_detail/` - fetch success/failure, retry after failure

## Known Limitations

- **Register flow:** stubbed as a "coming soon" snackbar, per the "out of scope" note.
- **Token refresh:** not implemented (out of scope) - `restoreSession()` calls `/auth/me`
  once at startup; a 401 there is treated as an expired session and clears local storage.
- **Flavors:** implemented as three `main_*.dart` entry points reading `--dart-define`
  values, not native Android/iOS flavor splitting.
