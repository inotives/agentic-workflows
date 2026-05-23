#!/usr/bin/env sh

# devterm.zsh - Open a tmux session with four panes in a tiled layout, all rooted at the same directory.
# Useful as a quick dev environment: editor, terminal, build output, and scratch space.
# Usage: scripts/devterm.zsh [directory] [session-name]
# Tip: symlink into ~/.local/bin/ or similar to make it available from any directory
#   ln -s "$(pwd)/scripts/devterm.zsh" ~/.local/bin/devterm

set -eu

dir="${1:-$PWD}"
session="${2:-work}"

if [ ! -d "$dir" ]; then
  printf '%s\n' "Not a directory: $dir" >&2
  exit 1
fi

dir="$(cd "$dir" && pwd)"

if ! command -v tmux >/dev/null 2>&1; then
  printf '%s\n' "tmux is not installed or not on PATH" >&2
  exit 1
fi

if tmux has-session -t "$session" 2>/dev/null; then
  if [ -n "${TMUX:-}" ]; then
    tmux switch-client -t "$session"
  else
    tmux attach -t "$session"
  fi
  exit 0
fi

# Pane layout after select-layout tiled:
#   index 0 = top-left
#   index 1 = top-right
#   index 2 = bottom-left
#   index 3 = bottom-right
p0=$(tmux new-session -d -s "$session" -c "$dir" -P -F '#{pane_id}')
tmux set-option -t "$session" -g mouse on >/dev/null
p1=$(tmux split-window -h -t "$p0" -c "$dir" -P -F '#{pane_id}')
tmux split-window -v -t "$p0" -c "$dir" >/dev/null
tmux split-window -v -t "$p1" -c "$dir" >/dev/null

tmux select-layout -t "$session:0" tiled >/dev/null
tmux select-pane -t "$p0" >/dev/null

if [ -n "${TMUX:-}" ]; then
  tmux switch-client -t "$session"
else
  tmux attach -t "$session"
fi
