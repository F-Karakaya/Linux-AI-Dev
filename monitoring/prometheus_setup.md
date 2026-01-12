# Prometheus & Grafana Setup for AI Workloads

This guide outlines the production-ready configuration for monitoring Linux AI systems using Prometheus, Node Exporter, and NVIDIA DCGM Exporter.

## 1. Architecture Overview

- **Node Exporter**: Collects OS-level metrics (CPU, Memory, Disk I/O, Network).
- **NVIDIA DCGM Exporter**: Collects deep GPU telemetry (Utilization, Memory, ECC Errors, Power, Temperature).
- **Prometheus**: Time-series database that scrapes metrics from the exporters.
- **Grafana**: Visualization dashboard connected to Prometheus.

## 2. Install & Configure Exporters

### Node Exporter
Download and run Node Exporter as a systemd service (see `deployment/systemd_service.md` for service template).

```bash
wget https://github.com/prometheus/node_exporter/releases/download/v1.5.0/node_exporter-1.5.0.linux-amd64.tar.gz
tar xvfz node_exporter-*.*
cd node_exporter-*.*
./node_exporter
```
*Metrics exposed at `:9100/metrics`*

### NVIDIA DCGM Exporter
Run using Docker for isolation and ease of update.

```bash
docker run -d --gpus all --rm -p 9400:9400 \
   nvcr.io/nvidia/k8s/dcgm-exporter:3.1.8-3.1.5-ubuntu22.04
```
*Metrics exposed at `:9400/metrics`*

## 3. Configure Prometheus

Create a `prometheus.yml` configuration file:

```yaml
global:
  scrape_interval: 15s

scrape_configs:
  - job_name: 'ai_server_node'
    static_configs:
      - targets: ['localhost:9100']

  - job_name: 'ai_server_gpu'
    static_configs:
      - targets: ['localhost:9400']
```

## 4. Grafana Dashboards

Recommended Dashboards to Import:
1. **Node Exporter Full** (ID: 1860) - For comprehensive system health.
2. **NVIDIA DCGM Exporter Dashboard** (ID: 12239) - For GPU-specific insights.

## 5. Alerts (Example)

To detect potential training failures or hardware issues, add alert rules in Prometheus:

```yaml
groups:
- name: GPU_Alerts
  rules:
  - alert: HighGPUTemperature
    expr: DCGM_FI_DEV_GPU_TEMP > 85
    for: 5m
    annotations:
      summary: "GPU high temperature warning"
```
