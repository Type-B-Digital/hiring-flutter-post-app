# NewsBay

NewsBay is a Flutter application that consumes the DummyJSON API to display a feed of posts, search functionality, and detailed post views, complete with an authentication flow.

## Architecture & Tech Stack

* **Architecture**: Clean Architecture (Data, Domain, Presentation) with a Feature-Driven folder structure.
* **State Management**: BLoC (Business Logic Component).
* **Networking**: Dio with custom error mapping.

## Setup Instructions

### Prerequisites
* Flutter SDK (Latest Stable)
* Dart SDK

### Installation & Running

1. Clone the repository and navigate to the project root.
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run the application:
   ```bash
   flutter run
   ```

## Authentication Credentials

The application connects to the DummyJSON authentication endpoint. To access the app, use the following test credentials:
* **Username**: `emilys`
* **Password**: `emilyspass`

## Technical Notes & Limitations

* **Author Details**: The DummyJSON `/posts` endpoint returns a `userId` but omits user details (such as name and avatar). To avoid the N+1 query problem on the client side, additional network requests to fetch individual user profiles were intentionally omitted.
* **Build Flavors**: Native Android build flavors via `flutter_flavorizr` were omitted due to current package incompatibility with modern Android Kotlin DSL (`build.gradle.kts`) configurations.

## Testing

Unit tests cover the core business logic models, repositories, and BLoC classes (approx. 91% business logic coverage).

To run the tests:
```bash
flutter test
```

## Development Note

AI developer tools were utilized during the lifecycle of this project strictly as an assistive aid. Core architectural decisions and feature implementations were manually crafted, with AI tools leveraged exclusively for drafting documentation, fine-tuning configurations, and performing localized code optimizations.
