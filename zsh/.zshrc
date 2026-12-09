# ============================================================================
# ~/.zshrc
# Contains configurations for interactive terminal sessions
# ============================================================================

# Path to your oh-my-zsh installation
export ZSH="$HOME/.oh-my-zsh"

# Theme (will be overridden by Starship at the end)
ZSH_THEME="robbyrussell"

# Enable command auto-correction
ENABLE_CORRECTION="true"

# Oh-my-zsh plugins
plugins=(
  git
  vscode
  sublime
)

if [ -f "$ZSH/oh-my-zsh.sh" ]; then
  source "$ZSH/oh-my-zsh.sh"
fi

# ============================================================================
# PYTHON & PACKAGE MANAGEMENT
# ============================================================================

# Python aliases - use pip3/python3 explicitly
alias pip='pip3'
alias python='python3'

# Disable auto-correct for tools that have their own syntax
alias sqlfluff='nocorrect sqlfluff'

# ============================================================================
# VERSION MANAGERS
# ============================================================================

# mise - handles Python, Node, and other language versions per-project
if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate zsh)"
fi

# nvm - Node version manager (loaded via mise if needed, but keeping for compatibility)
export NVM_DIR="$HOME/.nvm"
[ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"
[ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"

# ============================================================================
# COMPLETIONS
# ============================================================================

autoload -U +X bashcompinit && bashcompinit
if [ -f "/opt/homebrew/bin/terraform" ]; then
  complete -o nospace -C /opt/homebrew/bin/terraform terraform
fi

# ============================================================================
# CUSTOM FUNCTIONS & ALIASES
# ============================================================================

# VSCode opener
code() {
  VSCODE_CWD="$PWD" open -n -b "com.microsoft.VScode" --args "$@"
}

# Sublime Text alias
alias subl="open -a /Applications/Sublime\ Text.app"

# Fuzzy cd into repo directories
fcd() {
  local home_dev_dir="$HOME/Documents/Repos"
  local target_dir
  target_dir=$(find "$home_dev_dir" -maxdepth 2 -type d 2>/dev/null | grep -v "/\." | sort | uniq | fzf +m -1 -e -i --query "${1:-}")
  if [ -n "$target_dir" ]; then
    cd "$target_dir" || return
  fi
}

# Fix docker paths
alias fix_docker="docker context use rancher-desktop && \
rm ~/.docker/cli-plugins/docker-buildx && \
rm ~/.docker/cli-plugins/docker-compose && \
ln -s ~/.rd/bin/docker-buildx ~/.docker/cli-plugins/docker-buildx && \
ln -s ~/.rd/bin/docker-compose ~/.docker/cli-plugins/docker-compose"

# ============================================================================
# PROMPT
# ============================================================================

if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

# Rancher Desktop binaries if present
if [ -d "$HOME/.rd/bin" ]; then
  export PATH="$HOME/.rd/bin:$PATH"
fi

# ============================================================================
# LOCAL OVERRIDES (Uncommitted)
# ============================================================================
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
