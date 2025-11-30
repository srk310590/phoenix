#!/bin/bash

# Exit on error
set -e

# Enable build during deployment
export SCM_DO_BUILD_DURING_DEPLOYMENT=true

echo "Starting Phoenix deployment build..."

# Install Node.js dependencies and build frontend
echo "Building frontend..."
cd app

# Install pnpm using standalone installer (no root needed)
echo "Installing pnpm..."
if ! command -v pnpm &> /dev/null; then
    # Download and install pnpm standalone (no root required)
    curl -fsSL https://get.pnpm.io/install.sh | sh -
    # Add pnpm to PATH for current session
    export PNPM_HOME="$HOME/.local/share/pnpm"
    export PATH="$PNPM_HOME:$PATH"
else
    echo "pnpm already available"
fi

# Verify pnpm is available
if ! command -v pnpm &> /dev/null; then
    # Fallback: try to use pnpm from home directory
    export PNPM_HOME="$HOME/.local/share/pnpm"
    export PATH="$PNPM_HOME:$PATH"
    
    # If still not found, use the pnpm binary directly
    if [ -f "$PNPM_HOME/pnpm" ]; then
        alias pnpm="$PNPM_HOME/pnpm"
    fi
fi

# Install dependencies and build using pnpm
echo "Installing frontend dependencies with pnpm..."
pnpm install --frozen-lockfile

echo "Building frontend..."
pnpm run build

cd ..

# Install Python dependencies
echo "Installing Python dependencies..."
pip install --upgrade pip
pip install -e ".[container]"

# Create symlinks for local packages (if needed)
echo "Setting up symlinks..."
if [ -f "tox.ini" ]; then
    pip install tox || true
    tox run -e add_symlinks || echo "Symlinks setup skipped"
fi

# Create data directory for SQLite persistence
echo "Creating data directory..."
mkdir -p /home/site/wwwroot/data

echo "Build completed successfully!"