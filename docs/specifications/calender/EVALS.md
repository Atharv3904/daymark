# DayMark Frontend — Calendar & Daily Tracking EVALS

## 1. Architecture

- [ ] Calendar follows Feature-first Clean Architecture.
- [ ] Bloc/Cubit manages calendar state.
- [ ] Existing Task and Productivity contracts are reused.
- [ ] No duplicate repositories or business calculations are introduced.

## 2. Calendar Views

- [ ] Monthly view displays dates and day-state indicators.
- [ ] Weekly view displays dates and daily progress.
- [ ] Daily view displays selected-date tasks and history.
- [ ] Month and week navigation work correctly.
- [ ] Current date is highlighted independently of selected date.

## 3. Date Selection

- [ ] Current date is selected by default unless navigation provides another date.
- [ ] Selecting a date updates the daily view.
- [ ] Selected date remains consistent across view changes.
- [ ] Task actions preserve relevant date context.
- [ ] Timezone and date boundaries follow approved rules.

## 4. Day States

- [ ] Completed state displays correctly.
- [ ] Partial state displays correctly.
- [ ] Pending state displays correctly.
- [ ] Missed state displays correctly.
- [ ] No-scheduled-task state displays correctly.
- [ ] All states come from authoritative Productivity results.
- [ ] Calendar does not independently calculate day states.

## 5. Day Tracking

- [ ] Manual completion works only where approved.
- [ ] Manual completion does not silently complete tasks.
- [ ] Automatic missed-day state follows approved rules.
- [ ] Task changes refresh the corresponding calendar date.

## 6. UI States

- [ ] Loading state works.
- [ ] Loaded state works.
- [ ] Empty state works.
- [ ] Error state provides feedback and retry.
- [ ] Unavailable history is distinguished from request failure.

## 7. Testing

- [ ] Month/week navigation tests pass.
- [ ] Date selection tests pass.
- [ ] Current-date and selected-date tests pass.
- [ ] Day-state rendering tests pass.
- [ ] Task update integration tests pass.
- [ ] Manual and automatic tracking tests pass where approved.
- [ ] Actual test results are reported.

## 8. Release Gate

- [ ] All approved requirements pass.
- [ ] No duplicate productivity logic exists.
- [ ] No unrelated features are modified.
- [ ] Unresolved business rules are not implemented through assumptions.
