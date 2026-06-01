#!/usr/bin/env bash
# phase_recon.sh - Network reconnaissance
run_recon() {
    section "PHASE 1 — RECONNAISSANCE"
    QUICK_SCAN="$RESULTS_DIR/scan_quick.txt"
    FULL_SCAN="$RESULTS_DIR/scan_full.txt"
    UDP_SCAN="$RESULTS_DIR/scan_udp.txt"

    if [ -n "$CUSTOM_PORTS" ]; then
        info "Targeted port scan: $CUSTOM_PORTS"
        nmap -sV --open -p "$CUSTOM_PORTS" "$TARGET" -oN "$QUICK_SCAN" >/dev/null 2>&1
    else
        info "Quick service scan (top 1000 ports)..."
        nmap -sV --open -T4 "$TARGET" -oN "$QUICK_SCAN" >/dev/null 2>&1
    fi
    cat "$QUICK_SCAN"

    info "Full port scan running in background (all 65535 ports)..."
    nmap -sV -sC -A -p- -T4 "$TARGET" -oN "$FULL_SCAN" >/dev/null 2>&1 &
    NMAP_PID=$!

    info "UDP top-20 scan..."
    run_if_exists nmap -sU --top-ports 20 -T4 "$TARGET" -oN "$UDP_SCAN" >/dev/null 2>&1

    info "Waiting for full port scan..."
    wait "$NMAP_PID"
    success "Full scan done."

    OPEN_PORTS=$(grep "open" "$QUICK_SCAN" 2>/dev/null | awk '{print $1}' | cut -d/ -f1 | paste -sd,)
    info "Open ports: ${BOLD}${OPEN_PORTS:-none detected}${NC}"
}