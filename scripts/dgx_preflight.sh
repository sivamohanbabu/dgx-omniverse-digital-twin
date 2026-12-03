#!/usr/bin/env bash
set -euo pipefail

echo "=== DGX Preflight Check for Isaac Lab / WheeledLab / Omniverse ==="
echo "Date: $(date -u)"
echo "Hostname: $(hostname)"
echo "OS: $(grep -E '^(PRETTY_NAME|VERSION_ID)=' /etc/os-release 2>/dev/null | tr '\n' ' ' || uname -a)"
echo "Architecture: $(uname -m)"

echo ""
echo "--- GPU & NVIDIA Driver ---"
if command -v nvidia-smi >/dev/null 2>&1; then
  nvidia-smi --query-gpu=index,name,memory.total,driver_version --format=csv,noheader
  GPU_NAMES="$(nvidia-smi --query-gpu=name --format=csv,noheader)"
  if echo "$GPU_NAMES" | grep -qiE "A100|H100|H200|V100"; then
    echo "[WARN] Detected datacenter GPU without RT Cores ($GPU_NAMES)."
    echo "       State-based headless RL works; RTX camera rendering (RSS_VISUAL_CONFIG / Kit RTX) is unsupported."
  else
    echo "[OK] GPU detected: $GPU_NAMES"
  fi
else
  echo "[FAIL] nvidia-smi not found. NVIDIA GPU driver is required."
fi

echo ""
echo "--- Container & Python Tooling ---"
command -v docker >/dev/null 2>&1 && docker --version || echo "[WARN] docker not found"
command -v conda >/dev/null 2>&1 && conda --version || echo "[WARN] conda not found (install Miniconda or use NGC container)"
command -v git >/dev/null 2>&1 && git --version || echo "[FAIL] git not found"
command -v python3 >/dev/null 2>&1 && python3 --version || echo "[WARN] python3 not found"

echo ""
echo "--- Disk Space (Recommend >= 60 GB free for Isaac Sim + caches) ---"
df -h .
