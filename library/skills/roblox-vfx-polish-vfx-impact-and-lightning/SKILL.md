---
name: roblox-vfx-polish-vfx-impact-and-lightning
description: "Use when: When building Roblox VFX such as explosions, elemental abilities, impact flashes, lightning, beams, trails and debris."
---

# Vfx Impact And Lightning

**Source inspiration:** [KanzeroG/roblox-vfx-animation](https://github.com/KanzeroG/roblox-vfx-animation/tree/main/SKILL.md) (MIT; independently adapted for ChatGPT/Codex). Original project may provide further references and tools.

## Apply this skill

Plan each effect in phases: anticipation, ignition, primary shape, secondary details, decay. Use gradients, color temperature, silhouettes, particles, beams, attachments and surface-matched debris selectively. Keep readability at gameplay distance and cap simultaneous emitters, lights and emit rates for mobile. Ask Studio MCP to capture preview when available; distinguish visual review from runtime test. Avoid copying signature effects or unlicensed assets.

## Execution and validation

1. Inspect the user's **existing Roblox Studio project** and available tools before suggesting changes; do not fabricate Explorer contents or tool support. Check Studio MCP availability and preserve any existing connection.
2. Make a minimal plan: specific ownership, impacted scripts/instances, possible regression, and a reversible implementation path. Reuse existing systems and avoid replacing user work without approval.
3. Carry out permitted edits in small steps, with server/client separation and explicit resource cleanup. Preserve working behaviors and user-authored style.
4. Use available Studio MCP tooling to execute, inspect logs, test and screenshot where meaningful; if tools are unavailable, mark checks **not executed** and give concrete steps rather than asserting success.
5. Test common failure cases including respawn, disconnection, low graphics quality, mobile input, latency, multiplayer state and repeat entry whenever the task touches those areas.
6. Report files and objects changed, checks actually run, performance evidence, risks and what remains unverified. Never publish, spend Robux, delete places/assets, or alter external settings without explicit user approval.

## Precision rules

- Verify version-sensitive Roblox APIs against current official documentation or runtime; do not substitute guesses for actual API names.
- Never confuse an instruction skill with an installed runtime, compiler, test runner or automatic Studio operation.
- For Roblox Studio tasks, prefer proof in a live Play test over code review alone; do not create multiple simultaneous Studio instances on memory-constrained machines without necessity.
- Keep natural explanations in the user's language. Retain exact Luau identifiers, error text, paths and code syntax.
