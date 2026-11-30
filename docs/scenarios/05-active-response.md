# Scenario 5 — Active Response: automatic IP blocking

| | |
|---|---|
| **Goal** | Go from detection to **automatic response**: block the attacker's IP |
| **Attacker** | Kali Linux (192.168.56.12) — Hydra |
| **Response** | `firewall-drop` (built-in), iptables `DROP` on the agent for **600 s** |
| **Config** | [`configs/manager/ossec-active-response.xml`](../../configs/manager/ossec-active-response.xml) |
| **MITRE ATT&CK** | T1110 Brute Force · T1078 Valid Accounts |

![Active Response config](../../screenshots/05-active-response/ossec-active-response-config.png)

## Run it

```bash
# On Kali
hydra -l agent -P /usr/share/wordlists/rockyou.txt ssh://192.168.56.11 -t 4
```

![Hydra](../../screenshots/05-active-response/hydra-attack.png)

## Result — timeline

| Time | Rule | Event |
|------|-----:|-------|
| 12:05:27.536 | 5758 | Maximum authentication attempts exceeded |
| 12:05:27.925 | 2502 | User missed the password more than one time |
| 12:05:29.961 | 5763 | sshd: brute force trying to get access to the system |
| 12:05:31.783 | 5760 | sshd: authentication failed |
| **12:05:32.080** | **651** | **Host Blocked by firewall-drop Active Response** |
| +600 s | 652 | Host Unblocked by firewall-drop Active Response |

**About 2.1 seconds** passed between the brute-force detection (5763) and the block (651).

![Host blocked](../../screenshots/05-active-response/host-blocked-alerts.png)

Check on the agent:

```bash
sudo iptables -L INPUT -n | grep 192.168.56.12    # DROP rule present
```

## Analysis

- The SOC moves from *detect* to *respond* with no human action.
- Risk: blocking legitimate users (false positives). Tune the trigger rule and timeout, and whitelist admin IPs with `<white_list>` in the manager's `ossec.conf`.
