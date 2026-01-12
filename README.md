# Linux End-to-End AI Development, Deployment, and Monitoring

**This repository demonstrates a complete production lifecycle for AI/ML systems on Linux.** It is designed to prove engineering competence in system-level operations, containerization, observability, and automated deployment of AI workloads, moving beyond simple notebook prototyping.

## Repository Structure

- **`app/`**: Contains the core AI application logic (training loop and inference API).
  - `train.py`: Simulates a robust PyTorch training loop with logging, checkpoints, and signal handling.
  - `inference.py`: FastAPI application serving model predictions with health checks.
  - `requirements.txt`: Minimal dependencies for production reproducibility.
- **`bash/`**: Production-grade shell scripts for lifecycle management.
  - `install_cuda.sh`: Verifies NVIDIA driver, CUDA toolkit, and GPU visibility.
  - `setup_env.sh`: Automates virtual environment creation and dependency installation.
  - `run_training.sh`: Launches background training processes with log redirection and PID tracking.
  - `cleanup.sh`: Safely removes temporary artifacts and cache files.
- **`docker/`**: Containerization configuration following NVIDIA best practices.
  - `Dockerfile`: Multi-stage build using `nvidia/cuda` base images.
  - `docker-compose.yml`: Orchestration for the AI service, network isolation, and resource implementation.
  - `entrypoint.sh`: Flexible entrypoint handling both training and inference modes.
- **`monitoring/`**: Observability tools for system and hardware metrics.
  - `cpu_mem_monitor.sh`: Lightweight bash-based logger for CPU/RAM usage.
  - `gpu_monitor.sh`: Captures GPU utilization, memory, and power draw via `nvidia-smi`.
  - `prometheus_setup.md`: Guide for integrating Prometheus, Node Exporter, and NVIDIA DCGM Exporter.
- **`deployment/`**: Strategies for production deployment.
  - `systemd_service.md`: Configuration for running the app as a managed system service.
  - `cron_jobs.md`: Automation patterns for retraining and maintenance.
  - `nginx_reverse_proxy.md`: Production web server configuration for the inference API.
- **`docs/`**: Advanced technical documentation.
  - `linux_commands.md`: Reference for advanced debugging (`strace`, `lsof`, `numactl`).
  - `performance_tuning.md`: System-level optimizations (Swap, NUMA, I/O).
  - `troubleshooting.md`: Diagnostic workflows for common failure scenarios (Zombies, CUDA errors).

## Setup & Execution

### 1. Environment Setup
Native Linux setup using the provided scripts:
```bash
# Verify GPU availability
./bash/install_cuda.sh

# Create environment
./bash/setup_env.sh
source .venv/bin/activate
```

### 2. Training
Launch a training job in the background. The script handles `nohup` and log management automatically.
```bash
./bash/run_training.sh
# Check progress
tail -f logs/training_*.log
```

### 3. Inference API
Start the FastAPI server for real-time predictions.
```bash
uvicorn app.inference:app --host 0.0.0.0 --port 8000
```
Test the endpoint:
```bash
curl -X POST "http://localhost:8000/predict" -H "Content-Type: application/json" -d '{"text": "Production AI is awesome", "request_id": "test_1"}'
```

## Docker Deployment
Full containerized stack with GPU support.
```bash
# Build and Run
docker-compose -f docker/docker-compose.yml up --build -d

# View Logs
docker-compose -f docker/docker-compose.yml logs -f ai-app
```

## Monitoring Strategy
Production monitoring relies on three pillars described in `monitoring/prometheus_setup.md`:
1. **System Metrics**: Node Exporter (CPU, RAM, Disk).
2. **GPU Telemetry**: NVIDIA DCGM Exporter (Temp, Power, SM Utilization).
3. **Application Metrics**: Prometheus Python Client (Latency, Request count).

## Results & Verification
See the `results/` directory for execution artifacts, including:
- **Training Logs**: `results/training.log`
- **System Metrics CSV**: `results/system_metrics.csv`
- **Inference Response**: `results/inference_response.json`

## 👤 Author

Furkan Karakaya
AI & Computer Vision Engineer

📧 [se.furkankarakaya@gmail.com](mailto:se.furkankarakaya@gmail.com)

## ⭐ If this project helps your workflow or research, consider starring the repository.

