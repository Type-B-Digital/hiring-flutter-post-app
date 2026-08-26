# Flutter Post App

A production-ready Flutter application built with Clean Architecture and the BLoC state management pattern. The app integrates with the [DummyJSON API](https://dummyjson.com) to provide user authentication, session persistence via Flutter Secure Storage, paginated posts browsing, debounced search, and post detail views.

---

## Key Features

- **Authentication System**:
  - Secure login using DummyJSON credentials (`emilys` / `emilyspass`).
  - Error handling for invalid credentials with user-facing error banners and notifications.
  - JWT token and user profile caching with `flutter_secure_storage`.
  - Session auto-restoration upon app launch.
  - Logout and session cleanup.
- **Posts Management**:
  - Infinite scroll pagination for posts feed.
  - Live search with configurable debounce timing.
  - Pull-to-refresh posts list.
  - Comprehensive post detail view (body, tags, reaction counts, view count).
- **Environment & Configuration Management**:
  - Multi-environment support (**Development**, **Staging**, **Production**).
  - Runtime configuration using `--dart-define` flags or flavor entry point files.
- **Comprehensive Testing**:
  - 100% test coverage for BLoCs, Repositories, Models, and Data Sources using `mocktail` and `bloc_test`.

---

## Prerequisites & Technology Stack

- **Flutter SDK**: `>=3.0.0`
- **Dart SDK**: `>=3.0.0`
- **State Management**: `flutter_bloc` & `bloc`
- **Networking**: `http`
- **Local Storage**: `flutter_secure_storage`
- **Testing Tools**: `flutter_test`, `mocktail`, `bloc_test`

---

## Setup & Installation

1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd flutter_post_app
   ```

2. **Fetch project dependencies**:
   ```bash
   flutter pub get
   ```

3. **Verify setup**:
   ```bash
   flutter doctor
   ```

---

## Running the Application

You can launch the app under **Development**, **Staging**, or **Production** environment configurations using either compile-time `--dart-define` flags or designated entry point target files.

### Method 1: Using `--dart-define` (Recommended)

- **Development Environment**:
  ```bash
  flutter run --dart-define=ENV=dev
  ```
  *(Configured with: Pagination Limit = 10, Search Debounce = 300ms)*

- **Staging Environment**:
  ```bash
  flutter run --dart-define=ENV=staging
  ```
  *(Configured with: Pagination Limit = 15, Search Debounce = 500ms)*

- **Production Environment**:
  ```bash
  flutter run --dart-define=ENV=prod
  ```
  *(Configured with: Pagination Limit = 20, Search Debounce = 800ms)*

- **Custom Overrides**:
  ```bash
  flutter run --dart-define=ENV=dev --dart-define=API_BASE_URL=https://dummyjson.com --dart-define=PAGINATION_LIMIT=25
  ```

---

### Method 2: Using Flavor Entry Point Files (`-t`)

- **Development Mode**:
  ```bash
  flutter run -t lib/main_dev.dart
  ```

- **Staging Mode**:
  ```bash
  flutter run -t lib/main_staging.dart
  ```

- **Production Mode**:
  ```bash
  flutter run -t lib/main_prod.dart
  ```

---

## Testing Instructions

The repository includes a complete test suite covering unit tests for Models, Remote API Data Sources, Repositories, and BLoCs.

### 1. Run All Tests
To execute all test files in the project:
```bash
flutter test
```

### 2. Run Specific Test Files
To run unit tests for a specific module:

- **Auth Repository Tests**:
  ```bash
  flutter test test/features/auth/auth_repository_test.dart
  ```
- **Auth BLoC Tests**:
  ```bash
  flutter test test/features/auth/auth_bloc_test.dart
  ```
- **Posts BLoC Tests**:
  ```bash
  flutter test test/features/posts/posts_bloc_test.dart
  ```
- **Widget & App Tests**:
  ```bash
  flutter test test/widget_test.dart
  ```

### 3. Run Tests by Filter Name
To run tests matching a specific name or keyword:
```bash
flutter test --name="login_withInvalidCredentials"
```

### 4. Generate Coverage Report
To calculate code coverage metrics:
```bash
flutter test --coverage
```

---

## Project Architecture & Directory Structure

```text
lib/
├── core/
│   ├── blocs/                # BLoC state management (AuthBloc, PostsBloc)
│   ├── config/               # AppConfig and Environment configuration
│   ├── data/                 # Remote API & Local Storage Data Sources & Repositories
│   ├── exeptions/            # Exceptions & Failure definitions
│   └── models/               # Domain Models (User, Post, PostsResponse)
├── screens/
│   └── pages/
│       ├── auth/             # LoginScreen, ProfileScreen
│       └── posts/            # MainLayoutScreen, DashboardScreen, PostDetailScreen
├── theme/                    # AppTheme tokens, typography, and styling
├── main.dart                 # Default entry point using AppConfig.fromEnvironment()
├── main_dev.dart             # Development flavor entry point
├── main_staging.dart         # Staging flavor entry point
└── main_prod.dart            # Production flavor entry point

test/
└── features/
    ├── auth/                 # Unit tests for Auth Models, API Data Source, Repository & BLoC
    └── posts/                # Unit tests for Post Models, API Data Source, Repository & BLoC
```

---

## Credentials for Testing

To log into the application, you can use valid DummyJSON credentials:
- **Username**: `emilys`
- **Password**: `emilyspass`
