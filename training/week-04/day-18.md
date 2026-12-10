Delta Specs & Mid-Implementation Requirement Changes -
focus - Adapting code when business rules change during implementation

AI technique: Surgical Delta Prompting.
Daily deliverable: Refactored domain and repository layers adapting to three major requirement changes within a 1,500-token budget.

1. What is a Delta Spec?
   Imagine you are developing a task management application.

Your original requirement says:
A task can be assigned to one user.

After implementation begins, the stakeholder changes the requirement:
A task can now be assigned to multiple users.

A common mistake is explaining the entire project again to the AI agent.
Instead, use a Delta Spec: describe only what changed, what remains unchanged, and which contracts are affected.

2. Old Contract → New Contract
   Area Old contract New contract
   Assignment One user Multiple users
   Domain field userId assigneeIds
   Repository Single assignment Multiple assignments
   Validation One user required At least one user required

3. Create DELTA_SPEC.md

# DELTA_SPEC

## Change 01: Task Assignment

Old Contract:

- A task belongs to one user.
- Field: userId

New Contract:

- A task can belong to multiple users.
- Field: assigneeIds (List<int>)
- At least one assignee is required.

## Unchanged

- Task ID
- Task title
- Task status

## Impacted Modules

- Task Entity
- Task Model
- Task Repository
- Assignment validation
- Related unit tests

3. Surgical Delta Prompt
   Use this with your coding agent:
   Read DELTA_SPEC.md and the impacted method ranges.

Apply only the three approved requirement changes.

Rules:

1. Preserve all unchanged contracts.
2. Modify only impacted files.
3. Maintain existing architecture.
4. Update affected unit tests.
5. Show a minimal diff.
6. Run dart analyze and dart test.
7. Report changed files and verification results.

Do not regenerate entire files unnecessarily.
Do not invent additional business rules.

The curriculum calls this Surgical Delta Prompting. Instead of giving the agent the complete project again, provide:

- DELTA_SPEC.md containing old and new contracts.
- Only the impacted method or interface ranges.
- Instructions to preserve unrelated implementation.

Day 19 learning outcome: You can now audit whether every specification requirement has a corresponding test and whether that test actually passes.
