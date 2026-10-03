# ginit

A tiny Bash script that initializes a local Git repository and pushes it to GitHub in one command. No copy-pasting URLs, no manual `git remote add`.

> Fun fact: this repo was published using **ginit** 🤯

## Requirements

- [Git](https://git-scm.com)
- [GitHub CLI (`gh`)](https://cli.github.com) - authenticated via `gh auth login`

## Installation

```bash
# Clone or download the script, then make it executable
cd /tmp && curl -O https://raw.githubusercontent.com/fransallen/ginit/main/ginit.sh
chmod +x ginit.sh

# Install it to your PATH without the .sh extension
sudo cp ginit.sh /usr/local/bin/ginit && sudo chmod +x /usr/local/bin/ginit
```

## Usage

```
ginit [<owner>/<repo> | <repo>] [options]
```

Run inside the project directory you want to publish.

The optional positional argument sets where the repo is created. Pass just a
name (`ginit my-tool`) to create it under your own account, or `owner/repo`
(`ginit acme/my-tool`) to create it under another user or organization you have
access to. With no argument, the repo is created under your GitHub account
(detected via `gh`) using the current directory name.

| Option                    | Description                | Default                |
| ------------------------- | -------------------------- | ---------------------- |
| `-n`, `--name <n>`        | Repository name, optionally `<owner>/<repo>` | Current directory name |
| `-d`, `--desc <desc>`     | Repository description     | _(none)_               |
| `-p`, `--public`          | Make the repository public | Private                |
| `-b`, `--branch <branch>` | Default branch name        | `main`                 |
| `-m`, `--message <msg>`   | Initial commit message     | `init`                 |
| `-h`, `--help`            | Show help                  | -                      |

## Examples

```bash
# Quickest possible use - private repo, name from current directory
ginit

# Name the repo explicitly (created under your own account)
ginit my-awesome-tool

# Create it under an organization or another account you have access to
ginit acme/my-awesome-tool

# Public repo with a custom name and description
ginit --public --name my-awesome-tool --desc "Does something awesome"

# Custom branch and commit message
ginit --branch dev --message "initial commit"
```

## What it does

1. Checks that `git` and `gh` are installed
2. Checks that you are authenticated with GitHub CLI (`gh auth status`)
3. Detects your GitHub username automatically via the GitHub API (skipped when you pass an explicit `owner/repo`)
4. Runs `git init` (skipped if already initialized), `git add .`, and `git commit`
5. Creates the GitHub repository with `gh repo create` and pushes

## License

MIT
