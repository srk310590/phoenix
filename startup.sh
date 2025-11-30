#!/bin/bash

set -e

# Azure Web App provides PORT environment variable
# Phoenix uses PHOENIX_PORT, so we map it
export PHOENIX_PORT=${PORT:-6006}

# Set host (Phoenix defaults to 0.0.0.0, but we'll set it explicitly)
export PHOENIX_HOST=0.0.0.0

# Set working directory for SQLite persistence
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

# Start Phoenix (no command-line arguments needed - uses environment variables)
echo "Starting Phoenix on $PHOENIX_HOST:$PHOENIX_PORT"
exec python3 -m phoenix.server.main serve