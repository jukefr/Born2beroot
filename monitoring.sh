#!/usr/bin/env bash

echo "██████╗  ██████╗ ██████╗ ███╗   ██╗██████╗ ██████╗ ███████╗██████╗  ██████╗  ██████╗ ████████╗
██╔══██╗██╔═══██╗██╔══██╗████╗  ██║╚════██╗██╔══██╗██╔════╝██╔══██╗██╔═══██╗██╔═══██╗╚══██╔══╝
██████╔╝██║   ██║██████╔╝██╔██╗ ██║ █████╔╝██████╔╝█████╗  ██████╔╝██║   ██║██║   ██║   ██║
██╔══██╗██║   ██║██╔══██╗██║╚██╗██║██╔═══╝ ██╔══██╗██╔══╝  ██╔══██╗██║   ██║██║   ██║   ██║
██████╔╝╚██████╔╝██║  ██║██║ ╚████║███████╗██████╔╝███████╗██║  ██║╚██████╔╝╚██████╔╝   ██║
╚═════╝  ╚═════╝ ╚═╝  ╚═╝╚═╝  ╚═══╝╚══════╝╚═════╝ ╚══════╝╚═╝  ╚═╝ ╚═════╝  ╚═════╝    ╚═╝"

echo "#Architecture: $(uname -a)"

echo "#CPU physical: $(grep -c "physical id" /proc/cpuinfo)"

echo "#vCPU: $(grep -c "processor" /proc/cpuinfo)"

memory_used=$(free -m | awk '/Mem:/ {print $3}')
memory_total=$(free -m | awk '/Mem:/ {print $2}')
memory_percent=$(awk "BEGIN {printf \"%.2f\", ($memory_used/$memory_total)*100}")
echo "#Memory Usage: $memory_used/${memory_total}MB (${memory_percent}%)"

