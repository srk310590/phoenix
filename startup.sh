#!/bin/bash

set -e

# Set port
export PHOENIX_PORT=${PORT:-6006}

# Set working directory
export PHOENIX_WORKING_DIR=/home/site/wwwroot/data
mkdir -p "$PHOENIX_WORKING_DIR"

# Navigate to repository
cd /home/site/repository

# Install Phoenix - use the Python that's in PATH (which Azure will set correctly)
echo "Installing Phoenix..."
python3 -m pip install --upgrade pip --break-system-packages --quiet
python3 -m pip install -e ".[container]" --break-system-packages

# Create symlinks if needed
if [ -f "tox.ini" ]; then
    python3 -m pip install tox --break-system-packages --quiet || true
    tox run -e add_symlinks || echo "Symlinks skipped"
fi

# Start Phoenix
echo "Starting Phoenix on port $PHOENIX_PORT"
exec python3 -m phoenix.server.main serve --host 0.0.0.0 --port $PHOENIX_PORT