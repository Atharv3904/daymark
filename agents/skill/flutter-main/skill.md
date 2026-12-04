---
name: flutter-main
description: Guidelines for managing DayMark Flutter application entry point, initialization, global dependency injection, providers, routing, authentication lifecycle, and application-level integration.
---

# Flutter Main Skill

## Responsibility

Manage application-level initialization and coordination through `main.dart` and existing application bootstrap files.

## Core Rules

1. **Application Initialization**
   - Initialize Flutter bindings and required platform services.
   - Initialize dependency injection before accessing registered dependencies.
   - Follow the existing startup sequence.

2. **Global State Management**
   - Register global Bloc/Cubit providers using the existing architecture.
   - Provide application-wide state managers at the appropriate scope.
   - Avoid duplicate Bloc/Cubit instances.
   - Manage authentication-dependent initialization correctly.

3. **Authentication Lifecycle**
   - Handle authenticated, unauthenticated, and session-checking states.
   - Load required application data after authentication.
   - Clear user-specific state during logout.
   - Prevent duplicate initialization and unnecessary API calls.

4. **Application Navigation**
   - Use the existing GoRouter configuration and follow flutter router skill file.
   - Preserve authentication protection and navigation behavior.
   - Never recreate or duplicate MainNavigationShell.
   - Preserve all five navigation tabs.

5. **Cross-Feature Coordination**
   - Coordinate global state refreshes when required.
   - Support Dashboard refresh after successful Task mutations.
   - Keep feature-specific business logic inside its respective feature.
   - Avoid direct API calls or repository access from main.dart.

6. **Architecture Boundaries**
   - Do not place business logic, validation, SQL, or API implementation in main.dart.
   - Do not move feature-specific state management into the application entry point unnecessarily.
   - Reuse existing GetIt registrations and shared infrastructure.

7. **Code Quality**
   - Keep main.dart minimal and readable.
   - Follow existing naming and dependency injection conventions.
   - Handle initialization failures appropriately.
   - Avoid unnecessary application rebuilds.

8. **Main-Level Error Handling**

- Wrap `main()` initialization and application startup in `try-catch`.
- Handle failures from `WidgetsFlutterBinding.ensureInitialized()`, dependency injection initialization, and required platform service initialization.
- Use `catch (error, stackTrace)` to capture unexpected startup errors.
- Log errors and stack traces without exposing sensitive information.
- If initialization fails, show a fallback error screen instead of leaving the application blank or crashing silently.
- Handle errors in `runApp()` startup configuration where applicable.
- Do not silently ignore exceptions or use empty catch blocks.
- Keep startup error handling inside the application bootstrap/main entry point.
- Do not move feature-specific API, repository, or business error handling into `main.dart`.

## Verification

Before completing changes:

- Verify application startup.
- Verify dependency injection.
- Verify authentication lifecycle.
- Verify global Bloc/Cubit initialization.
- Verify navigation preservation.
- Run `dart format`, `flutter analyze`, and relevant tests.

## Important

Read the relevant feature SPECs, EVALs, and Skills before modifying application-level integration. Never introduce new architecture or change existing navigation behavior without approval.
