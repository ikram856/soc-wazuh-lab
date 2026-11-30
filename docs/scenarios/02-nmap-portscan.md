# Scenario 2 — Port scan (Nmap)

| | |
|---|---|
| **Goal** | Detect network reconnaissance without a dedicated IDS |
| **Attacker** | Kali Linux — Nmap 7.95 |
| **Target** | 192.168.56.11 |
| **Data source** | iptables `LOG` rule (prefix `PORTSCAN:`) → kernel log |
| **Custom rules** | [`rules/local_rules.xml`](../../rules/local_rules.xml) — 100099 → 100100 / 100101 / 100102 |
| **MITRE ATT&CK** | T1046 Network Service Discovery |

## Setup

```bash
sudo ./configs/iptables-rules.sh
sudo journalctl -k | grep PORTSCAN      # lines must appear
```

![Custom rules](../../screenshots/02-nmap-portscan/custom-rules.png)
![iptables log](../../screenshots/02-nmap-portscan/iptables-portscan-log.png)

## Run it

```bash
# On Kali
sudo nmap -sS 192.168.56.11   # TCP SYN scan
sudo nmap -sU 192.168.56.11   # UDP scan
```

![Nmap SYN scan](../../screenshots/02-nmap-portscan/nmap-syn-scan.png)

## Detection chain

```mermaid
flowchart LR
  A[Nmap on Kali] --> B[iptables LOG<br/>PORTSCAN:]
  B --> C[Kernel log]
  C --> D[Wazuh analysisd]
  D --> E{Rule 100099}
  E -->|PROTO=TCP| F[100100 · level 15]
  E -->|PROTO=UDP| G[100101 · level 15]
  E -->|PROTO=ICMP| H[100102 · level 15]
```

## Result

**146 alerts** in about 2 minutes (07:50:40 → 07:52:53): **140 × rule 100100** (TCP, dense bursts) and **6 × rule 100101** (UDP, spaced out, which matches UDP's higher latency).

![TCP scan alerts](../../screenshots/02-nmap-portscan/tcp-scan-alerts.png)
![UDP scan alerts](../../screenshots/02-nmap-portscan/udp-scan-alerts.png)

## Analysis

- Level 15: a port scan is malicious by itself, unlike a single failed login.
- Limitation: one alert per logged packet, so it is noisy. A production version should use a `frequency`/`timeframe` rule (e.g. 20 events in 10 s from the same `srcip`) to raise one correlated alert.
