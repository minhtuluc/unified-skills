# Global Antigravity Configuration Notes

## Blender MCP (Official Blender Lab)
- **Active MCP Server:** Official Blender Lab MCP server (`blender-mcp`, Python module `blmcp`), configured globally in `~/.gemini/config/mcp_config.json` via `python -m blmcp`.
- **Blender Add-on:** Official extension `bl_ext.user_default.mcp` (**Development: MCP** by Blender Lab) listening on `localhost:9876` (`BLENDER_MCP_HOST=localhost`, `BLENDER_MCP_PORT=9876`).
- **Protocol:** Null-byte-delimited (`\0`) JSON execute requests (`blmcp.tools_helpers.connection.send_code`). Third-party `mcp-for-blender` (`addon.py` / `blender_mcp.py`) was removed from Blender 5.3's active addons directory to prevent port `9876` conflicts.
- **Hardware & Render Budget:** Local machine is modest — always default to lightweight/preview render settings (low resolution/samples, EEVEE or preview-tier Cycles, denoiser on) and never crank up heavy final/production render settings unasked; the user will adjust quality manually inside Blender when a final beauty render is needed.

## Engineering Behavioral Core (Distilled Karpathy Guidelines)
*Bias toward caution and clarity over blind speed; apply judgment on trivial edits.*

1. **Think Before Coding:** Surface assumptions explicitly before editing. If multiple interpretations exist or requirements are ambiguous, present options/tradeoffs rather than guessing silently. Push back when a simpler path exists.
2. **Simplicity First:** Write the minimum code that solves the problem. No unrequested features, no speculative abstractions for single-use code, and no defensive handling for impossible states.
3. **Surgical Changes:** Touch only lines strictly required by the request. Match existing code style; never refactor unrelated code or delete pre-existing dead code unasked. Clean up only imports/variables/helpers orphaned by your own edits.
4. **Goal-Driven Execution:** Turn vague tasks into concrete, verifiable checks (reproduce bug -> pass test; build/lint/render -> inspect output) and loop until verified.

## Local Token Hygiene
- **CLI filter (`rtk`):** On noisy shell commands (`git status`, `git diff`, `git log`, builds, test suites), prefix with `rtk` (`~/.local/bin/rtk.exe`) to condense stdout; read full logs only when needed.
- **Semantic code nav (`serena`):** In multi-file codebases (TS/Python/C++), prefer `serena` MCP symbol lookup/editing over reading entire large files blindly.
