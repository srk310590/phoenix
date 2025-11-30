#!/bin/bash

# Exit on error
set -e

# Enable build during deployment (if not already set)
export SCM_DO_BUILD_DURING_DEPLOYMENT=true

echo "Starting Phoenix deployment build..."

# Install Node.js dependencies and build frontend
echo "Building frontend..."
cd app

# Install pnpm if not available
if ! command -v pnpm &> /dev/null; then
    echo "Installing pnpm..."
    npm install -g pnpm@9.15.5
fi

# Install dependencies and build
pnpm install --frozen-lockfile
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