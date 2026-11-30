# Installation guide

Step-by-step reproduction of the lab. Estimated time: 2–3 hours.

## 1. Prerequisites

| Item | Minimum |
|------|---------|
| Host | 16 GB RAM, 4+ CPU cores, ~80 GB free disk |
| Hypervisor | VirtualBox 7.x |
| ISOs | Ubuntu Server 22.04 LTS, Ubuntu Desktop 24.04 LTS, Kali Linux 2024+ |

| VM | vCPU | RAM | Disk | IP (Host-only) |
|----|------|-----|------|----------------|
| Wazuh server (Ubuntu Server 22.04) | 4 | 6 GB | 30 GB | 192.168.56.10 |
| Ubuntu agent (Ubuntu 24.04.3) | 2 | 2 GB | 20 GB | 192.168.56.11 |
| Kali Linux (attacker) | 2 | 4 GB | 25 GB | 192.168.56.12 |

## 2. Network

Each VM has **two network adapters** in VirtualBox:

1. **NAT** — internet access for package installation.
2. **Host-only** (`vboxnet0`, 192.168.56.0/24, DHCP off) — the isolated lab network used for all agent ↔ server traffic and all attacks.

Set a static IP on the Host-only interface of each VM (netplan on Ubuntu, `/etc/network/interfaces` on Kali), then check with `ping` between machines.

## 3. Wazuh server (all-in-one)

```bash
curl -sO https://packages.wazuh.com/4.9/wazuh-install.sh
sudo bash wazuh-install.sh -a

sudo systemctl status wazuh-manager
sudo systemctl status wazuh-indexer
sudo systemctl status wazuh-dashboard
```

The script prints the dashboard `admin` password at the end. **Store it somewhere safe and never commit or screenshot it.**

Dashboard: `https://192.168.56.10` (self-signed certificate warning is expected).

## 4. Ubuntu agent

```bash
# Wazuh APT repository
curl -s https://packages.wazuh.com/key/GPG-KEY-WAZUH \
  | sudo gpg --no-default-keyring --keyring gnupg-ring:/usr/share/keyrings/wazuh.gpg --import
sudo chmod 644 /usr/share/keyrings/wazuh.gpg
echo "deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main" \
  | sudo tee /etc/apt/sources.list.d/wazuh.list
sudo apt-get update
sudo apt-get install wazuh-agent      # same version as the manager (4.9.2)

# Point the agent to the manager, then enroll it
sudo sed -i 's|<address>.*</address>|<address>192.168.56.10</address>|' /var/ossec/etc/ossec.conf
sudo systemctl daemon-reload
sudo systemctl enable --now wazuh-agent
sudo /var/ossec/bin/agent-auth -m 192.168.56.10
sudo systemctl restart wazuh-agent
```

Check on the manager: `sudo /var/ossec/bin/agent_control -l` → the agent must be `Active`.

## 5. Agent group

```bash
sudo /var/ossec/bin/agent_groups -a -g linux-agents
sudo /var/ossec/bin/agent_groups -a -i 002 -g linux-agents   # 002 = agent ID
```

## 6. Apply the lab configuration

| File in this repo | Where it goes | Then |
|-------------------|---------------|------|
| [`rules/local_rules.xml`](../rules/local_rules.xml) | manager: `/var/ossec/etc/rules/local_rules.xml` (back up the original first) | `sudo systemctl restart wazuh-manager` |
| [`configs/manager/ossec-active-response.xml`](../configs/manager/ossec-active-response.xml) | manager: inside `<ossec_config>` of `/var/ossec/etc/ossec.conf` | `sudo systemctl restart wazuh-manager` |
| [`configs/agent/agent.conf`](../configs/agent/agent.conf) | dashboard → Endpoint Groups → agent.conf | pushed automatically to the agents |
| [`configs/agent/audit.rules`](../configs/agent/audit.rules) | agent: `/etc/audit/rules.d/wazuh-users.rules` | `sudo apt install auditd && sudo augenrules --load` |
| [`configs/iptables-rules.sh`](../configs/iptables-rules.sh) | monitored host | `sudo ./iptables-rules.sh` |

Validate the rules syntax before restarting:

```bash
sudo /var/ossec/bin/wazuh-logtest     # paste a PORTSCAN log line and check that rule 100100 matches
```

Create the FIM test directories on the agent:

```bash
sudo mkdir -p /tmp/fim/realtime /tmp/fim/whodata
```

You are ready to run the [scenarios](scenarios/).

## Troubleshooting

| Problem | Fix |
|---------|-----|
| Agent stays *Never connected* | Check the Host-only IP in the agent `ossec.conf`, and that ports 1514/1515 are reachable on the manager |
| Manager won't restart after editing rules | XML error in `local_rules.xml` → `sudo /var/ossec/bin/wazuh-analysisd -t` |
| No PORTSCAN alerts | `sudo journalctl -k \| grep PORTSCAN` must show lines; otherwise the iptables rule is missing |
| Too many FIM alerts | Narrow the monitored directories or add `<ignore>` entries (GNOME/dconf, WirePlumber files) |
