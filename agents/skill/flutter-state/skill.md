---
name: flutter-state
description: Shared standards for designing immutable, predictable presentation states in DayMark Flutter features.
---

Flutter State Skill

1. Purpose and Scope
   Define shared principles for presentation state across DayMark Flutter features.
   This Skill provides state-design rules used by both flutter-bloc and flutter-cubit. Follow those Skills for their specific implementation patterns.

2. State Responsibilities
   Represent the UI condition and the data required to render it.
   Keep state classes focused on presentation state.
   Keep API calls, business logic, repository access, and data transformations outside state classes.
   Keep state independent of Data-layer implementation details.
   Use Domain entities or approved presentation models, not API request/response models.
3. Immutability and Equality
   Make state objects immutable.
   Follow the project's established Equatable convention.
   Include every meaningful state property in equality comparisons.
   Use const constructors where possible.
   Avoid mutable collections; expose immutable data or defensive copies according to project conventions.
4. State Modeling
   Use clear, feature-specific names that describe the UI condition.
   Model initial, loading, success/loaded, and error conditions where the feature requires them.
   Add operation-specific states only when they represent a meaningful UI condition, such as saving, uploading, or deleting.
   Do not create states that have no distinct UI or behavioral meaning.
   Avoid unnecessary nullable fields and duplicated representations of the same condition.
   Do not default to one large state class with a status enum and many nullable fields. Choose the clearest model that satisfies the feature requirements and project architecture.
   Do not force separate classes for every minor variation when a simpler model is clearer and consistent with the relevant Bloc/Cubit Skill.
5. Data and Operation Preservation
   Preserve already-loaded data during secondary operations when the UI needs to keep displaying it.
   Include the data needed by the UI in operation-specific states where appropriate.
   Do not discard valid data unnecessarily when an operation starts or fails.
   Use required properties when a state cannot be meaningful without the data.
6. Errors and Feedback
   Follow the established AppFailure and error-handling conventions.
   Represent failures in a form the UI can handle.
   Keep error mapping and business rules outside state classes.
   Use the project's established mechanism for transient success feedback; do not add duplicate message systems.
7. Feature Requirements
   Read the feature's SPEC.md and EVALS.md before changing its state design.
   State structure must support the required UI behavior and acceptance criteria.
   Do not invent new business rules or state requirements.
   If a requirement is ambiguous or conflicts with an established Skill, report it rather than guessing.
8. Verification
   Test applicable initial, loading, success, and error conditions.
   Test operation states and data preservation where required.
   Verify equality behavior.
   Update relevant state-management and widget tests.
   Run flutter analyze and relevant tests.
9. Expected Result
   DayMark presentation states are immutable, meaningful, easy to understand, and consistent across features while remaining appropriate to the state-management approach in use.
