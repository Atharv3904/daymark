Spec-to-Implementation Traceability & Verification -

Today's goal: Verify that every requirement in SPEC.md has a corresponding unit test that passes.

AI technique: Contract Matrix Verification

Give the AI agent only:

- SPEC.md assertions (requirement statements).
- Test method headers (not full test bodies).
  The agent checks whether each requirement has a corresponding test, without reading the test implementations. AI-Driven Flutter Development(6).pdf

Exercise 1 — Understand traceability
Traceability means mapping each requirement to its relevant test.

Contract Matrix Verification Prompt -

2. Practical AI agent prompt
   Use this prompt with your coding agent:
   ROLE: Act as a Senior QA and Dart Test Traceability Auditor.

OBJECTIVE:
Verify requirement-to-test traceability.

INSTRUCTIONS:

1. Read SPEC.md and extract all requirement assertions.
2. Inspect test method headers only.
3. Map each requirement to its corresponding test method.
4. Identify requirements without matching tests.
5. Do not assume a test passes based on its name.
6. Do not modify implementation or test files.

OUTPUT:
Create a Requirement Traceability Matrix with:

- Requirement ID
- Requirement description
- Corresponding test method
- Coverage status: COVERED / MISSING
- Notes

Finally, report:

- Total requirements
- Covered requirements
- Missing requirements
- Coverage percentage

Do not invent mappings or test results.

3. Expected deliverable
   REQUIREMENT_TRACEABILITY_MATRIX.md

It should clearly show which specification requirements have corresponding tests and which still need attention.

1. The objective
   Your agent must:
1. Read requirement assertions from SPEC.md.
1. Read test method names from the relevant test files.
1. Map each requirement to a corresponding test.
1. Identify missing test coverage.
1. Avoid claiming that a test passes based only on its name.

Verify the Traceability Matrix
You have created the requirement-to-test mapping. Now verify whether the mapped tests actually pass.

1. Final agent prompt
   ROLE: Senior Dart QA and Traceability Engineer.

TASK:
Generate REQUIREMENT_TRACEABILITY_MATRIX.md.

1. Read SPEC.md and extract every requirement.
2. Inspect relevant test method headers.
3. Map each requirement to its corresponding test.
4. Run the relevant Dart unit tests.
5. Record actual execution results.
6. Mark each requirement:
   - PASS: matching test passes.
   - FAIL: matching test fails.
   - MISSING: no matching test.
   - REVIEW: mapping is ambiguous.
7. Never invent test mappings or execution results.
8. Do not modify implementation or tests.

OUTPUT:

- Requirement ID
- Requirement description
- Test method
- Execution result
- Coverage status
- Missing coverage summary

Include total requirements, covered requirements,
missing requirements and coverage percentage.
