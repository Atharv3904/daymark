# EVALS.md — Dashboard Frontend

**Project:** DayMark | **Platform:** Flutter | **Status:** Planned

## 1. Purpose

Verify that Dashboard satisfies its `SPEC.md`. Evals must validate actual UI behavior, data correctness, integration, and tests—not merely code existence.

## 2. Daily Overview

- [ ] **DASH-FR-01:** Display the current date correctly.
- [ ] Display an appropriate greeting.
- [ ] Date follows the project's established timezone/date rules.

- [ ] **DASH-FR-02:** Display total tasks correctly.
- [ ] Display completed tasks correctly.
- [ ] Display pending tasks correctly.
- [ ] Display overdue tasks correctly.
- [ ] Counts follow authoritative task rules.

- [ ] **DASH-FR-03:** Display daily completion percentage correctly.
- [ ] Percentage follows authoritative productivity rules.
- [ ] Handle zero eligible tasks without division errors.
- [ ] Do not independently duplicate calculation logic.

## 3. Weekly Summary & Streak

- [ ] **DASH-FR-04:** Display weekly productivity summary.
- [ ] Weekly period follows authoritative productivity rules.
- [ ] Metrics match the Productivity feature.
- [ ] Empty or unavailable weekly data is handled correctly.

- [ ] **DASH-FR-05:** Display current streak.
- [ ] Streak matches authoritative productivity rules.
- [ ] Handle zero streak correctly.
- [ ] Handle unavailable streak data without UI failure.

## 4. Quick Add

- [ ] **DASH-FR-06:** Quick Add entry point is visible and functional.
- [ ] Opens the shared task-creation flow.
- [ ] Task creation is not implemented separately in Dashboard.
- [ ] Successfully created task appears after Dashboard refresh.
- [ ] Creation errors are handled correctly.

## 5. Upcoming Tasks

- [ ] **DASH-FR-07:** Display upcoming tasks.
- [ ] Task eligibility follows authoritative task rules.
- [ ] Ordering follows authoritative task rules.
- [ ] Display limit follows approved requirements.
- [ ] Empty upcoming-task section is handled correctly.
- [ ] Task information is displayed accurately.

## 6. Navigation

- [ ] **DASH-FR-08:** Selecting a task opens its existing details/edit flow.
- [ ] Selecting daily summary opens the relevant daily task view.
- [ ] Weekly summary navigation works when its route exists.
- [ ] Streak navigation works when its route exists.
- [ ] No broken routes or navigation crashes.
- [ ] Navigation uses existing application routing conventions.

## 7. Data Refresh & Consistency

- [ ] **DASH-FR-09:** Dashboard reflects task creation.
- [ ] Dashboard reflects task completion.
- [ ] Dashboard reflects task updates.
- [ ] Dashboard reflects task deletion.
- [ ] Dashboard reflects relevant scheduling changes.
- [ ] Refresh/reload behavior works correctly.
- [ ] Dashboard data matches Task, Calendar, and Productivity features.
- [ ] No stale or inconsistent metrics remain after relevant mutations.

## 8. UI States

- [ ] **DASH-FR-10:** Loading state displays correctly.
- [ ] Loaded state displays correct dashboard content.
- [ ] Empty state is handled appropriately.
- [ ] No tasks are treated as a valid state, not an error.
- [ ] Error state provides appropriate feedback.
- [ ] Retry works where applicable.
- [ ] Empty sections are handled independently.
- [ ] No crashes from null, missing, or empty collections.
- [ ] State transitions work correctly.

## 9. Architecture & Business Rules

- [ ] Dashboard uses existing authoritative feature contracts.
- [ ] No duplicate task-count calculations.
- [ ] No duplicate overdue logic.
- [ ] No duplicate completion-percentage logic.
- [ ] No duplicate weekly productivity calculations.
- [ ] No duplicate streak calculations.
- [ ] Widgets do not directly access remote APIs/data sources.
- [ ] Business calculations are not implemented in UI widgets.
- [ ] Existing repositories and data sources are reused.
- [ ] No unnecessary use cases, repositories, or abstractions are introduced.
- [ ] Bloc/Cubit responsibilities follow project conventions.
- [ ] Dependency injection follows existing patterns.

## 10. API & Backend Boundaries

- [ ] Flutter communicates through approved REST API contracts.
- [ ] No direct PostgreSQL access exists in Flutter.
- [ ] No database credentials exist in frontend.
- [ ] Backend-owned calculations are consumed, not reimplemented.
- [ ] API errors are mapped to appropriate frontend states.
- [ ] API response handling is null-safe.

## 11. Testing

- [ ] Dashboard Bloc/Cubit tests pass.
- [ ] Widget tests cover dashboard sections.
- [ ] Loading, loaded, empty, and error states are tested.
- [ ] Quick Add integration is tested.
- [ ] Navigation interactions are tested.
- [ ] Task mutation refresh behavior is tested.
- [ ] Daily metrics are verified against authoritative data.
- [ ] Weekly summary and streak are verified against authoritative data.
- [ ] Null and empty collection cases are tested.
- [ ] Relevant regression tests pass.

## 12. Final Evaluation

- [ ] All applicable EVALS pass.
- [ ] No unrelated features were modified.
- [ ] No duplicated business logic was introduced.
- [ ] SPEC acceptance criteria are satisfied.
- [ ] Relevant tests were executed.
- [ ] Actual commands and test results are reported.

**Final Status:** PASS / FAIL / BLOCKED

**Evidence:** Record test names, commands, results, and unresolved issues.

**Rule:** A requirement is PASS only when its behavior is verified. Code existence alone is insufficient.
