---
name: review-since
description: "Read-only review of changes since a fixed point (commit, branch, tag, or merge-base) on three separate axes: Correctness (bugs, security, concurrency, missing tests), Standards (the repo's documented conventions plus a small code-smell baseline), and Spec (does it do what the issue/spec asked?). Use when asked to review a branch, a PR, work-in-progress changes, or to \"review since X\"."
license: MIT
---

Read-only review of everything changed since a fixed point, on three independent axes:

- **Correctness**: does the code work, safely, under realistic inputs?
- **Standards**: does it follow this repo's documented conventions?
- **Spec**: does it do what the originating issue/spec asked, no less and no more?

Never edit code during the review.

Requires only `git`. Use `gh`, an issue-tracker tool, or sub-agents if available; each step says what to do without them.

## 1. Pin the fixed point

- Use the ref the user gave. If none, use the merge-base with the default branch
  (`git symbolic-ref --short refs/remotes/origin/HEAD`, else `main`, else `master`) and state which you picked. Ask only if that fails.
- `BASE=$(git merge-base <ref> HEAD)`. Stop here if the ref doesn't resolve.
- Diff: `git diff $BASE` (committed + staged + unstaged). Check `git status --porcelain` for untracked files and include relevant ones. State whether uncommitted work is included.
- Also capture `git log --oneline $BASE..HEAD` and `git diff --stat $BASE`.
- Exclude noise: vendored code, lockfiles, generated code (e.g. `*.pb.go`, `*_gen.*`, mocks, minified or compiled assets).
- Stop only when there are neither tracked changes since the base nor relevant untracked files. If the tracked diff is empty, review relevant untracked files directly as new additions.
- If the review exceeds about 3,000 changed lines, say so and offer to review by directory.

## 2. Find the spec

In order, stop at the first hit:
1. A path, URL, or text the user provided.
2. The PR/MR description for this branch (e.g. `gh pr view --json title,body`, if available).
3. Issue references in commit messages or the branch name (`#123`, `Closes #45`, `ABC-123`), fetched with whatever tracker access you have.
4. A spec file under `docs/`, `specs/`, or similar matching the branch or feature name.
5. Ask the user. If there is none, skip the Spec axis and say so in the report.

## 3. Find the standards

- Convention docs: agent instruction files (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.cursor/rules/`, `.github/copilot-instructions.md`) at the root **and** in every directory the diff touches; `CONTRIBUTING.md`, `CODING_STANDARDS.md`, style guides, ADRs.
- Tooling configs (linters, formatters, `.editorconfig`, type-checker settings): use these only to list what is already enforced, so the review skips it.

**Smell baseline** (applies even when the repo documents nothing):
- The repo overrides it: a documented standard that endorses a pattern suppresses the smell.
- Always a judgement call ("possible Feature Envy"), never a hard violation. Report one only with a concrete cost in this diff.
- Apply each smell as it fits the language (e.g. skip inheritance-based ones where there is no inheritance).

- **Mysterious Name**: the name doesn't reveal what it does or holds. → rename; if no honest name comes, the design is murky.
- **Long Function**: one function doing several things at different levels of abstraction. → extract the steps.
- **Long Parameter List**: many params, especially boolean flags. → group into a type, or split the function.
- **Duplicated Code**: the same logic shape in more than one place in the change. → extract and share.
- **Feature Envy**: code that mostly works on another type's or module's data. → consider moving it there.
- **Data Clumps**: the same fields or params keep travelling together. → consider one type.
- **Primitive Obsession**: a string or number standing in for a domain concept. → consider a small named type.
- **Repeated Switches**: the same switch on the same discriminator in several places. → consider one shared table or interface.
- **Speculative Generality**: abstractions, params, or interfaces with one implementation and no current need. → inline until a need appears.
- **Message Chains**: callers navigating `a.b().c().d()`. → consider hiding the walk.
- **Middle Man**: a type or function that mostly delegates. → consider calling the target directly.

## 4. Review each axis

If you can spawn sub-agents, run the three axes in parallel, each with a fresh context and a read-only brief.
Otherwise run them in sequence, finishing and writing down each axis's findings before starting the next.

Each axis gets the diff command, commit list, `--stat`, and these shared rules:

> Read-only: do not edit files. Read surrounding code, not just the hunks.
> Record each finding with its severity (blocker, major, minor, or nit), confidence (high, medium, or low), file and line, a short title, the concrete impact, supporting code or rule, and a one-line fix.
> Worst first, max 15 findings. If nothing is wrong, write "No findings"; do not pad.

**Correctness**: logic errors and edge cases (null/empty, boundaries, off-by-one); error handling (swallowed or lost errors, wrong error types); concurrency (races, leaked threads/goroutines/tasks, missing cancellation or timeouts, lock ordering); security (injection, authn/authz gaps, secrets in code or logs, unvalidated input); resource leaks; backward compatibility (public API, schema, migrations, wire formats); and whether changed behaviour is covered by tests. Every finding needs a concrete failing scenario: inputs/state → wrong result.

**Standards**: the standards files and the "already enforced" list from step 3, plus the smell baseline pasted in full.
(a) Each place the diff breaks a documented standard: cite file + rule; may be blocker or major.
(b) Baseline smells: name the smell, quote the hunk; at most minor.
Skip anything tooling enforces.

**Spec**: the spec contents.
(a) Requirements missing or partial; (b) behaviour not asked for (scope creep); (c) requirements that look implemented but wrong.
Quote the spec line for each. End with a table: requirement → done / partial / missing.

## 5. Verify

- For every blocker or major finding, open the cited code and confirm the claim. Drop refuted findings; downgrade unconfirmed ones to low confidence.
- If two axes report the same location and claim, keep it once, in its owning axis: bug → Correctness; unrequested behaviour → Spec; convention breach or unrequested abstraction → Standards.

## 6. Report

Start with a Markdown summary panel so readers can see whether changes are needed before reading the details. Keep findings grouped by axis and sorted by severity within each axis. Count the findings that remain after verification and deduplication.

- For each reviewed axis, use **Changes needed** if it contains a blocker or major finding, **Pass with comments** if it contains only minor or nit findings, and **Pass** if it has no findings. Show severity counts from highest to lowest and omit zero counts. Use `0` for a clean axis and `—` for a skipped axis.
- If any axis needs changes, the overall outcome is **Changes needed**. Otherwise, use **Pass with comments** or **Pass** based on the findings, adding `on reviewed axes` if Spec was skipped.
- Use a clickable `path:line` link when the review surface supports a verified file or diff link. Otherwise show the same location in inline code. Include the impact and its evidence together in a short paragraph, then give a concrete suggested fix.

Use this structure, repeating the finding block as needed:

    ## Review since <ref> (<short BASE sha>, <N> commits, uncommitted: yes|no)

    **Outcome** <overall outcome>

    | Area | Status | Findings |
    | --- | --- | --- |
    | Correctness | <status> | <counts> |
    | Standards | <status> | <counts> |
    | Spec | <status or Skipped: no spec available> | <counts> |

    ### Correctness

    #### <Severity> · <plain-language title>

    **Where** <path:line> · **Confidence** <High | Medium | Low>

    <Impact and evidence.>

    **Suggested fix** <one sentence>

    ### Standards
    <finding blocks or "No findings.">

    ### Spec
    <finding blocks or "No findings.", then the requirement table, or "Skipped: no spec available.">

Use `No findings.` in any reviewed section without findings. Offer to fix specific findings; do not fix anything unprompted.

## Why separate axes

A change can pass one axis and fail another: correct but off-spec, on-spec but buggy, correct and on-spec but against the repo's conventions. Reporting them separately stops one axis from masking another.
