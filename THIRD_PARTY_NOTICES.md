# Third-Party Notices

This bundle curates and adapts skills and behavioral guidelines from the following open-source repositories. All upstream copyrights and licenses remain with their respective authors.

| Upstream Repository | License | Pinned Commit SHA | Items Included |
|---|---|---|---|
| [multica-ai/andrej-karpathy-skills](https://github.com/multica-ai/andrej-karpathy-skills) | MIT (derived from Andrej Karpathy) | `2c606141936f1eeef17fa3043a72095b4765b9c2` | Distilled 4-pillar Behavioral Core in `config/GEMINI.md` |
| [obra/superpowers](https://github.com/obra/superpowers) | MIT | `22f0b463e7a5e579904dd6211a520321035526f7` | `systematic-debugging`, `verification-before-completion`, `test-driven-development` |
| [mattpocock/skills](https://github.com/mattpocock/skills) | MIT | `bbadaa631c37af594e5a05c9cefacd9956136b18` | `improve-codebase-architecture` |
| [pbakaus/impeccable](https://github.com/pbakaus/impeccable) | Apache-2.0 | `89dd7ea1627fa5a68fc528212293fa9e46ee8972` | `impeccable` |
| [anthropics/skills](https://github.com/anthropics/skills) | See upstream `LICENSE.txt` inside skill folders | `e4bb5d960d87126ff3b3a8af1a104b7db67560ba` | `pdf`, `docx`, `mcp-builder`, `pptx`, `xlsx` |
| [EL4CTEO/blender-skills](https://github.com/EL4CTEO/blender-skills) | MIT | `ab601e27a247c18773924188eb580f81c561b249` | `blender-core`, `blender-asset-qa`, `blender-hardsurface-modeling`, `blender-lighting-lookdev`, `blender-rendering` |
| [CloudAI-X/threejs-skills](https://github.com/CloudAI-X/threejs-skills) | MIT | `0e181866f095b5f06d005133876e926515390d95` | `threejs-fundamentals`, `threejs-geometry`, `threejs-materials`, `threejs-lighting`, `threejs-loaders`, `threejs-performance` |
| [emilkowalski/skills](https://github.com/emilkowalski/skills) | MIT | `64eb3deb9a5fbfa041faf783e0bc3fd635872e9c` | `animation-performance` |

## Optional Local CLI & MCP Companions Installed by `install.ps1 -WithTools`

| Tool Repository | License | Notes |
|---|---|---|
| [rtk-ai/rtk](https://github.com/rtk-ai/rtk) | Apache-2.0 (`rtk-oss` variant only) | Installs the pure-OSS `rtk-oss` CLI binary with SHA256 verification; does **not** install `rtk-proxy` or harness hooks. |
| [oraios/serena](https://github.com/oraios/serena) | MIT | Installs `serena-agent` via `uv tool install -p 3.13 serena-agent` as a local MCP server (`--context antigravity`); does **not** install `serena-hooks`. |
