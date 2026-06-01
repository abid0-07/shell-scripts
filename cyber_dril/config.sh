#!/usr/bin/env bash
# config.sh - Global configuration & defaults

# Colors
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

# Defaults
LPORT="4444"
WORDLIST="/usr/share/wordlists/rockyou.txt"
FAST_WORDLIST="/usr/share/wordlists/fasttrack.txt"
USER_LIST="/usr/share/seclists/Usernames/top-usernames-shortlist.txt"
CONNECT_TIMEOUT=5
NUCLEI_RATE_LIMIT=50
NUCLEI_TIMEOUT=10

# Flags (overridden via CLI in main.sh)
SKIP_BRUTE=0
QUIET=0
ENABLE_COMPLEX=0
CUSTOM_PORTS=""
RESULTS_DIR=""