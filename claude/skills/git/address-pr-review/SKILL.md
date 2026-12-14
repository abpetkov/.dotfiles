---
name: address-pr-review
description: Address GitHub PR review comments on the current branch by deciding whether each comment should be accepted or rejected, implementing accepted fixes, and avoiding PR comments, commits, or pushes. Use when the user invokes /address-pr-review or asks to address PR review comments after creating a PR.
disable-model-invocation: true
---

# Address PR Review

## Workflow

1. Identify the PR for the current branch:
   - Inspect branch status and the associated GitHub PR.
   - Use GitHub MCP first for PR review data; use `gh` only if MCP is unavailable or cannot fetch the needed review comments.
   - If no PR can be found, ask the user for the PR URL or number before making changes.

2. Gather review comments before editing:
   - Read all unresolved PR review comments and review threads that apply to the current diff.
   - Read the nearby code before deciding whether a comment is valid.
   - Group duplicate comments that call for the same fix.

3. Decide whether to accept or reject each comment:
   - Accept when the comment identifies a real correctness, maintainability, product, test, or clarity issue that should be fixed in this branch.
   - Reject when the comment is stale, incorrect, out of scope, already handled, conflicts with product intent, or would create worse behavior.
   - If rejecting any comment, tell the user the rejected comment and the reason, then take no further action for that comment.

4. Implement accepted fixes:
   - Make only the changes needed to address accepted comments.
   - Follow the existing codebase patterns and keep unrelated changes intact.
   - Add or update focused tests when the accepted fix changes behavior or prevents a regression.

5. Verify the result:
   - Run the narrowest useful tests, type checks, or linters for the changed area when practical.
   - If verification cannot be run, explain why.

## Guardrails

- Do not comment on the PR.
- Do not reply to review threads.
- Do not resolve review threads.
- Do not commit.
- Do not push.
- Do not merge.
- Do not make broad refactors while addressing review comments.
- If a comment requires a product decision or has multiple plausible interpretations, ask the user before editing.

## Final Response

Summarize:

- Accepted comments and implemented fixes.
- Rejected comments and reasons.
- Verification run, or why it was skipped.
- Any comments that still need user input.
