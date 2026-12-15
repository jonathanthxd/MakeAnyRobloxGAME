---
name: roblox-foundations-cross-server-services
description: "Use when: When using MessagingService, MemoryStore, matchmaking queues, leaderboards or cross-server features."
---

# Cross Server Services

**Source inspiration:** [TabooHarmony/roblox-brain](https://github.com/TabooHarmony/roblox-brain/tree/main/skills/core/roblox-server-data) (MIT; independently adapted for ChatGPT/Codex). Original project may provide further references and tools.

## Apply this skill

Choose persistent DataStore vs ephemeral MemoryStore vs MessagingService by durability need. Design expiry, deduplication, retries, idempotency and dropped-message handling. Never treat cross-server delivery as guaranteed. Avoid leaking private player data into topics. Test a real multi-server scenario and surface API limits before production.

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
