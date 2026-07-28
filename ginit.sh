#!/bin/bash

# ginit.sh - Quickly initialize a local Git repo and push it to GitHub
# Usage: ginit.sh [<owner>/<repo> | <repo>] [options]
#
# Arguments:
#   <owner>/<repo>          Create the repo under a user or org you have access to
#   <repo>                  Repository name (same as --name)
#
# Options:
#   -n, --name <n>          Repository name, optionally '<owner>/<repo>'
#                           (default: current directory name)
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
REPO_OWNER=""
REPO_DESC=""
VISIBILITY="--private"
BRANCH="main"
COMMIT_MSG="init"

# ── Helpers ──────────────────────────────────────────────────────────────────
# Accepts either '<repo>' or '<owner>/<repo>' and sets REPO_NAME / REPO_OWNER.
parse_target() {
  local target="$1"

  if [[ "$target" != */* ]]; then
    REPO_NAME="$target"
  else
    REPO_OWNER="${target%%/*}"
    REPO_NAME="${target#*/}"
    if [[ -z "$REPO_OWNER" || "$REPO_NAME" == */* ]]; then
      REPO_NAME=""
    fi
  fi

  if [[ -z "$REPO_NAME" ]]; then
    echo "Error: invalid repository '$target'." >&2
    echo "Expected '<repo>' or '<owner>/<repo>'." >&2
    exit 1
  fi
}

# ── Argument parsing ─────────────────────────────────────────────────────────
TARGET_SET=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -n|--name)    parse_target "$2"; TARGET_SET=1; shift 2 ;;
    -d|--desc)    REPO_DESC="$2";   shift 2 ;;
    -p|--public)  VISIBILITY="--public"; shift ;;
    -b|--branch)  BRANCH="$2";      shift 2 ;;
    -m|--message) COMMIT_MSG="$2";  shift 2 ;;
    -h|--help)
      sed -n '3,20p' "$0" | sed 's/^# \{0,1\}//'
      exit 0 ;;
    -*)
      echo "Unknown option: $1"
      echo "Run 'ginit.sh --help' for usage."
      exit 1 ;;
    *)
      if [[ -n "$TARGET_SET" ]]; then
        echo "Error: repository already specified, unexpected argument: $1" >&2
        exit 1
      fi
      parse_target "$1"; TARGET_SET=1; shift ;;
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

# ── Detect GitHub username dynamically (unless an owner was given) ───────────
if [[ -z "$REPO_OWNER" ]]; then
  REPO_OWNER=$(gh api user --jq '.login' 2>/dev/null)
  if [[ -z "$REPO_OWNER" ]]; then
    echo "Error: Could not determine your GitHub username." >&2
    exit 1
  fi
fi

FULL_NAME="$REPO_OWNER/$REPO_NAME"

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
CREATE_ARGS=("$FULL_NAME" "$VISIBILITY" --source=. --remote=origin --push)

if [[ -n "$REPO_DESC" ]]; then
  CREATE_ARGS+=(--description "$REPO_DESC")
fi

gh repo create "${CREATE_ARGS[@]}"

# ── Done ──────────────────────────────────────────────────────────────────────
echo ""
echo "✓ Repository ready: https://github.com/$FULL_NAME"
