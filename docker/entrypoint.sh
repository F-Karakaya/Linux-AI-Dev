#!/bin/bash
set -e

# Function to run training
run_train() {
    echo "Starting Training Mode..."
    exec python3 train.py "$@"
}

# Function to run inference API
run_inference() {
    echo "Starting Inference API Mode..."
    # Using uvicorn directly for production-grade async server
    exec uvicorn inference:app --host 0.0.0.0 --port 8000
}

# Switch based on the command passed to the container
case "$1" in
    train)
        shift
        run_train "$@"
        ;;
    inference)
        run_inference
        ;;
    *)
        # If the user passes a custom command (e.g. /bin/bash), execute it
        echo "Executing custom command: $@"
        exec "$@"
        ;;
esac
