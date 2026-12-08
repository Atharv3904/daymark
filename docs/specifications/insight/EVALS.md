# EVALS.md — Productivity & Insights

## 1. Metrics Evaluation

- [ ] Current productivity streak is calculated correctly.
- [ ] Longest productivity streak is calculated correctly.
- [ ] Total productive days is accurate.
- [ ] Daily completion percentage follows approved rules.
- [ ] Weekly productivity score follows approved formulas.
- [ ] Monthly productivity score follows approved formulas.
- [ ] Historical productivity heatmap displays correct date-based values.
- [ ] Period selection retrieves the correct productivity summary.

## 2. Business Rules Evaluation

- [ ] Productive-day criteria are explicitly approved and enforced.
- [ ] Empty-day handling follows approved rules.
- [ ] Cancelled tasks are handled correctly.
- [ ] Overdue and incomplete tasks are handled correctly.
- [ ] Reopened tasks affect historical calculations correctly.
- [ ] Timezone and day boundaries follow approved rules.
- [ ] Daylight-saving transitions are handled correctly.
- [ ] No productivity formula or threshold is assumed without approval.

## 3. Historical Recalculation

- [ ] Task creation triggers applicable recalculation.
- [ ] Task deletion triggers applicable recalculation.
- [ ] Task date changes trigger applicable recalculation.
- [ ] Completion and reopening trigger applicable recalculation.
- [ ] Relevant status changes trigger applicable recalculation.
- [ ] Historical metrics remain consistent after recalculation.
- [ ] Dashboard, Calendar, and Insights receive consistent results.

## 4. Architecture & Integration

- [ ] Productivity has one authoritative calculation implementation.
- [ ] Domain owns productivity rules and calculation contracts.
- [ ] Presentation uses Bloc/Cubit and does not contain business formulas.
- [ ] Data accesses task history through approved contracts.
- [ ] Dashboard consumes shared productivity results.
- [ ] Calendar consumes shared day-state/productivity results.
- [ ] Task Management remains responsible for task records and mutations.
- [ ] No duplicate calculations exist in UI widgets or dependent features.

## 5. Backend & Database

- [ ] Flutter communicates through approved FastAPI REST APIs.
- [ ] Backend enforces authentication and user ownership.
- [ ] PostgreSQL queries use parameterized SQL.
- [ ] Database constraints and indexes follow project conventions.
- [ ] Historical data and calculated values remain consistent.
- [ ] Persistence strategy follows approved architecture.
- [ ] No unapproved endpoints, schemas, ORM, or migration tools are introduced.

## 6. UI & Reliability

- [ ] Loading state works correctly.
- [ ] Loaded state displays accurate metrics.
- [ ] Empty history is handled separately from request failures.
- [ ] Error state provides appropriate feedback and retry where applicable.
- [ ] Unavailable historical data is not incorrectly treated as a calculation failure.

## 7. Testing

- [ ] Unit tests cover all productivity metrics.
- [ ] Tests cover streak boundaries and historical dates.
- [ ] Tests cover empty, cancelled, overdue, and reopened tasks.
- [ ] Tests cover timezone and daylight-saving boundaries.
- [ ] Tests cover historical recalculation triggers.
- [ ] Integration tests verify Task Management data access.
- [ ] Integration tests verify Dashboard and Calendar consistency.
- [ ] Authorization and user-data isolation are tested.
- [ ] Actual test results are documented.

## 8. Approval Gates

Keep implementation blocked wherever these rules remain undefined:

- Productive-day criteria and score formulas.
- Empty-day, cancelled-task, overdue-task, and reopened-task handling.
- Timezone, day-boundary, and daylight-saving behavior.
- Historical recalculation triggers and strategy.
- Computed versus persisted metrics.

## 9. Release Criteria

- **PASS:** All approved metrics, business rules, integrations, and tests pass.
- **FAIL:** An approved requirement or test fails.
- **BLOCKED:** An unresolved calculation rule prevents reliable implementation.

The final evaluation report must include test evidence, failures, unresolved decisions, and final status. Never invent productivity formulas or duplicate authoritative calculations.

## 10. EVALS-Driven Bug Detection & Fixing

- Evaluate every applicable criterion against the actual implementation.
- Mark each criterion as PASS, FAIL, BLOCKED, or NOT APPLICABLE.
- Investigate the root cause of every confirmed failure.
- Fix confirmed defects in the relevant implementation files.
- Do not invent missing productivity rules to make tests pass.
- Add regression tests for confirmed defects.
- Rerun relevant tests after fixing issues.
- Verify Dashboard, Calendar, and Insights consistency after relevant changes.
- Do not mark a criterion PASS without actual verification.
- Report unresolved issues and evidence honestly.
