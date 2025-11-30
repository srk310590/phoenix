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

# Install Python dependencies in virtual environment
echo "Installing Python dependencies..."

# Find Python executable
if command -v python3 &> /dev/null; then
    PYTHON_CMD="python3"
elif command -v python &> /dev/null; then
    PYTHON_CMD="python"
else
    echo "Error: Python not found"
    exit 1
fi

echo "Using Python: $($PYTHON_CMD --version)"

# Create virtual environment
VENV_DIR="/home/site/wwwroot/venv"
echo "Creating virtual environment at $VENV_DIR..."
$PYTHON_CMD -m venv "$VENV_DIR" || {
    echo "venv module not available, trying virtualenv..."
    # Try installing virtualenv first (might work with --break-system-packages)
    $PYTHON_CMD -m pip install --user virtualenv --break-system-packages || {
        echo "Failed to create virtual environment"
        exit 1
    }
    $PYTHON_CMD -m virtualenv "$VENV_DIR"
}

# Activate virtual environment
echo "Activating virtual environment..."
source "$VENV_DIR/bin/activate"

# Upgrade pip in virtual environment
echo "Upgrading pip..."
pip install --upgrade pip

# Install Phoenix with dependencies
echo "Installing Phoenix..."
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