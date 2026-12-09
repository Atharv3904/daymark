Day 15 — Non-UI Architecture -

Today's milestone: Build one complete, non-UI Dart feature from start to finish, using the concepts from Days 11–14.

1. The main idea: four-stage build
   Today, we will not ask AI to build the entire feature in one prompt. We will divide the work into four stages and reset the AI context between stages.

why reset context - Imagine AI has read thousands of lines of code during implementation. If we keep adding more tasks to that same conversation, old details and irrelevant information can accumulate. Each stage should receive only the information it needs.

Suppose you finish Stage 1 in one AI conversation and want to start Stage 2 in a fresh conversation. How will the new conversation know what was decided?

You give it a short HANDOFF.md file.

Think of it as a project status note that tells the next AI session:

- What we are building.
- What decisions are already approved.
- Which files exist.
- What has been completed.
- What must happen next.
- What must not be changed.

Example:

# HANDOFF.md

1. Feature: DayMark Task Management.
2. Goal: Build a non-UI task feature package.
3. Language: Dart.
4. Architecture: Domain, Data, Repository.
5. Model: Task.
6. Task fields: id, title, isCompleted.
7. Repository: TaskRepository interface.
8. Implementation: TaskRepositoryImpl.
9. Stream: Broadcast task updates.
10. Error: TaskNotFoundException.
11. DI: Constructor injection.
12. Tests: Use package:test.
13. Specification: SPEC.md is approved.
14. Completed: Stage 1 — Specification.
15. Next: Stage 2 — Implement domain models.

The exact details will change as we progress through the stages. Keep it to approximately 15 lines, as the PDF recommends.

1. The main idea: four-stage build
   Today, we will not ask AI to build the entire feature in one prompt. We will divide the work into four stages and reset the AI context between stages.
1. Stage 1 — SPEC

   Define requirements, contracts, edge cases and expected behaviour.
   Output: SPEC.md

1. Stage 2 — Models

   Implement the domain models and exceptions from the approved specification.
   Output: model files

1. Stage 3 — Repository / Streams

   Implement repository contracts, data handling, Streams and dependency wiring.
   Output: repository files

1. Stage 4 — Tests

   Test the feature against the specification, including edge cases and Stream behaviour.
   Output: test files

stage 1 :

# Task Management — SPEC

## 1. Objective

Build a non-UI task management feature.

## 2. Model

Task:

- id: String
- title: String
- isCompleted: bool

## 3. Repository Contract

- Future<List<Task>> getTasks()
- Future<void> addTask(Task task)
- Future<void> deleteTask(String id)
- Stream<List<Task>> watchTasks()

## 4. Expected Behaviour

- Return all existing tasks.
- Return an empty list when no tasks exist.
- Add a valid task.
- Delete a task using its ID.
- Emit updated task lists after changes.
- Throw TaskNotFoundException for an unknown ID.

## 5. Stream Lifecycle

- Support multiple listeners.
- Emit the latest task-list changes.
- Close the StreamController during disposal.
- Consumers must cancel their subscriptions.

## 6. Edge Cases

- Empty task list.
- Unknown task ID.
- Duplicate task ID.
- Empty task title.
- Multiple Stream listeners.
- Subscription cancellation.
- Controller disposal.

## 7. Constraints

- Null-safe Dart.
- No UI implementation.
- Constructor-based dependency injection.
- Keep domain logic independent of Flutter.
- All requirements must have corresponding tests.

1. How we'll use HANDOFF.md
   We'll maintain one file, updating it after each stage:
1. After Stage 1 — Spec

   Record approved requirements, contracts and edge cases.

1. After Stage 2 — Models

   Record created or reused models, fields, nullability and exceptions.

1. After Stage 3 — Repository / Streams

   Record repository contracts, implementations, dependencies and Stream lifecycle.

1. After Stage 4 — Tests

   Record test results, analyzer results and remaining issues.

   the next AI session reads relevants HANDOFF.md As a compact 15 line summary written at the end of milestone.
   such as after Models and before Repositories,
   Important: Updating the handoff does not mean automatically approving the work. It must accurately report what was completed and verified.

Curriculum stage Calendar work

1. Spec Audit + business-rule approval + final contracts
2. Models Calendar domain entities and API schemas/models
3. Repo / Streams Backend aggregation, Flutter repositories, data sources and state integration
4. Tests Backend and Flutter tests, EVALS and analyzer verification

File Responsibility
spec.md What must be implemented
EVALS.md How implementation will be evaluated
HANDOFF.md What has actually been completed and what comes next
Skills How the implementation should be performed

HANDOFF.md tells the next AI agent or developer where the previous agent stopped and how to continue without repeating completed work.
Exactly! That's one of the biggest benefits of using HANDOFF.md: reducing context noise and unnecessary token consumption.

You can instruct Antigravity to treat HANDOFF.md as the primary context when starting a new implementation stage, rather than rereading the entire previous conversation.

However, there is one important distinction:

- Previous chat history: Don't use it as an implementation source.
- HANDOFF.md: Use it to understand completed work, decisions, current status, and next steps.
- SPEC.md and EVALS.md: Still read these because they define requirements and validation criteria.
- Actual source files: Inspect relevant files before modifying or depending on them. HANDOFF is not proof that the current code matches its report.

in Agent.md-

## Context Management & Session Isolation

To minimize context noise, redundant file reading, and unnecessary token consumption, follow these rules:

1. Do not use previous conversation messages, chat history, or earlier AI discussions as an implementation source.
2. Treat the current feature's `HANDOFF.md` as the primary source for understanding implementation progress, completed stages, existing decisions, known issues, and next steps.
3. Read the relevant `spec.md` and `EVALS.md` to understand requirements and validation criteria.
4. Read only the skills and source files relevant to the current implementation stage.
5. Do not reread files already sufficiently documented in HANDOFF unless verification, modification, or dependency inspection requires it.
6. Never assume HANDOFF is proof that implementation exists or is correct. Verify relevant files in the actual codebase before relying on them.
7. Do not recreate previously completed work unless a verified defect or specification change requires it.
8. Do not repeat previous explanations, investigations, or decisions unless necessary to resolve a conflict.
9. Report the actual files read before implementation.
10. Update HANDOFF.md after completing the current stage with verified implementation details, test results, unresolved issues, and the next stage's instructions.

**Priority:** Current specification and EVALS define what must be done. HANDOFF defines current implementation status. Actual source code defines what currently exists.

1. Why do we need HANDOFF.md?
   Imagine you're implementing the Calendar feature in DayMark using Antigravity.

You divide implementation into four stages:

1. Stage 1 — Specification
2. Stage 2 — Models
3. Stage 3 — Repository / Streams
4. Stage 4 — Tests
   After Stage 2, you start a fresh AI session.

The new AI agent needs to know:

- What has already been implemented?
- Which files were created?
- Which decisions were approved?
- Which tests passed or failed?
- Are there any unresolved issues?
- What should be implemented next?
  Instead of reading your entire previous conversation, it reads HANDOFF.md.

2. What does HANDOFF.md contain?
   Section Purpose
   Current Progress Current implementation stage
   Completed Work What has been implemented
   Files Created/Modified Actual file paths
   Architecture Decisions Decisions that must be preserved
   Validation Results Actual tests, formatter and analyzer results
   Known Issues Unresolved problems
   Next Steps Instructions for the next stage

What we actually did
You created a project-specific AI development system:

1. AGENTS.md: Trained the agent how to follow your coding rules and architecture.
2. SPEC.md: Taught it what your application features must do.
3. EVALS.md: Defined how it should check its work, identify bugs and verify quality.
4. SKILL.md: Gave it reusable technical procedures.
5. HANDOFF.md: Helped it remember project progress between conversations.
6. 8 implementation stages: Controlled how it develops frontend, backend and database features.

So what should you call this?
What you built
Project-Specific AI Agent Development System
You configured an existing AI model with project knowledge, instructions, skills, evaluation rules and a repeatable development workflow.
