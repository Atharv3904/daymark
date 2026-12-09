# DayMark Frontend — Calendar & Daily Tracking EVALS

## 1. Architecture

- [x] Follows Feature-first Clean Architecture.
- [x] Bloc/Cubit manages Calendar state.
- [x] Existing Task and Productivity contracts are reused.
- [x] No duplicate repositories or business calculations exist.
- [x] Actual files and specifications read are reported before implementation.

## 2. Calendar Views

- [x] Monthly view displays dates and day-state indicators.
- [x] Weekly view displays dates and daily progress.
- [x] Daily view displays selected-date tasks, progress, and history.
- [x] Month and week navigation work correctly.
- [x] Week boundaries follow Monday–Sunday.
- [x] Current date is highlighted independently of selected date.

## 3. Date Selection

- [x] Current date is selected by default unless navigation provides another date.
- [x] Selecting a date updates the daily view.
- [x] Selected date remains consistent across view changes.
- [ ] Task actions preserve relevant date context. *(NOT APPLICABLE — Task CRUD is outside Calendar scope per `spec.md` §11)*
- [x] Date-only operations use `YYYY-MM-DD`.
- [x] Timezone and date boundaries follow approved backend rules.

## 4. Day States

- [x] Completed, Partial, Pending, Missed, and No Scheduled Tasks display correctly.
- [x] State precedence follows the approved Calendar SPEC.
- [x] Day states use authoritative Productivity results.
- [x] Manual completion is distinguishable from task-derived completion.
- [x] Calendar does not independently calculate completion percentages, eligibility, or missed-day states.

## 5. Day Tracking

- [x] Manual completion is available only for eligible past and current local dates.
- [x] Future dates and dates without eligible tasks cannot be manually completed.
- [x] Manual completion does not modify tasks, percentages, or task history.
- [x] Repeated marking does not create duplicate records.
- [x] Undo removes manual completion and restores the applicable task-derived state.
- [x] Automatic missed-day status follows approved Productivity rules.
- [x] Task changes refresh the corresponding calendar date.

## 6. UI States

- [x] Loading and loaded states work.
- [x] Empty state is handled correctly.
- [x] Errors provide feedback and retry behavior.
- [x] Unavailable history is distinguished from task-request failure.
- [x] Manual completion and undo provide success/failure feedback.
- [x] Backend validation errors are handled gracefully.

## 7. Testing and Verification

- [x] Month/week navigation tests pass.
- [x] Date selection and date-context tests pass.
- [x] Current-date and selected-date tests pass.
- [x] Day-state rendering and precedence tests pass.
- [x] Task update integration tests pass.
- [x] Manual completion, duplicate prevention, and undo tests pass.
- [x] Loading, empty, and error-state tests pass.
- [x] Actual test commands and results are reported.
- [x] Formatter and analyzer results are reported accurately.

## 8. Release Gate

- [x] All approved requirements pass.
- [x] No duplicate Productivity or Task business logic exists.
- [x] Existing Task functionality remains unaffected.
- [x] Existing five-tab MainNavigationShell remains unchanged.
- [x] No unrelated files or features are modified.
- [x] No unresolved business rules are implemented through assumptions.
- [x] Implementation complies with approved frontend and backend specifications.
