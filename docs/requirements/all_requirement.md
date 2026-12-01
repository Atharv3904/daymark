DayMark — Product & Engineering Requirements
Document type: Master product requirements
Status: Draft for feature-level specification
Client: Flutter (Dart)
Backend: Python FastAPI
Database: PostgreSQL (SQL)
Purpose: Define DayMark's product scope and shared engineering constraints. Feature-specific spec.md files define implementation detail.

1. Product Vision
   DayMark is a personal task-management and productivity application for planning tasks, organizing work, tracking completion across dates, reviewing history, understanding productivity, and supporting focused work.
   Objectives

- Plan and manage daily work.
- Make task completion and progress visible.
- Review past dates and task history.
- Support recurring tasks and reminders.
- Calculate productivity and streaks from explicit, testable rules.
- Provide useful analytics.
- Support focused work with a configurable Pomodoro timer.
- Protect user data with backend-enforced authentication and authorization.
  Users and Principles
- Initial target: individual users.
- Collaboration, teams, sharing, and social features are outside the initial scope.
- Predictable task lifecycle; reliable date/time/history behavior; secure ownership; separated business logic; testable rules; incremental implementation.

2. Technology and Boundaries
   Area Technology
   UI Flutter
   Language Dart
   Architecture Feature-first Clean Architecture
   State management Bloc/Cubit
   Backend Python FastAPI
   API communication REST / HTTP, JSON
   Database PostgreSQL, SQL
   Push notifications Firebase Cloud Messaging
   Local notifications Flutter Local Notifications
   Preferences SharedPreferences (non-sensitive only)
   Dependency injection GetIt
   Navigation GoRouter
   Charts Package selected when a concrete chart requirement exists

Rules

- Flutter communicates with the backend through documented API endpoints; it must never connect directly to PostgreSQL or contain database credentials.
- Backend authentication and authorization must be enforced server-side. Client-side authorization alone is insufficient.
- The backend must validate authenticated-user ownership for user-specific records on every relevant operation.
- Never expose database credentials, signing secrets, private API keys, or other server secrets in the Flutter client.
- Use parameterized SQL or the project's approved database-access approach; never build SQL queries by unsafe string concatenation with user input.
- Keep API contracts explicit, validated, and versioned when project conventions require it.
- FCM and local notifications have distinct responsibilities; decide their design in the relevant feature specification.
- Add packages or backend dependencies only for an approved concrete need.

3. Navigation
   The planned primary destinations are:
1. Home / Dashboard
1. Calendar
1. Tasks
1. Insights
1. Profile
   Authentication routes and modal/detail flows must have consistent back behavior and use GoRouter. Route details belong in the navigation specification.
1. Product Requirements
   4.1 Authentication and Profile

- Registration, login, logout, forgot-password, password reset, jwt management.
- Profile management.
- User profile/settings data must belong to the authenticated user.
- Detailed authentication behavior is defined in the Authentication SPEC.
  4.2 Dashboard
  Planned content:
- Date and greeting.
- Selected/current-day total, completed, pending, overdue.
- Daily completion percentage.
- Weekly summary and current streak.
- Quick Add.
- Upcoming tasks.
  Dashboard values must be derived from shared authoritative task/productivity rules. Feature specs define exact calculations and inclusion rules.
  4.3 Tasks
  Task information:
- Title (required), description (optional).
- Start date, due date, optional start/end times.
- Priority: Low, Medium, High, Urgent.
- Category.
- Status: Pending, In Progress, Completed, Cancelled.
- Optional subtasks, reminders, recurrence.
- Completion timestamp.
- Attachments are a future enhancement.
  Operations:
- Create, read/list, update, delete/archive, status changes, complete/reopen, filtering, sorting, grouping, and date-based viewing.
- Feature specs must define validation, date/time constraints, and allowed lifecycle transitions.
  4.4 Calendar and Daily Tracking
  Planned capabilities:
- Monthly, weekly, and daily views.
- Select a date and view its tasks/history.
- Current-day highlighting.
- Completed, partial, pending, missed, and no-scheduled-task day distinctions.
- Manual day completion marking where approved.
- Automatic missed-day marking after the applicable deadline.
  Day states and productivity calculations must be defined in a dedicated specification before implementation.
  4.5 Productivity and Streaks
  Planned metrics:
- Current and longest streak.
- Total productive days.
- Daily completion percentage.
- Weekly/monthly productivity scores.
- Calendar heatmap.
  The productivity SPEC must define: productive-day criteria, empty days, cancelled/overdue tasks, reopened tasks, timezone/day boundaries, daylight-saving behavior, and recalculation after historical changes. This master document does not approve a formula.
  4.6 Categories and Priorities
  Default categories: Work, Study, Personal, Health, Fitness, Shopping, Finance, Other.
- Custom categories may be created, edited, and deleted.
- Priorities: Low, Medium, High, Urgent.
- Category ownership, duplicate names, default-category protection, and deletion behavior must be specified.
  4.7 Recurring Tasks
- Daily, weekly, monthly, and custom recurrence.
- Selected weekdays.
- Completion history.
- Prevent duplicate occurrence generation.
  Model recurrence rules separately from generated occurrences unless an approved design says otherwise. Define recurrence boundaries, end conditions, missed occurrences, future edits, and timezone behavior in the recurrence SPEC.
  4.8 Reminders and Notifications
- Task reminders, upcoming-task notifications, daily planning reminders, overdue notifications, and custom reminder times.
- Respect OS permission and user preferences.
  Feature SPEC must define delivery method, scheduling, rescheduling after edits, cancellation after deletion/completion, timezone changes, and platform limitations.
  4.9 Analytics and Insights
  Planned analytics:
- Daily, weekly, and monthly productivity/completion charts.
- Category and priority distribution.
- Completed vs pending.
- Most productive weekday.
- Trends.
  Every metric needs a documented calculation and date range. Shared rules must be reused by Dashboard and Calendar.
  4.10 Focus Mode
  Pomodoro defaults:
- Focus: 25 minutes.
- Short break: 5 minutes.
- Long break: 15 minutes.
  Capabilities:
- Session history and focus-time statistics.
- Associate a session with a task.
- Custom durations.
  The Focus SPEC must define pause/resume, lifecycle, app backgrounding, interruptions, completion, and persistence.

5. Database Requirements
   Use normalized PostgreSQL with UUID keys where appropriate, foreign keys, constraints, indexes, timestamps, and appropriate database-level integrity rules.
   Proposed Initial Entities/Tables

- profiles
- tasks
- subtasks
- categories
- task_reminders
- recurring_rules
- daily_productivity
- focus_sessions
- user_settings
  These are a proposal, not a mandate to create every table immediately. Add a table only when an approved feature requires it.
  Shared Database Rules
- Use versioned database migrations.
- Use appropriate created/updated timestamps.
- Enforce data validity through suitable constraints, indexes, and foreign keys.
- Enforce user ownership and authorization through backend checks and appropriate database permissions; evaluate additional database-level policies when warranted by the approved architecture.
- Child records must be protected against parent-ID manipulation and unauthorized ownership changes.
- Use unique constraints for logical duplicates where needed.
- Define explicit deletion and history behavior.
- Authentication identities must be associated with application user records through the approved backend authentication design.
- Preserve required historical records; derived statistics must not become the only source of truth.
- Use parameterized SQL and transactions for operations requiring atomicity.
- Define the database access layer and transaction ownership according to the approved backend architecture; feature specs must not assume an unselected ORM or database library.

6. Architecture
   Feature-first Clean Architecture for the Flutter client. Each feature uses only the layers it needs:

- Data: data sources, API DTOs/models, repository implementations.
- Domain: entities, repository contracts, use cases where justified.
- Presentation: Bloc/Cubit, pages, reusable widgets.
  Flutter Rules
- UI contains no business logic or direct backend/database access.
- Domain does not depend on Flutter, HTTP clients, FastAPI, PostgreSQL, SQL, or backend implementation details.
- Depend on abstractions; use constructor injection.
- Keep entities distinct from data models; JSON mapping belongs in Data.
- Explicit types and sound null safety.
- Avoid unsafe null assertions when safe alternatives exist.
- Typed error handling.
- Manage subscriptions/controllers correctly.
- Keep classes focused and avoid unnecessary abstractions/packages.
  Backend Rules
- Backend is implemented with Python FastAPI and exposes API contracts consumed by Flutter.
- Keep request/response schemas, routing, business logic, database access, and persistence responsibilities organized according to the existing backend architecture.
- Validate request data at API boundaries.
- Enforce authentication, authorization, ownership, and business rules server-side.
- Keep database access out of route handlers when the established project architecture separates it into services/repositories or equivalent components.
- Use safe, parameterized SQL and transactions where appropriate.
- Return consistent, documented API responses and safe error details; never expose internal exceptions, secrets, or database details to clients.
- Do not introduce an ORM, repository framework, migration tool, or other backend dependency without approval or an existing project convention.

7. UI/UX and Design
   Product direction: premium, minimal, polished visual design with liquid-glass styling where appropriate.

Requirements:

- Responsive layout for supported form factors.
- Light and dark themes.
- Consistent spacing and typography.
- Reusable components and accessible contrast.
- Subtle motion.
- Loading, empty, success, and error states.
- Confirmation for destructive actions.
- Clear navigation/back behavior.
- Authentication-aware splash/session entry.
  Exact design tokens, screen layouts, and component specs belong in a separate design specification; do not invent them in feature business specs.

8. Security and Privacy

- Never expose database credentials, private keys, signing secrets, or backend secrets in Flutter.
- Backend authorization is required; client-side authorization alone is insufficient.
- Use secure session/token handling according to the approved authentication design.
- Enforce least privilege for backend and database credentials.
- Validate input at appropriate boundaries.
- Map authentication/backend errors safely.
- Protect user-specific records through server-side ownership and authorization checks.
- Never log passwords, tokens, recovery secrets, database credentials, or sensitive user data.
- Review local storage and notification payloads for sensitive content.
- Security-sensitive decisions require review before release.

9. Quality Attributes
   DayMark should be maintainable, testable, secure, reliable, consistent across features, extensible, accessible, privacy-conscious in diagnostics, and efficient.

Specific performance targets, supported OS versions, accessibility conformance, and offline behavior remain open decisions and must be documented when required. 10. Scope and Specification Workflow
Initial product scope includes accounts, task lifecycle, subtasks, categories/priorities, calendar/history, productivity/streaks, recurrence, reminders, analytics, focus mode, profile/settings, and secure backend integration.

This is the long-term scope, not a requirement to implement all features simultaneously.
Workflow - 1. Inspect the project and relevant requirements. 2. Identify open questions/conflicts. 3. Create or update one feature spec.md. 4. Approve the specification before coding. 5. Implement only the approved task. 6. Verify and report actual results.
Feature SPECs are authoritative for detailed implementation behavior. Avoid duplicating detailed feature rules in this master document.

111. FastAPI + PostgreSQL Backend Requirements
     These requirements apply to backend development across DayMark. They supplement the existing product, architecture, database, and security requirements. Feature-specific spec.md files remain authoritative for detailed feature behavior and implementation decisions.
     11.1 Configuration and Environment

- Use environment-based configuration for environment-specific values.
- Validate required configuration during application startup.
- Never hardcode secrets, credentials, or environment-specific configuration in source code.
- Provide a safe example configuration file such as .env.example when appropriate.
- Do not commit real secrets or production credentials.
- Keep configuration responsibilities organized according to the approved backend architecture.
  11.2 Application Lifecycle
- Use FastAPI's application lifecycle mechanisms for initialization and cleanup of shared resources.
- Initialize required resources during application startup.
- Release resources cleanly during application shutdown.
- Avoid unmanaged global resources.
  11.3 API and Routing
- Organize API endpoints by approved feature boundaries.
- Keep route handlers focused on HTTP concerns.
- Use request and response schemas for API contracts.
- Validate incoming request data at API boundaries.
- Keep API contracts explicit and documented.
- Apply API versioning when required by the approved API design or project conventions.
- Do not add endpoints outside the approved feature scope.
  11.4 Database Connections and Access
- Use a properly managed PostgreSQL connection strategy.
- Connections and cursors must be released reliably.
- Use connection pooling when appropriate to the approved architecture and deployment requirements.
- Database access must follow the project's approved access pattern.
- Avoid database operations directly inside route handlers when the architecture separates those responsibilities.
- Never expose database credentials or internal database details through API responses or logs.
  11.5 Transactions and Data Integrity
- Use transactions for operations that require atomicity.
- Ensure partial failures do not leave inconsistent data.
- Use database constraints as an additional integrity boundary.
- Define transaction ownership and boundaries according to the approved architecture.
- Preserve data integrity during related multi-record operations.
- Do not introduce transaction abstractions without a concrete requirement.
  11.6 Database Migrations
- Database schema changes must be version-controlled and reproducible.
- Use the approved migration approach once selected.
- Do not rely on manual production database changes.
- Migrations must be reviewed for data safety and integrity.
- Avoid creating tables, columns, indexes, or constraints without an approved feature requirement.
  11.7 Authentication, Authorization, Ownership, and JWT Management
- Authentication must be implemented and enforced by the backend.
- Protected endpoints must verify the authenticated user.
- Every operation involving user-owned data must enforce ownership and authorization.
- Never trust client-provided user IDs or ownership information without server-side verification.
- Prevent unauthorized access through manipulated resource IDs.
- Enforce authorization consistently across read, create, update, delete, and other relevant operations.
- Authentication and session behavior must follow the approved Authentication SPEC.
  JWT Requirements
- JWT handling must follow the approved authentication architecture and specification.
- Validate token signature, permitted algorithm, issuer, audience (when applicable), expiration, and required claims.
- Reject malformed, expired, invalidly signed, or otherwise unacceptable tokens.
- Do not trust token claims without validating the token.
- Define access-token and refresh-token lifetimes explicitly in the Authentication SPEC.
- If refresh tokens are used, define secure issuance, storage, rotation, reuse detection where required, revocation, and logout behavior.
- Define the behavior for token expiration, refresh failure, revoked sessions, password changes, and account security events.
- Keep signing keys and token-related secrets on the server; never include them in the Flutter client or source control.
- Store JWT access tokens and refresh tokens (if used) in Flutter Secure Storage on the Flutter client.
- Never store authentication tokens in SharedPreferences, ordinary local files, or other unprotected storage.
- Use Flutter Secure Storage's platform-appropriate secure storage mechanisms (such as iOS Keychain and secure Android storage).
- Retrieve tokens securely when needed for authenticated API requests.
- Clear securely stored tokens during logout and applicable session invalidation.
- Avoid placing sensitive personal data or secrets in JWT claims.
- Define session/device management and concurrent-session behavior where required.
- Ensure logout and token revocation behavior is clearly specified; deleting a client-side token alone must not be assumed to revoke a server-valid token.
- JWT-related errors must be handled consistently and safely without exposing token contents or cryptographic details.
- Do not introduce a JWT library, token format, refresh-token strategy, or revocation mechanism without an approved architectural decision or existing project convention.
  11.8 Error Handling
- Use centralized and consistent error-handling conventions.
- Return predictable API error responses.
- Expose safe, user-appropriate error details.
- Never expose stack traces, internal exceptions, SQL errors, database credentials, or implementation details to clients.
- Preserve useful diagnostic information internally without exposing sensitive data.
- Avoid inconsistent error formats across features.
  11.9 Logging and Observability
- Use structured and appropriately leveled logging.
- Logs should help diagnose failures and understand application behavior.
- Never log passwords, tokens, secrets, credentials, recovery codes, or sensitive personal data.
- Avoid excessive or duplicate logging.
- Do not expose sensitive information through error messages or diagnostics.
- Add observability mechanisms only when justified by project requirements.
  11.10 Testing Requirements
  Backend testing must be added according to the feature and risk involved.

Tests may include:

- API endpoint tests.
- Request validation tests.
- Business-rule tests.
- Database integration tests.
- Authentication and authorization tests.
- Ownership and access-control tests.
- Error-handling tests.
- Regression tests for previously fixed issues.
- Tests must verify actual behavior rather than implementation details unnecessarily.
- Use isolated and predictable test data.
- Tests must not depend on production data or credentials.
- Test requirements and scope must be defined before implementation where significant.
  11.11 API Documentation
- Maintain accurate API documentation.
- Request schemas, response schemas, status codes, and error behavior must be documented.
- FastAPI-generated OpenAPI documentation should reflect the implemented API.
- Documentation must remain consistent with approved feature specifications and actual implementation.
- Do not document unimplemented or unapproved behavior as available functionality.
  11.12 Health and Readiness
- Provide an application health check when required by deployment or operational needs.
- Database connectivity/readiness checks should be included when required.
- Health endpoints must not expose secrets, internal configuration, sensitive data, or infrastructure details.
- Keep health-check behavior simple and aligned with actual operational requirements.
  11.13 Dependencies and Reproducibility
- Backend dependencies must be explicitly declared and reproducible.
- Use the project's approved dependency-management approach.
- Add dependencies only when they address an approved concrete requirement.
- Review dependency security, maintenance, compatibility, and necessity.
- Do not introduce frameworks or packages merely because they are commonly used.
  11.14 Query Performance and API Scalability
- Avoid unnecessarily expensive database queries.
- Avoid N+1 query patterns where relevant.
- Use indexes based on actual query requirements.
- Large collections must use pagination when appropriate.
- Filtering, sorting, and pagination behavior must be explicitly defined by the relevant API/feature specification.
- Avoid returning unnecessary database fields or unbounded datasets.
- Performance optimization must be based on a real requirement or measured bottleneck rather than premature complexity.
  11.15 Date, Time, and Timezone Handling
- Define consistent date/time storage and interpretation rules.
- Use timezone-aware handling where timestamps represent real moments in time.
- Clearly distinguish date-only values from timestamps.
- Backend date calculations must follow approved DayMark rules.
- Recurrence, reminders, task scheduling, productivity, and streak calculations must consistently respect the approved timezone and day-boundary rules.
- Avoid implicit or inconsistent timezone conversions.
  11.16 Backend Security
- Use secure defaults for API behavior.
- Validate and constrain user input.
- Protect against unauthorized resource access.
- Use least-privilege database and application credentials.
- Avoid exposing sensitive information in responses, logs, or error messages.
- Review security-sensitive backend changes before release.
- Apply additional security controls only when required by the approved threat model, architecture, or feature requirements.
  11.17 Scope Control and Implementation Workflow
- Backend implementation must follow the same requirements-first workflow as frontend development.
- Inspect the existing backend before proposing architectural changes.
- Identify missing requirements, conflicts, and decisions that require approval.
- Propose changes before modifying files when the task requires architectural or structural changes.
- Wait for approval before implementing proposed changes.
- Implement only the approved scope.
- Do not create unnecessary layers, abstractions, tables, endpoints, dependencies, infrastructure, or configuration.
- Do not assume a specific ORM, migration framework, authentication library, database-access library, caching system, background-job system, or deployment platform unless it is already established or explicitly approved.
- Verify changes with relevant tests, analysis, and actual execution where applicable.
- Report what was changed, what was verified, and any remaining limitations.
