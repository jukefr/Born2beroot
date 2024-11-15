#!/usr/bin/env bash

architecture=$(uname -a 2>/dev/null || echo "Unknown")

cpu_physical=$(grep -c "physical id" /proc/cpuinfo 2>/dev/null || echo 0)

vcpu=$(grep -c "processor" /proc/cpuinfo 2>/dev/null || echo 0)

memory_used=$(free -m 2>/dev/null | awk '/Mem:/ {print $3}' || echo 0)
memory_total=$(free -m 2>/dev/null | awk '/Mem:/ {print $2}' || echo 0)
memory_percent=$(awk "BEGIN {printf \"%.2f\", ($memory_used/$memory_total)*100}" 2>/dev/null || echo "0.00")

disk_used=$(df --total -BM 2>/dev/null | awk '/total/ {print $3}' | sed 's/M//' || echo 0)
disk_total=$(df --total -BM 2>/dev/null | awk '/total/ {print $2}' | sed 's/M//' || echo 0)
disk_used_mb=$(awk "BEGIN {printf \"%d\", $disk_used * 8}" 2>/dev/null || echo 0)
disk_total_gb=$(awk "BEGIN {printf \"%d\", $disk_total * 8 / 1000}" 2>/dev/null || echo 0)
disk_percent_used=$(awk "BEGIN {printf \"%d\", 100 * $disk_used / $disk_total}" 2>/dev/null || echo 0)

# top is not reliable so we use mpstat from sysstat
# cpu_idle=$(top -bn1 | grep "Cpu(s)" | awk '{split($0, arr, ","); print arr[4]}' | awk '{print $1}')
cpu_idle=$(mpstat -P ALL 1 1 2>/dev/null | grep Average | grep all | awk '{print $12}' || echo 0.0)
cpu_used=$(awk "BEGIN {printf \"%.1f\", 100.00 - $cpu_idle}" 2>/dev/null || echo 0.0)

last_boot=$(who -b 2>/dev/null | awk '{print $3, $4}' || echo "N/A")

is_lvm=$(lsblk 2>/dev/null | awk '{print $6}' | grep -q "lvm" && echo "yes" || echo "no")

tcp_connections=$(ss -t 2>/dev/null | grep -c ESTAB || echo 0)

users_logged=$(who 2>/dev/null | wc -l || echo 0)

ip_address=$(hostname -I 2>/dev/null | awk '{print $1}' || echo "N/A")
mac_address=$(ip link show 2>/dev/null | awk '/ether/ {print $2}' || echo "N/A")

sudo_amount=$(find /var/log/sudo -name "log.json" -exec grep command {} + 2>/dev/null | wc -l || echo 0)

output=$(cat <<EOF
#Architecture: $architecture
#CPU physical : $cpu_physical
#vCPU : $vcpu
#Memory Usage: $memory_used/${memory_total}MB (${memory_percent}%)
#Disk Usage: ${disk_used_mb}/${disk_total_gb}Gb (${disk_percent_used}%)
#CPU load: $cpu_used%
#Last boot: $last_boot
#LVM use: $is_lvm
#Connections TCP : $tcp_connections ESTABLISHED
#User log: $users_logged
#Network: IP $ip_address ($mac_address)
#Sudo : $sudo_amount cmd
EOF
)

echo "$output" | wall