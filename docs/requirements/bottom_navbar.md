# SPEC.md — Main Navigation (Feature 4.1)

**Feature:** Main Navigation  
**Status:** Planned  
**Priority:** Core  
**Platform:** Flutter Mobile Application

## 1. Overview

The Main Navigation provides access to the primary DayMark application modules through a persistent bottom navigation bar.

The application must contain five main navigation destinations:

1. Home / Dashboard
2. Calendar
3. Tasks
4. Insights
5. Profile

Navigation must provide a consistent user experience, preserve relevant page state, and support back navigation throughout the application.

## 2. Bottom Navigation Items

| Tab      | Purpose                      |
| -------- | ---------------------------- |
| Home     | Daily productivity overview  |
| Calendar | Calendar-based task planning |
| Tasks    | Task management              |
| Insights | Productivity analytics       |
| Profile  | User profile and settings    |

Each item must contain an icon and label.

The selected destination must be visually distinguishable from unselected destinations.

## 3. Navigation Behavior

- Tapping a navigation item opens its corresponding main feature.
- The bottom navigation bar remains visible on main navigation screens.
- Switching tabs must not unnecessarily recreate screens or lose their state.
- Each tab should maintain its navigation history where supported.
- The selected tab must correctly reflect the active destination.
- Navigation must follow the existing routing architecture.
- Navigation must not create duplicate screens or routes.

## 4. Back Navigation

**Back navigation must be supported on every applicable page throughout the application.**

Requirements:

- Every secondary page must provide a back navigation option.
- Android system back must behave correctly.
- App-bar back buttons must navigate to the previous logical screen.
- Back navigation must preserve the previous screen's state where appropriate.
- If a tab has internal navigation history, back should navigate within that tab before leaving the main navigation.
- Back navigation must not unexpectedly close the application while internal navigation history exists.
- Navigation must not create infinite loops or duplicate pages.

### Main Navigation Back Behavior

When the user is on a main tab:

- Back behavior must follow the application's defined navigation policy.
- It must not unexpectedly switch tabs.
- The application must handle the root navigation state consistently.

When the user is on a secondary page:

- Back returns to the previous logical page.
- The main bottom navigation should remain available or be hidden according to the page's navigation design.
- The behavior must be consistent across features.

## 5. State Preservation

The navigation system should preserve relevant state when switching tabs, including:

- Scroll position.
- Selected date.
- Search/filter state.
- Previously opened tab state.
- Loaded content where appropriate.

Use the existing project architecture and navigation solution. Avoid implementing separate navigation logic inside individual feature widgets.

## 6. Authentication

- Main navigation is accessible only to authenticated users.
- Unauthenticated users must be redirected to the authentication flow.
- Logout must clear authenticated navigation state.
- After logout, protected pages must not remain accessible through navigation history.
- Account switching must not display data from the previous user.

## 7. UI Requirements

- Persistent bottom navigation on main destinations.
- Five navigation destinations.
- Clear selected/unselected states.
- Consistent icons and labels.
- Responsive layout.
- Accessible touch targets.
- Screen-reader labels.
- Navigation must respect the application design system.
- Avoid excessive animations.
- Navigation transitions should feel consistent.

## 8. Functional Requirements

| ID     | Requirement                                  |
| ------ | -------------------------------------------- |
| NAV-01 | Provide Home/Dashboard navigation            |
| NAV-02 | Provide Calendar navigation                  |
| NAV-03 | Provide Tasks navigation                     |
| NAV-04 | Provide Insights navigation                  |
| NAV-05 | Provide Profile navigation                   |
| NAV-06 | Maintain selected-tab state                  |
| NAV-07 | Preserve relevant tab state                  |
| NAV-08 | Support internal page navigation             |
| NAV-09 | Support back navigation on applicable pages  |
| NAV-10 | Support Android system back                  |
| NAV-11 | Prevent duplicate navigation stacks          |
| NAV-12 | Protect navigation with authentication       |
| NAV-13 | Clear protected navigation history on logout |
| NAV-14 | Maintain consistent navigation behavior      |
| NAV-15 | Support accessibility                        |

## 9. Architecture Requirements

- Follow the application's existing routing architecture.
- Main navigation must be centralized.
- Individual features must not independently implement the main bottom navigation.
- Each feature must use the shared navigation system.
- Navigation state must not be duplicated unnecessarily.
- Avoid direct navigation logic scattered across widgets.
- Navigation must support future features without requiring architectural restructuring.

## 10. Acceptance Criteria

- [ ] All five tabs are available.
- [ ] Every tab opens the correct feature.
- [ ] Selected tab is visually indicated.
- [ ] Bottom navigation remains consistent.
- [ ] Switching tabs preserves appropriate state.
- [ ] Internal navigation works correctly.
- [ ] Every secondary page supports back navigation.
- [ ] Android system back behaves correctly.
- [ ] Back navigation returns to the expected screen.
- [ ] Navigation stacks do not contain duplicate pages.
- [ ] Authentication protects main navigation.
- [ ] Logout clears protected navigation state.
- [ ] Navigation works without UI or state inconsistencies.
- [ ] Accessibility requirements are addressed.
- [ ] Tests and static analysis pass.

## 11. Definition of Done

Main Navigation is complete when all five primary destinations work, tab state is managed correctly, back navigation works across all applicable pages, authentication rules are enforced, state preservation is verified, and navigation tests pass.

**Core Principle:** Main navigation must provide a consistent application-wide navigation system. Individual features must integrate with it instead of creating their own navigation behavior.
