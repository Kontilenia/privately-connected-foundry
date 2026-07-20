#!/bin/bash
set -e

VENV_DIR="$HOME/.venvs/privately-connected-foundry"

echo "Creating virtual environment at $VENV_DIR..."
rm -rf "$VENV_DIR"
python -m venv "$VENV_DIR"

echo "Activating virtual environment..."
source "$VENV_DIR/bin/activate"

echo "Upgrading pip..."
python -m pip install --upgrade pip

echo "Installing dependencies from requirements.txt..."
python -m pip install -r src/backend/requirements.txt

echo "Post-create setup complete."