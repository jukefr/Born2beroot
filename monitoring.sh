#!/usr/bin/env bash

echo "██████╗  ██████╗ ██████╗ ███╗   ██╗██████╗ ██████╗ ███████╗██████╗  ██████╗  ██████╗ ████████╗
██╔══██╗██╔═══██╗██╔══██╗████╗  ██║╚════██╗██╔══██╗██╔════╝██╔══██╗██╔═══██╗██╔═══██╗╚══██╔══╝
██████╔╝██║   ██║██████╔╝██╔██╗ ██║ █████╔╝██████╔╝█████╗  ██████╔╝██║   ██║██║   ██║   ██║
██╔══██╗██║   ██║██╔══██╗██║╚██╗██║██╔═══╝ ██╔══██╗██╔══╝  ██╔══██╗██║   ██║██║   ██║   ██║
██████╔╝╚██████╔╝██║  ██║██║ ╚████║███████╗██████╔╝███████╗██║  ██║╚██████╔╝╚██████╔╝   ██║
╚═════╝  ╚═════╝ ╚═╝  ╚═╝╚═╝  ╚═══╝╚══════╝╚═════╝ ╚══════╝╚═╝  ╚═╝ ╚═════╝  ╚═════╝    ╚═╝"

echo "#Architecture: $(uname -a)"

echo "#CPU physical : $(grep -c "physical id" /proc/cpuinfo)"

echo "#vCPU : $(grep -c "processor" /proc/cpuinfo)"

memory_used=$(free -m | awk '/Mem:/ {print $3}')
memory_total=$(free -m | awk '/Mem:/ {print $2}')
memory_percent=$(awk "BEGIN {printf \"%.2f\", ($memory_used/$memory_total)*100}")
echo "#Memory Usage: $memory_used/${memory_total}MB (${memory_percent}%)"

disk_used=$(df --total -BM | awk '/total/ {print $3}' | sed 's/M//')
disk_total=$(df --total -BM | awk '/total/ {print $2}' | sed 's/M//')
disk_used_mb=$(awk "BEGIN {printf \"%d\", $disk_used * 8}")
disk_total_gb=$(awk "BEGIN {printf \"%d\", $disk_total * 8 / 1000}")
disk_percent_used=$(awk "BEGIN {printf \"%d\", 100 * $disk_used / $disk_total}")
echo "#Disk Usage: ${disk_used_mb}/${disk_total_gb}Gb (${disk_percent_used}%)"

# top is not reliable so we use mpstat from sysstat
# cpu_idle=$(top -bn1 | grep "Cpu(s)" | awk '{split($0, arr, ","); print arr[4]}' | awk '{print $1}')
cpu_idle=$(mpstat -P ALL 1 1 | grep Average | grep all | awk '{print $12}')
cpu_used=$(awk "BEGIN {printf \"%.1f\", 100.00 - $cpu_idle}")
echo "#CPU load: $cpu_used%"

last_boot=$(who -b | awk '{print $3, $4}')
echo "#Last boot: $last_boot"

is_lvm=$(lsblk | awk '{print $6}' | grep -q "lvm" && echo "yes" || echo "no")
echo "#LVM use: $is_lvm"

tcp_connections=$(ss -t | grep -c ESTAB)
echo "#Connections TCP : $tcp_connections ESTABLISHED"

users_logged=$(who | wc -l)
echo "#User log: $users_logged"

ip_address=$(hostname -I | awk '{print $1}')
mac_address=$(ip link show | awk '/ether/ {print $2}')
echo "#Network: IP $ip_address ($mac_address)"

sudo_amount=$()
echo "#Sudo : $sudo_amount cmd"

