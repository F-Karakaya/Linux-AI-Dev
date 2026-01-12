#!/bin/bash

# GPU Monitor using nvidia-smi
LOG_FILE="gpu_metrics.csv"
INTERVAL=1

if ! command -v nvidia-smi &> /dev/null; then
    echo "Error: nvidia-smi not found. Cannot monitor GPU."
    exit 1
fi

echo "Timestamp,GPU_ID,Utilization_%,Memory_Used_MB,Power_Draw_W,Temp_C" > "$LOG_FILE"
echo "Monitoring GPU. Logging to $LOG_FILE. Press [CTRL+C] to stop."

while true; do
    TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")
    
    # Query specific metrics in CSV format from nvidia-smi
    # index, utilization.gpu, memory.used, power.draw, temperature.gpu
    nvidia-smi --query-gpu=index,utilization.gpu,memory.used,power.draw,temperature.gpu \
        --format=csv,noheader,nounits | while read -r line; do
            echo "$TIMESTAMP,$line" >> "$LOG_FILE"
        done
        
    sleep "$INTERVAL"
done
