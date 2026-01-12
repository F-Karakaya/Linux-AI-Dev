# System Performance Tuning for AI Workloads

Optimizing Linux for high-performance AI training and inference involves more than just Python code optimization.

## 1. CPU Affinity & NUMA Awareness

On dual-socket systems, cross-socket memory access kills performance.

### `numactl`
Bind your training process to the CPU cores local to the GPU being used.
```bash
# Run on cores 0-15 and memory node 0
numactl --cpunodebind=0 --membind=0 python train.py
```

### `taskset`
Manually set CPU affinity for a running process to prevent context switching.
```bash
taskset -cp 0-7 <PID>
```

## 2. Memory Management

### Swapiness
For Deep Learning, swapping is fatal to performance. Reduce swappiness to favor keeping pages in RAM.
```bash
# Temporary
sudo sysctl vm.swappiness=10
# Permanent in /etc/sysctl.conf
vm.swappiness=10
```

### OOM Killer
Protect critical training processes from being killed by the Out-Of-Memory killer during memory pressure spikes.
```bash
echo -1000 > /proc/<PID>/oom_score_adj
```

## 3. GPU Optimization

### Persistence Mode
Keep the GPU driver loaded even when no processes are running to reduce latency startup costs.
```bash
nvidia-smi -pm 1
```

### Clock Locking (Advanced)
Lock GPU clocks to a stable high frequency to prevent throttling and jitter (requires root and cooling awareness).
```bash
nvidia-smi -lgc 1410
```

## 4. Disk I/O

- **Noatime**: Mount datasets with `noatime` to prevent write operations (updating access times) during reads.
- **Page Cache**: Ensure enough RAM is free for OS page masking if you are reading standard image files from disk.
