# UMAttend Flutter - Technology Stack

## Core Platform
- **Flutter**: 3.0.0+ (cross-platform: Android, iOS, Web, macOS, Linux, Windows)
- **Dart SDK**: >=3.0.0 <4.0.0
- **Material Design 3**: `useMaterial3: true`

## Dependencies

### State Management
| Package | Version | Purpose |
|---|---|---|
| `flutter_riverpod` | ^2.5.1 | State management (ConsumerWidget/ConsumerStatefulWidget) |

### Navigation
| Package | Version | Purpose |
|---|---|---|
| `go_router` | ^14.0.0 | Declarative routing (installed, not yet wired) |

### Network
| Package | Version | Purpose |
|---|---|---|
| `dio` | ^5.4.0 | HTTP client |
| `retrofit` | ^4.1.0 | Type-safe REST API client (code-gen) |
| `json_annotation` | ^4.8.1 | JSON serialization annotations |

### Local Storage
| Package | Version | Purpose |
|---|---|---|
| `hive` | ^2.2.3 | NoSQL local database |
| `hive_flutter` | ^1.1.0 | Flutter Hive integration |
| `flutter_secure_storage` | ^9.0.0 | Encrypted key-value storage (tokens) |

### Authentication
| Package | Version | Purpose |
|---|---|---|
| `google_sign_in` | ^6.2.1 | Google OAuth |
| `jwt_decoder` | ^2.0.1 | JWT token parsing |

### QR Code
| Package | Version | Purpose |
|---|---|---|
| `qr_flutter` | ^4.1.0 | QR code generation |
| `mobile_scanner` | ^5.0.0 | Camera-based QR scanning |

### UI Utilities
| Package | Version | Purpose |
|---|---|---|
| `flutter_svg` | ^2.0.10 | SVG rendering |
| `cached_network_image` | ^3.3.1 | Image caching |
| `shimmer` | ^3.0.0 | Loading skeleton animations |
| `lottie` | ^3.1.0 | Lottie JSON animations |

### Utilities
| Package | Version | Purpose |
|---|---|---|
| `intl` | any | Date/number formatting |
| `timeago` | ^3.6.1 | Relative time strings |
| `freezed_annotation` | ^2.4.1 | Immutable data classes |
| `equatable` | ^2.0.5 | Value equality for entities |
| `dartz` | ^0.10.1 | Functional programming (Either type) |
| `logger` | ^2.0.2 | Structured logging |
| `connectivity_plus` | ^6.0.0 | Network connectivity detection |

### Firebase (Optional)
| Package | Version | Purpose |
|---|---|---|
| `firebase_core` | ^3.6.0 | Firebase initialization |
| `firebase_messaging` | ^15.1.3 | Push notifications |
| `flutter_local_notifications` | ^18.0.1 | Local notification display |
| `firebase_analytics` | ^11.3.3 | Usage analytics |
| `firebase_crashlytics` | ^4.1.3 | Crash reporting |

## Dev Dependencies
| Package | Version | Purpose |
|---|---|---|
| `build_runner` | ^2.4.8 | Code generation runner |
| `json_serializable` | ^6.7.1 | JSON model generation |
| `retrofit_generator` | ^8.1.0 | Retrofit client generation |
| `freezed` | ^2.4.7 | Immutable class generation |
| `hive_generator` | ^2.0.1 | Hive adapter generation |
| `flutter_lints` | ^3.0.1 | Flutter lint rules |
| `very_good_analysis` | ^5.1.0 | Strict lint rules |
| `mockito` | ^5.4.4 | Mocking for tests |

## Fonts
- **Inter** (Regular, Medium 500, SemiBold 600, Bold 700) — loaded from `assets/fonts/`

## Development Commands

```bash
# Install dependencies
flutter pub get

# Run code generation (models, Retrofit, Freezed, Hive adapters)
flutter pub run build_runner build --delete-conflicting-outputs

# Watch mode for code generation
flutter pub run build_runner watch --delete-conflicting-outputs

# Run app (debug)
flutter run

# Run tests
flutter test

# Run with coverage
flutter test --coverage

# Build Android APK
flutter build apk --release

# Build Android App Bundle
flutter build appbundle --release

# Build iOS
flutter build ios --release

# Analyze code
flutter analyze
```

## Configuration Files
- `pubspec.yaml` — dependencies and asset declarations
- `analysis_options.yaml` — lint rules (very_good_analysis)
- `android/app/build.gradle.kts` — Android build config
- `.env` (not committed) — `API_BASE_URL`, `GOOGLE_CLIENT_ID`
- `android/app/google-services.json` (not committed) — Firebase Android config
- `ios/Runner/GoogleService-Info.plist` (not committed) — Firebase iOS config
