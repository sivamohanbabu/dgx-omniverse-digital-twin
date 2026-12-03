# Day 1: DGX Preflight, Isaac Lab & Headless WheeledLab Training

## Goal for Day 1
Verify your DGX node, install **Isaac Sim 4.5.0 + Isaac Lab v2.0.2 + WheeledLab**, and complete a headless RL training run (`RSS_DRIFT_CONFIG`).

---

## Step 1: Run DGX Preflight (10 min)
```bash
chmod +x scripts/*.sh
./scripts/dgx_preflight.sh
```
Check the output for:
1. **Architecture:** `x86_64` (standard DGX A100/H100/Station) vs `aarch64` (DGX Spark).
2. **GPU Model:**
   * **L40S / RTX:** Full support (state + camera tasks).
   * **A100 / H100 / H200:** State-based `--headless` RL only (no hardware RT cores for RTX cameras).

---

## Step 2: Choose Setup Path

### Path A — `x86_64` DGX with Conda (Native Ubuntu / DGX OS)
```bash
./scripts/setup_wheeledlab_dgx.sh
```
*(Requires `conda`, `git`, `cmake`, and `build-essential`.)*

### Path B — NGC Container (Recommended on Shared DGX Clusters or `aarch64` DGX Spark)
Pull the official Isaac Sim container matching your architecture and launch with GPU + Vulkan access:
```bash
docker run --name isaac-sim --entrypoint bash -it --gpus all \
  -e "ACCEPT_EULA=Y" -e "PRIVACY_CONSENT=Y" \
  -v ~/wheeledlab-workspace:/workspace \
  nvcr.io/nvidia/isaac-sim:4.5.0
```
Inside the container, clone **Isaac Lab `v2.0.2`** and **WheeledLab**, force `pip install --force-reinstall "numpy<2"`, and install the 4 WheeledLab packages in editable mode:
```bash
cd /workspace
git clone https://github.com/UWRobotLearning/WheeledLab.git
cd WheeledLab/source
pip install -e wheeledlab -e wheeledlab_tasks -e wheeledlab_assets -e wheeledlab_rl
```

---

## Step 3: Run Headless RL Training
```bash
conda activate WL   # if using Conda
cd ~/wheeledlab-workspace/WheeledLab

# Drifting policy (headless, W&B disabled for quick verification)
python source/wheeledlab_rl/scripts/train_rl.py --headless -r RSS_DRIFT_CONFIG train.log.no_wandb=True
```

### Troubleshooting DGX A100 / H100 Errors
If you see `VkResult: ERROR_DEVICE_LOST` or `carb.graphics-vulkan.plugin` on an A100/H100:
1. Open `WheeledLab/source/wheeledlab_rl/wheeledlab_rl/startup.py`.
2. Change line 32 from `args_cli.enable_cameras = True` to `args_cli.enable_cameras = False` when running state-only configs (`RSS_DRIFT_CONFIG`, `RSS_ELEV_CONFIG`).
3. Ensure `RSS_VISUAL_CONFIG` (which requires camera rendering) is reserved for RT-core GPUs (L40S / RTX).

---

## Day 1 Checkpoint
By the end of Day 1 you should observe:
* `nvidia-smi` showing active GPU compute memory used by PhysX/RL training.
* Episode reward and training iteration logs advancing cleanly in headless mode.
* Model checkpoints written under `WheeledLab/logs/`.
