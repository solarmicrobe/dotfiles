# planning

Use when work spans multiple steps, involves coordination risk, or would benefit from an explicit execution sequence.

## Do

- Make plans only as detailed as the task requires.
- Break work into concrete, verifiable steps.
- Put risky, uncertain, or dependency-blocking work early.
- Keep the next action obvious.
- Update the plan if reality changes.
- Define success criteria that can be checked independently.
- For tickets, specs, plans, PRs, or non-ephemeral docs, load `~/agent-rules/durable-artifacts.md`; a routine turn-local execution plan does not trigger it.
- When an out-of-scope follow-up is worth remembering and does not warrant a Jira ticket, load `~/agent-rules/deferred-work.md` before capturing it.

## Avoid

- Writing ceremonial plans for trivial tasks.
- Mixing exploration, implementation, and verification into one vague step.
- Treating a plan as fixed when new evidence invalidates it.
- Scanning TODO files without a deferred-work trigger.

## Surface

- Goal.
- Ordered steps.
- Verification checkpoints and blockers.

## Goal-Driven Execution

Transform tasks into verifiable goals:

- "Add validation" -> "Write tests for invalid inputs, then make them pass".
- "Fix the bug" -> "Write a test that reproduces it, then make it pass".
- "Refactor X" -> "Ensure tests pass before and after".

For multi-step work, state a brief plan:

```text
1. [Step] -> verify: [check]
2. [Step] -> verify: [check]
3. [Step] -> verify: [check]
```

Strong success criteria let the agent loop independently. Weak criteria like "make it work" require clarification.
