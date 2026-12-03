---
name: flutter-presentation
description: Defines DayMark's feature presentation layer using Cubit/Bloc, pages, and widgets
---

The Presentation layer owns:

- Cubit or Bloc: UI state, events, and presentation-level orchestration.
- Pages: screen composition and navigation-facing UI.
- Widgets: reusable feature-specific UI components.
  Rules

1. Follow the existing DayMark folder structure and naming conventions.
2. Pages and widgets must interact with the Domain layer through use cases.
3. Cubit/Bloc must call use cases; it must not call data sources, repositories' data implementations, Dio, or APIs directly.
4. Keep business rules and data access out of widgets and pages.
5. Represent loading, success, empty, and error states explicitly where relevant.
6. Keep widgets small, reusable, and focused.
7. Do not duplicate shared navigation, authentication, theme, or network logic.
8. Add or update tests for Cubit/Bloc behavior and important UI states.
   Expected structure
   presentation/
   ├── cubit/ or bloc/
   ├── pages/
   └── widgets/
   Use either Cubit or Bloc according to the established pattern in the feature; do not introduce both without a clear requirement.
