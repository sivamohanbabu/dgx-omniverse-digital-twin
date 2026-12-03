# Day 2: USD Composer, USD Explorer, Omniverse Links & Digital Twins

## Goal for Day 2
Use `NVIDIA-Omniverse/kit-app-template` to scaffold **`usd_composer`** and **`usd_explorer`**, understand **OpenUSD + Omniverse Links**, and connect everything into a clear **Digital Twin** workflow.

---

## Step 1: Scaffold `kit-app-template` Apps (Morning)
```bash
./scripts/setup_kit_app_dgx.sh
cd ~/omniverse-workspace/kit-app-template
```
Create both reference apps using the Kit App Template CLI (`./repo.sh template new`):
1. **`usd_composer`** — Select *Application* -> `USD Composer`.
2. **`usd_explorer`** — Select *Application* -> `USD Explorer`.

Build and launch (requires an RT-core GPU such as L40S/RTX; on headless DGX servers, use Omniverse Streaming / WebRTC client rather than local monitor output):
```bash
./repo.sh build
./repo.sh launch
```

---

## Step 2: Core Concepts to Master in Composer & Explorer

### A. OpenUSD Building Blocks
* **Stage:** The composed 3D world loaded in memory.
* **Prim (Primitive):** Every node in the scene tree (meshes, lights, cameras, robots, sensors).
* **Sublayers:** Stack multiple `.usd` files cleanly (e.g., `facility_shell.usd` + `lighting.usd` + `robots.usd` + `telemetry_overlay.usd`) so teams never overwrite each other's work.
* **References & Payloads:** Link external robot/machine assets without duplicating geometry; payloads let `usd_explorer` defer heavy geometry loading on giant factory scenes.
* **Variants:** Toggle alternate layouts, robot models, or operating modes on the same prim.

### B. `usd_composer` vs. `usd_explorer`
| Tool | Primary Role | Typical Tasks |
| :--- | :--- | :--- |
| **`usd_composer`** | Scene authoring & assembly | Import CAD/URDF, assign PBR materials, tune lighting, configure PhysX colliders/joints, manage sublayers |
| **`usd_explorer`** | Large-scene review & ops | Walk/fly through full-scale facilities, section cuts, measure clearances, markups/comments, live inspection |

---

## Step 3: Understanding Omniverse Links & the Digital Twin (Afternoon)

A **Digital Twin** combines four live loops:
1. **Geometry & Semantics (OpenUSD + USD Composer):** Accurate physical dimensions, materials, and asset metadata (serial numbers, joint limits).
2. **Omniverse Links / Connectors (Data Ingestion):**
   * **Design Links:** Connectors for Revit, SolidWorks, Rhino, Blender, and Unreal sync geometry changes into USD.
   * **Runtime Links (IoT / ROS 2 / Telemetry):** Python Kit extensions or Omniverse Kafka/MQTT/ROS 2 bridges write real-time values (temperature, battery SOC, wheel RPM, pose `x, y, yaw`) onto USD Prim properties.
3. **Physics & AI Simulation (Isaac Sim + WheeledLab):**
   * Runs "what-if" counterfactuals, trains policies (`WheeledLab` on DGX), and validates safety before deploying to physical hardware (`RealLab`).
4. **Operational Visibility (`usd_explorer`):**
   * Operators monitor live factory/fleet state inside `usd_explorer`, inspect anomalies, and replay historical incidents.

---

## Day 2 Capstone Checklist
Can you explain and demonstrate:
* [ ] Why **Sublayers** and **Payloads** keep a multi-team Digital Twin scalable?
* [ ] What belongs in **`usd_composer`** (authoring) vs. **`usd_explorer`** (inspection/streaming)?
* [ ] How a live sensor message (e.g., robot `(x, y, yaw)` or motor temp) updates a **USD Prim attribute**?
* [ ] How **WheeledLab** headless RL policies on DGX feed back into a robotics **Digital Twin**?
