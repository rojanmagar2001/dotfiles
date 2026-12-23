#!/usr/bin/env bash
# Claude Code status line: directory, git branch, model, context window used,
# plan limits used.

input=$(cat)

dir=$(printf '%s' "$input" | jq -r '.workspace.current_dir // .cwd // ""')
model=$(printf '%s' "$input" | jq -r '.model.display_name // "?"')
used=$(printf '%s' "$input" | jq -r '.context_window.used_percentage // empty')
branch=$(git --no-optional-locks -C "$dir" branch --show-current 2>/dev/null)
gitdir=$(git --no-optional-locks -C "$dir" rev-parse --git-dir 2>/dev/null)

# In a linked worktree the leaf directory is named after the branch, which the
# branch segment already shows. Fall back to the main repo name instead.
label=$(basename "$dir")
case "$gitdir" in
    */.git/worktrees/*) label=$(basename "${gitdir%%/.git/worktrees/*}") ;;
esac

reset=$'\033[0m'
dim=$'\033[2m'
blue=$'\033[34m'
magenta=$'\033[35m'
cyan=$'\033[36m'
sep="${dim} │ ${reset}"

# Green below 50%, yellow below 80%, red from there.
level_color() {
    if [ "$1" -lt 50 ]; then
        printf '\033[32m'
    elif [ "$1" -lt 80 ]; then
        printf '\033[33m'
    else
        printf '\033[31m'
    fi
}

out="${blue} ${label}${reset}"
[ -n "$branch" ] && out+="${sep}${magenta} ${branch}${reset}"
out+="${sep}${cyan}󰧑 ${model}${reset}"

if [ -n "$used" ]; then
    pct=${used%.*}
    [ "$pct" -gt 100 ] && pct=100
    color=$(level_color "$pct")

    filled=$(((pct + 5) / 10))
    [ "$filled" -gt 10 ] && filled=10
    bar="${color}"
    for ((i = 0; i < filled; i++)); do bar+="█"; done
    bar+="${dim}"
    for ((i = filled; i < 10; i++)); do bar+="█"; done

    out+="${sep}${bar}${reset}${color} ${pct}%${reset}"
fi

# Either window can be missing: before the first response of a session, or on a
# plan that does not report limits.
for window in five_hour:5h seven_day:7d; do
    limit=$(printf '%s' "$input" | jq -r ".rate_limits.${window%:*}.used_percentage // empty")
    limit=${limit%.*}
    [ -n "$limit" ] && out+="${sep}${dim}${window#*:}${reset} $(level_color "$limit")${limit}%${reset}"
done

printf '%s' "$out"
