#!/usr/bin/env bash
set -euo pipefail

# Day 2 Setup Script for NVIDIA-Omniverse/kit-app-template (usd_composer & usd_explorer)
WORKDIR="${1:-$HOME/omniverse-workspace}"
mkdir -p "$WORKDIR"
cd "$WORKDIR"

if [[ ! -d kit-app-template ]]; then
  git clone https://github.com/NVIDIA-Omniverse/kit-app-template.git
fi

cd kit-app-template
echo ""
echo "kit-app-template cloned at: $WORKDIR/kit-app-template"
echo "Next interactive steps:"
echo "  1. ./repo.sh template new   # Choose Application -> USD Composer (and repeat for USD Explorer)"
echo "  2. ./repo.sh build"
echo "  3. ./repo.sh launch"
