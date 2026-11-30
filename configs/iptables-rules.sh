#!/usr/bin/env bash
# Log every NEW inbound connection with the "PORTSCAN: " prefix so that Wazuh
# can read it from the kernel log and match it with rules 100099-100102.
# Run on the monitored host (sudo required). Not persistent across reboots:
# use iptables-persistent / netfilter-persistent to keep it.
set -euo pipefail

sudo iptables -A INPUT \
  -m state --state NEW \
  -j LOG \
  --log-prefix "PORTSCAN: " \
  --log-level 4

echo "[+] iptables LOG rule added. Check with:"
echo "    sudo iptables -L INPUT -n --line-numbers"
echo "    sudo journalctl -k | grep PORTSCAN"
