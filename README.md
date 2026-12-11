# Workstation Architecture and Migration Guide

This document describes the tooling hierarchy, daily workflows, and the migration procedure for macOS workstations.

---

## 1. Tooling Hierarchy

To prevent runtime conflicts and broken environments, maintain strict boundaries between tools:

```
┌─────────────────────────────────────────────────────────────┐
│ 1. Homebrew (macOS System & Core Binaries)                   │
│    • GUI Applications: Rancher, iTerm2                      │
│    • Compiled CLI tools: git, gh, jq, fzf, starship, ripgrep│
│    • System managers: mise, uv                              │
└──────────────────────┬──────────────────────────────────────┘
                       │ installs
       ┌───────────────┴───────────────┐
       ▼                               ▼
┌───────────────────────────┐   ┌───────────────────────────┐
│ 2. mise (Polyglot Tools)  │   │ 3. uv (Python Ecosystem)  │
│    • Terraform / OpenTofu │   │    • Python runtimes      │
│    • Node.js              │   │    • Python CLI tools     │
│    • Go                   │   │    • Project .venv & deps │
└───────────────────────────┘   └─────────────┬─────────────┘
                                              │ executes
                                              ▼
                                ┌───────────────────────────┐
                                │ 4. poetry (Legacy Repos)  │
                                │    • Isolated via uvx     │
                                └───────────────────────────┘
```

### Responsibility Matrix

| Tool | Scope | Do Use For | Do NOT Use For |
| :--- | :--- | :--- | :--- |
| **Homebrew** | OS level | GUI casks, compiled binaries (`git`, `jq`, `gh`), `mise`, `uv` | Python packages, Python interpreters, Node packages |
| **mise** | Polyglot runtimes | Terraform versions, Node versions, Go versions | Project virtual environments, Python dependencies |
| **uv** | Python engine & packages | Python interpreter versions, virtual environments, ad-hoc scripts, Python CLI tools | Non-Python runtimes |
| **poetry** | Legacy repos | Repositories with an existing `poetry.lock` | New projects, global tool installation |

---

## 2. Daily Workflows

### Python Runtime Management
Let `uv` manage Python interpreter binaries. Do not use `pyenv` or `brew install python@3.x`.

```zsh
# List available Python versions
uv python list

# Install required Python versions
uv python install 3.11 3.12

# Pin a Python version in the current directory
uv python pin 3.11
```

### Project Development

#### Case A: New or Modern Python Project
```zsh
# Initialize a new project
uv init my-project
cd my-project

# Add dependencies
uv add google-cloud-bigquery pandas

# Add development dependencies
uv add --dev pytest ruff

# Run tests or applications inside the environment
uv run pytest
uv run python main.py
```

#### Case B: Legacy Repository with `poetry.lock`
Do not install Poetry globally. Run Poetry inside an isolated cache with `uvx`:

```zsh
# Install project dependencies
uvx poetry install

# Run commands within the Poetry environment
uvx poetry run pytest
uvx poetry run python main.py
```

#### Case C: Single-File Script (No Project Folder)
Do not create temporary virtual environments. Use inline dependencies:

```zsh
uv run --with "google-cloud-bigquery,pandas" script.py
```

### Global CLI Tools (e.g., Ruff, Marimo, Pre-commit)
Do not use `pip install --user` or `pipx`. Use `uv tool`:

```zsh
# Install a tool globally into ~/.local/bin
uv tool install ruff
uv tool install marimo
uv tool install pre-commit

# Update all installed tools
uv tool upgrade --all
```

### Polyglot Tools (Terraform, Node)
Manage multi-language versions with `mise`:

```zsh
# Install and pin Terraform locally in a repo
mise use terraform@1.8.5

# Install and pin Node.js
mise use node@20
```

---

## 3. Dotfiles Structure

Configuration files are grouped by component. Symlinks point from `$HOME` to this repository:

```
dotfiles/
├── Brewfile                  # Homebrew bundle dump
├── README.md                 # Migration and tooling guide
├── install.sh                # Automated setup script
├── .gitignore                # Excludes local files and backups
├── git/
│   ├── .gitconfig            # Base Git configuration
│   └── .gitconfig-work       # Work Git configuration override
├── zsh/
│   ├── .zprofile             # Homebrew shellenv
│   ├── .zshenv               # Compiler flags, sops functions, PATH
│   └── .zshrc                # Plugins, prompt, aliases
├── config/
│   ├── starship.toml         # Terminal prompt styling
│   └── mise/
│       └── config.toml       # Polyglot tool versions
└── hammerspoon/
    └── init.lua              # Window management rules
```

### Local Overrides (Uncommitted)
Machine-specific variables and credentials must not be committed to Git. The shell configs source `.local` files automatically when present:
* `~/.zshrc.local`: Local shell aliases and non-portable variables.
* `~/.zshenv.local`: Local secrets and environment tokens.
* `~/.gitconfig.local`: Local Git identity, signing keys, or work emails.

### Excluded Items (Never Track in Git)
* SSH keys: `~/.ssh/`
* Encryption keys: `~/.age/`, `*.pem`, `*.json`
* Cloud credentials: `~/.config/gcloud/`, `~/.aws/`, `~/.kube/config`, `~/.databricks/`
* Shell history files: `~/.zsh_history`, `~/.lesshst`

---

## 4. New Mac Setup Procedure

Follow these steps in sequence on a new machine:

### Step 1: Install Xcode Command Line Tools
```zsh
xcode-select --install
```

### Step 2: Install Homebrew
```zsh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### Step 3: Clone Repository
```zsh
git clone git@github.com:Ge0r6eC/dotfiles.git ~/Documents/Repos/dotfiles
```

### Step 4: Run Bootstrap Script
```zsh
cd ~/Documents/Repos/dotfiles

# Option A: Link configuration files and install all Homebrew packages
./install.sh --all

# Option B: Link configuration files only
./install.sh --links
```

### Step 5: Install Python Runtimes
```zsh
uv python install 3.11 3.12
```

### Step 6: Authenticate Cloud SDKs
Authenticate credentials manually. Do not copy credential files between machines:
```zsh
gh auth login
gcloud auth login --update-adc
```
