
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

The app is moving to a feature-first layout. `features/loan` and `features/tractor` are the patterns to copy.

- `lib/core/`: shared code with no feature logic. `ApiClient` (all HTTP calls), `SessionManager` (stored login, farmer ID), `widgets/` (form fields, messages, dialogs) and `utils/` (financial year, formats).
- `lib/features/<name>/`: `data/` (services), `models/`, `providers/`, `screens/`, `widgets/`.
- `features/cultivation` (crop cycles, investments, workers, returns, summary) replaces `lib/screens/dashboard/` and its services and models. Those are unused; do not extend them.
- `features/market` (E-Market): quantities in quintals, prices per quintal. Send every change through `runMarketAction`, which shows the refusal of the backend and loads the market again. Users who are not farmers see only the market and mandi tabs (`StartTab.forUser`), and quality inspectors without another role only the inspections. These have two tabs, what waits and what is finished; inspectors get their own finished ones, admins all. Its tests play back answers recorded from the backend in `test/fixtures/market`; record them again when the API changes.
- `features/mandi`: daily market prices per crop with trend and support price. Three sections: all crops, favorites (followed) and my crops, which are the crop cycles of the current year matched by `farmCropIds`. Reuses region, buttons and `MarketAsync` of `features/market`. Crop pictures are in `assets/crops` and are chosen by the market's English name in `crop_picture.dart`; a crop without one of its own gets the seedling, never a similar crop.
- `features/assistant` ("Ask Agrivo", opened from the header by farmers): the backend sends a topic with figures and `AnswerCard` writes the sentence. Always show the year or crop that was understood, because the AI can misunderstand a question.
- PDF pages are drawn with `core/pdf/page_pdf.dart`, because the pdf fonts cannot join Telugu and Hindi letters.
- After any change to investments, payments or returns call `refreshMoney(ref)`, which updates every tab and the dashboard cards.
- The year runs April to March. Use `financialYearOf`; do not hardcode the months.
- Texts the user sees go into `lib/l10n/app_en.arb`, `app_te.arb` and `app_hi.arb`; then run `flutter gen-l10n`. Use `context.texts` in widgets and `appTexts` elsewhere. Values sent to the backend stay in English. Read crop names with `cropNameFrom`.
- Not moved yet: `lib/screens/`, `lib/services/`, `lib/models/`. Move one feature at a time, with tests.
- New services call `ApiClient`. Do not use `http`, `dotenv` or the login keys in SharedPreferences directly.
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

