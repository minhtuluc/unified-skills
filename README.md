# Antigravity Unified Configs & Skills

Portable, conflict-free Antigravity configuration bundle synced across machines — combining an ultra-thin global `GEMINI.md`, **12 non-overlapping global skills**, **10 project-scoped skills**, a portable MCP server template, and an optional local-only token hygiene stack (`rtk-oss` + `serena`).

> **Design rule:** No bloated global instructions, no duplicate workflow skills that fight Antigravity built-ins (`/plan`, `/grill-me`, `swarm`, `browser`), and **zero** network MITM proxies or deep harness hooks.

---

## Repository Layout

```text
unified-skills/
├── config/
│   ├── GEMINI.md                  # Global rule (19 lines): Blender MCP + Karpathy core + Token hygiene
│   └── mcp_config.template.json   # Portable MCP config (sketchup, arduino, blender, serena)
├── skills/                        # 12 curated global skills -> ~/.gemini/config/skills/
├── project-skills/                # 10 project-only skills -> <repo>/.agents/skills/
├── install.ps1                    # Windows installer (PowerShell 5.1+)
├── install.sh                     # macOS / Linux installer
├── manifest.json                  # Exact upstream repo URLs & pinned commit SHAs
└── THIRD_PARTY_NOTICES.md         # Upstream credits & licenses
```

---

## What's Inside

### 1. Global Rule (`config/GEMINI.md`)
* **Blender MCP (Official Blender Lab):** Notes `blmcp` on `localhost:9876` and enforces a **modest hardware render budget** (default to lightweight/preview render settings; never crank final/production samples unasked).
* **Engineering Behavioral Core:** Distilled 4-pillar Karpathy guidelines (*Think Before Coding, Simplicity First, Surgical Changes, Goal-Driven Execution*).
* **Local Token Hygiene:** Encourages `rtk` for noisy CLI outputs and `serena` MCP symbol tools on multi-file codebases.

### 2. 12 Global Skills (`skills/`)
* **Engineering discipline (`obra/superpowers` & `mattpocock/skills`):** `systematic-debugging`, `verification-before-completion`, `test-driven-development`, `improve-codebase-architecture` *(patched for Antigravity native `/grill-me` and skill names)*.
* **Blender 5.3 workflows (`EL4CTEO/blender-skills`):** `blender-core`, `blender-asset-qa`, `blender-hardsurface-modeling`, `blender-lighting-lookdev`, `blender-rendering` *(adapted for Official Blender Lab `blmcp` tools + preview render constraint)*.
* **UI/UX craft (`pbakaus/impeccable`):** `impeccable` *(configured for `~/.gemini/config/skills/impeccable/scripts`)*.
* **Documents (`anthropics/skills`):** `pdf`, `docx`.

### 3. 10 Project-Only Skills (`project-skills/`)
Kept out of global config to avoid context noise until needed in a specific repository:
* **Three.js r186 / WebGPU / TSL (`CloudAI-X/threejs-skills`):** `threejs-fundamentals`, `threejs-geometry`, `threejs-materials`, `threejs-lighting`, `threejs-loaders`, `threejs-performance`.
* **Motion (`emilkowalski/skills`):** `animation-performance`.
* **Utilities (`anthropics/skills`):** `mcp-builder`, `pptx`, `xlsx`.

---

## Quick Start on Another Machine

### Windows (PowerShell)

```powershell
git clone https://github.com/minhtuluc/unified-skills.git "$env:TEMP\unified-skills"
cd "$env:TEMP\unified-skills"

# Option A: Install GEMINI.md + 12 global skills only
.\install.ps1

# Option B: Full setup (also installs rtk-oss v1.2.1 + uv + serena-agent and merges mcp_config.json)
.\install.ps1 -WithTools -WithMcp
```

Attach project-only skills to a specific repository:

```powershell
.\install.ps1 -ProjectDir "C:\path\to\your-project" -ProjectSkills threejs-fundamentals,threejs-materials,threejs-lighting,threejs-performance
```

### macOS / Linux

```bash
git clone https://github.com/minhtuluc/unified-skills.git /tmp/unified-skills
cd /tmp/unified-skills
chmod +x install.sh
./install.sh            # or: ./install.sh --with-mcp
```

---

## Token & Privacy Notes

* **Machine-specific files intentionally excluded:** `~/.gemini/config/config.json` (contains machine-specific hostname, UI theme, and per-machine permission grants) is **never** committed.
* **Pure local token savings:**
  * Disable unused Marketplace plugins in Antigravity's Plugins UI to keep the baseline system prompt lean.
  * Antigravity auto-compacts around ~250K–256K tokens (fixed system default); use `/context` and `/compact` manually at natural milestones.
  * `install.ps1 -WithTools` installs **`rtk-oss`** (Apache-2.0, SHA256-verified, **no `rtk-proxy`**) and **`serena-agent`** via `uv` (**no `serena-hooks`**).
* **MCP server prerequisites:** `blender` expects `blmcp` (`python -m blmcp`), `sketchup` expects `sketchup_mcp`, and `arduino` expects global npm `arduino-mcp-server` + `arduino-cli.exe`.
