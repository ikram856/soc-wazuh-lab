# 🛡️ SOC Lab — Threat Detection & Automated Response with Wazuh

> A virtualized Security Operations Center built with **Wazuh 4.9.2**. It detects 5 real attack scenarios, maps them to **MITRE ATT&CK** and blocks the attacker automatically with **Active Response**.

![Wazuh](https://img.shields.io/badge/Wazuh-4.9.2-blue?style=flat-square)
![Ubuntu](https://img.shields.io/badge/Ubuntu-22.04%20%7C%2024.04-E95420?style=flat-square&logo=ubuntu&logoColor=white)
![Kali](https://img.shields.io/badge/Kali_Linux-Attacker-557C94?style=flat-square&logo=kalilinux&logoColor=white)
![MITRE](https://img.shields.io/badge/MITRE_ATT%26CK-Mapped-red?style=flat-square)
![VirtualBox](https://img.shields.io/badge/VirtualBox-Lab-183A61?style=flat-square&logo=virtualbox)
![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)

🇫🇷 [Version française](README.fr.md)

---

## 📑 Table of contents

- [Context](#-context)
- [What this lab demonstrates](#-what-this-lab-demonstrates)
- [Architecture](#-architecture)
- [Repository structure](#-repository-structure)
- [Quick start](#-quick-start)
- [Detection scenarios](#-detection-scenarios)
- [Results](#-results)
- [Limitations & next steps](#-limitations--next-steps)
- [Disclaimer](#%EF%B8%8F-disclaimer)
- [Author](#-author)

---

## 🎓 Context

End-of-year project (**PFA**) for the engineering program at **FST Marrakech**, *Sécurité IT* (SIT) track, carried out during an internship at **OCP Group, Jorf Lasfar industrial complex (JFC)** in 2026.

**Problem:** security events are scattered across machines, so attacks go unnoticed. **Goal:** centralize, correlate and respond with a free, open-source SIEM/XDR.

## ✅ What this lab demonstrates

- Deploying a full Wazuh stack (manager, indexer, dashboard) and enrolling agents
- Writing and debugging **custom detection rules** (Nmap scans via iptables logs)
- **File Integrity Monitoring** in real time, enriched with **auditd (whodata)**
- Mapping every alert to **MITRE ATT&CK**
- **Automated response**: attacker IP blocked about 2 s after detection
- Analysing alerts the way a SOC analyst does: timelines, severity, noise, false positives

## 🧪 Architecture

```mermaid
flowchart TB
  subgraph LAB["Host-only network · 192.168.56.0/24"]
    K["🐉 Kali Linux<br/>Attacker<br/>192.168.56.12<br/><i>Hydra · Nmap</i>"]
    A["🐧 Ubuntu 24.04 agent<br/>Target<br/>192.168.56.11<br/><i>Wazuh agent · auditd · iptables</i>"]
    subgraph S["Wazuh server · Ubuntu Server 22.04 · 192.168.56.10"]
      M["Manager<br/>rules & correlation"]
      I["Indexer<br/>storage & search"]
      D["Dashboard<br/>https://192.168.56.10"]
    end
  end
  K -- "SSH brute force, port scan" --> A
  A -- "events (1514/tcp)" --> M
  M --> I --> D
  M -. "Active Response: firewall-drop" .-> A
```

| Machine | Role | IP | Resources |
|---------|------|----|-----------|
| Ubuntu Server 22.04 LTS | Wazuh manager + indexer + dashboard | 192.168.56.10 | 4 vCPU · 6 GB RAM · 30 GB |
| Ubuntu 24.04.3 LTS | Monitored Linux target (agent `002`) | 192.168.56.11 | 2 vCPU · 2 GB RAM |
| Kali Linux | Attacker (Hydra, Nmap, Netcat) | 192.168.56.12 | 2 vCPU · 4 GB RAM |
| Windows 10 *(optional)* | Windows agent, not used in the 5 scenarios | 192.168.56.13 | — |

Each VM has a **NAT** adapter (internet, for installation) and a **Host-only** adapter (isolated lab traffic).

## 🗂️ Repository structure

```
soc-wazuh-lab/
├── README.md                        ← you are here (English)
├── README.fr.md                     ← French version
├── rules/
│   └── local_rules.xml              ← custom Nmap detection rules (100099–100102)
├── configs/
│   ├── iptables-rules.sh            ← iptables LOG rule for scan detection
│   ├── manager/
│   │   └── ossec-active-response.xml← firewall-drop Active Response
│   └── agent/
│       ├── agent.conf               ← Syscheck/FIM (realtime + whodata)
│       └── audit.rules              ← auditd watches on account files
├── docs/
│   ├── installation.md              ← step-by-step setup + troubleshooting
│   ├── rules-reference.md           ← every rule triggered, level, MITRE
│   └── scenarios/                   ← one page per scenario (commands, alerts, analysis)
├── screenshots/                     ← evidence, one folder per scenario
└── LICENSE
```

## 🚀 Quick start

Full guide: **[docs/installation.md](docs/installation.md)**

```bash
# 1. Wazuh server (Ubuntu Server, 192.168.56.10)
curl -sO https://packages.wazuh.com/4.9/wazuh-install.sh && sudo bash wazuh-install.sh -a

# 2. Agent (Ubuntu, 192.168.56.11): install wazuh-agent 4.9.2, then
sudo /var/ossec/bin/agent-auth -m 192.168.56.10 && sudo systemctl restart wazuh-agent

# 3. Custom rules + Active Response (manager)
sudo cp rules/local_rules.xml /var/ossec/etc/rules/local_rules.xml
#    paste configs/manager/ossec-active-response.xml into /var/ossec/etc/ossec.conf
sudo systemctl restart wazuh-manager

# 4. FIM + auditd + iptables (agent)
#    agent.conf → Dashboard > Endpoint Groups ; audit.rules → /etc/audit/rules.d/
sudo ./configs/iptables-rules.sh
```

## 🔍 Detection scenarios

| # | Scenario | Attack / action | Key rules | MITRE ATT&CK | Details |
|:-:|----------|-----------------|-----------|--------------|---------|
| 1 | SSH brute force | `hydra -l agent -P rockyou.txt ssh://…` | 5760, 5503, 5715 | T1110, T1078 | [→](docs/scenarios/01-ssh-bruteforce.md) |
| 2 | Port scan | `nmap -sS` / `nmap -sU` | **100100**, **100101** (custom, lvl 15) | T1046 | [→](docs/scenarios/02-nmap-portscan.md) |
| 3 | File Integrity Monitoring | create / modify / delete a file | 554, 550, 553 | T1565, T1070.004 | [→](docs/scenarios/03-fim.md) |
| 4 | Unauthorized user creation | `sudo adduser` | **5902**, 5904, 5402 | T1136 | [→](docs/scenarios/04-user-creation.md) |
| 5 | Active Response | Hydra brute force → auto block | 5763 → **651** | T1110 | [→](docs/scenarios/05-active-response.md) |

<details>
<summary><b>📸 Screenshot preview</b></summary>

| SSH brute force | Port scan (140 TCP alerts) |
|---|---|
| ![](screenshots/01-ssh-bruteforce/bruteforce-alerts.png) | ![](screenshots/02-nmap-portscan/tcp-scan-alerts.png) |
| **New user detected** | **Attacker blocked (rule 651)** |
| ![](screenshots/04-user-creation/user-creation-alerts.png) | ![](screenshots/05-active-response/host-blocked-alerts.png) |

</details>

## 📊 Results

| Scenario | Date (2026) | Alerts | Measured speed |
|----------|-------------|--------|----------------|
| SSH brute force | Jul 14 | 10 failures (5 × 5760 + 5 × 5503) + 1 success (5715) | 10 alerts within **~2 s** |
| Port scan (Nmap) | Jul 28 | **146** (140 TCP + 6 UDP) | first alert as the scan starts, over ~2 min of scanning |
| FIM | Jul 31 | 3 test operations detected · 23 FIM alerts in total | each change detected **immediately** (realtime) |
| User creation | Aug 2 | 11 (5 distinct rules) | detected within the same second as `adduser` |
| Active Response | Aug 17 | 651 (blocked) + 652 (unblocked after 600 s) | **2.1 s** from detection (5763) to block |

Full rule list: [docs/rules-reference.md](docs/rules-reference.md)

## 🧭 Limitations & next steps

**Limitations**
- Small isolated lab: results don't prove behaviour at the scale of thousands of endpoints.
- The Nmap rules come from a community repo and raise one alert per packet. A production version needs frequency-based correlation.
- Active Response can block legitimate users if thresholds are too aggressive.
- FIM in realtime on broad directories creates noise (desktop/session files).

**Next steps**
- Enroll the Windows 10 agent with **Sysmon** (PowerShell, process creation, RDP brute force)
- Add a NIDS (**Suricata**) for network-level detection
- Correlation rules with `frequency` / `timeframe` to reduce scan noise
- Alerting to email / Slack, plus a SOAR playbook (e.g. Shuffle)
- Vulnerability Detection and SCA (CIS benchmark) modules

## ⚠️ Disclaimer

For **educational use in an isolated lab only**. Never run these attacks against systems you don't own or aren't explicitly authorized to test. No credentials, agent keys or certificates are included in this repository.

## 👩‍💻 Author

**Ikram Ezziouani** — Engineering student, IT Security (SIT), FST Marrakech

Internship supervisors at OCP Group: M'hammed Imelloul, Mohammed Selmani Bouayoune

[![LinkedIn](https://img.shields.io/badge/LinkedIn-0077B5?style=flat-square&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/ikram-ezziouani-b7737b25b/)
[![GitHub](https://img.shields.io/badge/GitHub-100000?style=flat-square&logo=github&logoColor=white)](https://github.com/ikram856)

## 📚 References

- [Wazuh documentation](https://documentation.wazuh.com)
- [MITRE ATT&CK](https://attack.mitre.org)
- [Satz-N-Sentry/wazuh-nmap-detection](https://github.com/Satz-N-Sentry/wazuh-nmap-detection): base of the custom Nmap rules

## 📄 License

[MIT](LICENSE)
