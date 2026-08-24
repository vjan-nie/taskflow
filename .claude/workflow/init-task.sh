#!/usr/bin/env bash
# init-task.sh — create a new task folder under .claude/workflow/tasks/
#
# Usage: ./.claude/workflow/init-task.sh <task-slug>
#
# Creates the standard four-file structure:
#   .claude/workflow/tasks/<slug>/
#     01-audit.md       (empty, to be filled by Phase 1 agent)
#     02-plan.md        (empty, to be filled by Phase 2A agent)
#     03-diff.patch     (empty, to be filled by Phase 2B agent)
#     04-review.md      (empty, to be filled by Phase 3 agent)

set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <task-slug>" >&2
  echo "Example: $0 T1-add-undo-button" >&2
  exit 1
fi

SLUG="$1"

if [[ ! "$SLUG" =~ ^[a-zA-Z0-9_-]+$ ]]; then
  echo "Error: slug must be alphanumeric with dashes or underscores (got: '$SLUG')" >&2
  exit 1
fi

# Locate the .claude/workflow/tasks dir relative to the script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TASKS_DIR="$SCRIPT_DIR/tasks"
TASK_DIR="$TASKS_DIR/$SLUG"

if [[ -d "$TASK_DIR" ]]; then
  echo "Task folder already exists: $TASK_DIR" >&2
  echo "Aborting to avoid overwriting existing work." >&2
  exit 1
fi

mkdir -p "$TASK_DIR"

# Create the four standard files as empty placeholders
touch "$TASK_DIR/01-audit.md"
touch "$TASK_DIR/02-plan.md"
touch "$TASK_DIR/03-diff.patch"
touch "$TASK_DIR/04-review.md"

# Add to .gitignore at repo root if not already there
# (workflow docs are typically not committed; comment this out if you want them tracked)
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
GITIGNORE="$REPO_ROOT/.gitignore"
IGNORE_ENTRY=".claude/workflow/tasks/"

if [[ -f "$GITIGNORE" ]]; then
  if ! grep -qxF "$IGNORE_ENTRY" "$GITIGNORE"; then
    echo "" >> "$GITIGNORE"
    echo "# Workflow per-task artifacts (managed by init-task.sh)" >> "$GITIGNORE"
    echo "$IGNORE_ENTRY" >> "$GITIGNORE"
    echo "Added '$IGNORE_ENTRY' to .gitignore"
  fi
else
  echo "Note: no .gitignore at repo root. Task folder is not gitignored." >&2
fi

echo "Task folder created: $TASK_DIR"
echo ""
echo "Next steps:"
echo "  1. In your coding assistant, run Phase 1 (audit) with the prompt"
echo "     from .claude/workflow/templates/P1-audit.template.md adapted"
echo "     to this task. The agent should write to:"
echo "     $TASK_DIR/01-audit.md"
echo ""
echo "  2. After human approval of the audit, run Phase 2 with the prompt"
echo "     from P2-plan-execute.template.md. Agent writes:"
echo "     $TASK_DIR/02-plan.md  and  $TASK_DIR/03-diff.patch"
echo ""
echo "  3. In a SEPARATE coding-assistant session, run Phase 3 with the"
echo "     prompt from P3-adversarial-review.template.md. Agent writes:"
echo "     $TASK_DIR/04-review.md"
