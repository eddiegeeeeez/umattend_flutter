# UMAttend Flutter - Development Guidelines

## Widget Patterns

### Screen Widget Types
- Screens with local state → `ConsumerStatefulWidget` + `ConsumerState<T>`
- Screens with no local state → `ConsumerWidget` (build receives `WidgetRef ref`)
- Private sub-widgets within a file → `StatelessWidget` with underscore prefix (`_InfoRow`, `_StatCard`, `_MenuItem`)

```dart
// Stateful screen
class CreateEventScreen extends ConsumerStatefulWidget {
  const CreateEventScreen({super.key});
  @override
  ConsumerState<CreateEventScreen> createState() => _CreateEventScreenState();
}

// Stateless screen
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) { ... }
}

// Private sub-widget
class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});
  ...
}
```

### Constructor Convention
- Always use `super.key` (not `Key? key`)
- Named parameters only; required fields use `required`
- Optional fields have defaults or are nullable

```dart
const AppButton({
  super.key,
  required this.text,
  this.onPressed,
  this.variant = ButtonVariant.primary,
  this.isLoading = false,
});
```

## Design System Usage

### Always use AppTheme constants — never hardcode colors or spacing
```dart
// ✅ Correct
color: AppTheme.mutedForeground
padding: const EdgeInsets.all(AppTheme.spacing4)
borderRadius: BorderRadius.circular(AppTheme.radiusMd)

// ❌ Wrong
color: Color(0xFF737373)
padding: const EdgeInsets.all(16)
borderRadius: BorderRadius.circular(8)
```

### Spacing constants
| Constant | Value |
|---|---|
| `AppTheme.spacing1` | 4px |
| `AppTheme.spacing2` | 8px |
| `AppTheme.spacing3` | 12px |
| `AppTheme.spacing4` | 16px |
| `AppTheme.spacing6` | 24px |
| `AppTheme.spacing8` | 32px |

### Border radius constants
| Constant | Value |
|---|---|
| `AppTheme.radiusSm` | 6px |
| `AppTheme.radiusMd` | 8px |
| `AppTheme.radiusLg` | 12px |
| `AppTheme.radiusXl` | 16px |

### Color tokens
- `AppTheme.primary` / `AppTheme.primaryForeground`
- `AppTheme.secondary` / `AppTheme.secondaryForeground`
- `AppTheme.muted` / `AppTheme.mutedForeground`
- `AppTheme.destructive` / `AppTheme.destructiveForeground`
- `AppTheme.border`, `AppTheme.input`, `AppTheme.ring`

## Component Usage

### AppButton
```dart
AppButton(
  text: 'Create Event',
  onPressed: _handleSubmit,
  variant: ButtonVariant.primary,   // primary | secondary | outline | ghost | destructive
  size: ButtonSize.md,              // sm | md | lg
  isLoading: _isLoading,
  fullWidth: true,
  icon: const Icon(Icons.add),
)
```
- Disable during async ops by setting `isLoading: true` (automatically disables `onPressed`)
- Always check `mounted` before calling `setState` after async operations

### AppCard
```dart
AppCard(
  onTap: () => Navigator.pushNamed(context, '/event-detail'),
  padding: const EdgeInsets.all(AppTheme.spacing4),  // optional, defaults to spacing4
  child: ...,
)
```

### AppTextField
```dart
AppTextField(
  label: 'Event Title',
  hint: 'Enter event title',
  controller: _titleController,
  validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
  prefixIcon: const Icon(Icons.location_on),
  maxLines: 4,  // for multiline
)
```
- Always wrap in `Form` with a `GlobalKey<FormState>` when using validators
- Dispose all `TextEditingController`s in `dispose()`

## Async Operation Pattern
```dart
bool _isLoading = false;

Future<void> _handleAction() async {
  setState(() => _isLoading = true);
  
  await Future.delayed(const Duration(seconds: 2)); // replace with real API call
  
  if (mounted) {
    setState(() => _isLoading = false);
    // navigate or show feedback
  }
}
```

## Navigation
Currently uses `MaterialApp.routes` named routes:
```dart
Navigator.pushNamed(context, '/events');
Navigator.pushReplacementNamed(context, '/login');
Navigator.pop(context);
```
Route constants: `/login`, `/events`, `/event-detail`, `/create-event`, `/profile`, `/qr-scanner`

> Note: `go_router` is installed but not yet wired. New screens should still use named routes until migration.

## Entity Design

### Domain entities extend Equatable
```dart
class EventEntity extends Equatable {
  // all fields final
  const EventEntity({required this.id, ...});
  
  @override
  List<Object?> get props => [id, title, ...]; // include all fields
}
```
- Use `const` constructors
- Nullable fields for optional data (`String? description`)
- Enums defined in the same file as the entity that uses them

## Status Badge Pattern
Status colors are determined by a switch on the enum — always use this pattern:
```dart
Color _getStatusColor(EventStatus status) {
  switch (status) {
    case EventStatus.upcoming:  return Colors.blue;
    case EventStatus.ongoing:   return Colors.green;
    case EventStatus.ended:     return Colors.grey;
    case EventStatus.cancelled: return AppTheme.destructive;
  }
}
```
Badge container:
```dart
Container(
  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
  decoration: BoxDecoration(
    color: _getStatusColor(event.status),
    borderRadius: BorderRadius.circular(4),  // or 20 for pill shape
  ),
  child: Text(
    event.status.name.toUpperCase(),
    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
  ),
)
```

## Date Formatting
Always use `intl` package with `DateFormat`:
```dart
DateFormat('MMM dd, yyyy • hh:mm a').format(date)  // "Jan 15, 2024 • 02:30 PM"
DateFormat('MMM dd, yyyy').format(date)             // "Jan 15, 2024"
DateFormat('hh:mm a').format(date)                  // "02:30 PM"
```

## Form Screens Pattern
1. Declare `GlobalKey<FormState> _formKey`
2. Declare `TextEditingController` for each field
3. Override `dispose()` to dispose all controllers
4. Validate with `_formKey.currentState!.validate()` before submission
5. Show `SnackBar` for validation errors and success feedback

## Feedback to Users
Use `ScaffoldMessenger.of(context).showSnackBar(...)` for transient messages:
```dart
ScaffoldMessenger.of(context).showSnackBar(
  const SnackBar(content: Text('Event created successfully!')),
);
```
Use `showDialog` with `AlertDialog` for confirmations (e.g., logout).
Use `showModalBottomSheet` for action sheets (e.g., attendance options).

## File & Naming Conventions
- Files: `snake_case.dart`
- Classes: `PascalCase`
- Private widgets in same file: `_PascalCase`
- Private methods: `_camelCase`
- Constants: `camelCase` (static const on AppTheme)
- Enums: `PascalCase` type, `camelCase` values

## Import Order
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
// then relative imports, deepest last
import '../../widgets/cards/app_card.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/event_entity.dart';
```

## Platform-Specific Notes
- Android: `MainActivity` extends `FlutterActivity` with no overrides (minimal)
- iOS/macOS: Standard Flutter embedding via `AppDelegate`/`MainFlutterWindow`
- All platform runners are boilerplate — do not modify unless adding platform channels
- Android package: `com.umindanao.umattend.umattend_flutter`
- Registered plugins (auto-generated): connectivity_plus, firebase suite, google_sign_in, mobile_scanner, flutter_secure_storage

## Code Generation
Run after modifying models, Retrofit services, or Freezed classes:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```
Generated files (`.g.dart`, `.freezed.dart`) are not manually edited.
