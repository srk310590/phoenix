#!/bin/bash

# Azure Web App provides PORT environment variable
# Phoenix uses PHOENIX_PORT, so we map it if PORT is set
if [ -n "$PORT" ]; then
    export PHOENIX_PORT=$PORT
fi

# Set working directory for SQLite persistence in Azure
# This ensures data persists across deployments
export PHOENIX_WORKING_DIR=/home/site/wwwroot/data

# Start Phoenix server
python -m phoenix.server.main serve