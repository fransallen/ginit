#!/bin/bash

# ginit.sh - Quickly initialize a local Git repo and push it to GitHub
# Usage: ginit.sh [options]
#
# Options:
#   -n, --name <n>          Repository name (default: current directory name)
#   -d, --desc <desc>       Repository description
#   -p, --public            Make the repository public (default: private)
#   -b, --branch <branch>   Default branch name (default: main)
#   -m, --message <msg>     Initial commit message (default: "init")
#   -h, --help              Show this help message
#
# Install (to use as 'ginit' without the .sh extension):
#   sudo cp ginit.sh /usr/local/bin/ginit && sudo chmod +x /usr/local/bin/ginit

set -e

# ── Defaults ────────────────────────────────────────────────────────────────
REPO_NAME=$(basename "$PWD")
REPO_DESC=""
VISIBILITY="--private"
BRANCH="main"
COMMIT_MSG="init"

# ── Argument parsing ─────────────────────────────────────────────────────────
while [[ $# -gt 0 ]]; do
  case "$1" in
    -n|--name)    REPO_NAME="$2";   shift 2 ;;
    -d|--desc)    REPO_DESC="$2";   shift 2 ;;
    -p|--public)  VISIBILITY="--public"; shift ;;
    -b|--branch)  BRANCH="$2";      shift 2 ;;
    -m|--message) COMMIT_MSG="$2";  shift 2 ;;
    -h|--help)
      sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//'
      exit 0 ;;
    *)
      echo "Unknown option: $1"
      echo "Run 'ginit.sh --help' for usage."
      exit 1 ;;
  esac
done

# ── Preflight checks ─────────────────────────────────────────────────────────
if ! command -v git &>/dev/null; then
  echo "Error: git is not installed." >&2
  exit 1
fi

if ! command -v gh &>/dev/null; then
  echo "Error: GitHub CLI (gh) is not installed." >&2
  echo "Install it from https://cli.github.com and run 'gh auth login'." >&2
  exit 1
fi

if ! gh auth status &>/dev/null; then
  echo "Error: Not authenticated with GitHub CLI." >&2
  echo "Run 'gh auth login' first." >&2
  exit 1
fi

# ── Detect GitHub username dynamically ───────────────────────────────────────
GH_USER=$(gh api user --jq '.login' 2>/dev/null)
if [[ -z "$GH_USER" ]]; then
  echo "Error: Could not determine your GitHub username." >&2
  exit 1
fi

# ── Initialize git repo ───────────────────────────────────────────────────────
if [[ -d ".git" ]]; then
  echo "Notice: Git repository already initialized, skipping 'git init'."
else
  git init
  echo "Initialized Git repository."
fi

# Stage and commit
git add .
git commit -m "$COMMIT_MSG"

# Rename/create the branch
git branch -M "$BRANCH"

# ── Create GitHub repo ────────────────────────────────────────────────────────
CREATE_ARGS=("$REPO_NAME" "$VISIBILITY" --source=. --remote=origin --push)

if [[ -n "$REPO_DESC" ]]; then
  CREATE_ARGS+=(--description "$REPO_DESC")
fi

gh repo create "${CREATE_ARGS[@]}"

# ── Done ──────────────────────────────────────────────────────────────────────
echo ""
echo "✓ Repository ready: https://github.com/$GH_USER/$REPO_NAME"
