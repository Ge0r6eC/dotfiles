# ============================================================================
# ~/.zshenv
# Contains environment variables for all shell sessions (including scripts)
# ============================================================================

# Local bin (where uv installs tools - modifies $PATH)
if [ -f "$HOME/.local/bin/env" ]; then
  . "$HOME/.local/bin/env"
fi

# Build Dependencies (for packages that need compilation)
export LDFLAGS="-L/opt/homebrew/opt/freetds/lib -L/opt/homebrew/opt/openssl@3/lib"
export CFLAGS="-I/opt/homebrew/opt/freetds/include"
export CPPFLAGS="-I/opt/homebrew/opt/openssl@3/include"

# Docker build optimizations
export DOCKER_BUILDKIT=1
export COMPOSE_DOCKER_CLI_BUILD=1

# Less pager settings
export PAGER="less -FRSX"

export ZSH_AUTOSUGGEST_STRATEGY=(history completion)
export SOPS_AGE_KEY_FILE="$HOME/.age/key.txt"

# Aliases & Functions
ai() {
    local -x GEMINI_API_KEY
    if command -v sops >/dev/null 2>&1 && [ -f "$HOME/access.age.json" ]; then
        GEMINI_API_KEY=$(sops --decrypt "$HOME/access.age.json" | jq -r .GEMINI_API_KEY)
    fi

    # Enable the macOS native sandbox
    local -x GEMINI_SANDBOX=false

    # Explicitly allow the CLI to read/write its own configuration and log folder
    local -x SANDBOX_MOUNTS="$HOME/.gemini:/root/.gemini:rw"

    # Trust the workspace
    local -x GEMINI_CLI_TRUST_WORKSPACE=true

    local gemini_bin
    gemini_bin="$(command -v gemini 2>/dev/null || echo "$HOME/.nvm/versions/node/v22.23.2/bin/gemini")"
    "$gemini_bin" "$@"
}

openc() {
    local key=""
    if command -v sops >/dev/null 2>&1 && [ -f "$HOME/access.age.json" ]; then
        key=$(sops --decrypt "$HOME/access.age.json" | jq -r .GEMINI_API_KEY)
    fi
    local -x GEMINI_API_KEY="$key"
    local -x GOOGLE_GENERATIVE_AI_API_KEY="$key"
    local -x GOOGLE_API_KEY="$key"

    local -x SEATBELT_PROFILE=strict-open

    opencode "$@"
}

# Local environment overrides (uncommitted secrets and machine-specific variables)
[[ -f "$HOME/.zshenv.local" ]] && source "$HOME/.zshenv.local"
