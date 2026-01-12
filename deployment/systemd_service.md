# Deploying AI Application as a Systemd Service

For production deployments on Linux avoiding Docker, or for managing the Docker daemon itself, `systemd` is the standard init system.

## Service File Configuration

Create a file at `/etc/systemd/system/ai-inference.service`:

```ini
[Unit]
Description=AI Inference API Service
After=network.target
# If using NVIDIA drivers, ensure they are loaded
After=nvidia-persistenced.service

[Service]
Type=simple
User=ai-user
Group=ai-user
WorkingDirectory=/opt/linux-ai-dev/app
Environment="PATH=/opt/linux-ai-dev/.venv/bin:/usr/bin"
Environment="CUDA_VISIBLE_DEVICES=0"

# Command to start the service
ExecStart=/opt/linux-ai-dev/.venv/bin/uvicorn inference:app --host 0.0.0.0 --port 8000

# Restart policy for resilience
Restart=always
RestartSec=5s

# Logging configuration (logs go to journald)
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
```

## Management Commands

1. **Reload Daemon**: `sudo systemctl daemon-reload`
2. **Enable on Boot**: `sudo systemctl enable ai-inference`
3. **Start Service**: `sudo systemctl start ai-inference`
4. **View Logs**: `journalctl -u ai-inference -f`
