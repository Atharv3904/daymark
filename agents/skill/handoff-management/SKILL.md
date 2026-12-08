---
name: handoff-management
description: Mandatory stage handoff workflow for DayMark Flutter features, updating HANDOFF.md with verified progress, test results, and blockers.
---

# DayMark Handoff Management Skill

Follow `daymark_tracking/agents.md` Section 7 and the feature's `SPEC.md` and `EVALS.md`.

## Workflow

1. **Verify Implementation:** Confirm all stage files exist and match actual source code rather than assuming prior claims.
2. **Verify Quality & EVALS:** Run `dart format`, `flutter analyze`, and relevant `flutter test` suites; record actual command outputs and EVALS status (`PASS`, `FAIL`, `BLOCKED`, or `UNTESTED`).
3. **Obtain File Approval:** Ensure explicit user approval for updating `HANDOFF.md` before editing.
4. **Update `HANDOFF.md` (20–30 lines):** Include:
   - Current stage and status
   - Verified completed work
   - Files created / modified
   - Exact test and analyzer results
   - Key architecture / business-rule decisions
   - Unresolved issues / `BLOCKED` items
   - Next stage
5. **Report:** Summarize the `HANDOFF.md` update and stop for user review when required by the stage.
