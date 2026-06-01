#!/usr/bin/env bash
# phase_flags.sh - CTF flag hunting
generate_flags() {
    section "PHASE 5 — FLAG HUNTER"
    FLAG_FILE="$RESULTS_DIR/flag_hunter.sh"
    cat > "$FLAG_FILE" << 'FLAGS'
#!/bin/bash
echo "=== BY NAME ==="; find / -name "flag*" -o -name "*.flag" -o -name "user.txt" -o -name "root.txt" -o -name "proof.txt" 2>/dev/null
echo "=== BY CONTENT ==="; grep -r "FLAG{" / 2>/dev/null; grep -r "CTF{" / 2>/dev/null; grep -r "HTB{" / 2>/dev/null
echo "=== COMMON ==="; cat /root/root.txt 2>/dev/null; cat /home/*/user.txt 2>/dev/null; cat /home/*/flag.txt 2>/dev/null
FLAGS
    chmod +x "$FLAG_FILE"
    cat "$FLAG_FILE"
    success "Saved to $FLAG_FILE"
}