#!/bin/bash

# Exit on error
set -e

# Enable build during deployment (if not already set)
export SCM_DO_BUILD_DURING_DEPLOYMENT=true

echo "Starting Phoenix deployment build..."

# Install Node.js dependencies and build frontend
echo "Building frontend..."
cd app

# Install pnpm using corepack (comes with Node.js, no root needed)
if ! command -v pnpm &> /dev/null; then
    echo "Setting up pnpm using corepack..."
    # Enable corepack (comes with Node.js 16.9+)
    corepack enable || true
    # Install pnpm via corepack
    corepack prepare pnpm@9.15.5 --activate || {
        echo "Corepack not available, installing pnpm locally..."
        # Fallback: install pnpm locally (no -g flag)
        npm install pnpm@9.15.5
        # Add local node_modules/.bin to PATH
        export PATH="$PWD/node_modules/.bin:$PATH"
    }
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