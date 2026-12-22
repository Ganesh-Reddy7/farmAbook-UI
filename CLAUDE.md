
# FarmABook Mobile - Project Instructions

## Technology Stack

- Flutter
- Dart
- REST API integration
- PostgreSQL-backed Spring Boot backend

Inspect pubspec.yaml to identify actual Flutter and package versions.

## Architecture

- Understand the existing application architecture.
- Follow existing folder and package structures.
- Keep UI, business logic and data access separated.
- Reuse existing widgets and services.
- Avoid introducing duplicate implementations.

## Folder Structure

The app is moving to a feature-first layout. `features/loan` is the pattern to copy.

- `lib/core/`: shared code with no feature logic. `ApiClient` (all HTTP calls) and `SessionManager` (stored login, farmer ID).
- `lib/features/<name>/`: `data/` (services), `models/`, `providers/`, `screens/`, `widgets/`.
- Not moved yet: `lib/screens/`, `lib/services/`, `lib/models/`. Move one feature at a time, with tests.
- New services call `ApiClient`. Do not use `http`, `dotenv` or the login keys in SharedPreferences directly.
- `lib/services/ApiService.dart` is unused and sends the wrong farmer ID. Do not use it.
- Use snake_case file names and `package:farmabook/...` imports across folders.

## Flutter Development

- Follow Dart and Flutter best practices.
- Use null safety.
- Keep widgets modular and reusable.
- Prefer const constructors where applicable.
- Avoid unnecessarily large widget classes.
- Follow existing state management conventions.

## UI Development

- Maintain consistent application design.
- Reuse existing themes and design components.
- Support different screen sizes.
- Handle loading, success, empty and error states.
- Preserve existing navigation behaviour.
- Consider accessibility.

## State Management

- Identify the existing state management solution first.
- Follow existing conventions.
- Do not introduce another state management library without approval.

## API Integration

- Follow actual Spring Boot API contracts.
- Reuse existing API clients and repositories.
- Handle HTTP errors consistently.
- Handle authentication and token refresh securely.
- Avoid hardcoding API URLs.
- Use environment-specific configuration where available.
- Handle network failures and timeouts.

## Models

- Keep Dart models consistent with backend DTOs.
- Handle nullable fields correctly.
- Implement serialization using existing project conventions.
- Verify JSON field names and data types.

## Testing

- Write unit and widget tests for new functionality.
- Add integration tests where appropriate.
- Run flutter analyze.
- Run relevant flutter test commands.
- Verify that existing screens are not broken.

## Important Restrictions

- Do not change navigation without understanding its impact.
- Do not remove existing functionality without approval.
- Do not hardcode credentials or sensitive information.
- Do not introduce unnecessary dependencies.

