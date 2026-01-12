#!/bin/bash
set -e

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}[INFO] Starting CUDA and GPU verification...${NC}"

# 1. Check if NVIDIA GPU is present via LSPCI
echo -e "${GREEN}[INFO] Checking for NVIDIA hardware...${NC}"
if lspci | grep -i nvidia > /dev/null; then
    echo -e "${GREEN}[OK] NVIDIA GPU found.${NC}"
else
    echo -e "${RED}[WARN] No NVIDIA GPU hardware detected via lspci. This might be a container or VM.${NC}"
fi

# 2. Check for nvidia-smi
echo -e "${GREEN}[INFO] Checking for NVIDIA drivers...${NC}"
if command -v nvidia-smi &> /dev/null; then
    echo -e "${GREEN}[OK] nvidia-smi found.${NC}"
    DRIVER_VERSION=$(nvidia-smi --query-gpu=driver_version --format=csv,noheader | head -n 1)
    echo -e "${GREEN}[INFO] NVIDIA Driver Version: $DRIVER_VERSION${NC}"
else
    echo -e "${RED}[ERROR] nvidia-smi not found. Drivers may not be installed.${NC}"
    exit 1
fi

# 3. Check for specific CUDA toolkit compiler (nvcc)
echo -e "${GREEN}[INFO] Checking for CUDA Toolkit (nvcc)...${NC}"
if command -v nvcc &> /dev/null; then
    NVCC_VERSION=$(nvcc --version | grep "release" | awk '{print $6}' | cut -c2-)
    echo -e "${GREEN}[OK] CUDA Toolkit found. Version: $NVCC_VERSION${NC}"
else
    echo -e "${RED}[WARN] nvcc not found. CUDA Toolkit might not be in PATH or installed. Runtime might still work if drivers are present.${NC}"
fi

# 4. Verify GPU visibility
echo -e "${GREEN}[INFO] Verifying GPU visibility...${NC}"
GPU_COUNT=$(nvidia-smi --query-gpu=count --format=csv,noheader | head -n 1)
if [ "$GPU_COUNT" -gt 0 ]; then
    echo -e "${GREEN}[OK] $GPU_COUNT GPU(s) detected and accessible.${NC}"
else
    echo -e "${RED}[ERROR] Driver detected but no GPUs are visible.${NC}"
    exit 1
fi

echo -e "${GREEN}[SUCCESS] GPU environment verification complete.${NC}"
