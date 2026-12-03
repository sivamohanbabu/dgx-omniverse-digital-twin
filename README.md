# DGX 2-Day Sprint: WheeledLab, USD Composer, USD Explorer & Digital Twins

![DGX Omniverse OpenUSD Digital Twin Architecture](docs/media/dgx-digital-twin-architecture.png)

A focused **2-day execution guide and starter toolkit** to run **NVIDIA Isaac Lab + WheeledLab** and **Omniverse `kit-app-template` (`usd_composer` & `usd_explorer`)** on an **NVIDIA DGX** system, culminating in a working mental model and prototype of a **Digital Twin**.

---

## Architecture Overview: How Everything Connects into a Digital Twin

A **Digital Twin** is not just a static 3D CAD render—it is a **physically accurate virtual replica synchronized with real-time data and physics simulation**:

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    OPENUSD STAGE (Single Source of Truth)               │
│   Layers • Prims • Payloads • Physics (PhysX) • Materials • Metadata    │
└───────▲─────────────────────────▲───────────────────────────▲───────────┘
        │                         │                           │
┌───────┴────────┐       ┌────────┴────────┐         ┌────────┴───────────┐
│  USD Composer  │       │  USD Explorer   │         │ Omniverse Links /  │
│ (Authoring)    │       │ (View & Review) │         │ Live Telemetry     │
│ Assemble CAD,  │       │ Navigate large  │         │ CAD, BIM, ROS 2,   │
│ lights, robots │       │ facility twins  │         │ IoT / MQTT streams │
└────────────────┘       └─────────────────┘         └────────▲───────────┘
                                                              │
                                                     ┌────────┴───────────┐
                                                     │ Isaac Sim / Lab &  │
                                                     │ WheeledLab RL      │
                                                     │ (Headless DGX Sim) │
                                                     └────────────────────┘
```

1. **OpenUSD:** Non-destructive layered scene graph combining geometry, physics, and live attributes.
2. **USD Composer (`templates/apps/usd_composer`):** Authoring tool to assemble scenes, robots, terrains, lighting, and physics.
3. **USD Explorer (`templates/apps/usd_explorer`):** Large-scale facility viewer for inspection, sectioning, measuring, and streaming.
4. **Omniverse Links / Connectors:** Bridges syncing CAD/BIM tools, ROS 2, and IoT sensors into the USD Stage.
5. **Isaac Lab + WheeledLab:** GPU-accelerated PhysX simulation and Reinforcement Learning (`--headless` on DGX) for autonomous mobile robots.

---

## DGX Compatibility Check (Read Before Day 1)

| DGX Hardware Type | Architecture | State-Based RL (`RSS_DRIFT_CONFIG`, `RSS_ELEV_CONFIG`) | Camera / RTX Rendering (`RSS_VISUAL_CONFIG`, `usd_composer`, `usd_explorer`) |
| :--- | :--- | :--- | :--- |
| **DGX with L40S / RTX GPUs** | `x86_64` | Supported (`--headless`) | Supported (hardware RT cores present; supports streaming/GUI) |
| **DGX A100 / H100 / H200** | `x86_64` | Supported (`--headless`, **disable camera rendering**) | Not natively supported (no RT cores -> Vulkan/RTX camera errors) |
| **DGX Spark** | `aarch64` | Supported via `aarch64` NGC container | Supported via `aarch64` container (fewer validated GUI/OpenXR features) |

> [!IMPORTANT]
> In `WheeledLab/source/wheeledlab_rl/wheeledlab_rl/startup.py`, `args_cli.enable_cameras = True` is set unconditionally. On **A100/H100** DGX nodes without RT cores, set `enable_cameras = False` for state-only headless runs (`RSS_DRIFT_CONFIG`, `RSS_ELEV_CONFIG`).

---

## 2-Day DGX Schedule

### Day 1 — DGX Preflight + Headless Isaac Lab & WheeledLab
* **Morning (2–3 hrs): Environment & Preflight**
  * Run `./scripts/dgx_preflight.sh` to verify GPU model, driver, architecture (`x86_64` vs `aarch64`), Docker/NVIDIA Container Toolkit, and Conda.
  * Set up Python `3.10`, **Isaac Sim `4.5.0`**, **Isaac Lab `v2.0.2`**, and downgrade NumPy (`pip install --force-reinstall "numpy<2"`).
  * Clone & install `UWRobotLearning/WheeledLab` (or run `./scripts/setup_wheeledlab_dgx.sh`).
* **Afternoon (3–4 hrs): Headless RL Training**
  * Launch headless training (`RSS_DRIFT_CONFIG`, `train.log.no_wandb=True`).
  * Understand headless vs. GUI execution, check GPU utilization (`nvidia-smi`), and inspect saved policy checkpoints/logs.
* Full guide: [`docs/day1-wheeledlab-dgx.md`](docs/day1-wheeledlab-dgx.md)

### Day 2 — `kit-app-template` (`usd_composer` & `usd_explorer`) + Digital Twin Capstone
* **Morning (2–3 hrs): OpenUSD + `kit-app-template`**
  * Clone `NVIDIA-Omniverse/kit-app-template` via `./scripts/setup_kit_app_dgx.sh`.
  * Generate both **`usd_composer`** and **`usd_explorer`** reference apps.
  * Learn OpenUSD core primitives: **Prims, Properties, Layers, References, Payloads, and Variants**.
* **Afternoon (3–4 hrs): Omniverse Links & Digital Twin Integration**
  * Connect a scene built in **USD Composer** into **USD Explorer**.
  * Map how live robot poses/telemetry (from Isaac Sim / WheeledLab / ROS 2 / IoT) update USD attributes in real time to form a closed-loop **Digital Twin**.
* Full guide: [`docs/day2-composer-explorer-digital-twin.md`](docs/day2-composer-explorer-digital-twin.md)

---

## Project Result Visual Templates

> [!NOTE]
> These images are **illustrative result templates** showing the expected Day 1 training outputs and Day 2 Digital Twin viewport layout. Replace them with your own live DGX screenshots/plots under `docs/media/` as you complete each milestone.

### Day 1 Result Template — Headless WheeledLab RL (`RSS_DRIFT_CONFIG`)
![Day 1 WheeledLab Headless RL Result Template](docs/media/wheeledlab-headless-rl-result.png)

### Day 2 Result Template — USD Explorer & Live Digital Twin Telemetry
![Day 2 USD Explorer Digital Twin Result Template](docs/media/usd-explorer-digital-twin-result.png)

---

## Runnable Infrastructure Options

| Environment / Provider | GPU / Shape | Container / Tooling | Best For |
| :--- | :--- | :--- | :--- |
| **DGX Station / L40S / RTX Node** | L40S, RTX 4080/4090/6000 Ada (with RT Cores) | Native Ubuntu (`python=3.10`) or `nvcr.io/nvidia/isaac-sim:4.5.0` | Full stack: headless RL + RTX camera policies (`RSS_VISUAL_CONFIG`) + `usd_composer` / `usd_explorer` |
| **DGX A100 / H100 / H200** | Datacenter GPUs (no RT Cores) | `nvcr.io/nvidia/isaac-sim:4.5.0` (`--gpus all`) | High-throughput **headless state-based RL** (`RSS_DRIFT_CONFIG`, `RSS_ELEV_CONFIG` with camera rendering off) |
| **DGX Spark (`aarch64`)** | Grace + Blackwell (`DGX OS 7`) | `nvcr.io/nvidia/isaac-sim` (`aarch64` container) | ARM64 containerized Isaac Sim/Lab runs |
| **NVIDIA Brev** | 1-click L40S / cloud GPUs | Pre-configured terminal/Jupyter + `nvcr.io` | Fastest cloud setup without local hardware |
| **AWS EC2 (`G5` / `G6` / `G6e`)** | A10G / L4 / L40S (scales with **SageMaker HyperPod** & **NVIDIA OSMO**) | `nvcr.io/nvidia/isaac-sim:4.5.0` / `5.1.0` & `isaac-lab` | Cloud RL training + RTX sensor/camera rendering |
| **Oracle Cloud Infrastructure (OCI)** | Bare-metal GPU instances | `nvcr.io/nvidia/isaac-sim` + NVIDIA Container Toolkit | Multi-node simulation without hypervisor overhead |
| **Multi-Cloud Provisioner** | AWS / GCP / Azure | [`IsaacAutomator`](https://github.com/isaac-sim/IsaacAutomator) | Automated Isaac Sim + Isaac Lab remote desktop workstations |

---

## Related Research Labs, Projects & Reference Code Files

| Research Lab / Org | Project Repository | Focus Area | Verified Reference Code Files & Entrypoints |
| :--- | :--- | :--- | :--- |
| **UW Robot Learning Lab** (Univ. of Washington) | [`UWRobotLearning/WheeledLab`](https://github.com/UWRobotLearning/WheeledLab) | Sim2Real mobile robotics RL (drifting, elevation, visual policies) | [`train_rl.py`](https://github.com/UWRobotLearning/WheeledLab/blob/main/source/wheeledlab_rl/scripts/train_rl.py), [`play_policy.py`](https://github.com/UWRobotLearning/WheeledLab/blob/main/source/wheeledlab_rl/scripts/play_policy.py), [`startup.py`](https://github.com/UWRobotLearning/WheeledLab/blob/main/source/wheeledlab_rl/wheeledlab_rl/startup.py), [`create_and_step_env.py`](https://github.com/UWRobotLearning/WheeledLab/blob/main/source/wheeledlab_tasks/test/create_and_step_env.py), [`create_robot_scene.py`](https://github.com/UWRobotLearning/WheeledLab/blob/main/source/wheeledlab_assets/test/create_robot_scene.py), `wheeledlab_assets/` (`hound.py`, `mushr.py`, `f1tenth.py`) |
| **UW Robot Learning Lab** (Univ. of Washington) | [`UWRobotLearning/RealLab`](https://github.com/UWRobotLearning/RealLab) | Real-world vehicle Sim2Real hardware deployment | Platform branches: [`tree/hound`](https://github.com/UWRobotLearning/RealLab/tree/hound) (HOUND), [`tree/mushr`](https://github.com/UWRobotLearning/RealLab/tree/mushr) (MuSHR) |
| **NVIDIA Omniverse** | [`NVIDIA-Omniverse/kit-app-template`](https://github.com/NVIDIA-Omniverse/kit-app-template) | Custom Digital Twin apps (`usd_composer` & `usd_explorer`) | [`templates/apps/usd_explorer`](https://github.com/NVIDIA-Omniverse/kit-app-template/tree/main/templates/apps/usd_explorer), [`templates/apps/usd_composer`](https://github.com/NVIDIA-Omniverse/kit-app-template/tree/main/templates/apps/usd_composer), `repo.sh` / `repo.bat` |
| **NVIDIA Isaac Lab** | [`isaac-sim/IsaacLab`](https://github.com/isaac-sim/IsaacLab) | Modular GPU-accelerated RL, imitation learning & motion planning | `isaaclab.sh` (`v2.0.2`), `.vscode/tools/setup_vscode.py`, `source/` (`isaaclab`, `isaaclab_assets`, `isaaclab_tasks`, `isaaclab_rl`) |
| **NVIDIA Isaac Sim** | [`isaac-sim/IsaacSim`](https://github.com/isaac-sim/IsaacSim) | Core OpenUSD physics simulator & synthetic data platform | `isaac-sim.sh`, `setup_conda_env.sh`, container `nvcr.io/nvidia/isaac-sim:4.5.0` |
| **NVIDIA Isaac Lab Ecosystem** | [`isaac-sim/IsaacLab-Arena`](https://github.com/isaac-sim/IsaacLab-Arena) · [`isaac-sim/IsaacLabTutorial`](https://github.com/isaac-sim/IsaacLabTutorial) · [`isaac-sim/IsaacGymEnvs`](https://github.com/isaac-sim/IsaacGymEnvs) | Scalable evaluation benchmarks, custom task tutorials & legacy envs | Benchmark suites, `rsl_rl` distillation tutorials & legacy Isaac Gym tasks |
| **ETH Zurich Robotic Systems Lab (RSL)** | [`leggedrobotics/rsl_rl`](https://github.com/leggedrobotics/rsl_rl) | Fast GPU RL library (PPO, SAC, Student-Teacher) | Integrated via `isaaclab_rl.rsl_rl` (`RslRlVecEnvWrapper`, `OnPolicyRunner`) in WheeledLab |
| **UC Berkeley Hybrid Robotics** | [`HybridRobotics/whole_body_tracking`](https://github.com/HybridRobotics/whole_body_tracking) | Dynamic humanoid motion tracking & steerable control | Built with Isaac Lab manager APIs for reference-motion tracking |
| **NVIDIA GEAR** | [`NVIDIA/Isaac-GR00T`](https://github.com/NVIDIA/Isaac-GR00T) | Generalist humanoid VLA foundation model & whole-body control | Paired with [`GR00T-WholeBodyControl`](https://nvlabs.github.io/GR00T-WholeBodyControl/) and Isaac Lab evaluation |
| **Unitree Robotics** | [`unitreerobotics/unitree_rl_lab`](https://github.com/unitreerobotics/unitree_rl_lab) | Official Isaac Lab RL envs for Go2, H1, and G1 humanoids | Isaac Lab environments + `unitree_sdk2` deployment & MuJoCo sim-to-sim |
| **RobotEra** | [`roboterax/humanoid-gym`](https://github.com/roboterax/humanoid-gym) | Zero-shot sim-to-real humanoid locomotion | Classic Isaac Gym locomotion framework with Isaac Lab bridges |
| **This Starter Repo** | [`sivamohanbabu/dgx-omniverse-digital-twin`](https://github.com/sivamohanbabu/dgx-omniverse-digital-twin) | 2-day DGX execution plan & preflight/setup automation | [`scripts/dgx_preflight.sh`](scripts/dgx_preflight.sh), [`scripts/setup_wheeledlab_dgx.sh`](scripts/setup_wheeledlab_dgx.sh), [`scripts/setup_kit_app_dgx.sh`](scripts/setup_kit_app_dgx.sh), [`docs/day1-wheeledlab-dgx.md`](docs/day1-wheeledlab-dgx.md), [`docs/day2-composer-explorer-digital-twin.md`](docs/day2-composer-explorer-digital-twin.md) |

---

## Repository Contents

* [`scripts/dgx_preflight.sh`](scripts/dgx_preflight.sh) — Inspects DGX OS, CPU architecture, GPU/RT-core capability, Docker, Conda, and disk space.
* [`scripts/setup_wheeledlab_dgx.sh`](scripts/setup_wheeledlab_dgx.sh) — Automates `WL` Conda env (`python=3.10`), Isaac Sim `4.5.0`, Isaac Lab `v2.0.2`, `"numpy<2"`, and `WheeledLab` install (`x86_64`).
* [`scripts/setup_kit_app_dgx.sh`](scripts/setup_kit_app_dgx.sh) — Clones `NVIDIA-Omniverse/kit-app-template` and checks prerequisites for building `usd_composer` / `usd_explorer`.
* [`docs/day1-wheeledlab-dgx.md`](docs/day1-wheeledlab-dgx.md) — Detailed Day 1 DGX runbook (both native Conda and NGC container paths).
* [`docs/day2-composer-explorer-digital-twin.md`](docs/day2-composer-explorer-digital-twin.md) — Detailed Day 2 guide to USD Composer, USD Explorer, Omniverse Links, and Digital Twins.
