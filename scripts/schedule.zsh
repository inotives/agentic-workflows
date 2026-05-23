#!/usr/bin/env sh

# schedule.zsh - Manage cron jobs for agentic skills and workflows.
# Creates, lists, and removes cron entries that run a skill/workflow on a schedule.
# Usage:
#   scripts/schedule.zsh add <skill-path> "<cron-expr>"              # schedule a skill
#   scripts/schedule.zsh add workflow <workflow-path> "<cron-expr>"  # schedule a workflow
#   scripts/schedule.zsh remove <skill-path>                         # remove a schedule
#   scripts/schedule.zsh list                                        # list all scheduled jobs
#   scripts/schedule.zsh run <skill-path>                            # run once immediately
#
# Each cron entry runs opencode headless with: "Run this skill: <path>"
# Override the agent command by setting AGENT_CMD env var (default: opencode -y)

set -eu

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TAG="# agent-schedule"
AGENT_CMD="${AGENT_CMD:-opencode -y}"

skill_name() {
  basename "$1"
}

make_prompt() {
  local type="$1" name="$2" path="$3"
  printf 'Run this %s: %s' "$type" "$path"
}

make_cron_line() {
  local expr="$1" type="$2" name="$3" path="$4"
  local prompt
  prompt="$(make_prompt "$type" "$name" "$path")"
  printf '%s cd %s && %s "%s"\n' "$expr" "$REPO_DIR" "$AGENT_CMD" "$prompt"
}

add_job() {
  local type="$1" path="$2" cron_expr="$3" name
  name="$(skill_name "$path")"

  if [ ! -f "$REPO_DIR/$path/SKILL.md" ] && [ ! -f "$REPO_DIR/$path" ]; then
    printf 'error: %s not found (expected SKILL.md or markdown file)\n' "$REPO_DIR/$path" >&2
    exit 1
  fi

  crontab -l 2>/dev/null | grep -F "$TAG $name" && {
    printf 'A schedule for "%s" already exists. Remove it first:\n  %s remove %s\n' "$name" "$0" "$path" >&2
    exit 1
  }

  local label
  case "$type" in
    skill)    label="skill" ;;
    workflow) label="workflow" ;;
    *)        label="item" ;;
  esac
  local comment="$TAG $label: $name"

  (crontab -l 2>/dev/null || true
   make_cron_line "$cron_expr" "$label" "$name" "$path" | sed "s/$/ $comment/"
  ) | crontab -

  printf 'Scheduled %s "%s" with cron expr: %s\n' "$label" "$name" "$cron_expr"
}

remove_job() {
  local name
  name="$(skill_name "$1")"

  crontab -l 2>/dev/null | grep -v "$TAG $name" | crontab -
  printf 'Removed schedule for "%s"\n' "$name"
}

list_jobs() {
  crontab -l 2>/dev/null | grep -F "$TAG" || printf 'No scheduled skills or workflows.\n'
}

detect_type() {
  case "$1" in
    *workflow*) printf 'workflow' ;;
    *)          printf 'skill' ;;
  esac
}

resolve_path() {
  local path="$1"
  for p in "$path" "$REPO_DIR/$path" "$REPO_DIR/$path/SKILL.md"; do
    [ -f "$p" ] && { printf '%s' "$p"; return 0; }
  done
  for d in "$path" "$REPO_DIR/$path"; do
    [ -d "$d" ] && [ -f "$d/SKILL.md" ] && { printf '%s' "$d"; return 0; }
  done
  printf 'error: cannot find skill/workflow at: %s\n' "$path" >&2
  exit 1
}

run_now() {
  local path="$1" resolved label name prompt
  resolved="$(resolve_path "$path")"
  label="$(detect_type "$path")"
  name="$(skill_name "$resolved")"
  prompt="$(make_prompt "$label" "$name" "$path")"

  printf 'Running: %s "%s"\n' "$AGENT_CMD" "$prompt"
  cd "$REPO_DIR" && $AGENT_CMD "$prompt"
}

case "${1:-}" in
  add)
    if [ $# -lt 3 ]; then
      printf 'Usage: %s add [workflow] <path> "<cron-expr>"\n' "$0" >&2
      exit 1
    fi
    if [ "$2" = "workflow" ]; then
      add_job workflow "$3" "$4"
    else
      add_job skill "$2" "$3"
    fi
    ;;
  remove)
    [ $# -lt 2 ] && { printf 'Usage: %s remove <path>\n' "$0" >&2; exit 1; }
    remove_job "$2"
    ;;
  list)
    list_jobs
    ;;
  run)
    [ $# -lt 2 ] && { printf 'Usage: %s run <path>\n' "$0" >&2; exit 1; }
    run_now "$2"
    ;;
  *)
    sed -n '3,11p' "$0"
    exit 1
    ;;
esac
