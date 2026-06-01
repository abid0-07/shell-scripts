# Cyber Drill Master v2.5

An automated, modular orchestrator for penetration testing and CTF labs. This suite of scripts automates the common phases of a security assessment, from initial reconnaissance to flag hunting.

## 🚀 Usage

The primary entry point is `main.sh`.

```bash
./main.sh [OPTIONS] <TARGET_IP>
```

### Options
- `-p <ports>`    Focus on specific ports (e.g., 22,80,443)
- `-w <file>`     Custom wordlist for brute-forcing
- `-o <dir>`      Output directory for results
- `-t <sec>`      Timeout per attempt (default: 5)
- `-s`            Skip brute-force attempts
- `-c`            Enable complex vulnerability scanning (Nuclei/CVE)
- `-q`            Quiet mode
- `-h`            Show help message

## 📂 Modular Structure

- **`main.sh`**: The master orchestrator. Handles CLI arguments, logs execution, and sequences the phases.
- **`config.sh`**: Global configuration, color definitions, and default paths/timeouts.
- **`helpers.sh`**: Common utility functions for logging, IP validation, dependency checking, and port testing.
- **`phase_recon.sh`**: Performs initial Nmap scans and extracts open ports.
- **`phase_enum.sh`**: Conducts service-specific enumeration (HTTP, SMB, SSH, FTP, etc.) and automated brute-forcing.
- **`phase_complex.sh`**: Runs advanced scans using Nuclei, CVE correlation, and Nmap Scripting Engine (NSE) vulnerability scripts.
- **`phase_payloads.sh`**: Generates customized reverse shell payloads for the target.
- **`phase_privesc.sh`**: Provides a post-exploitation checklist and automated local enumeration tips.
- **`phase_flags.sh`**: Searches for common CTF flag patterns (e.g., `user.txt`, `root.txt`).

## 🛠 Dependencies

The scripts rely on several industry-standard tools. Ensure they are installed:

- **Recon:** `nmap`, `searchsploit`
- **Web:** `gobuster`, `nikto`, `curl`, `wget`
- **Brute-force:** `hydra`, `sshpass`
- **SMB/Windows:** `enum4linux`, `smbclient`
- **Database:** `mysql`, `jq`

Install missing tools on Debian/Kali:
```bash
sudo apt update && sudo apt install -y nmap curl wget sshpass hydra gobuster nikto enum4linux smbclient mysql-client searchsploit jq
```

## ⚠️ Disclaimer

**FOR AUTHORIZED TESTING ONLY.** These scripts are designed for CTF labs and legal penetration testing engagements. Unauthorized use against systems you do not have explicit permission to test is illegal.
