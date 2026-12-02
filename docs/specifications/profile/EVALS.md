# EVALS.md — Profile Frontend

**Project:** DayMark | **Platform:** Flutter | **Status:** Planned

## 1. Purpose

Verify that Profile Frontend satisfies `SPEC.md`. Evals must validate actual behavior, persistence, integration, security, and UI—not merely code existence.

## 2. Profile Lifecycle

- [ ] **PROF-FR-01:** Every registered user has an associated profile.
- [ ] **PROF-FR-02:** Profile initialization follows the approved registration strategy.
- [ ] Profile initialization does not create duplicate records.
- [ ] Initialization is idempotent or protected against duplicate execution.
- [ ] Initialization failures are handled correctly.
- [ ] Retry behavior works as approved.

## 3. Profile Retrieval & Display

- [ ] **PROF-FR-03:** Retrieve the authenticated user's profile.
- [ ] **PROF-FR-04:** Display available profile information correctly.
- [ ] Handle incomplete profiles correctly.
- [ ] Missing optional information is not treated as an error.
- [ ] Profile data belongs to the authenticated user.

## 4. Profile Editing

- [ ] **PROF-FR-05:** Edit approved profile fields.
- [ ] Edit form is prepopulated with existing values.
- [ ] Only approved fields are editable.
- [ ] **PROF-FR-06:** Validate profile inputs.
- [ ] Invalid input displays appropriate feedback.
- [ ] **PROF-FR-07:** Changes persist successfully.
- [ ] Unchanged fields are preserved.
- [ ] Prevent duplicate submissions while saving.
- [ ] Successful changes are reflected in the UI.
- [ ] Failed updates do not display false success.

## 5. Profile Completion

- [ ] **PROF-FR-08:** Handle incomplete profiles.
- [ ] Required missing information is identified correctly.
- [ ] Approved completion flow works.
- [ ] Loading, empty/incomplete, error, and retry states work correctly.

## 6. Security & Ownership

- [ ] **PROF-FR-09:** Profile access is restricted to the authenticated user.
- [ ] Profile requests follow the existing authentication architecture.
- [ ] Client-controlled identifiers cannot expose another user's profile.
- [ ] Sensitive profile information is not unnecessarily exposed.
- [ ] No secrets are stored in ordinary preferences.
- [ ] Security-related errors are handled appropriately.

## 7. UI Synchronization

- [ ] **PROF-FR-10:** Successful profile updates reflect immediately in relevant UI.
- [ ] Updated profile data remains correct after reopening Profile.
- [ ] State is synchronized with the repository's authoritative data.
- [ ] No stale profile information remains after successful updates.

## 8. Notification & Reminder Preferences

- [ ] **PROF-FR-11:** View notification and reminder preferences.
- [ ] Update supported preferences.
- [ ] **PROF-FR-12:** Enable/disable approved reminders.
- [ ] Daily planning reminder can be enabled/disabled.
- [ ] **PROF-FR-13:** Configure approved reminder times/settings.
- [ ] Invalid settings are rejected with appropriate feedback.
- [ ] **PROF-FR-14:** Preferences persist for the authenticated user.
- [ ] Reopening Profile displays saved preferences correctly.
- [ ] Preferences are not falsely displayed as saved before persistence succeeds.

## 9. Notification Service Integration

- [ ] **PROF-FR-15:** Preference changes are communicated to the shared Notification Service.
- [ ] Relevant schedules are reconciled after preference changes.
- [ ] Notification permission handling uses the shared service.
- [ ] Permission denied/unavailable states are represented correctly.
- [ ] UI does not falsely claim notifications will be delivered.
- [ ] Profile does not implement its own scheduling or delivery engine.
- [ ] Integration failures are handled safely.

## 10. UI States

- [ ] Initial/loading state works.
- [ ] Loaded/content state works.
- [ ] Empty/incomplete state works.
- [ ] Saving state works.
- [ ] Success feedback works.
- [ ] Failure state works.
- [ ] Retry behavior works.
- [ ] Notification permission-related states work.
- [ ] State transitions do not cause crashes or inconsistent UI.

## 11. Architecture & Integration

- [ ] Clean Architecture conventions are followed.
- [ ] Bloc/Cubit responsibilities follow existing project patterns.
- [ ] Domain, repository, datasource, and presentation responsibilities are separated.
- [ ] Existing repositories and contracts are reused.
- [ ] Dependency injection follows existing conventions.
- [ ] Flutter communicates through approved REST API contracts.
- [ ] No direct PostgreSQL access exists in Flutter.
- [ ] No duplicate authentication, registration, password, or session logic is introduced.
- [ ] No duplicate notification scheduling/delivery logic is introduced.
- [ ] Task Management does not own reminder preferences.
- [ ] No unnecessary abstractions or dependencies are introduced.

## 12. Bottom Navigation

- [ ] Follow `bottom_navbar.md` for navigation integration and behavior.
- [ ] Reuse existing bottom navigation implementation.
- [ ] Profile navigation works through the existing navigation structure.
- [ ] Existing navigation state/history behavior is preserved.
- [ ] No duplicate navigation logic is introduced.
- [ ] Unrelated navigation functionality remains unchanged.

## 13. Testing

- [ ] Profile Bloc/Cubit tests pass.
- [ ] Profile repository tests pass.
- [ ] Data source tests pass.
- [ ] Profile widget tests pass.
- [ ] Initialization and registration integration tests pass.
- [ ] Profile validation tests pass.
- [ ] Persistence tests pass.
- [ ] User-isolation tests pass.
- [ ] Reminder preference tests pass.
- [ ] Notification Service integration tests pass.
- [ ] Loading, empty, success, error, and retry states are tested.
- [ ] Relevant regression tests pass.

## 14. Final Evaluation

- [ ] All applicable EVALS pass.
- [ ] All SPEC acceptance criteria are satisfied.
- [ ] No duplicated business logic is introduced.
- [ ] No unrelated features are modified.
- [ ] Relevant tests are executed.
- [ ] Actual commands and results are reported.
- [ ] Unresolved requirements are identified as BLOCKED.

**Final Status:** PASS / FAIL / BLOCKED

**Evidence:** Record test names, commands, results, and unresolved issues.

**Rule:** A requirement is PASS only when its behavior is verified. Code existence alone is insufficient.
