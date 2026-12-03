---
name: flutter-domain
description: Defines DayMark's feature domain layer using entities, use cases, and repository contracts
---

The Domain layer owns:

- Entities: core business objects and their domain-level behavior.
- Params: typed parameter objects used to pass inputs into use cases.
- Use cases: one focused application/business action per use case.
- Repository: abstract contracts describing the data operations required by the domain.
  Rules

1. Keep the Domain layer independent of Flutter, widgets, Cubit/Bloc, Dio, HTTP, JSON, PostgreSQL, and data-layer implementations.
2. Define entities using domain concepts; do not make domain entities depend on API response models.
3. Add params/ for reusable or non-trivial use-case inputs. Give each parameter object a clear name, typed fields, and only the validation appropriate to the domain.
4. Use parameter objects when a use case has multiple inputs or when the input represents a meaningful operation. For a simple single primitive input, follow the existing project convention rather than creating unnecessary wrappers.
5. Use cases should have one clear responsibility and accept domain parameters (or a simple value when appropriate).
6. Repository files in Domain must be abstract contracts. Never put API calls, SQL, JSON parsing, or storage implementation in them.
7. Return domain entities or domain result types from repository contracts; do not expose data models.
8. Keep business rules in the Domain layer when they are independent of UI and infrastructure.
9. Add unit tests for use-case behavior and domain rules.
   Expected structure
   domain/
   ├── entities/
   ├── params/
   ├── usecases/
   └── repositories/
   Params guidance

- Place parameter classes in domain/params/.
- Name them by operation, for example create_task_params.dart, update_profile_params.dart, or get_calendar_params.dart.
- Use immutable fields where practical.
- Avoid duplicating an entity as a params class. An entity represents a domain concept; params represent the input required to perform a use case.
- Do not put API-specific keys, JSON annotations, request DTOs, or transport details in params.
