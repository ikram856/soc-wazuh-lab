# Scenario 3 — File Integrity Monitoring (FIM)

| | |
|---|---|
| **Goal** | Detect file creation, modification and deletion in real time, with "who did it" |
| **Modules** | Syscheck (realtime / inotify) + auditd (whodata) |
| **Config** | [`configs/agent/agent.conf`](../../configs/agent/agent.conf), [`configs/agent/audit.rules`](../../configs/agent/audit.rules) |
| **Monitored** | `/tmp/fim/realtime`, `/tmp/fim/whodata`, `/etc/passwd`, `/etc/shadow`, `/etc/group`, `/etc/gshadow` |
| **MITRE ATT&CK** | T1565 Data Manipulation · T1070.004 File Deletion |

## Setup

![auditd status](../../screenshots/03-fim/auditd-status.png)
![auditctl rules](../../screenshots/03-fim/auditctl-rules.png)
![agent.conf](../../screenshots/03-fim/agent-conf-syscheck.png)

## Run it

```bash
# On the Ubuntu agent
echo "REALTIME" > /tmp/fim/realtime/file1.txt   # create
echo "MODIF"    > /tmp/fim/realtime/file1.txt   # modify
rm /tmp/fim/realtime/file1.txt                  # delete
```

![FIM commands](../../screenshots/03-fim/fim-test-commands.png)

## Result

| Rule | Level | Event | Timestamp |
|-----:|:-----:|-------|-----------|
| 554 | 5 | File added to the system | 10:23:55.217 |
| 550 | 7 | Integrity checksum changed | 10:24:11.320 |
| 553 | 7 | File deleted | 10:24:20.510 |

Each action was detected immediately. The FIM dashboard showed **23 alerts** in total over the capture window.

![FIM alerts](../../screenshots/03-fim/fim-alerts.png)

## Analysis

- With whodata, each alert carries the user, process and command behind the change.
- The extra alerts came from normal desktop activity (`~/.config/dconf/user`, WirePlumber state, `/etc/gshadow.lock`). **Lesson:** keep the monitored scope narrow and use `<ignore>` entries, or the analyst gets flooded.
