#!/bin/bash

# Exit on error
set -e

# Enable build during deployment
export SCM_DO_BUILD_DURING_DEPLOYMENT=true

# Set shell for pnpm installer
export SHELL=/bin/bash

echo "Starting Phoenix deployment build..."

# Install Node.js dependencies and build frontend
echo "Building frontend..."
cd app

# Download pnpm binary directly (no installer script needed)
echo "Setting up pnpm..."
PNPM_VERSION="9.15.5"
PNPM_DIR="$HOME/.local/share/pnpm"
PNPM_BIN="$PNPM_DIR/pnpm"

# Create directory if it doesn't exist
mkdir -p "$PNPM_DIR"

# Download pnpm standalone binary if not exists
if [ ! -f "$PNPM_BIN" ]; then
    echo "Downloading pnpm binary..."
    # Download the Linux x64 binary
    curl -fsSL "https://github.com/pnpm/pnpm/releases/download/v${PNPM_VERSION}/pnpm-linux-x64" -o "$PNPM_BIN"
    chmod +x "$PNPM_BIN"
    echo "pnpm downloaded successfully"
fi

# Add pnpm to PATH
export PATH="$PNPM_DIR:$PATH"

# Verify pnpm works
echo "Verifying pnpm installation..."
"$PNPM_BIN" --version || {
    echo "Error: pnpm binary not working"
    exit 1
}

# Install dependencies and build
echo "Installing frontend dependencies with pnpm..."
"$PNPM_BIN" install --frozen-lockfile

echo "Building frontend..."
"$PNPM_BIN" run build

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