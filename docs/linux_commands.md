# Essential Linux Commands for AI/ML Engineers

Beyond the basics (`cd`, `ls`, `grep`), these commands are critical for debugging and monitoring production AI systems.

## Process & Resource Management

### `htop`
Interactive process viewer. Use it to check for stuck python processes or high CPU load.
```bash
htop -u ai-user
```

### `watch`
Execute a program periodically. Great for monitoring directory sizes or simple GPU stats if `nvidia-smi -l` isn't available.
```bash
watch -n 1 "du -sh checkpoints/"
```

### `lsof` (List Open Files)
Find which process is holding a port or a file.
```bash
# Check who is using port 8000
lsof -i :8000
```

### `strace`
Trace system calls and signals. Invaluable for debugging "hanging" python scripts waiting on I/O.
```bash
# Trace file operations of a running PID
strace -p <PID> -e trace=file
```

## Text Processing

### `jq`
Command-line JSON processor. Essential for parsing logs or API responses.
```bash
# Extract accuracy from JSON logs
cat training_log.json | jq '.validation_accuracy'
```

### `awk`
Pattern scanning and processing language.
```bash
# Sum column 3 (memory usage) from a CSV log
awk -F',' '{sum+=$3} END {print sum}' metrics.csv
```

## Network

### `netstat` / `ss`
Investigate socket statistics.
```bash
# Show listening TCP sockets
ss -tuln
```
