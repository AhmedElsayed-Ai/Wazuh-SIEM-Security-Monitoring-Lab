#!/usr/bin/env bash
# Ahmed Elsayed — IT3B academic lab
# Read-only reproduction aid assembled from documented checks.
# Not a preserved original script and not newly executed.
# Run locally on the authorized Wazuh server; appropriate privileges required.

printf '\nComponent state:\n'
for unit in wazuh-manager wazuh-indexer wazuh-dashboard filebeat; do
  printf '%s: ' "$unit"
  systemctl is-active "$unit"
done
printf '\nListening TCP sockets:\n'
sudo ss -lnt
printf '\nAgent inventory:\n'
sudo /var/ossec/bin/agent_control -l
printf '\nTCP timestamps:\n'
sysctl net.ipv4.tcp_timestamps
