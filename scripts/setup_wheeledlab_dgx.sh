#!/usr/bin/env bash
set -euo pipefail

# Day 1 Setup Script for x86_64 Ubuntu / DGX OS with Conda
WORKDIR="${1:-$HOME/wheeledlab-workspace}"
mkdir -p "$WORKDIR"
cd "$WORKDIR"

if [[ "$(uname -m)" != "x86_64" ]]; then
  echo "Detected $(uname -m). On aarch64 (e.g. DGX Spark), use the NGC aarch64 container path in docs/day1-wheeledlab-dgx.md."
  exit 1
fi

if ! command -v conda >/dev/null 2>&1; then
  echo "Conda not found. Install Miniconda/Anaconda or use the NGC Docker container."
  exit 1
fi

eval "$(conda shell.bash hook)"
if ! conda env list | awk '{print $1}' | grep -qx "WL"; then
  conda create -n WL python=3.10 -y
fi
conda activate WL

pip install --upgrade pip
pip install 'isaacsim[all,extscache]==4.5.0' --extra-index-url https://pypi.nvidia.com

if [[ ! -d IsaacLab ]]; then
  git clone --branch v2.0.2 https://github.com/isaac-sim/IsaacLab.git
fi
(cd IsaacLab && ./isaaclab.sh -i)

# Critical compatibility fix required by WheeledLab
pip install --force-reinstall "numpy<2"

if [[ ! -d WheeledLab ]]; then
  git clone https://github.com/UWRobotLearning/WheeledLab.git
fi

cd WheeledLab/source
pip install -e wheeledlab -e wheeledlab_tasks -e wheeledlab_assets -e wheeledlab_rl

echo ""
echo "Setup complete! Test Day 1 headless training with:"
echo "  conda activate WL && cd $WORKDIR/WheeledLab"
echo "  python source/wheeledlab_rl/scripts/train_rl.py --headless -r RSS_DRIFT_CONFIG train.log.no_wandb=True"
