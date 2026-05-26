# SecureBox 🔒
### Linux Security Auditing & Hardening Tool
> Bahria University — Operating Systems Lab Project
> Team: Muhammad Hussain, Humayun Masood

---

## What is SecureBox?
SecureBox is a Bash-based automated security auditing tool for Linux systems. It scans your system in real time, identifies security vulnerabilities, and generates a detailed HTML report.

---

## Features
- 👤 User & Password Audit
- 🌐 Live Network Port Scan
- 🔥 Firewall Status Check
- 🔑 SSH Configuration Hardening
- 📁 Filesystem Permission Audit
- 📊 Auto-generated HTML Report
- ⏰ Optional Weekly Cron Scheduling

---

## Project Structure
securebox/
├── securebox.sh          # Main entry point
├── config/
│   └── defaults.conf     # Default configuration
├── modules/
│   ├── user_audit.sh     # User & password checks
│   ├── port_scan.sh      # Network port scanning
│   ├── service_firewall.sh # Firewall audit
│   ├── ssh_hardening.sh  # SSH config checks
│   └── filesystem_audit.sh # File permission audit
├── lib/
│   ├── colors.sh         # Terminal colors
│   ├── logging.sh        # Logging functions
│   ├── results.sh        # PASS/FAIL/WARN tracker
│   ├── report.sh         # HTML report generator
│   └── cron_setup.sh     # Cron job setup
├── harden/
│   └── auto_fix.sh       # Auto hardening fixes
└── reports/
└── sample-report.html # Sample output report

---

## Requirements
- Linux (Fedora / Ubuntu / Debian)
- Bash 4+
- nmap
- Root / sudo access

---

## Installation & Usage

### 1. Clone the repository
```bash
git clone https://github.com/HumayunMasood1/securebox.git
cd securebox
```

### 2. Install dependency
```bash
sudo dnf install nmap -y      # Fedora
sudo apt install nmap -y      # Ubuntu/Debian
```

### 3. Give permissions
```bash
chmod +x securebox.sh
chmod +x modules/*.sh
chmod +x lib/*.sh
chmod +x harden/auto_fix.sh
```

### 4. Run the audit
```bash
sudo bash securebox.sh
```

---

## Output Example
[PASS] SSH root login — Root SSH login not permitted
[FAIL] Empty password — User 'nobody' has weak password hash
[PASS] Firewall — firewalld is running
[WARN] Open ports — 8 unique local ports open
[PASS] Disk usage — Root filesystem below 85%

---

## Flags
| Flag | Description |
|------|-------------|
| `--quiet` | Run silently, no banner |
| `--install-cron` | Schedule weekly auto-scan |
| `--help` | Show usage |

---

## How It Works
SecureBox reads directly from your Linux system:

| Module | Data Source |
|--------|-------------|
| User Audit | `/etc/passwd` `/etc/shadow` |
| Port Scan | `ss -tlnp` |
| Firewall | `systemctl status firewalld` |
| SSH | `/etc/ssh/sshd_config` |
| Filesystem | `df -h` + `find /tmp` |

---

## Technologies Used
- Bash Scripting
- Linux System Files
- nmap
- HTML & CSS (report)

---

## License
This project is for educational purposes — Bahria University OS Lab.
