# DayMark Frontend — Calendar & Daily Tracking EVALS

## 1. Architecture

- [ ] Follows Feature-first Clean Architecture.
- [ ] Bloc/Cubit manages Calendar state.
- [ ] Existing Task and Productivity contracts are reused.
- [ ] No duplicate repositories or business calculations exist.
- [ ] Actual files and specifications read are reported before implementation.

## 2. Calendar Views

- [ ] Monthly view displays dates and day-state indicators.
- [ ] Weekly view displays dates and daily progress.
- [ ] Daily view displays selected-date tasks, progress, and history.
- [ ] Month and week navigation work correctly.
- [ ] Week boundaries follow Monday–Sunday.
- [ ] Current date is highlighted independently of selected date.

## 3. Date Selection

- [ ] Current date is selected by default unless navigation provides another date.
- [ ] Selecting a date updates the daily view.
- [ ] Selected date remains consistent across view changes.
- [ ] Task actions preserve relevant date context.
- [ ] Date-only operations use `YYYY-MM-DD`.
- [ ] Timezone and date boundaries follow approved backend rules.

## 4. Day States

- [ ] Completed, Partial, Pending, Missed, and No Scheduled Tasks display correctly.
- [ ] State precedence follows the approved Calendar SPEC.
- [ ] Day states use authoritative Productivity results.
- [ ] Manual completion is distinguishable from task-derived completion.
- [ ] Calendar does not independently calculate completion percentages, eligibility, or missed-day states.

## 5. Day Tracking

- [ ] Manual completion is available only for eligible past and current local dates.
- [ ] Future dates and dates without eligible tasks cannot be manually completed.
- [ ] Manual completion does not modify tasks, percentages, or task history.
- [ ] Repeated marking does not create duplicate records.
- [ ] Undo removes manual completion and restores the applicable task-derived state.
- [ ] Automatic missed-day status follows approved Productivity rules.
- [ ] Task changes refresh the corresponding calendar date.

## 6. UI States

- [ ] Loading and loaded states work.
- [ ] Empty state is handled correctly.
- [ ] Errors provide feedback and retry behavior.
- [ ] Unavailable history is distinguished from task-request failure.
- [ ] Manual completion and undo provide success/failure feedback.
- [ ] Backend validation errors are handled gracefully.

## 7. Testing and Verification

- [ ] Month/week navigation tests pass.
- [ ] Date selection and date-context tests pass.
- [ ] Current-date and selected-date tests pass.
- [ ] Day-state rendering and precedence tests pass.
- [ ] Task update integration tests pass.
- [ ] Manual completion, duplicate prevention, and undo tests pass.
- [ ] Loading, empty, and error-state tests pass.
- [ ] Actual test commands and results are reported.
- [ ] Formatter and analyzer results are reported accurately.

## 8. Release Gate

- [ ] All approved requirements pass.
- [ ] No duplicate Productivity or Task business logic exists.
- [ ] Existing Task functionality remains unaffected.
- [ ] Existing five-tab MainNavigationShell remains unchanged.
- [ ] No unrelated files or features are modified.
- [ ] No unresolved business rules are implemented through assumptions.
- [ ] Implementation complies with approved frontend and backend specifications.
