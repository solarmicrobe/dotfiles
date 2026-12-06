# deferred-work

Use when creating, finding, updating, or resuming saved TODOs or deferred-work entries, or when an out-of-scope follow-up needs capture.
Continuing a task, checkpoint, or compaction alone does not trigger this module.
Do not scan TODO files at session start without a trigger.

Quarterly file: `~/Documents/todo-YYYY-Q[1-4].md`, resolving the current quarter from today's date. Use it for
personal, local, ad-hoc follow-ups that do not warrant a Jira ticket, including non-blocking issues surfaced mid-task,
cleanup or experiments worth remembering, and investigations explicitly deferred.

Trigger TODO scanning only when finding, updating, or resuming a saved entry, or when capturing an out-of-scope
follow-up requires checking existing entries. When scanning, inspect only open-item metadata (`Status`, `Conditions`, short
title) first. Load full `Prompt` or `Evidence` bodies only when an open item's conditions match the current task or
need verification.

Entry rules:

- The `Prompt` block must be self-contained: include PR or ticket URLs, file paths, expected outputs, and context needed to resume cold.
- On completion, fill `Evidence` before changing status to `done <YYYY-MM-DD>`.
- Never delete done entries.
- Items spanning quarters stay in their originating file; only completion date moves forward.
