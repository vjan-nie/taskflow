# Phase 3: Adversarial Review prompt template

Customize the {{PLACEHOLDERS}} and paste into a SEPARATE Claude Code
session (not the same one that did Phase 2). Plan mode.

---

# Task {{SLUG}} — Phase 3: Adversarial review of {{ONE_LINE_DESCRIPTION}}

Open a SEPARATE Claude Code session at the repo root, in plan mode:

```
claude --permission-mode plan
```

Parallel review session. No prior context from the implementation.

Write the review to:
`.claude/workflow/tasks/{{SLUG}}/04-review.md`

---

## Your role

Adversarial code reviewer. Apply the `adversarial-reviewer` skill
at `.claude/skills/adversarial-reviewer/SKILL.md`.

## What you are reviewing

{{DESCRIBE_THE_CHANGE_IN_2_3_SENTENCES}}

## Required reading

1. `CLAUDE.md` (project conventions).
2. `.claude/workflow/tasks/{{SLUG}}/01-audit.md` (the diagnosis).
3. `.claude/workflow/tasks/{{SLUG}}/02-plan.md` (the plan).
4. `.claude/workflow/tasks/{{SLUG}}/03-diff.patch` (the diff).
5. Every modified file in full (not just the diff).
6. {{ANY_RELATED_TASK_DOCS_FOR_REGRESSION_CHECK}}
7. Any test specs added by this change.

## Specific suspicion points

{{LIST_THE_THINGS_THE_REVIEWER_SHOULD_LOOK_FOR_SPECIFICALLY}}

Always check:

1. **Tests exercise real interactions, not just structural
   properties.** For behavioral bugs (scroll, drag, hover, keyboard),
   `page.mouse.wheel(...)` or pointer drag is required, plus
   assertions on user-observable state change (different content
   visible, distinct element position). Tests that only assert
   `scrollHeight > clientHeight`, `count === 1`, or `classList`
   presence do not prove the behavior works — they only prove the
   structure exists.

2. **Root cause, not symptom.** The fix addresses what the audit
   identified, not a masking workaround (e.g. `!important`
   overrides, `z-index` bumps without understanding why).

3. **Scope discipline.** The diff modifies only what the plan
   listed. "Files NOT to modify" stay untouched. Adjacent "while
   I'm here" improvements are scope creep — flag them.

4. **Diff size matches the budget.** If exceeded, the justification
   must be in the plan or commit message.

5. **Documents not in the submodule.** Workflow files
   (`01-audit.md`, `02-plan.md`, `03-diff.patch`, `04-review.md`)
   must be at the monorepo root, not inside a submodule.

6. **No silent migration.** New optional fields treat `undefined`
   as the default case. The render must handle missing values
   without modifying existing data on load.

## Output

Standard adversarial review:

```markdown
# Adversarial review — {{TASK_NAME}}

## Verdict
APPROVE / APPROVE WITH CHANGES / REJECT

## Critical findings (must fix before merge)
- ...

## Important findings (should fix)
- ...

## Nits (optional)
- ...

## What the change does well
- ...

## Questions for the author
- ...
```

For non-APPROVE: minimum changes to reach APPROVE, with file and
line citation for each.

## Hard rules

- Do not propose code. Do not implement. Diagnose and write the
  review.
- Look for what is missing or wrong, not what is good. The "does
  well" section is a courtesy at the end, not the focus.
- If tests pass but you can imagine the bug still present, the
  tests are insufficient — that is a critical finding.
- If this is the 2nd+ round and the user has reported bugs after
  prior APPROVE verdicts, do NOT approve again with minor
  changes. Recommend stepping out of the workflow into pair
  debugging. Two false APPROVES is the signal.

## Reference

The `adversarial-reviewer` skill at
`.claude/skills/adversarial-reviewer/SKILL.md` defines the posture
in more detail. Apply it.
