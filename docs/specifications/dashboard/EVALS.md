# EVALS.md — Dashboard Frontend

**Project:** DayMark  
**Platform:** Flutter  
**Status:** Planned

## 1. Purpose

Verify that Dashboard satisfies its `SPEC.md`. Evaluations must validate actual UI behavior, data correctness, integration, and tests—not merely code existence.

## 2. Daily Overview

- [ ] **DASH-FR-01:** Display the current date correctly.
- [ ] Display an appropriate greeting.
- [ ] Date follows established timezone/date rules.

- [ ] **DASH-FR-02:** Display total, completed, pending, and overdue task counts correctly.
- [ ] Counts follow authoritative Task Management rules.

- [ ] **DASH-FR-03:** Display daily completion percentage correctly.
- [ ] Percentage follows authoritative Productivity rules.
- [ ] Handle zero eligible tasks without division errors.
- [ ] Do not duplicate calculation logic.

## 3. Weekly Summary & Streak

- [ ] **DASH-FR-04:** Display weekly productivity summary.
- [ ] Weekly period follows authoritative Productivity rules.
- [ ] Metrics match the Productivity feature.
- [ ] Empty or unavailable data is handled correctly.

- [ ] **DASH-FR-05:** Display current productivity streak.
- [ ] Streak matches authoritative Productivity rules.
- [ ] Handle zero or unavailable streak data correctly.

## 4. Upcoming Tasks

- [ ] **DASH-FR-06:** Display upcoming tasks.
- [ ] Task eligibility follows authoritative Task Management rules.
- [ ] Ordering follows approved requirements.
- [ ] Display limits follow approved requirements.
- [ ] Empty upcoming-task section is handled correctly.
- [ ] Task information is displayed accurately.

## 5. Navigation

- [ ] **DASH-FR-07:** Selecting a task opens its existing details/edit flow.
- [ ] Selecting daily summary opens the relevant daily task view.
- [ ] Weekly summary navigation works when its route exists.
- [ ] Streak navigation works when its route exists.
- [ ] No broken routes or navigation crashes.
- [ ] Existing application routing conventions are followed.

## 6. Data Refresh & Consistency

- [ ] **DASH-FR-08:** Dashboard reflects task creation.
- [ ] Dashboard reflects task completion and reopening.
- [ ] Dashboard reflects task updates and deletion.
- [ ] Dashboard reflects relevant scheduling changes.
- [ ] Refresh/reload behavior works correctly.
- [ ] Data matches Task Management, Calendar, and Productivity.
- [ ] No stale or inconsistent metrics remain after relevant mutations.

## 7. UI States

- [ ] **DASH-FR-09:** Loading state displays correctly.
- [ ] Loaded state displays correct dashboard content.
- [ ] Empty state is handled appropriately.
- [ ] No tasks are treated as a valid state, not an error.
- [ ] Error state provides appropriate feedback.
- [ ] Retry works where applicable.
- [ ] Empty sections are handled independently.
- [ ] No crashes from null, missing, or empty collections.
- [ ] State transitions work correctly.

## 8. Architecture & Business Rules

- [ ] Dashboard uses existing authoritative feature contracts.
- [ ] No duplicate task-count or overdue calculations.
- [ ] No duplicate completion-percentage calculations.
- [ ] No duplicate weekly productivity or streak calculations.
- [ ] Widgets do not directly access remote APIs/data sources.
- [ ] Business calculations are not implemented in UI widgets.
- [ ] Existing repositories and data sources are reused.
- [ ] No unnecessary use cases, repositories, or abstractions are introduced.
- [ ] Bloc/Cubit responsibilities follow project conventions.
- [ ] Dependency injection follows existing patterns.
- [ ] Dashboard contains no task creation or Quick Add implementation.

## 9. API & Backend Boundaries

- [ ] Flutter communicates through approved REST API contracts.
- [ ] No direct PostgreSQL access exists in Flutter.
- [ ] No database credentials exist in frontend.
- [ ] Backend-owned calculations are consumed, not reimplemented.
- [ ] API errors map to appropriate frontend states.
- [ ] API response handling is null-safe.

## 10. Testing

- [ ] Dashboard Bloc/Cubit tests pass.
- [ ] Widget tests cover dashboard sections.
- [ ] Loading, loaded, empty, and error states are tested.
- [ ] Navigation interactions are tested.
- [ ] Task mutation and refresh behavior is tested.
- [ ] Daily metrics are verified against authoritative data.
- [ ] Weekly summary and streak match Productivity results.
- [ ] Null and empty collection cases are tested.
- [ ] Relevant regression tests pass.

## 11. Final Evaluation

- [ ] All applicable EVALS pass.
- [ ] No unrelated features were modified.
- [ ] No duplicated business logic was introduced.
- [ ] SPEC acceptance criteria are satisfied.
- [ ] Relevant tests were executed.
- [ ] Actual commands and test results are reported.

**Final Status:** PASS / FAIL / BLOCKED

**Evidence:** Record test names, commands, results, and unresolved issues.

**Rule:** A requirement is PASS only when its behavior is verified. Code existence alone is insufficient.
