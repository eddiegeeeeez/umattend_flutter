# UMAttend Flutter - Project Structure

## Architecture Pattern
Clean Architecture with 3 layers: **Domain → Data → Presentation**, managed by Riverpod state management.

## Directory Layout

```
lib/
├── core/                        # Shared infrastructure
│   ├── config/                  # App configuration, env vars
│   ├── constants/               # Enums, string constants
│   ├── network/                 # Dio client, interceptors
│   ├── router/                  # go_router navigation config
│   ├── services/                # Core services (auth, storage)
│   ├── theme/
│   │   └── app_theme.dart       # shadcn-inspired ThemeData + color tokens
│   └── utils/                   # Helpers, formatters, extensions
│
├── domain/                      # Business logic (no Flutter deps)
│   ├── entities/
│   │   ├── event_entity.dart    # EventEntity + EventStatus enum
│   │   └── user_entity.dart     # UserEntity + UserRole enum
│   ├── repositories/            # Abstract repository interfaces
│   └── usecases/                # Single-responsibility use case classes
│
├── data/                        # Data layer implementations
│   ├── models/                  # JSON-serializable models (freezed/json_serializable)
│   ├── repositories/            # Concrete repository implementations
│   └── datasources/
│       ├── remote/              # Retrofit API services
│       └── local/               # Hive boxes, secure storage
│
├── presentation/                # UI layer
│   ├── providers/               # Riverpod providers
│   ├── screens/
│   │   ├── auth/
│   │   │   └── login_screen.dart
│   │   ├── events/
│   │   │   ├── events_screen.dart
│   │   │   ├── event_detail_screen.dart
│   │   │   └── create_event_screen.dart
│   │   ├── attendance/
│   │   │   └── qr_scanner_screen.dart
│   │   └── profile/
│   │       └── profile_screen.dart
│   └── widgets/
│       ├── buttons/
│       │   └── app_button.dart  # AppButton with variants/sizes
│       ├── cards/
│       │   └── app_card.dart    # AppCard with tap/padding
│       ├── inputs/
│       │   └── app_text_field.dart  # AppTextField with label
│       ├── loading/
│       │   └── skeleton_loader.dart
│       └── common/              # Shared widgets (badges, dialogs)
│
└── main.dart                    # Entry point, ProviderScope, MaterialApp
```

## Platform Directories
- `android/` - Kotlin MainActivity, Gradle build
- `ios/` - Swift AppDelegate, Xcode project
- `macos/` - Swift MainFlutterWindow
- `linux/` - C++ GTK runner
- `windows/` - C++ Win32 runner
- `web/` - HTML/manifest for web target
- `assets/images/`, `assets/icons/` - Static assets

## Key Relationships

```
main.dart
  └── ProviderScope (Riverpod root)
      └── MaterialApp (AppTheme.lightTheme / darkTheme)
          └── LoginScreen → EventsScreen (route: /events)
              ├── EventCard → EventDetailScreen (route: /event-detail)
              ├── QRScannerScreen (route: /qr-scanner)
              ├── CreateEventScreen (route: /create-event)
              └── ProfileScreen (route: /profile)
```

## Navigation
Currently uses `MaterialApp.routes` (named routes). `go_router` is installed but not yet wired — migration is planned.

## State Management
Screens extend `ConsumerStatefulWidget` or `ConsumerWidget` (Riverpod). Providers directory is empty — state is currently local (`setState`). Riverpod providers are the next implementation step.

## Data Flow (Target)
```
UI Widget → Riverpod Provider → UseCase → Repository Interface
                                              ↓              ↓
                                        Remote DataSource  Local DataSource
                                        (Retrofit/Dio)     (Hive)
```
