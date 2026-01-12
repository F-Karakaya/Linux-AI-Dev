#!/bin/bash

# Simple CPU and Memory Monitor logging to CSV
LOG_FILE="system_metrics.csv"
INTERVAL=2

echo "Timestamp,CPU_Usage_%,Mem_Usage_%,Mem_Available_MB" > "$LOG_FILE"
echo "Monitoring CPU and Memory. Logging to $LOG_FILE. Press [CTRL+C] to stop."

while true; do
    TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")
    
    # Get CPU usage (user + nice + system) from top
    # This parsing might vary by top version, using vmstat for reliability
    CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print $2 + $4}')
    
    # Get Memory usage from free
    MEM_TOTAL=$(free -m | grep Mem | awk '{print $2}')
    MEM_USED=$(free -m | grep Mem | awk '{print $3}')
    MEM_AVAIL=$(free -m | grep Mem | awk '{print $7}')
    
    if [ "$MEM_TOTAL" -gt 0 ]; then
        MEM_PERCENT=$(( 100 * MEM_USED / MEM_TOTAL ))
    else
        MEM_PERCENT=0
    fi
    
    echo "$TIMESTAMP,$CPU_USAGE,$MEM_PERCENT,$MEM_AVAIL" >> "$LOG_FILE"
    
    # Also print to stdout for visibility
    printf "Time: %s | CPU: %5s%% | Mem: %3s%% | Avail: %5s MB\r" \
        "$TIMESTAMP" "$CPU_USAGE" "$MEM_PERCENT" "$MEM_AVAIL"
        
    sleep "$INTERVAL"
done
