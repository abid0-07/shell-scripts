#!/usr/bin/env bash
# main.sh - Cyber Drill Master v2.5 Orchestrator
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/helpers.sh"

usage() {
    cat << EOF
Usage: $(basename "$0") [OPTIONS] <TARGET_IP>
Options:
  -p <ports>    Focus on specific ports (e.g., 22,80,443)
  -w <file>     Custom wordlist
  -o <dir>      Output directory
  -t <sec>      Timeout per attempt (default: 5)
  -s            Skip brute-force
  -c            Enable complex vulnerability scanning (Nuclei/CVE)
  -q            Quiet mode
  -h            Help
EOF
    exit 0
}

while getopts ":p:w:o:t:scqh" opt; do
    case $opt in
        p) CUSTOM_PORTS="$OPTARG" ;; w) WORDLIST="$OPTARG" ;; o) RESULTS_DIR="$OPTARG" ;;
        t) CONNECT_TIMEOUT="$OPTARG" ;; s) SKIP_BRUTE=1 ;; c) ENABLE_COMPLEX=1 ;;
        q) QUIET=1 ;; h) usage ;; :) die "Option -$OPTARG needs argument." ;; \?) die "Unknown option." ;;
    esac
done
shift $(( OPTIND - 1 ))
TARGET="${1:-}"
[ -z "$TARGET" ] && usage

KALI_IP=$(ip -4 addr show scope global | grep -oP '(?<=inet\s)\d+(\.\d+){3}' | head -1 || echo "<YOUR_IP>")
[ -z "$RESULTS_DIR" ] && RESULTS_DIR="$HOME/drill/results/$(date +%Y%m%d_%H%M%S)_${TARGET}"
mkdir -p "$RESULTS_DIR"

LOG="$RESULTS_DIR/session.log"
exec > >(tee -a "$LOG") 2>&1

validate_ip "$TARGET" || die "Invalid IP: $TARGET"

echo -e "${CYAN}╔══════════════════════════════════════════════╗"
echo -e "║        CYBER DRILL MASTER SCRIPT v2.5        ║"
echo -e "║        Authorized Testing / CTF Labs Only    ║"
echo -e "╚══════════════════════════════════════════════╝${NC}"

info "Target: ${BOLD}$TARGET${NC} | Attacker: $KALI_IP"
info "Results: $RESULTS_DIR | Log: $LOG"
info "Started: $(date)"

check_deps

[ ! -f "$WORDLIST" ] && { [ -f "${WORDLIST}.gz" ] && gunzip "${WORDLIST}.gz" || { warn "Wordlist missing."; SKIP_BRUTE=1; }; }

# ── Execute Phases ──────────────────────────────
source "$SCRIPT_DIR/phase_recon.sh"
run_recon

source "$SCRIPT_DIR/phase_enum.sh"
run_enumeration

source "$SCRIPT_DIR/phase_complex.sh"
run_complex_scan

source "$SCRIPT_DIR/phase_payloads.sh"
generate_payloads

source "$SCRIPT_DIR/phase_privesc.sh"
generate_privesc

source "$SCRIPT_DIR/phase_flags.sh"
generate_flags

section "SCAN COMPLETE — SUMMARY"
info "Results saved to: ${BOLD}$RESULTS_DIR${NC}"
ls -lh "$RESULTS_DIR/"
echo ""
CREDS="$RESULTS_DIR/credentials.txt"
[ -s "$CREDS" ] && { found "CREDENTIALS:"; cat "$CREDS"; } || warn "No auto-found creds. Try manual enumeration."
echo -e "\n${CYAN}$(printf '═%.0s' {1..50})${NC}"
info "Total time: $((SECONDS / 60))m $((SECONDS % 60))s"