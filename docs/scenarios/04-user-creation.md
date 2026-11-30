# Scenario 4 — Unauthorized user creation (persistence)

| | |
|---|---|
| **Goal** | Detect a new local account, a common persistence technique |
| **Target** | Ubuntu agent |
| **Data sources** | auth.log (sudo, PAM, useradd) + FIM/auditd on account files |
| **MITRE ATT&CK** | T1136 Create Account |

## Run it

```bash
sudo adduser test2
```

![adduser](../../screenshots/04-user-creation/adduser.png)

## Result — 11 alerts, 5 distinct rules

| Rule | Level | Description | Count |
|-----:|:-----:|-------------|:-----:|
| 5402 | 3 | Successful sudo to ROOT executed | 3 |
| 5501 | 3 | PAM: Login session opened | 2 |
| **5902** | **8** | **New user added to the system** | 2 |
| 5904 | 8 | Information from the user was changed | 2 |
| 5502 | 3 | PAM: Login session closed | 2 |

![User creation alerts](../../screenshots/04-user-creation/user-creation-alerts.png)

## Analysis

- The timeline mirrors `adduser`: sudo (19:09:59) → session + account creation (19:10:03–04) → profile update 5904 (19:10:24) → session closed (19:10:26).
- **5902 (level 8)** is the key alert: an analyst must check whether the account creation was legitimate.
- 5902 shows up twice for one command, which points to a duplicate event processed by the engine rather than a second manual run.
