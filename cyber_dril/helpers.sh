#!/usr/bin/env bash
# helpers.sh - Utility functions & validation
source "$(dirname "${BASH_SOURCE[0]}")/config.sh"

info()    { echo -e "${BLUE}[*]${NC} $*"; }
success() { echo -e "${GREEN}[✔]${NC} $*"; }
warn()    { echo -e "${YELLOW}[!]${NC} $*"; }
found()   { echo -e "${RED}[★]${NC} $*"; }
die()     { echo -e "${RED}[✘] FATAL:${NC} $*" >&2; exit 1; }

section() {
    echo -e "\n${CYAN}$(printf '═%.0s' {1..50})${NC}"
    echo -e "${CYAN}  ${BOLD}$*${NC}"
    echo -e "${CYAN}$(printf '═%.0s' {1..50})${NC}\n"
}

validate_ip() {
    [[ $1 =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ ]]
}

check_deps() {
    local tools=(nmap curl wget sshpass hydra gobuster nikto enum4linux smbclient mysql searchsploit jq)
    local missing=()
    for tool in "${tools[@]}"; do
        command -v "$tool" &>/dev/null || missing+=("$tool")
    done
    (( ${#missing[@]} > 0 )) && warn "Missing optional tools: ${missing[*]} — install with: sudo apt install -y ${missing[*]}"
}

port_open() {
    nmap -p "$1" --open -T4 "$TARGET" 2>/dev/null | grep -q "$1/tcp.*open"
}

run_if_exists() {
    local tool="$1"; shift
    if command -v "$tool" &>/dev/null; then "$tool" "$@"; else warn "'$tool' not installed — skipping."; fi
}