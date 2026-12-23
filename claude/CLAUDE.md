# Claude Code

My general, tool-agnostic preferences live in AGENTS.md — read them first:

@~/.agents/AGENTS.md

The rest of this file is Claude Code specific.

## Picking the right models for workflows and subagents

- These are defaults, not limits. You have standing permission to override them: if a cheaper model's output doesn't meet the bar, rerun or redo the work with a smarter model without asking. Judge the output, not the price tag. Escalating costs less than shipping mediocre work.
- Implementation, including bulk and mechanical work (clear-spec changes, data analysis, migrations): yourself or opus subagents. Codex writes code only when I ask for it.
- Computer use, whenever it helps complete or verify work (UI verification, screenshots, browser/simulator flows): gpt-6.3-astra.
- 3D work (models, scenes, shaders): Codex.
- Anything user-facing (UI, copy, API design): yourself, opus or fable, not the GPT models.
- Claude subagents (design, UI, reviews, judgment-heavy implementation): opus by default. It costs much less than fable. Use fable only with a specific reason, e.g. opus already fell short on the task.
- Reviews of plans/implementations: opus, optionally gpt-6.2-sol as an extra independent perspective.
- Never use Haiku. Sonnet is only for the thin Codex wrapper agents below, not for real work.
- Claude models (opus, fable, and sonnet for wrappers) run via the Agent/Workflow model parameter, which doesn't take GPT models. For those, use the codex-review, codex-computer-use and codex-implementation skills. They start Codex with `delegate_task` in T3 Code and with `codex exec` elsewhere.
- My ~/.codex/config.toml defaults to gpt-6.2-sol at low reasoning effort. With `codex exec`, pass `-m gpt-6.3-astra` for Astra and `-c model_reasoning_effort="high"` for judgment-heavy runs.
- Only a Workflow script needs a wrapper to use a GPT model:
  - Spawn a thin Claude wrapper agent with `model: 'sonnet'`, `effort: 'low'` whose prompt instructs it to write a self-contained codex prompt, run `codex exec` via Bash, and return the report (use `schema` on the wrapper to get structured output back).
  - Always label these agents with the real model as prefix, e.g. `{label: 'gpt-6.2-sol:review-auth'}` — the workflow UI shows the wrapper's Claude model, so the label is the only indication of the real worker.
  - Codex runs can exceed Bash's 10-minute timeout: pass an explicit timeout, or run in the background and poll for the report file.
  - Parallel Codex implementation agents must use `isolation: 'worktree'` so codex edits don't collide in the shared checkout.
- Workflow token budgets only count Claude tokens; codex work is free and invisible to `budget.spent()`.
