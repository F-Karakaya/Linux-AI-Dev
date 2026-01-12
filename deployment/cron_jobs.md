# Automating AI Workflows with Cron

Cron is essential for scheduling regular maintenance, retraining, or health check tasks in a Linux environment.

## Crontab Configuration

Edit the crontab for the current user:
```bash
crontab -e
```

## Recommended Schedules

### 1. Daily Model Retraining (Midnight)
Automate the retraining process every night at 00:00.
```cron
0 0 * * * /bin/bash /opt/linux-ai-dev/bash/run_training.sh >> /var/log/ai-retrain.log 2>&1
```

### 2. Hourly Health Check
Verify the inference API is responding every hour.
```cron
0 * * * * curl -f -s http://localhost:8000/health || echo "Health check failed at $(date)" >> /var/log/ai-health.log
```

### 3. Weekly Cleanup
Remove old checkpoints and logs every Sunday at 3 AM to save disk space.
```cron
0 3 * * 0 /bin/bash /opt/linux-ai-dev/bash/cleanup.sh >> /var/log/ai-cleanup.log 2>&1
```

## Best Practices
- **Always use absolute paths** for scripts and binaries.
- **Redirect output** (`>> logfile 2>&1`) to capture success and error messages; cron swallows stdout by default.
- **Environment Variables**: Cron runs with a minimal environment. Load necessary vars or source `.bashrc` inside your script if needed.
