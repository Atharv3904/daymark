objective: Find hidden defects in a specification before asking an AI agent to implement it.
The curriculum specifically focuses on four risk areas:

1. Race conditions.
2. Stream backpressure risks.
3. Invalid state transitions.
4. Malformed JSON inputs.
   Final deliverables:

- Hardened SPEC.md.
- A reusable spec-auditor skill that catches logic gaps before implementation starts.

1. What does adversarial auditing mean?
   It means deliberately trying to find weaknesses, missing requirements and failure scenarios in your specification before implementation.
   Think like this:

- Normal AI approach: "Implement this task."
- Adversarial AI approach: "Find every realistic way this requirement could fail."

Race Conditions & Stream Backpressure

1. Race condition
   A race condition occurs when two or more operations access or modify shared data concurrently, and the result depends on their execution order.
   Example: Task completion
   Two requests try to update the same task:

2. Stream backpressure
   A Dart Stream can produce events faster than its listener can process them.
   Producer generates 1,000 events per second.
   Consumer processes only 100 events per second.
   Pending work may accumulate, increasing memory usage and processing delays.

: Invalid State Transitions & Malformed JSON
Use AI to attack your SPEC.md before development begins.
Red-Team prompting asks AI to find weaknesses in that specification.

Act as a Senior Red-Team Requirements Auditor. Attack this SPEC.md before implementation. Identify race conditions, stream backpressure risks, invalid state transitions, malformed JSON, null values, and boundary cases. For each finding, provide severity, affected requirement, failure scenario, and recommended clarification. Identify missing test cases. Do not implement code or silently modify the specification. Return concise, actionable findings under 200 tokens.

Build the spec-auditor Skill -
: Turn the Red-Team auditing process into a reusable AI skill that can audit any future SPEC.md before implementation.
A skill is a reusable set of instructions that tells your AI agent how to perform a specific task consistently.

---

name: spec-auditor
description: Audits SPEC.md files for missing requirements,
edge cases, concurrency risks, and logical gaps before implementation.

---

# Spec Auditor

## Role

Act as a Senior Requirements Auditor.

## Objective

Find specification weaknesses before coding begins.

## Audit Checklist

1. Race Conditions
   - Concurrent requests
   - Duplicate operations
   - Conflicting updates

2. Stream Backpressure
   - Producer faster than consumer
   - Buffer overflow
   - Cancellation and error handling

3. Invalid State Transitions
   - Unsupported transitions
   - Missing lifecycle rules
   - Invalid terminal states

4. Malformed JSON
   - Missing required fields
   - Null values
   - Incorrect data types
   - Invalid enum values

5. Boundary Cases
   - Empty inputs
   - Minimum and maximum values
   - Duplicate records
   - Missing resources

## Output Format

For every finding, report:

- Finding ID
- Severity: Critical / High / Medium / Low
- Affected requirement
- Failure scenario
- Recommended clarification
- Missing test case

## Rules

- Read the complete SPEC.md before auditing.
- Do not implement or modify code.
- Do not invent requirements.
- Separate confirmed gaps from potential risks.
- Keep findings concise and actionable.
- Report when no issues are found in a category.
