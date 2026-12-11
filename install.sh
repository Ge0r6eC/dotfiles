#!/usr/bin/env bash
# ==============================================================================
# Workstation Bootstrap Script
# Links configuration files from repository to the user home directory.
# Backs up existing files before link operation.
# ==============================================================================

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles_backup/$(date +%Y%m%d_%H%M%S)"

log_info() {
  printf "[\033[0;34mINFO\033[0m] %s\n" "$1"
}

log_success() {
  printf "[\033[0;32mOK\033[0m] %s\n" "$1"
}

log_warn() {
  printf "[\033[0;33mWARN\033[0m] %s\n" "$1"
}

# Link a source file to a destination path
link_file() {
  local src="$1"
  local dest="$2"

  if [ ! -f "$src" ] && [ ! -d "$src" ]; then
    log_warn "Source file does not exist: $src"
    return 1
  fi

  # Create destination directory if it does not exist
  local dest_dir
  dest_dir="$(dirname "$dest")"
  if [ ! -d "$dest_dir" ]; then
    mkdir -p "$dest_dir"
  fi

  # Check if destination exists and is not a symlink to src
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    local current_target=""
    if [ -L "$dest" ]; then
      current_target="$(readlink "$dest" || true)"
    fi

    if [ "$current_target" = "$src" ]; then
      log_success "Already linked: $dest -> $src"
      return 0
    fi

    # Backup real file or different symlink
    mkdir -p "$BACKUP_DIR"
    mv "$dest" "$BACKUP_DIR/"
    log_info "Moved existing file to backup: $BACKUP_DIR/$(basename "$dest")"
  fi

  ln -sfn "$src" "$dest"
  log_success "Linked: $dest -> $src"
}

# Initialize local override file if it does not exist
init_local_override() {
  local file="$1"
  local template="$2"

  if [ ! -f "$file" ]; then
    printf "%s\n" "$template" > "$file"
    log_info "Created local template: $file"
  fi
}

# Install Oh-My-Zsh framework if not present
install_oh_my_zsh() {
  if [ ! -d "$HOME/.oh-my-zsh" ]; then
    log_info "Installing Oh-My-Zsh..."
    if command -v curl >/dev/null 2>&1; then
      KEEP_ZSHRC=yes RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
      log_success "Oh-My-Zsh installed."
    else
      log_warn "curl is not installed. Cannot install Oh-My-Zsh."
    fi
  else
    log_success "Oh-My-Zsh is already installed."
  fi
}

install_links() {
  install_oh_my_zsh

  log_info "Starting link process..."

  link_file "$DOTFILES_DIR/zsh/.zprofile" "$HOME/.zprofile"
  link_file "$DOTFILES_DIR/zsh/.zshenv" "$HOME/.zshenv"
  link_file "$DOTFILES_DIR/zsh/.zshrc" "$HOME/.zshrc"
  link_file "$DOTFILES_DIR/git/.gitconfig" "$HOME/.gitconfig"
  link_file "$DOTFILES_DIR/git/.gitconfig-work" "$HOME/.gitconfig-work"
  link_file "$DOTFILES_DIR/config/starship.toml" "$HOME/.config/starship.toml"
  link_file "$DOTFILES_DIR/config/mise/config.toml" "$HOME/.config/mise/config.toml"
  link_file "$DOTFILES_DIR/hammerspoon/init.lua" "$HOME/.hammerspoon/init.lua"

  # Initialize local override templates (not tracked by Git)
  init_local_override "$HOME/.zshrc.local" "# Local interactive shell overrides (not tracked by Git)"
  init_local_override "$HOME/.zshenv.local" "# Local environment variables and secrets (not tracked by Git)"
  init_local_override "$HOME/.gitconfig.local" "# Local git overrides (e.g., signing keys, alternative emails)"

  log_success "All configuration files linked successfully."
  log_info "Run 'exec zsh -l' to activate the shell environment."
}

install_brew() {
  # Activate Homebrew in current session if binary is present
  if ! command -v brew >/dev/null 2>&1; then
    if [ -x "/opt/homebrew/bin/brew" ]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [ -x "/usr/local/bin/brew" ]; then
      eval "$(/usr/local/bin/brew shellenv)"
    fi
  fi

  if ! command -v brew >/dev/null 2>&1; then
    log_warn "Homebrew is not installed. Install Homebrew first."
    return 1
  fi

  log_info "Installing packages from Brewfile..."
  brew bundle --file="$DOTFILES_DIR/Brewfile"
  log_success "Homebrew packages installed."
}

show_help() {
  cat << EOF
Usage: $(basename "$0") [options]

Options:
  --links     Link configuration files to home directory (default action)
  --brew      Run brew bundle to install packages from Brewfile
  --all       Link configuration files and install Homebrew packages
  -h, --help  Show this help message
EOF
}

main() {
  local action="${1:---links}"

  case "$action" in
    --links)
      install_links
      ;;
    --brew)
      install_brew
      ;;
    --all)
      install_links
      install_brew
      ;;
    -h|--help)
      show_help
      ;;
    *)
      log_warn "Unknown option: $action"
      show_help
      exit 1
      ;;
  esac
}

main "$@"
