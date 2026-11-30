# Wazuh rules reference

All rules triggered during the 5 scenarios. Rules `1000xx` are custom ([`rules/local_rules.xml`](../rules/local_rules.xml)); the others are built-in Wazuh rules.

| Rule ID | Level | Description | Scenario | MITRE ATT&CK |
|--------:|:-----:|-------------|----------|--------------|
| 5760 | 5 | sshd: authentication failed | 1, 5 | T1110 |
| 5503 | 5 | PAM: User login failed | 1 | T1110 |
| 5715 | 3 | sshd: authentication success | 1 | T1078 |
| 5501 | 3 | PAM: Login session opened | 1, 4 | T1078 |
| 5502 | 3 | PAM: Login session closed | 1, 4 | — |
| 100099 | 3 | Firewall portscan event detected (parent) | 2 | — |
| 100100 | 15 | Detected TCP SYN port scan via iptables log | 2 | T1046 |
| 100101 | 15 | Detected UDP port scan via iptables log | 2 | T1046 |
| 100102 | 15 | Detected ICMP scan via iptables log | 2 | T1046 |
| 554 | 5 | File added to the system | 3 | T1565 |
| 550 | 7 | Integrity checksum changed | 3 | T1565 |
| 553 | 7 | File deleted | 3 | T1070.004 |
| 5402 | 3 | Successful sudo to ROOT executed | 4 | T1078 |
| 5902 | 8 | New user added to the system | 4 | T1136 |
| 5904 | 8 | Information from the user was changed | 4 | T1136 |
| 2501 | 5 | syslog: User authentication failure | 5 | T1110 |
| 2502 | 10 | syslog: User missed the password more than one time | 5 | T1110 |
| 5758 | 8 | Maximum authentication attempts exceeded | 5 | T1110 |
| 5763 | 10 | sshd: brute force trying to get access to the system | 5 | T1110 |
| 651 | — | Host Blocked by firewall-drop Active Response | 5 | — |
| 652 | — | Host Unblocked by firewall-drop Active Response | 5 | — |

**Severity scale reminder:** 0–3 informational, 4–7 low/medium, 8–11 high, 12–15 critical.
