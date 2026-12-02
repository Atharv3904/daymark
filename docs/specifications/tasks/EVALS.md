# EVALS.md — Tasks Feature

## 1. Functional Evaluation

- [ ] Create tasks with required title and optional description.
- [ ] Support approved dates, times, priorities, categories, subtasks, recurrence, and reminders.
- [ ] Retrieve task details and collections.
- [ ] Update supported fields while preserving unchanged data.
- [ ] Support approved status transitions, completion, and reopening.
- [ ] Delete/archive tasks according to approved policy.
- [ ] Support approved filtering, sorting, grouping, and date-based queries.
- [ ] Prevent duplicate submissions.
- [ ] Show success only after backend persistence succeeds.

## 2. Validation & Lifecycle

- [ ] Validate title, identifiers, enums, dates, times, categories, and reminders.
- [ ] Enforce the approved status transition matrix.
- [ ] Maintain completion timestamps according to lifecycle rules.
- [ ] Handle invalid input with clear feedback.
- [ ] Do not assume unapproved defaults or constraints.

## 3. Category Evaluation

- [ ] Provide built-in categories: Work, Study, Personal, Health, Fitness, Shopping, Finance, Other.
- [ ] Support custom category create, edit, and delete.
- [ ] Enforce category ownership.
- [ ] Protect built-in categories.
- [ ] Prevent invalid task-category references.
- [ ] Follow approved duplicate-name and deletion rules.

## 4. Frontend Evaluation

- [ ] Follow existing Clean Architecture and Bloc/Cubit conventions.
- [ ] Handle loading, success, empty, failure, submitting, and validation states.
- [ ] Map API failures to application-owned errors.
- [ ] Use backend responses as the source of truth.
- [ ] Prevent duplicate actions.
- [ ] Do not connect Flutter directly to PostgreSQL.

## 5. Backend & Database Evaluation

- [ ] Validate requests and enforce authenticated ownership.
- [ ] Never trust client-supplied owner IDs.
- [ ] Use parameterized SQL.
- [ ] Enforce foreign keys, constraints, and data integrity.
- [ ] Follow existing migration and transaction conventions.
- [ ] Handle database and network failures safely.
- [ ] Avoid unnecessary sensitive-data logging.

## 6. Integration & Security

- [ ] Integrate with Authentication for user identity.
- [ ] Coordinate reminder changes with shared Notification Service.
- [ ] Allow Dashboard, Calendar, and Insights to consume task data without duplicating task rules.
- [ ] Verify users cannot access, modify, or delete another user's records.
- [ ] Test API contracts and frontend/backend data mapping.

## 7. Testing

- [ ] Unit tests for validation and lifecycle rules.
- [ ] Repository and data-source tests.
- [ ] API and database integration tests.
- [ ] Category ownership and integrity tests.
- [ ] Cross-user authorization tests.
- [ ] Bloc/Cubit state tests.
- [ ] Reminder integration and regression tests.

## 8. Approval Gates

Keep these unresolved until explicitly approved:

- Date/time and timezone rules.
- Initial status and transition matrix.
- Completion and reopening behavior.
- Delete/archive and restoration policy.
- Category optionality, duplicates, and deletion rules.
- Subtask lifecycle and limits.
- Recurrence generation rules.
- Reminder behavior after task changes.

## 9. Release Criteria

- **PASS:** All approved requirements and tests pass.
- **FAIL:** An approved requirement or test fails.
- **BLOCKED:** An unresolved decision prevents reliable implementation.

Final report must include test evidence, failures, unresolved decisions, and status. Never implement assumed business rules.
