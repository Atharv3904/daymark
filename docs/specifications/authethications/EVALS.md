# DayMark Authentication — EVALS

**Source:** `authentication/spec.md`  
**Status:** Draft — Pending Approval  
**Purpose:** Verify every Authentication requirement through manual, automated, API, database, integration, and security testing.

## 1. Evaluation Rules

Every test must have one status:

- **PASS:** Expected behavior verified with evidence.
- **FAIL:** Actual behavior differs from SPEC.
- **BLOCKED:** External dependency prevents testing.
- **NOT TESTED:** Verification not performed.

Never mark PASS based only on code inspection or an AI agent's report.

## 2. Requirement Evaluation Checklist

### EVAL-AUTH-01: Startup and Session Restoration

- [ ] No session → Welcome.
- [ ] Valid session → Home.
- [ ] Expired access token → Verify refresh behavior.
- [ ] Rejected/revoked refresh token → Clear invalid session.
- [ ] Network failure → Handle recoverably.

### EVAL-AUTH-02: Registration

- [ ] Email and password only.
- [ ] Empty, malformed email validation.
- [ ] Email trimming and password preservation.
- [ ] Password minimum 8 characters.
- [ ] Duplicate submission prevention.
- [ ] Successful registration and duplicate-account handling.
- [ ] Weak-password and network-error handling.
- [ ] PostgreSQL account persistence.
- [ ] Profile initialization and failure recovery.

### EVAL-AUTH-03: Login

- [ ] Valid and invalid credentials.
- [ ] Empty and malformed inputs.
- [ ] Email trimmed; password preserved.
- [ ] Unverified users cannot authenticate.
- [ ] Successful login establishes valid session.
- [ ] Network failure does not unnecessarily destroy valid session.

### EVAL-AUTH-04: Forgot Password

- [ ] Email validation and trimming.
- [ ] Neutral confirmation without account enumeration.
- [ ] Network failure and retry.
- [ ] Rate-limit handling without retry loops.
- [ ] Existing valid session remains unaffected.

### EVAL-AUTH-05: Password Reset

- [ ] Public recovery callback works unauthenticated.
- [ ] Valid, expired, malformed, and used links tested.
- [ ] New password minimum 8 characters.
- [ ] Confirmation matches exactly.
- [ ] Backend update verified.
- [ ] Failure never displays premature success.
- [ ] Post-reset behavior follows backend configuration.

### EVAL-AUTH-06: Email Verification

- [ ] Valid and invalid callbacks.
- [ ] Resend verification.
- [ ] Pending users cannot access protected routes.
- [ ] Valid session after verification → Home.
- [ ] No valid session → Login.

### EVAL-AUTH-07: Routing and Sign-Out

- [ ] Welcome → Login/Sign-up.
- [ ] Protected routes redirect unauthenticated users to Welcome.
- [ ] Public callbacks remain reachable but validated.
- [ ] Local session clearing verified.
- [ ] Confirmed sign-out → Welcome.
- [ ] Refresh rejection and revocation handled correctly.
- [ ] No redirect loops.

### EVAL-AUTH-08: Architecture and Error Handling

- [ ] DataSource maps API errors to application exceptions.
- [ ] Repository returns project Failure/Result.
- [ ] Bloc/Cubit emits correct states.
- [ ] UI displays safe messages.
- [ ] Backend/client exceptions do not leak into Presentation.
- [ ] Authentication does not duplicate Profile management logic.
- [ ] Flutter communicates with PostgreSQL only through FastAPI.

### EVAL-AUTH-09: Security and Privacy

- [ ] Passwords, tokens, and recovery secrets never logged.
- [ ] Approved secure token persistence.
- [ ] Backend secrets remain server-side.
- [ ] Callback validation prevents unauthorized changes.
- [ ] Rate limits handled safely.
- [ ] Pending verification cannot bypass route protection.
- [ ] User data isolation verified.

## 3. End-to-End Journeys

- [ ] New registration → Profile initialization → verification.
- [ ] Existing login → Home → app restart → session restoration.
- [ ] Forgot password → recovery callback → password reset → login.
- [ ] Pending verification → blocked access → successful verification.
- [ ] Login → token expiry → refresh → sign-out.

## 4. Verification Requirements

For applicable test cases, verify:

- Flutter UI, validation, navigation, and Bloc/Cubit states.
- FastAPI endpoints, request/response schemas, and error codes.
- PostgreSQL persistence, constraints, and user ownership.
- Token/session lifecycle and secure storage.
- Automated unit, widget, integration, and regression tests.

Use actual project configuration and API contracts. Never invent endpoint behavior or database structures.

## 5. Test Evidence

Record each test using:

| Field         | Details                      |
| ------------- | ---------------------------- |
| Test ID       | Unique ID                    |
| SPEC ID       | Related requirement          |
| Steps         | Actions performed            |
| Expected      | Required behavior            |
| Actual        | Observed behavior            |
| Evidence      | Screenshot, API, SQL, logs   |
| Manual status | PASS/FAIL/BLOCKED/NOT TESTED |
| Agent status  | PASS/FAIL/BLOCKED/NOT TESTED |

## 6. Defect Management

For each failure, record defect ID, severity, reproduction steps, expected/actual behavior, root cause, affected files, evidence, fix, and retest result.

Do not modify unrelated features. Obtain approval before fixes.

## 7. Feature Exit Criteria

Authentication is READY only when:

- [ ] All applicable SPEC requirements are evaluated.
- [ ] Required manual and automated tests pass.
- [ ] API and database integration is verified.
- [ ] Security and session behavior are verified.
- [ ] Critical/high defects are resolved and retested.
- [ ] Regression testing is completed.
- [ ] Evidence and remaining limitations are documented.

**Final decision:** PASS / FAIL / BLOCKED / NOT TESTED.

**Governing rule:** SPEC defines what to build; EVALS defines how to verify it. A feature is not complete merely because its screens open or unit tests pass.
