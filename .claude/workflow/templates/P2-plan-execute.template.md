# Phase 2: Plan + Execute prompt template

Customize the {{PLACEHOLDERS}} and paste into a Claude Code session in
plan mode. This phase has two sub-phases run in one session.

---

# Task {{SLUG}} — Phase 2: Implement {{ONE_LINE_DESCRIPTION}}

Open in plan mode:

```
claude --permission-mode plan
```

---

## Workspace guardrail (if applicable)

{{IF_USING_SUBMODULES_INCLUDE_DETACHED_HEAD_CHECK}}

```bash
cd {{SUBMODULE_PATH_IF_ANY}}
git status
# Must read "On branch main", NOT "HEAD detached at ...".
```

If detached: `git checkout main && git pull --ff-only`. Only edit
after confirming you are on a named branch.

---

## File paths

All workflow documents at MONOREPO ROOT:
`.claude/workflow/tasks/{{SLUG}}/`

Write plan to `02-plan.md`, diff to `03-diff.patch` under that path.

Do NOT write to a submodule's `.claude/` directory.

---

## Preconditions

The Phase 1 audit is complete and approved. Read it at
`.claude/workflow/tasks/{{SLUG}}/01-audit.md`.

The user has answered the audit's open questions. The agreed
decisions are:

{{LIST_DECISIONS_THE_USER_MADE_AFTER_READING_THE_AUDIT}}

Confirm scope:

- {{SCOPE_ITEM_1}}
- {{SCOPE_ITEM_2}}
- ...

If the audit revealed unexpected complexity not anticipated above
(e.g. a refactor is needed where a simple fix was assumed), STOP and
re-scope with the user before planning.

## Your task — phased

### Phase 2A — Plan (plan mode)

Produce a written plan. Do NOT implement yet.

1. **Exact files to modify**, line ranges, one-line description per
   change. {{IF_MULTIPLE_SUB_PHASES_BREAK_THEM_OUT_HERE}}

2. **Root cause from audit** restated. The fix addresses the cause,
   not a symptom.

3. **Test plan**: describe what failing state on `main` looks like
   and what passing state after the fix looks like, both as
   user-observable assertions. For behavioral bugs (scroll, drag,
   hover, keyboard interaction), tests must exercise real input,
   not just assert structural properties.

4. **Files NOT to modify**: explicitly list. {{NAME_AREAS_THAT_MUST_STAY_UNTOUCHED}}

5. **Manual verification steps**: what the user should do in the
   running app to confirm the fix.

6. **Rollback plan**: how to revert this change cleanly.

7. **Diff budget**: target line count. If exceeded during
   implementation, justify in the diff or stop and ask.

STOP. Show the plan. Wait for explicit user approval.

### Phase 2B — Execute

After the user approves the plan, implement it.

Run all verification commands and report verbatim output:

- Typecheck: `{{PROJECT_TYPECHECK_COMMAND}}`
- Lint: `{{PROJECT_LINT_COMMAND}}`
- Tests: `{{PROJECT_TEST_COMMAND}}`
- Specific specs added by this task: `{{COMMAND_FOR_THE_NEW_SPEC}}`

If any verification fails, STOP — do not retry blindly. Report the
failure verbatim and ask.

Save the final `git diff` to:
`.claude/workflow/tasks/{{SLUG}}/03-diff.patch`

## Hard rules

- The audit's diagnosis is the basis for the plan. Do not re-diagnose
  during implementation. If you disagree with the audit, STOP and ask.
- Apply the `critical-software-engineering` skill: surgical changes,
  no scope creep, no abstractions for single-use code, no comments
  unless genuinely cryptic.
- Diff target: {{DIFF_BUDGET}}. If exceeded, justify before exceeding.
- {{ANY_PROJECT_SPECIFIC_RULES_E_G_PRESERVE_FILE_HEADERS}}
- Do not modify files listed in "Files NOT to modify". If you find
  yourself wanting to, that is a signal — STOP and ask.

## When you are unsure

Stop and ask. A clarifying question costs one round-trip; a wrong
assumption costs an hour of rework.

## Output for the user

When done:

1. The diff.
2. Verbatim output of every verification command.
3. One-paragraph summary in plain English.
4. Manual verification steps the user should run in the live app.
5. {{IF_SUBMODULES_REMIND_OF_TWO_STEP_COMMIT_WORKFLOW}}
