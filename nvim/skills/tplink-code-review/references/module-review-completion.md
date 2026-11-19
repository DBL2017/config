# Full-source completion and continuation

Apply to full-file and current-module reviews through the same pipeline.
Do not apply to selections, excerpts, diffs or revision reviews.
This reference owns stage gates, continuation and delivery. Record operations live in
`record-tools.md`; consult `review-record-format.md` only for unfamiliar fields,
manual repair or migration. Read `concurrency-review.md` for shared-state or
asynchronous reasoning, not as a second completion checklist.

## 1. Inventory and initialize

For a full-file review, the complete discovered and in-scope inventory is the
single requested file, including an explicitly requested header or script.
Use `source.review_kind: file` and put its repository-relative path in the
legacy `source.module` field. Do not enumerate sibling files as targets.
For a module review, use `source.review_kind: module` (the legacy default) and
resolve implementation files against build inputs, conditional variants and
user paths. Distinguish discovered, in-scope and excluded counts; generated,
vendor and inactive sources need explicit inclusion/exclusion reasons.
Unless explicitly selected as the full-file target, headers/build/configuration/
tests support contracts, not target counts. Callers and helpers read to verify
a target contract are supporting files, not additional audit targets.
Unexplained or unreadable files are gaps, not convenient exclusions.

Before the per-file pass, use the record tools to create a unique session-local
review directory outside the reviewed repository. Save repository/module,
revision/worktree identity, reviewed variants, inventory and real content hashes.
Track supporting files whose contracts evidence depends on. A commit hash alone
does not identify dirty worktree content. Mark inventory reconciled only after
checking build/conditional inputs relevant to the selected target; a file
review does not require reconciling its whole directory. Source enumeration
is not review coverage.

## 2. Initial pass

Visit every in-scope target file. Record four checks with locations:
functional/normal/error paths; calls/interfaces; resource ownership/cleanup;
mutable state/execution contexts. Mark inspected, justified not applicable,
pending or blocked. Inspecting a file is not proof every integrated path is safe.
Use `input-boundary-review.md` to populate every target's
`functional_paths.risk_inventory` and dedicated `kind: risk_site` traces.
Discovery must explicitly account for strings, scanning, structured inputs and
allocation/I/O, with evidence for empty or inapplicable categories. Register
each candidate even when its safety proof will be deferred to integration.
For C/C++, include string/buffer operations and actual input/capacity/termination
bounds in the functional check, and conversion counts, truncation and meaningful
return-value propagation in the functional/interface checks. Include `strncpy`,
`sscanf` conversions, unbounded string APIs and bounded alternatives as applicable.
Inspect reads/resets/counters before lock acquisition as well as protected
regions; later locking cannot protect earlier accesses. Preserve caller evidence
for destructive error cleanup, such as deleting input that should be retried.

Persist every concrete suspect/confirmed finding with a stable issue ID before
switching files or verification tasks. Queue cross-file questions with reciprocal
issue links. Coverage-driven traces need no originating issue. Avoid repeatedly
deep-tracing the same shared helper; reference its stable trace/evidence ID.
Urgent verification is allowed, but then return to the next pending file.

Register each mutable object/coherent state group and link relevant file checks
to it. Every group needs a dedicated `kind: shared_state` trace; capacity or
allocation findings cannot close synchronization. An initial inspected state
check means discovery/handoff only. Empty inventories need evidenced no-state
reasons, not omitted groups.

Save after each file under the transaction/read-back policy in `record-tools.md`.
At the phase boundary, run `resume`, then:

```sh
python3 <skill-dir>/scripts/validate_review_record.py <review.json> --gate initial
```

Only then begin concentrated integration. All risk categories must have complete
discovery or evidenced non-applicability; broad inspected ranges alone do not
pass this gate. Pending risk sites, suspects and state proofs can
cross this gate; inaccessible files keep it open while other review work continues.
Tool-extracted candidates must each map to an exact call trace. Complete final
delivery also requires all applicable site scenarios and supplied prior findings
reconciled under `input-boundary-review.md`; one finding does not close other
failures in the same function.
Gate CLI output is compact; use `tool-output.md` only when additional diagnostic
pages are needed. Never mistake a returned subset for the full outstanding scope.

## 3. Integrate and reconcile

Trace material target-related end-to-end behavior, ownership transfers,
normal/error exits, startup/refresh/shutdown, and asynchronous paths. Establish actual callback
registration and dispatch, reader/writer contexts, aliases and ordering using
the concurrency reference. Resolve each registered state group independently.

Update traces and issue dispositions after each verification. Confirm defects
only with triggers and invalid behavior; dismiss only with counterevidence;
merge only the same root cause, preserving distinct triggers/impacts and IDs.
Keep pending/blocked questions actionable. Contract changes reopen dependent
checks, proofs and issue dispositions, including previously dismissed concerns.
Use explicit dependency IDs and evidence catalog references so the tools can
invalidate linked work instead of restarting unaffected files.

Before running the integration gate, perform a separate standards sweep over
every in-scope target file, even when functional defects are already confirmed.
Check applicable identifiers and naming rules, control statements, macros,
strings, resource handling and other explicit project/TP-LINK requirements.
Persist `file_checks[path].standards_review` with the applicable rule citations,
source evidence and each rule's satisfied/finding/exempt/not-applicable
disposition. Explain exemptions and applicability decisions rather than
checking only rules with findings. Its source hash is bound by the record tool;
the field schema is in `review-record-format.md`, and update examples are in
`record-tools.md`. A bare completion flag is insufficient.

This is an independent standards perspective, not a second functional audit.
Reuse current catalog evidence with `@E...` and record trace/state IDs or tracked
supporting files as dependencies. Existing resource, string and concurrency
proofs need not be retraced solely for this sweep. Verify new rules and gaps;
repeat analysis only when source, contracts or recorded dependencies invalidate
the reused evidence.

Register each confirmed actionable standards issue in the normal issue ledger
with its stable rule citation and lowest supported severity; do not omit a
verified Low finding merely because it has no runtime impact. If this sweep
changes an issue or trace, persist the linked changes as one logical transaction.
Missing or pending standards coverage does not reopen initial discovery, but
prevents integration/final completion, including for older version-3 records.

```sh
python3 <skill-dir>/scripts/validate_review_record.py <review.json> --gate integration
python3 <skill-dir>/scripts/generate_review_report.py <review.json>
python3 <skill-dir>/scripts/validate_review_record.py <review.json> --gate final
```

Integration requires complete initial coverage, reconciled inventory, resolved
material traces/issues/state groups, and recorded validation outcomes/limitations.
Risk sites must also have category-specific proofs or evidenced build/path
exclusions, with confirmed defects linked to issues. Shared-state closure
cannot close an independent string, parser or input-contract concern.
Inspect `validation` separately from `resume.task_count`: its status must be
`executed`, `unavailable`, `unsafe` or `not_applicable`, with specific details.
Unavailable tools alone do not block static review; unresolved material questions
do. Several serious findings, elapsed effort or a batch boundary are not exits.

Passing the initial gate is never a completion status. A full-source review is
complete only after integration passes, the report generator succeeds, and the
final gate passes. If any command fails or its result is ambiguous, read back
the record and resolve the discrepancy; do not issue a completed conclusion
from stale chat context. For an actual interruption, follow §5 and deliver only
the generated partial-report path and status in chat.

The generator builds the confirmed-issue/report bijection, saves the record,
reads back and validates the final gate, then atomically writes and reads back
the Markdown report in the working directory where the review starts, not beside
the session record. Run the first generation from that working directory.
Its filename is
`YYYY-MM-DD-Target-评审报告-v1.md`: the date is the first report's local date,
and Target is the full filename including extension for a file review, or the
module path's final component (repository name for a root module), with
filename-unsafe characters replaced. The record's `report_file`
and absolute `report_directory` preserve the name and destination across
continuations, including on a later date or from a different working directory.
Deliver only the saved report path and review status in chat, not its full
findings. Do not drop, add or regroup findings from memory. It does not prove
source reasoning or enforce a runtime hook. A rejected gate means repair the evidenced gap and
continue, not hand-write a substitute complete report.

Before writing, the generator checks the language of every rendered narrative
field: confirmed finding text and rule basis, limitations, exclusion reasons,
prior-finding reconciliation, and partial-report interruption/next-step text.
Each field must contain at least two Han characters and more Han characters than
unquoted Latin words; inline code spans are excluded from the count. If validation
fails, rewrite the named field in Simplified Chinese and regenerate. Keep paths,
symbols, commands and excerpts verbatim. This is a guard against English or
English-dominant prose, not a general language classifier.

## 4. Durable updates and recovery

`review.json` and adjacent append-only `issues.jsonl` are authoritative, not chat
or database-only summaries. `record-tools.md` owns logical transaction batching,
single-writer coordination, successful-update confirmation, conditional read-back,
recovery and Windows command rules. Apply that protocol instead of adding
queries after every successful update. Store facts/locations, not source bodies,
credentials or private reasoning.

At phase transitions and after compaction/continuation, run the record tool's
`resume`: it loads and validates both complete files internally and emits a
bounded working set. Check the expected source/scope and `resume_allowed: true`.
Before finalization, also require `task_count: 0`; this does not certify inventory
reconciliation or the separate `validation` outcome. Integration remains the
completion gate for those conditions.
Unfinished standards coverage appears as a file task without changing the
four-dimensional initial-coverage count; inspect its `standards_review` object.
Verify scope/variants, reconcile new/removed files against build inputs and
check source changes before continuing the first unfinished task. Query related
IDs only as needed. Changed files and supporting contracts invalidate dependent
work; retain unaffected evidence and all issue history. The `progress` gate is
run internally; re-run initial/integration gates at phase boundaries.

If a write is interrupted, use `recover` before further analysis or reporting.
If persistence fails, try another runtime-approved session-local location outside
the repository. If none works, record a completion blocker; never claim an
unsaved checkpoint or silently substitute conversation storage.

## 5. Real blockers and interruptions

Continue accessible work before interrupting unless the user/runtime stops it.
Agent transport failures, policy blocks and HTTP errors prove only a failed call,
not that source cannot be reviewed. If source is accessible, directly rebuild
objects/aliases, entry/registration/dispatch paths, normal/error/lifetime paths
and shared-state proofs; record an individual disposition for each pending item.
Do not repeatedly resubmit the same failed agent task.

For unresolved items record `blocker_type` (`agent_transport`, `tool_access`,
`source_context`, `reviewer_stop`), raw diagnostic/time/tool/request ID and
affected record IDs, attempted alternatives, executable `next_check` and required
`closure_evidence`. Use `raw_diagnostic_unavailable` rather than guessing a policy.
If only agent communication failed, state that source verification can continue.

A partial report is justified only by user stop, an actual inaccessible dependency
after reasonable alternatives, or an observed/enforced runtime/context limit.
Do not invent limits from task size. Save a factual `progress.interruption` and
run the generator with `--partial`. Preserve confirmed findings; use
`评审状态：未完成（阶段结果）` and `当前结论：需要修改` or `尚不能判定`,
never `通过`. Include concrete interruption, coverage, pending file/trace/state/
issue IDs, checkpoint path and next check. Keep item-level blocker/closure detail
in the queried record; a long pending list may reference that saved record.
At each continuation handoff, regenerate this same report with current findings,
coverage and next check; do not create a new date/version file or substitute chat
for the saved report. Continue accessible work instead of inventing interruptions
just to publish updates. On completion, clear the interruption and run the
generator without `--partial` to replace the same file with `评审状态：已完成`.
If records/tools are inaccessible, report the actual blocker without claiming
successful report generation or completion.
