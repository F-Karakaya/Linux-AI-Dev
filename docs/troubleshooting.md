# Troubleshooting Common Linux AI Failures

Diagnostic workflows for production issues.

## 1. "CUDA Interpreter Error" or "Driver Not Loaded"

**Symptoms**: PyTorch fails with CUDA errors, `nvidia-smi` hangs or returns an error.

**Diagnosis**:
- Check kernel module status: `lsmod | grep nvidia`
- Check dmesg for Xid errors: `dmesg | grep NVRM`

**Fix**:
- Reboot if `nvidia-smi` is hung.
- Reinstall drivers if kernel updated (`dkms` status).

## 2. Training Process Zombie State

**Symptoms**: `train.py` is not printing logs but process exists. GPU usage is 0%.

**Diagnosis**:
- Check process state: `ps -up <PID>` (State `D` means Uninterruptible Sleep, likely Device I/O wait).
- Use `strace`: `strace -p <PID>` to see if it's stuck on a specific fd.

**Fix**:
- If stuck in `D` state on NFS/Network drive, check network.
- `kill -9` might not work if in `D` state; requires addressing the I/O block.

## 3. Port Conflicts (Address already in use)

**Symptoms**: `inference.py` fails to start.

**Diagnosis**:
- Find the culprit: `lsof -i :8000` or `netstat -nlp | grep 8000`

**Fix**:
- Kill the old process: `kill <OLD_PID>`
- Or change port in `entrypoint.sh` / `docker-compose.yml`.

## 4. Permission Denied on Docker Socket

**Symptoms**: `docker-compose up` fails for non-root user.

**Fix**:
- Add user to docker group: `sudo usermod -aG docker $USER`
- Log out and log back in.
