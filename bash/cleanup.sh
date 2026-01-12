#!/bin/bash

PROJECT_ROOT="$(dirname "$(dirname "$(readlink -f "$0")")")"

echo "Cleaning up temporary files in $PROJECT_ROOT..."

# Clean Python cache
find "$PROJECT_ROOT" -type d -name "__pycache__" -exec rm -rf {} +
find "$PROJECT_ROOT" -type f -name "*.pyc" -delete

# Clean logs (optional, maybe ask user first in real scenario, but implemented as safe cleanup here)
# rm -rf "$PROJECT_ROOT/logs/*"

# Remove build artifacts
rm -rf "$PROJECT_ROOT/build"
rm -rf "$PROJECT_ROOT/dist"
rm -rf "$PROJECT_ROOT/*.egg-info"

echo "Cleanup complete."
