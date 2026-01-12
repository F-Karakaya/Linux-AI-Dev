#!/bin/bash

# Navigate to project root
SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_ROOT/app" || exit

LOG_DIR="$PROJECT_ROOT/logs"
mkdir -p "$LOG_DIR"

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
LOG_FILE="$LOG_DIR/training_$TIMESTAMP.log"

echo "Starting training run at $TIMESTAMP..."
echo "Logs will be written to $LOG_FILE"

# Activate virtualenv if present
if [ -f "$PROJECT_ROOT/.venv/bin/activate" ]; then
    source "$PROJECT_ROOT/.venv/bin/activate"
fi

# Run training in background with nohup to disconnect from terminal session
nohup python3 train.py \
    --epochs 10 \
    --batch-size 64 \
    --output-dir "$PROJECT_ROOT/checkpoints/$TIMESTAMP" \
    > "$LOG_FILE" 2>&1 &

PID=$!
echo "Training started with PID: $PID"
echo "Monitor progress with: tail -f $LOG_FILE"
echo "$PID" > "$LOG_DIR/last_run.pid"
