#!/bin/bash
set -euo pipefail

echo "=== Installing development tools on Amazon Linux 2023 ==="

command_exists() { command -v "$1" >/dev/null 2>&1; }

# --------------------------
# Docker Engine
# --------------------------
if command_exists docker; then
  echo "Docker is already installed."
else
  echo "Installing Docker..."
  sudo dnf install -y docker
  sudo systemctl enable --now docker
  sudo usermod -aG docker "$USER" || true
fi

# --------------------------
# Docker Compose v2 (CLI plugin via GitHub)
# Usage: docker compose ...
# --------------------------
if docker compose version >/dev/null 2>&1; then
  echo "Docker Compose v2 is already installed."
else
  echo "Installing Docker Compose v2 plugin from GitHub releases..."
  COMPOSE_VERSION="${COMPOSE_VERSION:-v2.29.7}"

  ARCH="$(uname -m)"
  case "$ARCH" in
    x86_64)  ARCH="x86_64" ;;
    aarch64|arm64) ARCH="aarch64" ;;
    *) echo "Unsupported arch: $(uname -m)"; exit 1 ;;
  esac

  sudo mkdir -p /usr/local/lib/docker/cli-plugins
  sudo curl -sSL "https://github.com/docker/compose/releases/download/${COMPOSE_VERSION}/docker-compose-linux-${ARCH}" \
    -o /usr/local/lib/docker/cli-plugins/docker-compose
  sudo chmod +x /usr/local/lib/docker/cli-plugins/docker-compose

  if ! docker compose version >/dev/null 2>&1; then
    echo "ERROR: docker compose not detected after install." >&2
    exit 1
  fi
fi

# --------------------------
# Python 3.9+ and pip
# --------------------------
if command_exists python3; then
  PYVER=$(python3 -V 2>&1 | awk '{print $2}')
  echo "Python $PYVER detected."
else
  echo "Installing Python 3..."
  sudo dnf install -y python3
fi

# Ensure pip exists
if python3 -m pip --version >/dev/null 2>&1; then
  echo "pip is already installed."
else
  echo "Installing pip..."
  sudo dnf install -y python3-pip || true
  python3 -m ensurepip --upgrade || true
fi

# Upgrade pip tooling
python3 -m pip install --upgrade pip setuptools wheel

# --------------------------
# Django
# --------------------------
if python3 -m pip show django >/dev/null 2>&1; then
  echo "Django is already installed."
else
  echo "Installing Django..."
  python3 -m pip install django
fi

echo "=== Installation complete! ==="
echo "Docker: $(docker --version 2>/dev/null || echo not found)"
echo "Compose: $(docker compose version 2>/dev/null || echo not found)"
echo "Python: $(python3 -V 2>/dev/null || echo not found)"
echo "pip: $(python3 -m pip --version 2>/dev/null || echo not found)"
echo "Django: $(python3 -m django --version 2>/dev/null || echo not found)"