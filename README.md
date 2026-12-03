# DGX 2-Day Sprint: WheeledLab, USD Composer, USD Explorer & Digital Twins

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

## Repository Contents

* [`scripts/dgx_preflight.sh`](scripts/dgx_preflight.sh) — Inspects DGX OS, CPU architecture, GPU/RT-core capability, Docker, Conda, and disk space.
* [`scripts/setup_wheeledlab_dgx.sh`](scripts/setup_wheeledlab_dgx.sh) — Automates `WL` Conda env (`python=3.10`), Isaac Sim `4.5.0`, Isaac Lab `v2.0.2`, `"numpy<2"`, and `WheeledLab` install (`x86_64`).
* [`scripts/setup_kit_app_dgx.sh`](scripts/setup_kit_app_dgx.sh) — Clones `NVIDIA-Omniverse/kit-app-template` and checks prerequisites for building `usd_composer` / `usd_explorer`.
* [`docs/day1-wheeledlab-dgx.md`](docs/day1-wheeledlab-dgx.md) — Detailed Day 1 DGX runbook (both native Conda and NGC container paths).
* [`docs/day2-composer-explorer-digital-twin.md`](docs/day2-composer-explorer-digital-twin.md) — Detailed Day 2 guide to USD Composer, USD Explorer, Omniverse Links, and Digital Twins.
