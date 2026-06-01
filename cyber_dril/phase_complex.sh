#!/usr/bin/env bash
# phase_complex.sh - Advanced vuln scanning & CVE correlation
run_complex_scan() {
    [ "$ENABLE_COMPLEX" -ne 1 ] && { warn "Complex scan disabled. Use -c to enable."; return; }
    section "PHASE 2.5 — COMPLEX VULNERABILITY SCANNING"
    VULN_REPORT="$RESULTS_DIR/vuln_report.txt"
    : > "$VULN_REPORT"

    if command -v nuclei &>/dev/null; then
        info "Running Nuclei (CVE/Misconfig)..."
        nuclei -u "$TARGET" -t http/cves/,http/exposures/,http/misconfiguration/ \
               -o "$RESULTS_DIR/nuclei_raw.jsonl" -rate-limit "$NUCLEI_RATE_LIMIT" \
               -timeout "$NUCLEI_TIMEOUT" -silent -jsonl 2>/dev/null || true
        [ -s "$RESULTS_DIR/nuclei_raw.jsonl" ] && \
        jq -r 'select(.info.severity == "high" or .info.severity == "critical") | "[\(.info.severity)] \(.info.name) | \(.matched-at)"' \
            "$RESULTS_DIR/nuclei_raw.jsonl" 2>/dev/null | sort -u >> "$VULN_REPORT"
    else warn "Nuclei missing. Skipping."; fi

    [ -n "$OPEN_PORTS" ] && {
        info "Running Nmap NSE vuln scripts..."
        run_if_exists nmap --script vuln,exploit,auth -p "$OPEN_PORTS" -T3 --script-args safe=1 "$TARGET" -oN "$RESULTS_DIR/nmap_vuln.txt" 2>/dev/null || true
        grep -iE "VULNERABLE|state: VULNERABLE" "$RESULTS_DIR/nmap_vuln.txt" 2>/dev/null >> "$VULN_REPORT" || true
    }

    info "Correlating versions with CVEs..."
    grep -E "open.*tcp" "$QUICK_SCAN" 2>/dev/null | while read -r line; do
        port=$(echo "$line" | awk '{print $1}' | cut -d/ -f1)
        svc=$(echo "$line" | awk '{print $2}')
        ver=$(echo "$line" | awk '{print $3}' | grep -vE "unknown|\/|")
        [ -z "$ver" ] && continue
        HITS=$(searchsploit -t -s "$svc $ver" 2>/dev/null | grep -iE "CVE-" | head -n 3)
        [ -n "$HITS" ] && { found "$svc $ver (Port $port)"; echo "$HITS" >> "$VULN_REPORT"; }
    done

    # Authenticated Web Scan
    for LF in "$RESULTS_DIR"/login_pages_*.txt; do
        [ -f "$LF" ] || continue
        while IFS= read -r line; do
            url=$(echo "$line" | awk '{print $1}')
            info "Testing $url for SQLi..."
            run_if_exists sqlmap -u "$url" --batch --risk=1 --level=2 -o "$RESULTS_DIR/sqli_$(echo "$url" | tr '/' '_').txt" 2>/dev/null || true
        done < "$LF"
    done

    success "Complex scan complete. Report: $VULN_REPORT"
    cat "$VULN_REPORT" 2>/dev/null || warn "No complex vulns found."
}