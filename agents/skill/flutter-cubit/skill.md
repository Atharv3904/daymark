---
name: flutter-cubit
description: Standards for implementing Flutter Cubit presentation logic in DayMark.
---

Flutter Cubit Skill

1. Purpose and Scope
   Define how DayMark features implement Cubit-based presentation logic.
   Use flutter-state for shared state-design principles. Use flutter-bloc for event-driven Bloc implementation.

2. Cubit Responsibilities
   Cubit coordinates presentation operations and exposes UI state.
   Cubit invokes Domain use cases through the approved architecture.
   Cubit emits states that describe the UI condition and operation result.
   Pages and widgets interact with Cubit through the established presentation pattern.
   Do not access Data sources, API clients, or repository implementations directly from Cubit.
   Keep business rules in the appropriate Domain layer.
3. State Design
   Follow all applicable rules in flutter-state.
   Use clear, feature-specific state classes or the approved state model for the feature.
   Represent meaningful initial, loading, loaded/success, error, and operation-specific conditions as required.
   Do not default to one large state class containing a status enum and many nullable fields.
   Avoid unnecessary nullable properties and duplicated status handling.
   Preserve existing displayed data during secondary operations when required.
   Follow the project's Equatable and immutable-state conventions.
4. Cubit Operations and Transitions
   Expose focused methods that represent presentation actions.
   Emit an appropriate loading or operation state when work begins.
   Invoke the required Domain use case.
   Emit a success/loaded state when the operation succeeds.
   Emit an error state when the operation fails.
   Preserve previously loaded data when the UI needs it during saving, uploading, deleting, or other secondary operations.
   Avoid redundant emissions and duplicated operation logic.
   Do not put API-specific request construction or response parsing in Cubit.
5. Error Handling
   Follow the established Either<AppFailure, T> and AppFailure conventions where applicable.
   Convert use-case outcomes into presentation states consistently.
   Do not duplicate Data-layer exception mapping or business validation in Cubit.
6. Architecture and Organization
   Keep Cubit and its state code in the feature's Presentation layer.
   Follow flutter-presentation, flutter-domain, flutter-data, flutter-params-separation, flutter-state, and other applicable Skills.
   Follow the feature's existing approved folder and naming conventions.
   Do not introduce unnecessary abstractions, packages, files, or duplicate state definitions.
7. Refactoring Existing Cubits
   Read the feature's SPEC.md and EVALS.md.
   Read this Skill, flutter-state, and all other relevant Skills.
   Inspect Cubit, states, pages, widgets, listeners, and tests.
   Identify confirmed violations, including inappropriate status-enum state designs.
   Refactor only non-compliant code.
   Update Cubit emissions, state consumers, and tests together.
   Preserve functionality and existing business behavior.
   Report ambiguities or conflicting requirements instead of inventing a solution.
8. Verification
   Test applicable initial, loading, success, and error transitions.
   Test secondary operations and data preservation where required.
   Verify state equality.
   Run relevant Cubit and widget tests.
   Run flutter analyze.
9. Expected Result
   DayMark Cubits use focused presentation methods, clear immutable states, predictable transitions, and strict Presentation-layer boundaries without duplicating Bloc event architecture.
