---
name: create-pr
description: Create `venturehacks` pull requests with branch hygiene, concise titles, business-focused Problem/Solution descriptions, research validation evidence, and Linear ticket handling. Use when the user asks to create, draft, open, or write a PR for any venturehacks repository.
disable-model-invocation: true
---

# Create PR

## Workflow

1. Inspect the branch and diff before creating the PR:
  - Check `git status`, `git diff`, recent commits, current branch, upstream tracking, and divergence from the base branch.
  - Identify the `venturehacks` repository name and default base branch.
  - Use GitHub MCP first for PR work; use `gh` only if MCP is unavailable or cannot perform the needed action.
2. Handle the branch before pushing:
  - If the current branch is `main`, `master`, a shared release branch, or clearly unrelated to the current change, check out a new branch before creating the PR.
  - If the current branch already matches the change, keep using it.
  - If the branch relationship is ambiguous and switching could mix unrelated work, ask before creating the branch.
  - Derive a short, descriptive branch name from the PR title.
  - Do not include the ticket number or slug in the branch name.
3. Ask for the Linear ticket when missing:
  - If the user did not provide a ticket number or URL and the diff does not clearly contain one, prompt for it before finalizing the PR body.
  - If the user says there is no ticket, omit the Linear closing line entirely. Do not invent a ticket.
  - If the ticket type is not clear, ask whether it is a new feature, an issue, or a bug.
  - Never put the ticket number in the title.
4. Include validation evidence when it exists:
  - Focus on research that led to the fix: production data from the database, Datadog/Rollbar exceptions or logs, metrics, replay/experiment results, and other investigation that justified the approach.
  - Do not mention specs, linters, or other CI-covered checks; those run in CI and are redundant in the PR body.
  - Put evidence under a `**Validation:**` subsection inside `Solution`. Omit `**Validation:**` entirely when the only things you could list are specs, linters, or "tests pass".



## Title Style

Write a short title that says what changed in product or system terms:

- Good: `Handle Gmail messages with missing From address`
- Good: `Hide conversations from quarantined startups in candidate Messages`
- Good: `Agent: Add common skill keyword aliases to keyword extractions`
- Good: `Fix apply blocking for Latin America job locations`
- Avoid: ticket numbers, implementation-only titles, vague titles like `Fix bug`, and titles that start with a Linear magic word.

Use a domain prefix only when it clarifies the surface area and matches repo convention, such as `Agent:`.

## Description Format

Use exactly these two top-level sections for normal feature, bug, and business-logic PRs:

```markdown
## Problem

[Explain the user/business issue first. Name the broken assumption, affected workflow, and impact. Include concrete examples, production facts, timeline, or data when useful.]

## Solution

[Explain the durable fix and why it resolves the underlying issue, not just the symptom. Include important implementation details in business terms.]

**Validation:**
- [Only when non-CI evidence exists: initial research, DB/production samples, Datadog/Rollbar exceptions or logs, or experiments that led to this solution. Include the result and a concrete example when useful.]

[magic word] WEL-1234
```

Omit the entire `**Validation:**` block (heading and bullets) when there is no research, production data, logs, or experimentation to report. Never invent a Validation section just to say specs or linters were run.

If the user provided a Linear URL, use it in the final line:

```markdown
[magic word] https://linear.app/wellfound/issue/WEL-1234/example-ticket-title
```

Keep the Linear closing line at the end of the description. Choose the magic word from the ticket type:

- `completes` for a new feature.
- `resolves` for an issue.
- `fixes` for a bug.



## Writing Guidance

- Lead with the actual failure mode or opportunity, not a file-by-file summary.
- Explain why the old behavior was wrong and why the new behavior closes the gap for good.
- Prefer concrete nouns from the product or system being changed.
- Use bullets when they make data easier to scan; otherwise use short paragraphs.
- Mention implementation details only when they help reviewers trust the behavior.
- For data-heavy fixes, include enough numbers to prove the approach, such as recall/precision deltas, affected rows, replay cohort size, or observed production counts.
- For validation, prefer evidence like "queried N affected rows in Redshift", "Datadog/Rollbar showed exception X for Y users", or "live replay on all 15 previously failing candidates: all 15 now passed". Never list specs or linters.
- For UI changes, include screenshots only if they are already available or easy to capture.
- For tiny cleanup, schema bump, or dependency PRs, it is acceptable to be shorter, but still preserve `Problem` and `Solution` when the user requested the standard format.

## Attribution

The user is the only author. Do not add an assistant signature or authorship trailer to anything this skill writes, including commit messages, commit trailers, and the PR description.

That includes `Co-Authored-By` lines and closing signatures from any assistant, such as `Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>`, a Cursor signature, or the equivalent from Codex or another tool. If a tool would insert one automatically, remove it before committing or opening the PR.

## Before Creating

Do not create the PR until:

- The branch is appropriate or a new branch has been checked out.
- The PR title has no ticket number.
- The branch name is derived from the PR title and has no ticket number.
- The body has exactly `Problem` and `Solution` as top-level sections for the standard flow.
- `**Validation:**` is included only when there is research, production data, logs, or experimentation to report.
- Validation does not mention specs, linters, or CI-covered checks.
- A missing ticket has been requested, or the user confirmed there is no ticket.
- The final line uses the correct Linear magic word when a ticket exists.
- Commit messages and the PR body have no assistant `Co-Authored-By` trailer or tool signature.

