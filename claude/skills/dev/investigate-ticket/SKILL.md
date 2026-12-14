---
name: investigate-ticket
description: Investigate a Linear ticket (bug report, "is this expected?" question, data issue, or small feature) across code, Redshift, Datadog, Rollbar, and vendor APIs until the cause is confirmed with production data, then return a verdict (bug, data fix, improvement, external, or no action) with a confidence level and a proposed fix. Use when the user invokes /investigate-ticket or hands over a Linear WEL ticket for bug duty, triage, or research.
disable-model-invocation: true
---

# Investigate Ticket

Input: a Linear ticket URL or ID (`WEL-1234`), optionally followed by notes. The notes override the defaults here. They may narrow the question, add IDs or hypotheses, authorize a fix, or ask for an implementation.

By default, investigate and recommend. Do not change code or data unless the notes ask for it.

## 1. Read the ticket

- Call `user-linear` `get_issue` with `includeRelations: true`, then `list_comments`. Comments often hold triage notes, earlier root-cause guesses, Slack excerpts, and plans.
- Open every screenshot. Use `extract_images` for images embedded in markdown and `get_attachment` for uploads. For CleanShot and similar share links, fetch the page, download the media URL with `curl`, then Read the file. Copy exact error text, URLs, and names from the images.
- If something can't be opened (Loom, a Slack thread), ask the user for it only when the verdict depends on it.
- Treat every claim in the ticket and its comments as a hypothesis to verify, including earlier "root cause confirmed" notes.

Before moving on, write down:
- The question to answer. Take it from the notes if given. Otherwise: what happened, why, whether it is a bug or expected, and what to do.
- Identifiers: user, candidate, company, organization, project, and agent IDs, plus emails, names, URLs, and timestamps.

## 2. Find the code path

| Product | Repo | Prod host | Redshift schema | Datadog services | Rollbar projects |
|---|---|---|---|---|---|
| Wellfound core: jobs, talent, recruit, admin, emails | `~/Development/angellist` | `wellfound.com` | `angellist` | `wellfound`, `wellfound-sidekiq`, `wellfound-frontend-talent` | `AngelList`, `Closing-Client-Side` |
| Reach: projects, agents, chat, sequences, autopilot, mailboxes | `~/Development/wellfoundai` | `reach.wellfound.com` | `wellfound_ai` | `wellfound-ai`, `wellfound-ai-sidekiq`, `wellfound-ai-temporal-worker` | `WellfoundAI` |
| Spider: search, profiles, enrichment, deep evaluation | `~/Development/data-core` | — | `spider` | `spider_api-throughput`, `spider` | `spider-api`, `spider` |

- Start from the symptom the user saw. Grep the exact error copy, URL path, or UI label from the screenshot to find the entry point. Follow it to the branch that produces that symptom.
- Tickets often cross repos (Reach calls Spider, and Reach upsells live in core). Read the other repo instead of guessing how it behaves.
- To find when behavior changed, use `git log -S`, `git log -L`, and blame. For old incidents, read the code as it was at the time: `git log --until=<date> -1 -- <path>`, then `git show <sha>:<path>`.

## 3. Confirm with data

**Redshift** (`user-redshift` `query`) is the default source for production state. Run SELECT queries only.
- Use the schema for the product. Core tables live in `angellist.*`. A core user searched for in `wellfound_ai.users` will look like they don't exist.
- Other schemas include `iterable_airbyte` (Iterable sends), `stripe_airbyte`, and `rudderstack_core_backend_production` / `rudderstack_core_frontend_production` (tracked events).
- Read column names from `information_schema.columns` instead of guessing them. Add a `LIMIT` to every query.
- The warehouse lags production, and some tables have stopped syncing. Before you conclude that a record is missing or a state is current, check the table's latest `updated_at` or `created_at`. If the table is stale, give the user a Rails console snippet to check the live state.
- To find who changed something and when, check `versions` (in both schemas), `angellist.audit_log_*`, `angellist.email_event_logs`, and `wellfound_ai.event_store_events`.

**Datadog** (follow the namespace's skill-loading instructions) **and Rollbar** (`user-rollbar`):
- Start broad, with a service and a time window around the incident. Inspect the attributes of a real log before you filter on them, because names differ per service (Reach uses `@response.status`, not `@http.status_code`). Never give the user a query you haven't seen return results.
- Old incidents may be past log retention. Say so rather than treating missing logs as evidence.
- Link every log and Rollbar item you cite.

**Vendor APIs** (Ribbon, Mux, Stripe, Merge, Spider, and others): read-only calls are fine with credentials from the repo's env file. Check the vendor's own record before you blame either side.

**Production Rails console** (`bin/konsolectl`): use it only for live state that Redshift can't provide. See Safety.

For bugs, size the impact: how many records or users are affected, since when, and whether it is still happening.

### Common ticket shapes

- **User hit an error:** find where that exact message is produced, list the branches that produce it, and match the user's data to one of them. The handled error messages for that flow help rule causes out.
- **"Is this expected?":** establish the intended behavior from the code, specs, comments, and the PR that introduced it, then compare it with what was reported.
- **"Is X valid?" or a data question:** count and describe the affected records, find who or what created them (a person, an importer, a job) and when, and check whether new ones are still being created.
- **Email or notification:** find the trigger and cadence, the audience, any thresholds and guards (flags, unsubscribes, notification settings), and the platform (Iterable campaign ID or SendGrid category). Then check whether it was actually sent.
- **Login or access:** separate authentication (did sign-in succeed?) from what happens after sign-in (routing, permissions, account or company state).
- **Vendor integration:** compare our record, the vendor's record, and the vendor's current API response.

## 4. Decide

Keep going until one explanation fits all the data and the main alternatives are ruled out with evidence. That is high confidence. If you can't reach it, stop and say what is missing and how to get it: a Datadog query you've verified, a console snippet for the user to run, or a question for the reporter.

| Verdict | Meaning | Deliver |
|---|---|---|
| Bug | The code does the wrong thing | Root cause with file references, the smallest fix, its risk, and a repair for affected records if needed |
| Data fix | The code is fine or already fixed, but specific records are in a bad state | A console snippet with a pre-check, the change, and a verification step. Also explain how the state arose; if it can happen again, it's a bug |
| Improvement | Works as built, but the product should change | A short plan that flags the product decisions |
| External | The cause is a vendor or third party (Ribbon, Google, LinkedIn, the customer's ATS) | What they need to do, the evidence, and a message draft |
| No action | Expected behavior, user error, already fixed, or not reproducible from the data | Why, with evidence |

When a fix needs a product decision (a behavior with more than one reasonable answer), ask the user with AskQuestion instead of choosing.

## 5. Report

Put the verdict and confidence first, then explain in plain language. Drop sections that don't apply.

```markdown
**<Verdict>** (<High | Medium | Low> confidence): <one-sentence answer to the question>

<What happened and why, in plain language. One to three short paragraphs.>

**Evidence**
- <record, with ID and app link>: <the state that matters, with timestamps>
- <query result or count>
- <Datadog or Rollbar link>: <what it shows>
- <code reference>

**Ruled out**
- <alternative>: <the evidence against it>

**Impact:** <N records or users since DATE; still happening or not>

**Next step:** <fix outline | console snippet | vendor ask | nothing>

**Reply for the reporter:** <two or three non-technical sentences the user can paste>
```

- Include the reporter reply when someone outside engineering is waiting on the answer, especially for no-action and external verdicts.
- Link the key records in the app so the user can open them. Core examples: `https://wellfound.com/u/<slug>`, `/company/<slug>`, and `/jobs/<id>`. Reach example: `https://reach.wellfound.com/recruit/projects/<project_id>/agents/<agent_id>/candidates/<candidate_id>`. Find other links in the repo's routes.
- Mark anything you inferred rather than verified.

## 6. Implement (only when asked)

When the notes or a follow-up message ask for the fix:
- Fix the confirmed root cause with the smallest change that follows existing patterns. Don't add speculative guards, fix things that weren't shown to be broken, or refactor nearby code.
- Use a worktree when the user asks for one, or when the checkout has unrelated changes (on bug duty, several tickets are usually in progress).
- When practical, prove the fix on realistic data: rerun the failing case locally, or in an isolated `rails runner` script with data mirrored from Redshift. Delete throwaway scripts afterward.
- Run every check CI runs on the touched files (find them in the CI config), including frontend type checks and build transforms, not just the linter.
- Don't commit, push, or open a PR. `/create-pr` handles that.

## Safety

- All warehouse and analytics queries are read-only.
- Never write to production (console, API, or vendor) unless the user explicitly asked for that write in this conversation. By default, give the user a snippet to run. Before a write the user approved, state the record count, side effects, and rollback, and verify the result afterward.
- Don't comment on, edit, or change the status of the Linear ticket.
- Delete temporary files, such as downloaded screenshots and scratch scripts, when you're done.
