---
name: implement-feature
description: Implements a planned feature or plan step, checks it against the business logic of the plan and ticket, runs /pr-parallel-review and fixes findings by severity, then stops for the user's review without committing, pushing, or opening a PR. Use when the user asks to start implementing a plan, brief, or step (e.g. "implement step 5c").
argument-hint: "[plan step, brief file, or ticket] [extra instructions]"
disable-model-invocation: true
---

# Implement Feature

Build the plan, check it, fix what's clearly worth fixing, then hand it to the user for review.

Instructions in the invocation override the defaults below. For example, "also fix the medium test gaps" changes the review triage.

## Never open a PR before the user's review

- Don't open a PR or push, even if the plan, a brief, or another skill (like `create-pr`) says to. Passing every check is not approval.
- Don't commit either, unless the invocation asked for it. Leave the changes in the working tree for review.
- Only a later message from the user, after they've reviewed the code, unlocks pushing and the PR.

## The change

The checks cover everything not yet on the default branch:
- `git diff $(git merge-base <default> HEAD)`: committed, staged, and unstaged changes. `<default>` comes from `git symbolic-ref --short refs/remotes/origin/HEAD`.
- Untracked files, from `git ls-files --others --exclude-standard`.

If this step is stacked on another unmerged branch, use that branch instead of `<default>`.

## Workflow

```
- [ ] 1. Implement the plan
- [ ] 2. Verify: tests and linter
- [ ] 3. Business-logic check
- [ ] 4. PR review and triage
- [ ] 5. Re-verify
- [ ] 6. Extra follow-ups from the invocation
- [ ] 7. Report and stop
```

### 1. Implement

- Find the plan: in the chat, a file the user pointed to, or an artifact. If it has several steps, build only the one named. If you can't tell which plan or step, ask before writing code.
- Find the ticket, if there is one, linked from the invocation or the plan. Fetch it when you only have an ID or a link.
- Follow the plan's constraints (files in scope, what not to touch, comment and test rules).
- When the plan and the code disagree, choose what fits the code and note the deviation for the report. Ask first only if it changes scope or user-visible behaviour.

### 2. Verify

- Run the tests for the code you touched.
- Run the project's linter on the changed files, the same way its CI or pre-commit hook does.
- Fix failures before moving on.

### 3. Business-logic check

Check that the code does what was asked, not just that it works. The ticket says what the business asked for; the plan says how to build it.

Give this to a subagent that hasn't seen your implementation reasoning. Pass it the plan, the ticket, and the change, and ask it to:
1. List every business rule in the plan and ticket: who or what it applies to, conditions, thresholds and limits, edge cases, failure and fallback behaviour, what must not happen, and what's out of scope.
2. For each rule, find the code that implements it and mark it as matches, missing, or differs (and how), with a file reference.
3. List behaviour in the change that neither source asks for.
4. List what the plan drops or changes from the ticket, and rules the sources leave ambiguous.

Then:
- Fix missing and differing rules, unless the difference is a deviation you already noted in step 1.
- Remove unrequested behaviour that's clearly scope creep.
- Leave for the user, each with a recommendation: ambiguous rules (say how you read them), gaps between the plan and the ticket, and unrequested behaviour you think should stay.

Do this before the review so the review sees the final code.

### 4. Review

Run `/pr-parallel-review` with two overrides for every lane:
- **Scope**: the change, as defined above. The skill's default, `origin/main..HEAD`, misses uncommitted work and assumes the default branch is `main`.
- **Severity**: tag every finding high, medium, or low.

Triage:

| Finding | Action |
|---|---|
| High, any lane | Fix |
| Unused code, any severity | Fix (remove it) |
| Medium security, concurrency, or performance | Fix |
| Medium tests | Leave for the user, with a recommendation |
| Low or low-medium, any lane | Leave for the user, with a recommendation |
| Pre-existing problem outside the diff | Don't fix; list it as worth a ticket |

### 5. Re-verify

After the fixes, re-run the tests and the linter.

### 6. Extra follow-ups

Do anything else the invocation lists, for example a parity check against research results, a monitors prompt, or local test data. Do it now, so it runs against the final code.

### 7. Report and stop

```markdown
## Implemented
What was built, in product terms. Deviations from the plan and why.

## Business logic
How many rules were checked, against the plan, the ticket, or both. Gaps fixed, one line each; omit the list if everything matched.

## Fixed during review
- One line each, by lane.

## Your call
- [severity, lane] Review finding, with file reference. Recommendation: ...
- Ambiguous rules, gaps between the plan and the ticket, and unrequested behaviour. Recommendation: ...

## Outside this change
Pre-existing problems worth a ticket. Omit if none.

## Checks
Tests, linter, and anything that couldn't run and why.
```

End by saying that nothing is committed, pushed, or opened as a PR, and that you're waiting for their review.
