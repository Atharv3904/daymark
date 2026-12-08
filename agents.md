# DayMark — Global Agent Instructions

**Standards:** SOLID · Null Safety · Explicit Types · Architecture · Verification · Security · User Control

## 1. Project & Architecture

- DayMark: Flutter/Dart frontend, Python FastAPI backend, PostgreSQL database.
- Flutter communicates exclusively through REST APIs. Never connect Flutter directly to PostgreSQL or introduce Supabase.
- Follow feature-first Clean Architecture: Presentation → Domain → Data.
- Use existing Bloc/Cubit, GetIt, GoRouter, and constructor injection patterns.
- Bloc/Cubit must invoke Use Cases, not access DataSources directly.

## 2. Authority & Context

- Follow system/safety rules, this file, approved specifications, relevant skills, then task instructions.
- Specs define expected behavior; HANDOFF.md defines progress; actual source code defines implementation.
- Locate and read relevant `spec.md`, `EVALS.md`, and `HANDOFF.md` before implementation.
- Inspect relevant source files, dependencies, and callers.
- If specifications are missing or ambiguous, stop and report.
- Never use previous conversations as implementation evidence.
- Never execute Git commands or perform Git operations.

## 3. Automatic Skill Discovery

- Identify task category and implementation stage.
- Automatically search for relevant project skills.
- Load only applicable `SKILL.md` files and required references.
- Follow skill prerequisites, workflows, and verification steps.
- Skills never override specifications, global rules, or user approvals.

## 4. Skill Exception Handling

- Report missing, inaccessible, outdated, incomplete, or failed skills explicitly.
- Never claim a skill was executed merely because it was loaded.
- Never silently substitute unrelated skills.
- If an alternative workflow is needed, explain it and obtain approval.
- Stop when reliable implementation is not possible.

## 5. Code, Security & Scope

- Apply SOLID, null safety, explicit types, and existing conventions.
- Handle Either/Failures consistently; never expose raw exceptions to UI.
- Protect secrets, tokens, user data, and authorization boundaries.
- Implement only approved requirements.
- Avoid unrelated refactoring and unnecessary dependencies.

## 6. File Approval

Before modifying files, provide a file-by-file proposal with path, changes, reason, and impact. Obtain explicit approval for every file. Stop if additional files become necessary. Never assume approval.

## 7. Context & Handoff

- Read only relevant files and report actual files inspected.
- Verify existing implementation before relying on HANDOFF.md.
- After every implementation stage, execute applicable EVALS and verification.
- Load and execute the handoff-management skill.
- Update HANDOFF.md (20–30 lines) with verified progress, tests, issues, and next steps.
- HANDOFF.md requires the same explicit file approval.
- Report failures or missing approval; never claim an unsuccessful update.

## 8. Verification & Delivery

- Run `dart format` on changed Dart files.
- Run `flutter analyze` and relevant tests.
- Fix introduced issues and rerun verification.
- Report actual results; never claim unexecuted checks passed.

**Final report:** Objective, specifications, skills loaded/executed, files inspected/modified, verification, test results, handoff status, and unresolved risks.
