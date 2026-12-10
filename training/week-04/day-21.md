DayMark — End-to-End Feature Audit

1. Authentication
   Register → Login → Logout → Forgot Password → Reset Password → Email Verification

2. Profile
   Profile details → Edit profile → Photo → Preferences → Theme

3. Dashboard
   Greeting → Daily overview → Weekly summary → Streak → Upcoming tasks

4. Task Management
   Create → Read → Update → Complete → Reopen → Delete → Categories

5. Calendar
   Month → Week → Day → Manual completion → Undo

6. Productivity / Insights
   Statistics → Completion percentage → Streaks → Date filters

7. Final Application Regression
   Navigation → API integration → Database persistence → Authentication lifecycle → Cross-feature behavior

UI Testing: प्रत्येक button, field, dialog, navigation आणि screen व्यवस्थित काम करतो का?
Functional Testing: पूर्ण user flow अपेक्षेप्रमाणे चालतो का?
API Testing: Frontend request आणि backend response योग्य आहेत का?
Database Testing: Data PostgreSQL मध्ये योग्य save, update आणि delete होतो का?
Integration Testing: एका feature मधील बदल दुसऱ्या feature मध्ये योग्य reflect होतो का?
Negative Testing: Invalid input, network failure, unauthorized access आणि edge cases.
Regression Testing: नवीन feature मुळे आधीचे features break झाले नाहीत ना?

Authethication -

Our requirement-by-requirement testing workflow
AI Agent + You + Me

1. You share the feature documents

- Feature SPEC
- Feature EVALS
- HANDOFF or related documentation, if applicable

2. We break them into individual requirements
   Example: AUTH-001, AUTH-002, AUTH-003.
   We identify the expected behavior and acceptance criteria for each.

3. You perform manual testing
   I guide you through the UI, Postman, database queries, and debugging.

4. AI agent performs technical verification
   It investigates implementation, executes automated tests, and fixes confirmed bugs after approval.

5. We verify and record evidence
   We compare actual results against the SPEC and EVALS.

6. Feature sign-off
   Only after all required checks pass do we move to the next feature.

Requirement tracking example
This is how we will track each requirement:
Requirement Manual test Agent test Evidence Status
AUTH-001 Pass Pass Screenshot + API PASS
AUTH-002 Pass Fail API error FAIL
AUTH-003 Not tested Not tested — NOT TESTED

We will use four statuses:

- PASS: Verified against the expected behavior.
- FAIL: Actual behavior does not meet the requirement.
- BLOCKED: Cannot test due to an external dependency or environment issue.
- NOT TESTED: Verification has not happened yet.
