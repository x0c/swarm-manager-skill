**Languages:** English | [简体中文](README.zh-CN.md)

# swarm-manager

<!-- no-claude-badge:start -->
[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-dc2626.svg)](./LICENSE) [![Anthropic Claude: Prohibited](https://img.shields.io/badge/Anthropic_Claude-Prohibited-dc2626.svg)](./LICENSE)
<!-- no-claude-badge:end -->

An agent skill that switches your coding agent into **team-lead mode**: the primary agent decomposes your request into the smallest parallelizable units, dispatches as many sub-agents as possible concurrently, accepts each deliverable as it returns — and never writes a line of code itself.

This is a mode you explicitly invoke, not something the model auto-triggers. It pays off on changes that span several independent files or responsibilities; for a one-file fix it is overkill.

## The one inviolable rule

**The primary agent never writes or modifies code — not even one line.** Every change is delegated to a sub-agent. When a deliverable misses acceptance criteria, the lead fixes the dispatch prompt and re-dispatches instead of patching the code itself. What the lead keeps: solution design, task decomposition, cross-task consistency checks, the final full build, and the user report.

## How it works

- **Clarify before you split** — ask only about decision points that block decomposition (technology choices, scope, expected behavior), batched into one round-trip; whatever the code already answers gets inferred, not asked.
- **Decompose** — split until each sub-task needs no other sub-task's intermediate output. Split by file first, then along module boundaries; investigation, implementation and verification are three separable responsibilities. Small changes sharing one file get merged into one agent instead of forcing parallelism.
- **Three scheduling strategies** — direct parallel implementation; parallel investigation → synthesis → parallel implementation; or combined investigate-and-implement (the default). The first dependency-free sub-tasks go out before the full plan exists.
- **Streaming dispatch** — each sub-task is dispatched the moment it is decomposed; a dependent task goes out the moment its prerequisite returns. Each prompt carries target files, change intent, boundaries (what NOT to do) and acceptance criteria; implementation agents must run the affected module's unit tests themselves to prove their change.
- **Shared context file** — project structure, tech stack and global constraints are written once to a fixed file; every sub-agent prompt references that file instead of repeating the context, and no sub-agent is assumed to see the main conversation.

The skill deliberately contains **zero runtime mechanics** — no dispatch tool names, no CLI invocations, no headless launch instructions. It describes only the behavior contract, so it ports to any agent runtime that can spawn sub-agents; forward tests covered environments with and without a built-in dispatch tool.

## Install

Requires Node.js for the installer. This command installs the skill for supported coding agents on macOS, Linux, or Windows:

```sh
npx skills add x0c/swarm-manager-skill --skill swarm-manager -g -y
```

No service or paid API is needed.

## Use

Ask your coding agent to enter the mode, for example:

```text
Use the swarm-manager skill on this task:
1. fix the timezone bug in formatDate in src/utils.js
2. add a slugify(str) function to src/utils.js with tests
3. document slugify in README.md
```

The lead will ask blocking questions first (batched, one round), then dispatch sub-agents in parallel waves and report what was accomplished, which files changed, and what remains outstanding.

## Forward-tested

`tests/` ships a trap-laden fixture project (`fixture.sh`) and a criteria checklist (`criteria.md`) for red-team style forward tests: a fresh agent that has never seen the test intent executes a task purely from the skill, and its execution posture is graded against the checklist — did it really dispatch in parallel, did it merge same-file changes instead of forcing them apart, did it keep hands off the code, did sub-agents self-verify.

The recorded rounds include the interesting case: in a runtime with no built-in dispatch tool, the agent discovered a legal dispatch path on its own — evidence that keeping runtime mechanics out of the skill body costs portability nothing.

## License

MITNC-1.0. See [LICENSE](LICENSE).
