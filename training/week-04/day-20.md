Final Capstone: End-to-End Requirement-to-Delivery

Full-Pipeline Disciplined
Execution: Execute Stakeholder
Interview → Micro-Specs →
Modular Skills → Interface-Scoped
Implementation → Delta Change
Handling → Traceability Audit.

    Stakeholder interview and requirement clarification
    Micro-spec decomposition
    Architecture and modular skills
    Implementation and delta changes
    Testing, traceability and final audit

Exercise 1 — Stakeholder Interview
I want a task management system where users can create tasks, assign them to people, track progress and complete tasks.

You must first identify missing business rules.
Your task: Identify the most important questions to ask before creating SPEC.md.

Examples:

- Can a task have multiple assignees?
- Who can edit or delete a task?
- What happens when a user completes a task?

Exercise 2: Micro-Spec Decomposition
Exercise 2 of 6
Now convert the stakeholder's broad request into independent modules.

1. Identify the modules
   For our illustrative Task Management System:
   Master Specification
   Task Management System

Task Module
Create, update, delete tasks

Assignment Module
Assign users to tasks

Progress Module
Track task status

Completion Module
Validate task completion

2. Create independent micro-specs
   Each module gets its own specification:
   specs/
   ├── MASTER_SPEC.md
   ├── task/
   │ └── SPEC.md
   ├── assignment/
   │ └── SPEC.md
   ├── progress/
   │ └── SPEC.md
   └── completion/
   └── SPEC.md

Each micro-spec should define:

- Responsibility
- Entity and field types
- Interface contracts
- Business rules
- Edge cases
- Expected unit tests

Why? The AI agent can work on one module using only its relevant specification instead of loading the entire project context.
Exercise 4: Interface-Scoped Implementation
Now we move from architecture planning to code implementation.

Objective: Make the AI agent generate code using only the relevant micro-spec, interface contracts, and impacted file ranges.

2. Interface-scoped implementation prompt
   Use this with your coding agent:
   ROLE: Senior Dart Developer.

TASK: Implement the Task module using its approved SPEC.md.

INSTRUCTIONS:

1. Read the Task module SPEC.md.
2. Read the relevant architecture and skill instructions.
3. Implement only the specified interfaces and methods.
4. Keep Domain and Data layers separate.
5. Use constructor-based dependency injection.
6. Follow null-safety and typed-error standards.
7. Do not modify unrelated modules.
8. Do not invent additional requirements.
9. Generate minimal code changes.
10. Report changed files and implementation decisions.

VERIFICATION:
Run dart analyze and dart test.
Report actual results.

recomended structure.-
specs/
│
├── task/
│ ├── MASTER_SPEC.md
│ ├── creation/
│ │ └── SPEC.md
│ ├── assignment/
│ │ └── SPEC.md
│ ├── progress/
│ │ └── SPEC.md
│ ├── completion/
│ │ └── SPEC.md
│ └── dashboard/
│ └── SPEC.md
│
├── dashboard/
│ ├── MASTER_SPEC.md
│ ├── overview/
│ │ └── SPEC.md
│ ├── analytics/
│ │ └── SPEC.md
│ └── activity/
│ └── SPEC.md
│
└── MASTER_SPEC.md

specs/
├── task/
│ ├── MASTER_SPEC.md
│ ├── assignment/
│ │ ├── SPEC.md
│ │ ├── EVALS.md
│ │ └── DELTA_SPEC.md
│ │
│ └── creation/
│ ├── SPEC.md
│ ├── EVALS.md
│ └── DELTA_SPEC.md

SPEC.md — What must be built.
EVALS.md — How to evaluate correctness.
DELTA_SPEC.md — What changed in the requirements.

2. Final capstone evidence package
   Your final repository should contain:
   project/
   ├── specs/
   │ ├── MASTER_SPEC.md
   │ ├── feature/
   │ │ ├── MASTER_SPEC.md
   │ │ └── module/
   │ │ ├── SPEC.md
   │ │ ├── EVALS.md
   │ │ └── DELTA_SPEC.md
   │ └── REQUIREMENT_TRACEABILITY_MATRIX.md
   │
   ├── .agents/
   │ └── skills/
   │
   ├── lib/
   ├── test/
   ├── AGENTS.md
   └── pubspec.yaml

This is a suggested consolidated structure based on the techniques you've learned, not a mandatory directory layout from the curriculum.
