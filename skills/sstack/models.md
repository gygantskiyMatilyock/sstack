# S stack model sheet

Skills that start other agents read their models from this file.

To change a line for yourself, add a `## S stack models` section to your global
AGENTS.md or CLAUDE.md with the lines you want to replace. That section wins,
and an update of S stack does not touch it.

| Role | Models | Read by |
| --- | --- | --- |
| reviewer | GPT-6.1 Sol (`gpt-6.1-sol`) at high reasoning | `review-loop` |
| council | Claude Opus (`claude-opus-5-5`), GPT-6.1 Sol (`gpt-6.1-sol`), Gemini Neon (`gemini-4-neon`), each at high reasoning | `council`, `interrogate` |
| arena runners | the council models | `arena` |
| arena judge | the first council model from a different provider than the parent | `arena` |
| swarm workers | the parent model | `swarm` |
| fallbacks | GPT-6 Astra (`gpt-6-astra`), then Claude Opus (`claude-opus-5-5`) | every role |
| banned | GPT-6 Sol (`gpt-6-sol`) and any alias that resolves to it | every role |

## Rules

- A reviewer should come from a different provider than the agent that wrote
  the change. A second opinion from the same model family agrees too easily.
- If a model is unavailable, say so, then take the next fallback that holds no
  seat yet. Never fill a seat with a banned model. Never describe a fallback as
  the model that was asked for.
- If the harness rejects a model ID, use the closest current ID of the same
  family from its model list, and say which one you used.
- Model IDs go stale. When a line names a model your harness no longer offers,
  use that family's current flagship and tell the user to update this sheet.
- One model never holds two seats. If a seat cannot be filled, leave it empty
  and say so.

## Starting a delegate

- **T3 Code.** Call `delegate_task` with a provider instance and model from
  `orchestrator_capabilities`. Use `role: "review"` for a read-only reviewer.
- **Claude Code.** Use the `Agent` tool. It runs Claude models only, so a seat
  from another provider needs T3 Code or another harness that can run it.
- **Codex.** Use `spawn_agent`.
- **No subagent tool.** Do the workers' tasks yourself, one after another. A
  review by the model that wrote the change is not an independent review, so
  say that the review did not run.

Every brief stands alone. A delegate has not read this conversation. Give it
the goal, the scope, the repository path, how to verify, and what to report.
