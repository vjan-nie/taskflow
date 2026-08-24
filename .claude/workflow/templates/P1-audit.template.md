# Phase 1: Audit prompt template

Customize this template for each task by filling in the {{PLACEHOLDERS}}.
Then paste the customized version into a Claude Code session in plan mode.

---

# Task {{SLUG}} — Phase 1: Audit {{ONE_LINE_DESCRIPTION}}

Open in plan mode:

```
claude --permission-mode plan
```

READ-ONLY audit. No code changes. Output is a written report.

Write the report to:
`.claude/workflow/tasks/{{SLUG}}/01-audit.md`

(Path is at the monorepo root. If the project uses submodules and you
are working from inside one, the full path is
`{{REPO_NAME}}/.claude/workflow/tasks/{{SLUG}}/01-audit.md` — never
write workflow documents inside a submodule.)

---

## Context — what the user wants

{{DESCRIBE_THE_USER_GOAL_OR_BUG_REPORT}}

{{INCLUDE_ANY_DESIGN_DECISIONS_THE_USER_HAS_ALREADY_MADE}}

## Out of scope

{{LIST_THINGS_THAT_ARE_EXPLICITLY_NOT_PART_OF_THIS_TASK}}

## Your task

Produce a written audit. No code edits, no diff. Cite file:line for
every claim.

### Step 1 — Locate the relevant code

{{INSTRUCTIONS_FOR_FINDING_THE_RELEVANT_FILES_INCLUDING_GREP_HINTS}}

### Step 2 — Reproduce the bug or confirm the current state

If this is a bug report, reproduce it manually before reading code.
Document exactly what you observed, in what conditions. Do not skip
this step — bugs that "passed structural tests but failed manual
verification" are common, and reading code without reproducing first
leads to misdiagnosis.

If this is a feature, document the current behavior of the area you
will modify.

### Step 3 — Diagnose

Identify the root cause (for a bug) or the minimum set of changes
needed (for a feature). State clearly:

- What you read and where (file:line).
- What you assume (and what you would need to verify).
- Risks and side effects.

### Step 4 — Minimum work

For each thing that needs to change, mark as:

- **New code**: describe in words.
- **Modification**: describe what changes.
- **Removal**: describe what goes away.
- **No change**: confirm.

### Step 5 — Cross-task interactions

- Does this touch code that other recent tasks modified?
- Are there shared primitives that this task affects?
- Are there tests that will need to change?

### Step 6 — Open questions

End with 1-3 specific questions for the user. Examples:

- "The state currently lives in component state. Should it persist
  across reloads? (URL parameter / localStorage / leave as-is)"
- "There are two reasonable places for the new option in the menu.
  Position A is consistent with X, position B with Y. Preference?"

These questions get answered before Phase 2 begins.

## Output format

Use this skeleton in your `01-audit.md`:

```markdown
# Audit — {{TASK_NAME}}

## Current state
- Main file: <file:line>
- Related files: <list>

## Manual reproduction (if a bug)
- What I did: <steps>
- What I observed: <what happened>
- Where it diverges from expected: <gap>

## Diagnosis
- Root cause: <paragraph>
- Cited lines: <file:line + excerpt>

## Minimum work
- Change 1: <one-liner>
- Change 2: <one-liner>
- Files NOT to modify: <list>

## Cross-task interactions
- <observations>

## Risks
- <risk: description>

## Tests
- Existing coverage: <files or "none">
- Where new tests go: <proposed location>

## Open questions for the user
- <question 1>
- <question 2>
```

## Hard rules

- No code edits. No diff. Words only.
- Cite file:line for every claim.
- If you cannot reproduce a reported bug, say so explicitly — do not
  pretend you did.
- If the request as worded is ambiguous, name the ambiguity in open
  questions rather than picking silently.
- Apply the `critical-software-engineering` skill: prefer simplicity,
  question abstractions, avoid speculative changes.

End with the open questions section. Do not propose a plan yet — that
is Phase 2.
