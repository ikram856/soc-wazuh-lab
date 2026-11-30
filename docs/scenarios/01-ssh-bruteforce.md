# Scenario 1 — SSH brute force

| | |
|---|---|
| **Goal** | Detect repeated failed SSH logins, then tell them apart from a successful login |
| **Attacker** | Kali Linux (192.168.56.12) — Hydra 9.5 |
| **Target** | Ubuntu agent (192.168.56.11), account `agent` |
| **Data source** | `/var/log/auth.log` (native, no extra sensor) |
| **MITRE ATT&CK** | T1110 Brute Force · T1078 Valid Accounts |

## Run it

```bash
# On Kali
hydra -l agent -P /usr/share/wordlists/rockyou.txt ssh://192.168.56.11
```

![Hydra attack](../../screenshots/01-ssh-bruteforce/hydra-attack.png)

Then log in once with the correct password (`ssh agent@192.168.56.11`) to generate a success event.

## What Wazuh shows

| Rule | Level | Meaning |
|-----:|:-----:|---------|
| 5760 | 5 | sshd: authentication failed (one per attempt) |
| 5503 | 5 | PAM: user login failed |
| 5715 | 3 | sshd: authentication success |
| 5501 / 5502 | 3 | PAM session opened / closed |

**Result:** 10 failure alerts (5 × 5760 + 5 × 5503) in about **2 seconds** (11:01:50.529 → 11:01:52.651), then the successful login is classified by rule 5715, followed by the session open/close (5501, 5502).

![Brute force alerts](../../screenshots/01-ssh-bruteforce/bruteforce-alerts.png)
![Successful login](../../screenshots/01-ssh-bruteforce/ssh-success-alert.png)

## Analysis

- Detection works only from the OS authentication logs, with no network sensor.
- One failed login is level 5 (not critical on its own); it is the **frequency** that indicates an attack. Scenario 5 turns this into an automatic response.
- Dashboard filter: `rule.id:(5760 OR 5503 OR 5715)`.
