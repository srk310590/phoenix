#!/bin/bash

# Azure Web App provides PORT environment variable
# Phoenix uses PHOENIX_PORT, so we map it if PORT is set
if [ -n "$PORT" ]; then
    export PHOENIX_PORT=$PORT
else
    # Fallback to default port if PORT is not set
    export PHOENIX_PORT=6006
fi

# Set working directory for SQLite persistence in Azure
# This ensures data persists across deployments
export PHOENIX_WORKING_DIR=/home/site/wwwroot/data

# Activate virtual environment
VENV_DIR="/home/site/wwwroot/venv"
if [ -f "$VENV_DIR/bin/activate" ]; then
    source "$VENV_DIR/bin/activate"
fi

# Start Phoenix server using virtual environment's Python
python -m phoenix.server.main serve