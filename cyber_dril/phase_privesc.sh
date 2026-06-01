#!/usr/bin/env bash
# phase_privesc.sh - Post-exploitation checklist
generate_privesc() {
    section "PHASE 4 — PRIVILEGE ESCALATION CHECKLIST"
    PRIVESC_FILE="$RESULTS_DIR/privesc_commands.sh"
    cat > "$PRIVESC_FILE" << 'PRIVESC'
#!/bin/bash
echo "=== IDENTITY ==="; whoami; id; hostname
echo "=== SUDO ==="; sudo -l 2>/dev/null
echo "=== OS ==="; cat /etc/os-release 2>/dev/null; uname -a
echo "=== SUID ==="; find / -perm -4000 -type f 2>/dev/null
echo "=== CRON ==="; cat /etc/crontab 2>/dev/null; ls -la /etc/cron* 2>/dev/null
echo "=== SERVICES ==="; ss -tulnp 2>/dev/null || netstat -tulnp 2>/dev/null
echo "=== FILES ==="; find /home /root -name "*.txt" -o -name "flag*" -o -name "*.conf" 2>/dev/null
echo "=== SECRETS ==="; grep -r "password\|secret\|token" /var/www/ 2>/dev/null | head -20
echo "=== DOCKER ==="; cat /proc/1/cgroup 2>/dev/null | grep -q docker && echo "IN DOCKER"
PRIVESC
    chmod +x "$PRIVESC_FILE"
    cat "$PRIVESC_FILE"
    success "Saved to $PRIVESC_FILE"
}