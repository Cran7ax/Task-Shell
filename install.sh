#!/usr/bin/env bash

set -u

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

QS_CONFIG_DIR="${HOME}/.config/quickshell"
II_DIR="${QS_CONFIG_DIR}/ii"

TODO_MODULE_DIR="${II_DIR}/modules/ii/sidebarRight/todo"
TODO_SERVICE_DIR="${II_DIR}/services"

GOOGLE_TASKS_DIR="${HOME}/.config/quickshell-google-tasks"
VENV_DIR="${GOOGLE_TASKS_DIR}/venv"

BACKUP_DIR="${GOOGLE_TASKS_DIR}/backups/$(date +%Y%m%d-%H%M%S)"

SOURCE_TASK_LIST="${PROJECT_DIR}/qml/sidebarRight/todo/TaskList.qml"
SOURCE_TODO_WIDGET="${PROJECT_DIR}/qml/sidebarRight/todo/TodoWidget.qml"
SOURCE_TODO_SERVICE="${PROJECT_DIR}/qml/services/Todo.qml"
SOURCE_SYNC="${PROJECT_DIR}/python/sync.py"
REQUIREMENTS="${PROJECT_DIR}/requirements.txt"


# ============================================================
# Colors
# ============================================================

if [[ -t 1 ]]; then
    RESET=$'\033[0m'
    BOLD=$'\033[1m'
    DIM=$'\033[2m'

    RED=$'\033[31m'
    GREEN=$'\033[32m'
    YELLOW=$'\033[33m'
    BLUE=$'\033[34m'
    MAGENTA=$'\033[35m'
    CYAN=$'\033[36m'
else
    RESET=""
    BOLD=""
    DIM=""

    RED=""
    GREEN=""
    YELLOW=""
    BLUE=""
    MAGENTA=""
    CYAN=""
fi


# ============================================================
# UI helpers
# ============================================================

banner() {
    printf '\n'
    printf "${CYAN}${BOLD}"
    printf '╔══════════════════════════════════════════════╗\n'
    printf '║                                              ║\n'
    printf '║        Google Tasks for Quickshell           ║\n'
    printf '║            ii Theme Integration              ║\n'
    printf '║                                              ║\n'
    printf '╚══════════════════════════════════════════════╝\n'
    printf "${RESET}"
}


section() {
    printf '\n'
    printf "${BLUE}${BOLD}━━━ %s ━━━${RESET}\n" "$1"
}


step() {
    printf "${CYAN}→${RESET} %s\n" "$1"
}


success() {
    printf "${GREEN}✓${RESET} %s\n" "$1"
}


warning() {
    printf "${YELLOW}!${RESET} %s\n" "$1"
}


error() {
    printf "${RED}✗ ERROR:${RESET} %s\n" "$1" >&2
}


note() {
    printf "${DIM}  %s${RESET}\n" "$1"
}


die() {
    error "$1"
    exit 1
}


backup_file() {
    local file="$1"

    if [[ -f "$file" ]]; then
        mkdir -p "$BACKUP_DIR"

        cp -- "$file" "$BACKUP_DIR/"

        success "Backed up $(basename "$file")"
    fi
}


confirm_installation() {
    printf '\n'

    warning "This integration will update the following ii files:"
    printf '\n'

    printf "  ${CYAN}•${RESET} %s\n" \
        "${TODO_MODULE_DIR}/TaskList.qml"

    printf "  ${CYAN}•${RESET} %s\n" \
        "${TODO_MODULE_DIR}/TodoWidget.qml"

    printf "  ${CYAN}•${RESET} %s\n" \
        "${TODO_SERVICE_DIR}/Todo.qml"

    printf '\n'
    note "Existing files will be backed up before anything is replaced."
    note "Your Google OAuth credentials and token will never be overwritten."

    printf '\n'
    printf "${YELLOW}${BOLD}Continue with installation? [Y/n] ${RESET}"

    local answer=""
    read -r answer

    case "${answer}" in
        ""|y|Y|yes|YES|Yes)
            printf '\n'
            success "Installation confirmed"
            ;;
        *)
            printf '\n'
            warning "Installation cancelled. No files were changed."
            exit 0
            ;;
    esac
}


# ============================================================
# Start
# ============================================================

banner


section "Checking system requirements"

step "Checking Quickshell"

if ! command -v quickshell >/dev/null 2>&1; then
    error "Quickshell was not found in PATH."
    note "Install Quickshell before installing this integration."
    exit 1
fi

success "Quickshell found"


step "Checking ii configuration"

if [[ ! -d "$II_DIR" ]]; then
    error "The ii Quickshell configuration was not found."
    note "Expected: $II_DIR"
    note "This integration currently supports the ii Quickshell configuration."
    exit 1
fi

success "ii configuration found"


step "Checking Python"

if ! command -v python3 >/dev/null 2>&1; then
    error "python3 was not found."
    note "Install Python 3 before continuing."
    exit 1
fi

success "Python found"


step "Checking project files"

if [[ ! -f "$SOURCE_TASK_LIST" ]] || \
   [[ ! -f "$SOURCE_TODO_WIDGET" ]] || \
   [[ ! -f "$SOURCE_TODO_SERVICE" ]] || \
   [[ ! -f "$SOURCE_SYNC" ]] || \
   [[ ! -f "$REQUIREMENTS" ]]; then

    error "The project repository appears incomplete."
    note "Run the installer from a complete quickshell-google-tasks repository."
    exit 1
fi

success "Project files verified"


# ============================================================
# Confirmation
# ============================================================

confirm_installation


# ============================================================
# Directories
# ============================================================

section "Preparing directories"

step "Creating ii Todo directories"

mkdir -p "$TODO_MODULE_DIR"
mkdir -p "$TODO_SERVICE_DIR"

success "ii directories ready"


step "Creating Google Tasks config directory"

mkdir -p "$GOOGLE_TASKS_DIR"
chmod 700 "$GOOGLE_TASKS_DIR"

success "Config directory ready"
note "$GOOGLE_TASKS_DIR"


# ============================================================
# Backup
# ============================================================

section "Creating backups"

BACKUP_CREATED=false

if [[ -f "${TODO_MODULE_DIR}/TaskList.qml" ]] || \
   [[ -f "${TODO_MODULE_DIR}/TodoWidget.qml" ]] || \
   [[ -f "${TODO_SERVICE_DIR}/Todo.qml" ]] || \
   [[ -f "${GOOGLE_TASKS_DIR}/sync.py" ]]; then

    BACKUP_CREATED=true

    backup_file "${TODO_MODULE_DIR}/TaskList.qml"
    backup_file "${TODO_MODULE_DIR}/TodoWidget.qml"
    backup_file "${TODO_SERVICE_DIR}/Todo.qml"
    backup_file "${GOOGLE_TASKS_DIR}/sync.py"

    printf '\n'
    success "Backup complete"
    note "$BACKUP_DIR"
else
    note "No existing files needed a backup."
fi


# ============================================================
# Install QML
# ============================================================

section "Installing Quickshell integration"

step "Installing TaskList.qml"

cp -- "$SOURCE_TASK_LIST" \
    "${TODO_MODULE_DIR}/TaskList.qml"

success "TaskList.qml installed"


step "Installing TodoWidget.qml"

cp -- "$SOURCE_TODO_WIDGET" \
    "${TODO_MODULE_DIR}/TodoWidget.qml"

success "TodoWidget.qml installed"


step "Installing Todo.qml service"

cp -- "$SOURCE_TODO_SERVICE" \
    "${TODO_SERVICE_DIR}/Todo.qml"

success "Todo.qml installed"


# ============================================================
# Install backend
# ============================================================

section "Installing Google Tasks backend"

step "Installing sync.py"

cp -- "$SOURCE_SYNC" \
    "${GOOGLE_TASKS_DIR}/sync.py"

chmod 700 "${GOOGLE_TASKS_DIR}/sync.py"

success "Google Tasks backend installed"


# ============================================================
# Python environment
# ============================================================

section "Setting up Python environment"

if [[ ! -d "$VENV_DIR" ]]; then
    step "Creating Python virtual environment"

    python3 -m venv "$VENV_DIR"

    success "Virtual environment created"
else
    success "Existing virtual environment found"
fi


step "Installing Python dependencies"

"${VENV_DIR}/bin/python" -m pip install \
    --upgrade pip

"${VENV_DIR}/bin/python" -m pip install \
    -r "$REQUIREMENTS"

success "Python dependencies ready"


# ============================================================
# OAuth
# ============================================================

section "Checking Google OAuth"

if [[ ! -f "${GOOGLE_TASKS_DIR}/client_secret.json" ]]; then
    warning "Google OAuth credentials are not configured."

    printf '\n'
    printf "  Expected location:\n"
    printf "  ${CYAN}%s${RESET}\n" \
        "${GOOGLE_TASKS_DIR}/client_secret.json"

    printf '\n'
    note "The installer does not create, download, or overwrite OAuth credentials."
    note "Add your own client_secret.json to continue with Google syncing."
else
    chmod 600 "${GOOGLE_TASKS_DIR}/client_secret.json"

    success "OAuth credentials found"
    success "Credentials secured with chmod 600"
fi


if [[ -f "${GOOGLE_TASKS_DIR}/token.json" ]]; then
    chmod 600 "${GOOGLE_TASKS_DIR}/token.json"

    success "Existing Google login preserved"
    success "Token secured with chmod 600"
else
    note "No Google login token found yet."
    note "You will authenticate with Google when the backend is first used."
fi


# ============================================================
# Verification
# ============================================================

section "Verifying installation"

step "Checking Python backend syntax"

"${VENV_DIR}/bin/python" \
    -m py_compile \
    "${GOOGLE_TASKS_DIR}/sync.py"

success "Python backend verified"


step "Checking installed files"

for file in \
    "${TODO_MODULE_DIR}/TaskList.qml" \
    "${TODO_MODULE_DIR}/TodoWidget.qml" \
    "${TODO_SERVICE_DIR}/Todo.qml" \
    "${GOOGLE_TASKS_DIR}/sync.py"
do
    if [[ ! -f "$file" ]]; then
        die "Installation verification failed: $file is missing."
    fi
done

success "All integration files verified"


# ============================================================
# Final summary
# ============================================================

printf '\n'
printf "${GREEN}${BOLD}"
printf '╔══════════════════════════════════════════════╗\n'
printf '║                                              ║\n'
printf '║          Installation Complete ✓             ║\n'
printf '║                                              ║\n'
printf '╚══════════════════════════════════════════════╝\n'
printf "${RESET}"

printf '\n'

printf "${BOLD}Installed:${RESET}\n"
printf "  ${GREEN}✓${RESET} Quickshell Todo integration\n"
printf "  ${GREEN}✓${RESET} Google Tasks Python backend\n"
printf "  ${GREEN}✓${RESET} Python virtual environment\n"

printf '\n'

printf "${BOLD}Config:${RESET}\n"
printf "  ${CYAN}%s${RESET}\n" "$GOOGLE_TASKS_DIR"

if [[ "$BACKUP_CREATED" == true ]]; then
    printf '\n'
    printf "${BOLD}Backup:${RESET}\n"
    printf "  ${CYAN}%s${RESET}\n" "$BACKUP_DIR"
fi

printf '\n'

if [[ ! -f "${GOOGLE_TASKS_DIR}/client_secret.json" ]]; then
    printf "${YELLOW}${BOLD}Next step:${RESET}\n"
    printf "  Add your Google OAuth client_secret.json\n"
    printf "  to the config directory before syncing.\n"
else
    printf "${GREEN}${BOLD}OAuth:${RESET}\n"
    printf "  Credentials configured and secured.\n"

    if [[ -f "${GOOGLE_TASKS_DIR}/token.json" ]]; then
        printf "  Existing Google login preserved.\n"
    else
        printf "  Sign in with Google when syncing for the first time.\n"
    fi
fi

printf '\n'

printf "${MAGENTA}${BOLD}Next step:${RESET}\n"
printf "  Restart Quickshell to load Google Tasks.\n"

printf '\n'
