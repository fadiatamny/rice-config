#!/usr/bin/env bash
set -euo pipefail

# ─── Colors ───────────────────────────────────────────────────────────────────
GREEN="\033[0;32m"
YELLOW="\033[0;33m"
CYAN="\033[0;36m"
RED="\033[0;31m"
BOLD="\033[1m"
RESET="\033[0m"

info()    { echo -e "${CYAN}[INFO]${RESET}  $*"; }
success() { echo -e "${GREEN}[OK]${RESET}    $*"; }
warn()    { echo -e "${YELLOW}[WARN]${RESET}  $*"; }
error()   { echo -e "${RED}[ERR]${RESET}   $*"; }

AI_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Central, non-secret configuration for the rice installers. Values in .env are
# exported so they are also available to the installers and runtimes they start.
load_env() {
    local env_file="$AI_DIR/.env"

    [[ -f "$env_file" ]] || return 0
    # shellcheck disable=SC1090
    set -a && source "$env_file" && set +a
}

UPDATE_MODE=false

usage() {
    echo "Usage: $(basename "$0") [--update]"
    echo "  --update  Refresh managed OpenCode and AI-development configuration only."
}

for arg in "$@"; do
    case "$arg" in
        --update) UPDATE_MODE=true ;;
        -h|--help) usage; exit 0 ;;
        *) error "Unknown option: $arg"; usage; exit 1 ;;
    esac
done

# Configuration-only updates do not install or configure runtimes, so they do
# not need the environment file.
if [[ "$UPDATE_MODE" != true ]]; then
    load_env
fi

default_ollama_models_dir() {
    if [[ -d /mnt && -w /mnt ]]; then
        printf '%s\n' "/mnt/ollama-models"
    else
        printf '%s\n' "$HOME/.ollama/models"
    fi
}

# OLLAMA_MODELS is the environment variable read by Ollama itself. Keep the
# *_DIR name as the user-facing setting so it is not confused with model tags.
OLLAMA_MODELS_DIR="${OLLAMA_MODELS_DIR:-${OLLAMA_MODELS:-$(default_ollama_models_dir)}}"
export OLLAMA_MODELS="$OLLAMA_MODELS_DIR"

# Override with a space-separated list, for example:
# OLLAMA_MODEL_TAGS="qwen3.8:27b qwen3.5:9b gemma4:e4b" ./ai.sh
OLLAMA_MODEL_TAGS="${OLLAMA_MODEL_TAGS:-qwen3.8:27b qwen3.5:9b gemma4:e4b}"
read -r -a OLLAMA_MODEL_LIST <<< "$OLLAMA_MODEL_TAGS"

# ─── Python check ─────────────────────────────────────────────────────────────
check_python() {
    if command -v python3 &>/dev/null; then
        success "Python3 found ($(python3 --version))"
        return 0
    fi

    error "Python3 is required for uvx / duckduckgo-mcp-server but was not found."
    echo ""

    local installed=false

    if command -v brew &>/dev/null; then
        echo -en "  ${BOLD}Install Python3 via Homebrew? [y/N]:${RESET} "
        read -r choice && echo ""
        [[ "$choice" =~ ^[Yy]$ ]] && brew install python3 && installed=true
    elif command -v apt &>/dev/null; then
        echo -en "  ${BOLD}Install Python3 via apt? [y/N]:${RESET} "
        read -r choice && echo ""
        [[ "$choice" =~ ^[Yy]$ ]] && sudo apt-get install -y python3 && installed=true
    elif command -v pacman &>/dev/null; then
        echo -en "  ${BOLD}Install Python3 via pacman? [y/N]:${RESET} "
        read -r choice && echo ""
        [[ "$choice" =~ ^[Yy]$ ]] && sudo pacman -S --noconfirm python && installed=true
    else
        error "No supported package manager found. Install Python3 manually: https://python.org"
        exit 1
    fi

    if ! command -v python3 &>/dev/null; then
        error "Python3 still not found. Re-run this script after installing Python3."
        exit 1
    fi

    success "Python3 installed ($(python3 --version))"
}

# ─── Install uv / uvx ────────────────────────────────────────────────────────
install_uv() {
    if command -v uvx &>/dev/null; then
        success "uvx already installed"
        return 0
    fi

    info "Installing uv (provides uvx for duckduckgo-mcp-server)..."
    curl -LsSf https://astral.sh/uv/install.sh | sh

    # Make uvx available in current session
    export PATH="$HOME/.local/bin:$PATH"

    if command -v uvx &>/dev/null; then
        success "uvx installed"
    else
        warn "uvx may need a shell restart to be found"
    fi
}

# ─── Install Ollama ───────────────────────────────────────────────────────────
install_ollama() {
    if command -v ollama &>/dev/null; then
        success "Ollama already installed"
        return 0
    fi

    info "Installing Ollama..."
    curl -fsSL https://ollama.com/install.sh | sh

    if command -v ollama &>/dev/null; then
        success "Ollama installed"
    else
        error "Ollama installation failed"
        return 1
    fi
}

# ─── Configure Ollama model storage ──────────────────────────────────────────
configure_ollama_model_storage() {
    export OLLAMA_MODELS="$OLLAMA_MODELS_DIR"

    if [[ "$(uname -s)" != "Linux" ]] || ! command -v systemctl &>/dev/null; then
        mkdir -p "$OLLAMA_MODELS_DIR"
        info "Ollama models will be stored in $OLLAMA_MODELS_DIR for this setup run."
        warn "Set OLLAMA_MODELS=$OLLAMA_MODELS_DIR in the Ollama service environment to persist it."
        return
    fi

    if ! systemctl cat ollama.service &>/dev/null; then
        mkdir -p "$OLLAMA_MODELS_DIR"
        info "Ollama models will be stored in $OLLAMA_MODELS_DIR for this setup run."
        warn "No system Ollama service found; persist OLLAMA_MODELS in the service that runs Ollama."
        return
    fi

    local service_user service_group
    service_user="$(systemctl show --property=User --value ollama.service)"
    service_user="${service_user:-root}"
    service_group="$(id -gn "$service_user")"

    info "Configuring Ollama model storage at $OLLAMA_MODELS_DIR..."
    sudo install -d -m 0755 -o "$service_user" -g "$service_group" "$OLLAMA_MODELS_DIR"
    sudo install -d -m 0755 /etc/systemd/system/ollama.service.d
    printf '[Service]\nEnvironment="OLLAMA_MODELS=%s"\n' "$OLLAMA_MODELS_DIR" |
        sudo tee /etc/systemd/system/ollama.service.d/override.conf >/dev/null
    sudo systemctl daemon-reload

    if systemctl is-active --quiet ollama.service; then
        sudo systemctl restart ollama.service
    fi

    success "Ollama models will be stored in $OLLAMA_MODELS_DIR"
}

# ─── Install opencode ─────────────────────────────────────────────────────────
install_opencode() {
    if command -v opencode &>/dev/null; then
        success "opencode already installed"
        return 0
    fi

    info "Installing opencode..."
    curl -fsSL https://opencode.ai/install | bash

    if command -v opencode &>/dev/null; then
        success "opencode installed"
    else
        warn "opencode may need a shell restart to be found"
    fi
}

# ─── Check AI copy sources and destinations before deployment ─────────────────
check_copy_dir() {
    local dest="$1"
    if [[ -L "$dest" || ( -e "$dest" && ! -d "$dest" ) ]]; then
        error "AI copy deployment requires a real directory at $dest. See README.md for Stow migration."
        return 1
    fi
    if [[ -d "$dest" && ! -x "$dest" ]]; then
        error "Cannot traverse AI copy destination directory: $dest"
        return 1
    fi
}

check_create_path() {
    local dest="$1" parent="${1%/*}"
    parent="${parent:-/}"
    while [[ ! -e "$parent" && ! -L "$parent" ]]; do
        [[ "$parent" != / ]] || break
        parent="${parent%/*}"
        parent="${parent:-/}"
    done
    if [[ ! -d "$parent" || ! -w "$parent" || ! -x "$parent" ]]; then
        error "Cannot create $dest: parent $parent must be writable and searchable."
        return 1
    fi
}

check_copy_entry() {
    local src="$1" dest="$2" omit="${3:-}" entry
    if [[ -L "$dest" || "$src" -ef "$dest" ]]; then
        error "Unsupported AI copy destination: $dest is a symlink or aliases its source. See README.md for Stow migration."
        return 1
    fi
    if [[ ! -e "$dest" ]]; then
        check_create_path "$dest" || return 1
    fi

    if [[ -d "$src" && ! -L "$src" ]]; then
        if [[ ! -r "$src" || ! -x "$src" ]]; then
            error "Cannot read or traverse AI copy source directory: $src"
            return 1
        fi
        check_copy_dir "$dest" || return 1
        # Check only paths the copy manages, not unrelated local files or tasks.
        for entry in "$src"/* "$src"/.[!.]* "$src"/..?*; do
            [[ -e "$entry" || -L "$entry" ]] || continue
            [[ "${entry##*/}" != "$omit" ]] || continue
            check_copy_entry "$entry" "$dest/${entry##*/}" || return 1
        done
    elif [[ ! -f "$src" || ! -r "$src" || -L "$src" ]]; then
        error "AI copy source must be a readable regular file or directory: $src"
        return 1
    elif [[ -e "$dest" && ! -f "$dest" ]]; then
        error "Incompatible AI copy destination: $dest. Resolve the conflict before copying."
        return 1
    elif [[ "$UPDATE_MODE" == true && -f "$dest" && ! -w "$dest" ]]; then
        error "Cannot overwrite AI copy destination file: $dest"
        return 1
    fi
}

check_required_ai_sources() {
    local path agent skill
    local -a required=(.config/opencode/opencode.jsonc .ai-development/POLICY.md)
    # These personas are referenced by opencode.jsonc.
    for agent in architect developer explorer janitor orchestrator summarizer; do
        required+=(".ai-development/agents/$agent/PERSONA.md")
    done
    # List every shipped skill explicitly so missing directories in a sparse
    # checkout cannot disappear from the completeness check. Keep this in sync
    # with .ai-development/skills when adding or removing a shipped skill.
    for skill in TLDR debug development-pipeline guideme handover model-routing \
        review session-summary state-tracker storage wait-what web-deep-search; do
        required+=(".ai-development/skills/$skill/SKILL.md")
    done
    for path in "${required[@]}"; do
        path="$AI_DIR/$path"
        if [[ ! -f "$path" || ! -r "$path" || ! -s "$path" || -L "$path" ]]; then
            error "Required AI source must be a nonempty readable regular file: $path"
            return 1
        fi
    done
}

check_legacy_removal() {
    local path="$1" parent="${1%/*}" entry
    if [[ ! -w "$parent" || ! -x "$parent" ]]; then
        error "Cannot remove legacy OpenCode path $path: parent $parent must be writable and searchable."
        return 1
    fi
    # In sticky directories an unprivileged user must own the parent or entry.
    # Bash's owner test follows symlinks, so do not use it to approve unlinking one.
    if [[ "$EUID" != 0 && -k "$parent" && ! -O "$parent" && ( -L "$path" || ! -O "$path" ) ]]; then
        error "Cannot verify permission to remove legacy OpenCode path $path from sticky directory $parent."
        return 1
    fi
    # Like the existing cleanup, do not traverse symlinks within the legacy tree.
    if [[ -d "$path" && ! -L "$path" ]]; then
        if [[ ! -r "$path" || ! -x "$path" ]]; then
            error "Cannot read or traverse legacy OpenCode directory: $path"
            return 1
        fi
        for entry in "$path"/* "$path"/.[!.]* "$path"/..?*; do
            [[ -e "$entry" || -L "$entry" ]] || continue
            check_legacy_removal "$entry" || return 1
        done
    fi
}

check_copy_tree() {
    local src="$1" dest="$2"
    # Full setup retains its optional missing-source behavior.
    if [[ "$UPDATE_MODE" != true && ! -d "$src" && ! -L "$src" ]]; then
        check_copy_dir "$dest"
    else
        check_copy_entry "$src" "$dest" "${3:-}"
    fi
}

preflight_ai_copy() {
    local opencode_dest="$HOME/.config/opencode" legacy
    if [[ "$UPDATE_MODE" == true ]]; then
        check_required_ai_sources || return 1
    fi
    check_copy_dir "$HOME/.config" || return 1
    check_copy_tree "$AI_DIR/.config/opencode" "$opencode_dest" || return 1
    check_copy_tree "$AI_DIR/.ai-development" "$HOME/.ai-development" tasks || return 1
    if [[ "$UPDATE_MODE" == true ]]; then
        # Legacy cleanup also touches this path, even if it is not in the source.
        check_copy_dir "$opencode_dest/skills" || return 1
        legacy="$opencode_dest/skills/fadi"
        if [[ -L "$legacy" ]]; then
            error "Unsupported legacy OpenCode link: $legacy. See README.md for Stow migration."
            return 1
        fi
        if [[ -e "$legacy" ]]; then
            check_legacy_removal "$legacy" || return 1
        fi
    fi
}

# ─── Deploy OpenCode configuration ────────────────────────────────────────────
cleanup_legacy_opencode() {
    local dest="$1"

    # Only remove paths previously managed by this repository.
    rm -rf "$dest/skills/fadi"
    rmdir "$dest/skills" 2>/dev/null || true
}

deploy_opencode_configs() {
    local src="$AI_DIR/.config/opencode"
    local dest="$HOME/.config/opencode"

    if [[ ! -d "$src" || -z "$(ls -A "$src")" ]]; then
        if [[ "$UPDATE_MODE" == true ]]; then
            error "Required AI source tree became unavailable: $src"
            return 1
        fi
        warn "No opencode configs found in $src — skipping"
        return 0
    fi

    # Existing file-based agents can conflict with directly configured agents.
    if [[ -d "$dest/agents" ]]; then
        warn "Existing OpenCode agent files in $dest/agents are preserved; review conflicts and clean up manually if desired."
    fi

    if [[ "$UPDATE_MODE" == true ]]; then
        info "Updating managed OpenCode configuration..."
        mkdir -p "$dest"
        cleanup_legacy_opencode "$dest"
        cp -r "$src/." "$dest/"
        success "Managed OpenCode configuration updated"
    else
        info "Adding missing OpenCode configs..."
        mkdir -p "$dest"
        cp -R -n "$src/." "$dest/"
        success "Missing OpenCode configs added to $dest"
    fi
}

# ─── Deploy AI development definitions ────────────────────────────────────────
deploy_ai_development() {
    local src="$AI_DIR/.ai-development"
    local dest="$HOME/.ai-development"

    if [[ ! -d "$src" || -z "$(ls -A "$src")" ]]; then
        if [[ "$UPDATE_MODE" == true ]]; then
            error "Required AI source tree became unavailable: $src"
            return 1
        fi
        warn "No AI development definitions found in $src — skipping"
        return 0
    fi

    mkdir -p "$dest"
    # Task records are user state, not managed configuration.
    local entry
    for entry in "$src"/* "$src"/.[!.]* "$src"/..?*; do
        [[ -e "$entry" || -L "$entry" ]] || continue
        [[ "${entry##*/}" != tasks ]] || continue
        if [[ "$UPDATE_MODE" == true ]]; then
            cp -R "$entry" "$dest/"
        else
            cp -R -n "$entry" "$dest/"
        fi
    done
    success "AI development definitions copied; local tasks preserved"
}

# ─── Pull Ollama models ───────────────────────────────────────────────────────
pull_models() {
    echo -en "  ${BOLD}Pull Ollama models? (${OLLAMA_MODEL_TAGS}) [y/N]:${RESET} "
    read -r pull_choice
    echo ""

    if [[ ! "$pull_choice" =~ ^[Yy]$ ]]; then
        info "Skipping model downloads"
        return 0
    fi

    for model in "${OLLAMA_MODEL_LIST[@]}"; do
        if ollama list 2>/dev/null | grep -q "^${model}"; then
            success "$model already pulled"
            continue
        fi

        info "Pulling ${BOLD}${model}${RESET}..."
        if ollama pull "$model"; then
            success "$model ready"
        else
            error "Failed to pull $model"
        fi
        echo ""
    done
}

# ─── Main ─────────────────────────────────────────────────────────────────────
main() {
    echo ""
    echo -e "${CYAN}${BOLD}  🤖 AI Environment Setup${RESET}"
    echo ""

    if [[ "$UPDATE_MODE" == true ]]; then
        warn 'Matching managed files in ~/.ai-development may be overwritten; local tasks are preserved.'
        warn 'Matching files in ~/.config/opencode may be overwritten; legacy skills/fadi may be removed. Existing agent files are preserved.'
        if [[ ! -t 0 ]]; then
            error "Update requires interactive confirmation; no changes made."
            return 1
        fi
        local choice
        echo -en "  ${BOLD}Proceed with update? [y/N]:${RESET} "
        if ! read -r choice || [[ ! "$choice" =~ ^([Yy]|[Yy][Ee][Ss])$ ]]; then
            echo ""
            info "Update cancelled; no changes made."
            return 1
        fi
        echo ""
        preflight_ai_copy || return 1
        info "Updating managed AI configuration only..."
        deploy_opencode_configs
        deploy_ai_development
        success "Managed AI configuration updated. OpenCode reloads active configuration automatically."
        return
    fi

    preflight_ai_copy || return 1
    check_python
    echo ""

    install_uv
    echo ""

    install_ollama
    echo ""

    configure_ollama_model_storage
    echo ""

    install_opencode
    echo ""

    deploy_opencode_configs
    echo ""

    deploy_ai_development
    echo ""

    pull_models

    echo ""
    success "AI environment ready. Restart your terminal if needed."
}

main
