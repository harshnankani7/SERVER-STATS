#!/bin/bash
#
# server-stats.sh - Basic Server Performance Stats
#

echo "==================== SERVER PERFORMANCE STATS ===================="
echo "Hostname       : $(hostname)"
echo "OS Version     : $(cat /etc/os-release | grep PRETTY_NAME | cut -d= -f2 | tr -d '\"')"
echo "Uptime         : $(uptime -p)"
echo "Load Average   : $(uptime | awk -F'load average:' '{ print $2 }')"
echo "Logged in users: $(who | wc -l)"
echo "------------------------------------------------------------------"

# CPU Usage
echo ">> CPU Usage:"
mpstat 1 1 | awk '/Average:/ && $2 ~ /all/ {printf "  User: %.1f%%  System: %.1f%%  Idle: %.1f%%\n", $3, $5, $12}'
echo "------------------------------------------------------------------"

# Memory Usage
echo ">> Memory Usage:"
free -h | awk '
/Mem:/ {
  used=$3; free=$4; total=$2; perc=$3/$2*100
  printf "  Total: %s  Used: %s  Free: %s  (%.1f%% used)\n", total, used, free, perc
}'
echo "------------------------------------------------------------------"

# Disk Usage
echo ">> Disk Usage (root partition):"
df -h / | awk 'NR==2 {printf "  Total: %s  Used: %s  Free: %s  (%s used)\n", $2, $3, $4, $5}'
echo "------------------------------------------------------------------"

# Top 5 processes by CPU usage
echo ">> Top 5 Processes by CPU Usage:"
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6 | column -t
echo "------------------------------------------------------------------"

# Top 5 processes by Memory usage
echo ">> Top 5 Processes by Memory Usage:"
ps -eo pid,comm,%cpu,%mem --sort=-%mem | head -n 6 | column -t
echo "------------------------------------------------------------------"

# Stretch Goal - Failed login attempts (if /var/log/auth.log exists)
if [ -f /var/log/auth.log ]; then
  echo ">> Recent Failed Login Attempts:"
  grep "Failed password" /var/log/auth.log | tail -n 5
else
  echo ">> Failed login attempts log not found (skipping)."
fi

echo "==================== END OF REPORT ===================="
