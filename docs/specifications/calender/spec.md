# Calendar & Daily Tracking Specification

## 1. Purpose

Implement Calendar and Daily Tracking with monthly, weekly, and daily views, date selection, task history, productivity states, and manual day completion.

## 2. Relevant Skills

Load only relevant skills: Flutter Bloc/Cubit, Dart Models, Null-Safe Collections, Error Handling, Interface-First Architecture, Dependency Injection, and Testing.

## 3. Implementation Instructions

Before implementation:

- Inspect existing Calendar, Task, and Productivity implementations.
- Read relevant frontend and backend specifications and skills.
- Identify actual data sources, date handling, calculations, and state management.
- Report the exact files read before implementation.
- Reuse authoritative rules; identify unresolved requirements.
- Avoid duplicated business logic and unrelated navigation changes.

## 4. Functional Requirements

- Monthly, weekly, and daily calendar views.
- Navigate between months and weeks; select dates.
- Display selected-date tasks, progress, and history.
- Highlight current and selected dates independently.
- Display Completed, Partial, Pending, Missed, and No Scheduled Tasks states.
- Support manual completion and undo.
- Reflect task changes in calendar data.
- Handle loading, empty, and error states.

## 5. Date and Navigation Rules

- Default to the current date unless navigation context specifies otherwise.
- Use `YYYY-MM-DD` for date-based operations.
- Follow Monday–Sunday week boundaries.
- Keep current date separate from selected date.
- Follow the user's configured timezone and backend date rules.
- Frontend must not independently determine timezone, eligibility, or missed-day deadlines.

## 6. Day States and Precedence

Display five states using this precedence:

1. No Scheduled Tasks: no eligible tasks exist.
2. Completed (Manual): eligible manual record exists.
3. Completed (Automatic): task completion is at least 80%.
4. Missed: past local date below 80%, after deadline.
5. Pending: current/future date with 0% completion.
6. Partial: current/future date above 0% and below 80%.

Productivity owns task-derived calculations and missed-day rules. Calendar consumes authoritative results. `completion_source` distinguishes `manual` (manual completion override), `automatic` (task-derived ≥80% completion), and `none` (not completed or no scheduled tasks). No Scheduled Tasks overrides every other state.

## 7. Manual Day Completion

Manual completion is included in the MVP.

- Allowed for eligible past and current local dates; not future dates.
- Disabled when no eligible scheduled tasks exist.
- Allowed even when all past-date tasks are 100% complete.
- Overrides task-derived status, except No Scheduled Tasks.
- Must not modify tasks, completion percentages, or task history.
- Repeated marking must not create duplicates.
- Undo removes the manual record and restores the task-derived state.
- Backend validates eligibility using the profile timezone and authenticated session identity.
- Frontend must handle backend validation and feedback.

## 8. Automatic Missed-Day Marking

Productivity owns deadline, timezone, and missed-day eligibility rules. Calendar displays authoritative status, never marks a still-eligible day as missed, and refreshes after relevant changes. Manual completion overrides Missed.

## 9. Architecture and Ownership

- **Presentation:** Calendar UI, Bloc/Cubit, views, selected-date state, manual actions, and UI states.
- **Domain:** Calendar entities, contracts, repository interfaces, and useful use cases.
- **Data:** Models, JSON mapping, remote data sources, and repository implementations.
- **Task Management:** Task data and mutations.
- **Productivity:** Task-derived completion, percentages, missed-day rules, and productivity calculations.
- **Calendar:** Date navigation, presentation, and manual completion interactions.
- **Backend Calendar:** Manual completion validation, persistence, and API orchestration.

Reuse existing repositories and shared dependencies. Flutter communicates through FastAPI REST APIs only; it must never access PostgreSQL directly. Follow existing backend conventions and approved API/database specifications. Do not assume endpoints, schemas, ORM, or migration tools.

## 10. UI States

Support loading, loaded, empty, and error states. Distinguish unavailable history from task failures. Provide retry and success/failure feedback. Disable manual completion for future dates and dates without eligible tasks.

## 11. Dependencies and Exclusions

Dependencies: Task Management, Productivity, and Backend Calendar specifications. Productivity must define authoritative task-derived rules before implementation.

Out of scope: Task CRUD, task completion logic, productivity scoring, streaks, eligibility calculations, missed-day deadlines, recurring tasks, reminders, notifications, and backend authentication implementation. Manual completion remains in scope.

## 12. Acceptance Criteria

- [ ] Monthly, weekly, and daily views work with date navigation.
- [ ] Monday–Sunday boundaries and date selection work correctly.
- [ ] Current and selected dates are distinguishable.
- [ ] Tasks, history, and all five day states display correctly.
- [ ] State precedence and timezone rules are respected.
- [ ] Productivity calculations are not duplicated.
- [ ] Manual completion, validation, duplicate prevention, and undo work.
- [ ] Task changes refresh the corresponding calendar state.
- [ ] Loading, empty, error, and retry behavior work.
- [ ] Existing Task functionality and five-tab MainNavigationShell remain unchanged.
- [ ] Relevant tests, formatter, and analyzer results are reported accurately.
- [ ] Implementation complies with approved frontend and backend specifications.
