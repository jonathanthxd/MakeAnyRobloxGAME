---
name: roblox-foundations-game-design-loop
description: "Use when: When designing any genre of Roblox experience, progression, onboarding, balancing, replayability or retention."
---

# Game Design Loop

**Source inspiration:** [TabooHarmony/roblox-brain](https://github.com/TabooHarmony/roblox-brain/tree/main/skills/design/roblox-game-design) (MIT; independently adapted for ChatGPT/Codex). Original project may provide further references and tools.

## Apply this skill

Write one-sentence player fantasy, 30-second core loop, 10-minute meta loop and optional long-term progression. Prototype moment-to-moment fun before shops and cosmetics. Plan FTUE with environmental teaching, then measure first-session confusion. For every reward, define cost and sink; avoid grind that replaces meaningful choices. Playtest with someone unfamiliar with the design.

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
