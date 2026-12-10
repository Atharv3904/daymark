Goal: Learn how to break one large product requirement into four independent module specifications without overwhelming the AI agent with unnecessary context.

micro-spec - what each micro spec contain -

. What each micro-spec must contain
Every module specification should define:

- Purpose and responsibilities.
- Inputs and outputs.
- Entities and interfaces.
- Dependencies.
- Business rules.
- Error cases.
- Test scenarios.

: Give the AI agent the master architecture for overall understanding, but only the relevant micro-spec when implementing an individual module.

1. Example: DayMark Task Management Epic
   Epic requirement:

"Build a complete task management system where users can create, organize, schedule, update, complete and track their tasks." 2. Break it into four modules
Module Responsibility Exclusions
Task Create, update, delete and retrieve tasks No category management
Category Create and manage categories No task scheduling
Schedule Manage deadlines and task dates No task CRUD
Progress Track completion and progress No task creation

Objective: Define how the four modules connect without mixing their responsibilities. 3. Example architecture contract

# Master Architecture Map

Epic: Task Management

Modules:

1. Task
2. Category
3. Schedule
4. Progress

Dependencies:
Task → Category
Schedule → Task
Progress → Task

Rules:

- Each module owns its business logic.
- Cross-module communication uses contracts.
- No circular dependencies.
- Shared terminology comes from Master Glossary.

1. What is a Domain Glossary?
   A Domain Glossary defines the important business terms used across your application.

# Master Domain Glossary

Task: A user-owned work item.
Category: A classification assigned to tasks.
Deadline: The date/time by which a task is due.
Completion: The state indicating a task is finished.
Progress: The measurement of task completion.
TaskStatus: Current lifecycle state of a task.
UserId: Unique identifier of the task owner.

Hierarchical Spec Tree is an AI-first requirement engineering technique in which you break one large product specification into smaller, organized levels of specifications.
Think of it as a tree structure:

- One master specification defines the overall system.
- Module-level specifications define individual modules.
- Smaller specifications define specific features or tasks inside those modules.
  The AI agent receives only the relevant level of detail needed for its current task.

3. How to organize it in your project
   specs/
   ├── MASTER_SPEC.md
   ├── DOMAIN_GLOSSARY.md
   │
   ├── task/
   │ ├── TASK_SPEC.md
   │ ├── CREATE_TASK_SPEC.md
   │ └── UPDATE_TASK_SPEC.md
   │
   ├── category/
   │ └── CATEGORY_SPEC.md
   │
   ├── schedule/
   │ └── SCHEDULE_SPEC.md
   │
   └── progress/
   └── PROGRESS_SPEC.md
