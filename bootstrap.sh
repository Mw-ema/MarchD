#!/usr/bin/env bash
# arch-setup bootstrap — run on fresh Arch install
# Usage: curl -fsSL https://raw.githubusercontent.com/Mw-ema/MarchD/main/arch-setup/bootstrap.sh | bash
# Or: git clone https://github.com/Mw-ema/MarchD && cd MarchD/arch-setup && ./bootstrap.sh

set -euo pipefail

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info()  { echo -e "${BLUE}[INFO]${NC} $*"; }
log_ok()    { echo -e "${GREEN}[OK]${NC}  $*"; }
log_warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
log_error() { echo -e "${RED}[ERROR]${NC} $*"; }

# Configuration
REPO_URL="https://github.com/Mw-ema/MarchD"
REPO_BRANCH="main"
SETUP_DIR="${HOME}/.local/share/arch-setup"
PLAYBOOK_DIR="${SETUP_DIR}/ansible"

# Detect if running from cloned repo or curl
if [[ -f "ansible/playbook.yml" ]]; then
    PLAYBOOK_DIR="$(pwd)/ansible"
    log_info "Running from local clone: $(pwd)"
else
    log_info "Bootstrapping from ${REPO_URL}..."
fi

# Check for root
if [[ $EUID -eq 0 ]]; then
    log_error "Don't run as root! Run as your regular user (with sudo access)."
    exit 1
fi

# Check sudo access
if ! sudo -n true 2>/dev/null; then
    log_info "This script needs sudo. You may be prompted for your password."
    sudo -v
fi

# Install prerequisites
log_info "Installing prerequisites (ansible-core, git, python, stow)..."
sudo pacman -Sy --needed --noconfirm ansible-core git python stow

# Clone or update repo
if [[ ! -d "${SETUP_DIR}/.git" ]]; then
    log_info "Cloning dotfiles repo to ${SETUP_DIR}..."
    git clone --branch "${REPO_BRANCH}" "${REPO_URL}" "${SETUP_DIR}"
else
    log_info "Updating existing repo..."
    git -C "${SETUP_DIR}" pull --ff-only
fi

# Ensure ansible.cfg is correct (fix for deprecated callback_whitelist)
log_info "Ensuring ansible.cfg is up to date..."
cat > "${PLAYBOOK_DIR}/ansible.cfg" << 'EOF'
[defaults]
inventory = localhost,
host_key_checking = False
retry_files_enabled = False
stdout_callback = yaml
collections_paths = ~/.ansible/collections:/usr/share/ansible/collections
roles_path = roles

[privilege_escalation]
become = True
become_method = sudo
become_flags = -H

[ssh_connection]
pipelining = True
control_path = ~/.ansible/cp/%%h-%%r
EOF

# Install Ansible collections
log_info "Installing Ansible collections..."
ansible-galaxy collection install -r "${PLAYBOOK_DIR}/requirements.yml" --force

# Run playbook (suppress cryptography deprecation warning)
log_info "Running Ansible playbook..."
cd "${PLAYBOOK_DIR}"
PYTHONWARNINGS="ignore::CryptographyDeprecationWarning" ansible-playbook playbook.yml --ask-become-pass "$@"

log_ok "Setup complete! Reboot to start your new environment."
log_info "If using SDDM: systemctl enable --now sddm"
log_info "If using auto-login: configure getty@tty1"