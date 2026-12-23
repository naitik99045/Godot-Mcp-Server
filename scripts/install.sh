#!/usr/bin/env bash
set -euo pipefail
python3 -m venv .venv
. .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -e .
printf 'Installed. Copy godot/addons/godot_mcp into your Godot project and enable the plugin.\n'
