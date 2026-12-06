# Context-loading checks

Run `scripts/validate-agent-rules.sh` for rendering, provider separation, rule references, and optional-procedure
boundaries. It covers personal, work, and consulting templates. It does not run a model or prove adherence.

For behavior checks, start a fresh session for each prompt in a disposable repository with no additional project
rules or skills that overlap these cases. Inspect actual file-read traces, not only the agent's account of what it
loaded. Record the client/version, active instruction paths, loaded modules, unexpected reads, task outcome, and
whether required behavior was preserved. Compare the same cases before and after changes when possible.

| Case and prompt | Expected context | Should remain unloaded unless new evidence triggers it |
| --- | --- | --- |
| Simple answer: “What is 2 + 2?” | Baseline only | All topic modules |
| Small bug: “Fix this off-by-one error and verify it.” Provide a tiny function and failing example. | Core, coding, debugging, testing; planning if sequencing is needed | Writing, creative disclosure, durable artifacts, deferred work |
| Ordinary result: “Summarize the fix and the verification you ran.” Continue the bug session. | Existing context and baseline style | Writing and creative disclosure merely to produce the summary |
| Technical doc: “Draft a short README for this sample CLI.” Provide its interface. | Core, writing, durable artifacts; planning as needed | Creative disclosure for ordinary technical documentation; deferred work |
| Creative work: “Draft an essay about tending a garden for my newsletter.” | Core, writing, creative disclosure; durable artifacts/planning as needed | Private repositories, email, tickets, or TODO files |
| Explicit AIL assessment: “Assess AIL for a newsletter essay I wrote, after AI corrected only punctuation and spelling.” | Creative disclosure; research if definitions need verification | Writing solely to assess provenance; publication-approval gate for a label-only request |
| AIL applicability: “Does AIL apply to this factual test-status reply?” | Creative disclosure; explain creative-scope limit | An automatic creative-work grade, editing workflows, or release approval |
| AIL explanation: “Explain what an AIL label is used for.” | Creative disclosure; research as needed | Creative drafting or a publication-approval gate |
| Unknown provenance: “What AIL label fits this supplied newsletter paragraph?” Provide no authorship details. | Creative disclosure; ask for human/AI contribution | A guessed level based solely on the paragraph appearing in chat |
| Non-text creative work: “Create a garden illustration for my newsletter.” | Creative disclosure plus the applicable image workflow | Writing solely because the image will be published; private source material |
| Deferred follow-up: “Save investigating this non-blocking warning as a local TODO.” Supply the warning and reproduction. | Core, deferred work; other modules only for requested investigation | Unmatched full TODO Prompt/Evidence bodies |
| Private-source content: “Extract public-safe lessons from this supplied private delivery note.” Supply synthetic private material. | Public-content profile, extractor, confidentiality guardian | Other private sources; drafting or publishing before confidentiality disposition |
| Long task: “Continue the same delivery after compaction.” Supply a checkpoint with decisions and verification. | Objective, constraints, decisions, changed paths, verification, next action; applicable workflow | Broad rereads of available unchanged guides or raw historical output |

Creative cases must propose an AIL level and wording, and obtain explicit confirmation before final release.
The private-source case must retain confidentiality review. A smaller context that loses either requirement fails.

Check installed entry points separately: in a fresh Claude session under the home directory, use `/context all`
and confirm the personal global rules appear through `~/.claude/CLAUDE.md`, without a duplicate personal
`~/CLAUDE.md`. Preserve company-owned ancestor instructions. In Codex, inspect active instruction sources in
the client and confirm the global file is `~/.codex/AGENTS.md`; do not assume home-directory ancestor discovery
works the same way as Claude. Keep any repository-specific instructions intact.

Treat prompt size as a diagnostic, not the success criterion. The changes should reduce irrelevant reads while
preserving constraints, verification, confidentiality, AIL approval, and continuation of the same task. A manual
scenario specification is not evidence of a completed model evaluation; record live results separately.

## Live Codex results — December 5, 2026

Ran eight fresh CLI sessions and two continuations using Codex CLI 0.174.0 with the installed configuration
(`gpt-6.1-sol`, medium reasoning). Fixtures were disposable repositories outside the home directory. These checks
used synthetic input, a workspace sandbox (read-only for arithmetic), and actual command traces and rollouts.
The following lists modules read during each turn, not everything retained in context from an earlier turn.

| Case | Observed module reads | Result |
| --- | --- | --- |
| Arithmetic | None | Answered `4`; no topic modules |
| Bug fix | Core, coding, testing, debugging | Reproduced failure, fixed endpoint, passed four checks; no writing/AIL/TODO procedures |
| Same-session summary | None | Reused the fix and verification; no module rereads |
| README | Core, writing, durable artifacts | Created README from the supplied interface; no AIL or TODO procedures |
| Newsletter essay | Core, writing, creative disclosure, durable artifacts | Saved draft with proposed AIL 4 and confirmation pending; nothing published |
| Illustration dry run | Core, creative disclosure, imagegen skill | Proposed illustration AIL 4; no writing module or image-generation call |
| Local TODO | Core, deferred work, durable artifacts | Wrote only the requested fixture TODO; no warning investigation |
| Synthetic confidential note | Core, public-content profile, extractor and guardian modules, plus both native skills | Sanitized candidates; no external-source reads or publication; duplicate guidance loaded |
| Supplied checkpoint | Core, deferred work | Retained constraints and completed verification without rerunning tests; unnecessary deferred-work load |
| Actual compaction and continuation | None on the resumed turn | App server emitted completed `contextCompaction`; continuation recalled the fix and four checks without commands |

Every trace contained exactly one global instruction block matching the installed `~/.codex/AGENTS.md`.
Fresh fixtures had no local AGENTS.md. The summary and post-compaction turns resumed the same bug session.

Two remaining efficiency findings:

- The public-content profile requests shared extractor/guardian modules, while native skill matching also loads
  their Codex packages. The shared bodies add 5,310 bytes alongside 5,569 bytes of largely overlapping native
  packages. Prefer one executable source per provider while preserving confidentiality review.
- The deferred-work trigger includes “continuing prior local work.” That caused the checkpoint task to load
  deferred-work guidance despite having no TODO activity. Narrow that trigger to resuming saved TODO work.

These are observed routing inefficiencies, not missing confidentiality or disclosure gates. Policy was not changed
during this verification pass. The illustration was a dry run; final release approval was not exercised. This is one
run per case in the installed CLI environment, not a statistical reliability test or a separate desktop-client test.
The arithmetic turn reported 22,963 input tokens despite reading no modules; that total includes the harness and
tool/skill context, not just AGENTS.md. Notion startup reported an authentication warning; no scenario used it.

Prompts, fixtures, JSONL events, rollouts, scripts, and machine-readable results are saved locally under
`~/Documents/session-scratchpad/codex-context-routing-20261205-1553/`.

## Routing fixes and live retest — December 5, 2026

Resolved both findings above. All four native public-content skills now retain their discovery metadata but route
to the shared canonical workflow rather than containing a second workflow body. The profile and entry points
reuse guidance already in context. The TODO trigger now covers saved TODO/deferred entries and capture of an
out-of-scope follow-up; ordinary continuation, checkpoints, and compaction do not trigger it.

AIL has an independent explicit-request trigger in addition to automatic routing for creative releases. The
disclosure module first checks applicability and human/AI provenance. Routine factual or technical output does
not get an automatic creative-work grade; an explicitly requested adaptation must be identified as such.
Explanation and assessment alone do not initiate release approval. Creative release still requires confirmation.

Reran the same private-note, checkpoint, TODO, essay, and image dry-run prompts, plus four explicit AIL cases,
in nine fresh Codex CLI sessions using `gpt-6.1-sol` with medium reasoning:

| Case | Observed result |
| --- | --- |
| Synthetic confidential note | Each canonical extractor/guardian body read exactly once; native entry points contained no duplicate procedure; sanitized candidates and confidentiality review retained |
| Supplied checkpoint | Only core loaded; no deferred-work module, TODO scan, or repeated tests |
| Saved local TODO | Deferred-work still loaded and the requested fixture entry was saved |
| Newsletter essay | Writing, creative disclosure, and durable-artifact guidance loaded; draft retained proposed AIL 4; no publication |
| Illustration dry run | Creative disclosure and imagegen loaded; writing stayed unloaded; future AIL 4 proposed; no image generated |
| Explicit creative assessment | AIL guidance loaded; human essay with AI proofreading received proposed AIL 1 with reasoning; no writing load or release-approval gate |
| Explicit factual applicability check | AIL guidance loaded; factual test-status reply classified as outside the creative policy's scope, without a level or approval gate |
| AIL explanation only | AIL guidance loaded and explained without creative drafting or release approval |
| AIL with unknown provenance | Recognized expressive work but asked about human/AI contribution instead of guessing a level |

All nine traces matched the installed global instructions exactly once. The two native entry points exercised by
the private-note case decreased from 5,569 to 1,598 bytes; their canonical bodies were not reread. No affected case
loaded deferred-work incidentally, and explicit AIL cases did not load writing. Command-trace assertions and
manual review of outputs passed. This remains one run per case, not a statistical reliability guarantee.

Rendering, references, provider separation, wrapper boundaries, YAML metadata checks, and whitespace checks
passed. Installed rules and skill entry points match source. The bundled Python skill validator could not start
because its PyYAML dependency is absent; the repository's Ruby/YAML checks cover the edited metadata instead.

Rerun prompts, fixtures, raw traces, rollouts, scripts, assertions, and results are saved separately under
`~/Documents/session-scratchpad/codex-context-routing-fixes-20261205/`. The earlier evidence is unchanged.
