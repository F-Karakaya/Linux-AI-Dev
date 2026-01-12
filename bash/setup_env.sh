#!/bin/bash
set -e

PROJECT_ROOT="$(dirname "$(dirname "$(readlink -f "$0")")")"
VENV_DIR="$PROJECT_ROOT/.venv"

echo "Setting up environment in $PROJECT_ROOT..."

# Check for python3
if ! command -v python3 &> /dev/null; then
    echo "Error: python3 could not be found."
    exit 1
fi

# Create Virtual Environment
if [ -d "$VENV_DIR" ]; then
    echo "Virtual environment already exists at $VENV_DIR."
else
    echo "Creating virtual environment..."
    python3 -m venv "$VENV_DIR"
fi

# Activate
source "$VENV_DIR/bin/activate"

# Install Dependencies
if [ -f "$PROJECT_ROOT/app/requirements.txt" ]; then
    echo "Installing dependencies..."
    pip install --upgrade pip
    pip install -r "$PROJECT_ROOT/app/requirements.txt"
    echo "Dependencies installed."
else
    echo "Warning: requirements.txt not found."
fi

echo "Environment setup complete. To activate run: source .venv/bin/activate"
