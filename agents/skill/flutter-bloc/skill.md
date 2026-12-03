---
name: flutter-bloc
description: Standards for implementing Flutter Bloc event-driven presentation logic in DayMark.
---

Flutter Bloc Skill

1. Purpose and Scope
   Define how DayMark features implement Bloc-based presentation logic.
   Use flutter-state for shared state-design principles. Use flutter-cubit for Cubit-specific implementation.

2. Bloc Responsibilities
   Bloc receives presentation events and coordinates the corresponding operation.
   Bloc communicates with Domain through the approved use cases.
   Bloc emits states that describe the UI condition and operation result.
   Keep widgets and pages communicating with Bloc through the project's established presentation pattern.
   Do not access Data sources, API clients, or repository implementations directly from Bloc.
3. Events
   Model meaningful user actions or feature operations as immutable event classes.
   Use clear, feature-specific names, such as TasksRequested, TaskCreated, or TaskDeleted.
   Include only the input data needed to perform the operation.
   Keep events free of API calls, business logic, and UI implementation.
   Avoid duplicate events that represent the same action without a clear requirement.
   Follow the project's established Equatable and file-organization conventions.
4. States
   Follow all applicable rules in flutter-state.
   Use clear, feature-specific state names.
   Represent meaningful UI conditions and operation outcomes.
   Avoid unnecessary nullable fields, duplicate status representations, and states without distinct meaning.
   Do not use a single status-enum state with many nullable fields as the default pattern.
   Preserve loaded data during secondary operations when required by the UI.
5. Event Handling and Transitions
   Handle each event using the established Bloc event-handler conventions.
   Emit the appropriate loading, success, and failure states.
   Keep event handlers focused on orchestration.
   Use Domain use cases rather than implementing business rules in Bloc.
   Follow existing concurrency and event-transformer conventions; do not introduce new concurrency behavior without a requirement.
   Avoid redundant state emissions and duplicated operation logic.
6. Error Handling
   Follow the established result, AppFailure, and error-handling conventions.
   Convert operation outcomes into presentation states consistently.
   Do not duplicate Data-layer exception mapping or business validation in Bloc.
7. Architecture and Organization
   Keep Bloc, event, and state code in the feature's Presentation layer.
   Follow flutter-presentation, flutter-domain, flutter-data, flutter-params-separation, flutter-state, and other applicable Skills.
   Follow the feature's existing approved folder and naming conventions.
   Do not introduce unnecessary abstractions, packages, files, or duplicate event/state definitions.
8. Refactoring Existing Blocs
   Read the feature's SPEC.md and EVALS.md.
   Read this Skill, flutter-state, and all other relevant Skills.
   Inspect Bloc, events, states, pages, widgets, listeners, and tests.
   Identify confirmed violations.
   Refactor only non-compliant code.
   Update event dispatches, handlers, state consumers, and tests together.
   Preserve functionality and existing business behavior.
   Report ambiguities or conflicting requirements instead of inventing a solution.
9. Verification
   Test meaningful event-to-state transitions.
   Test loading, success, and failure behavior.
   Test data preservation during secondary operations where required.
   Run relevant Bloc and widget tests.
   Run flutter analyze.
10. Expected Result
    DayMark Blocs use clear immutable events, meaningful immutable states, predictable event-to-state transitions, and strict Presentation-layer boundaries.
