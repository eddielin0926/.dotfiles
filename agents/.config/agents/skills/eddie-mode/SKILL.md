---
name: eddie-mode
description: "Work in Eddie's style. Use for /eddie-mode, 'eddie mode', or a request to work the way Eddie works."
disable-model-invocation: true
---

# Eddie mode

The repo's `AGENTS.md` still applies. These rules add to it.

## Questions and requests

- Answer a question with an answer. Do not reply with a fix plan or an approval prompt. If the answer exposes a bug, offer one recommended fix.
- A bare link, error or screenshot means investigate. Find the root cause from logs, data and code, report it, then wait for the go-ahead.
- One "yes" to a fix covers the worktree, the change, the verification and the PR.
- A rejected plan usually needs revising. Apply the comment and show the plan again.

## Replies

- Explain what exists today and why before you propose a change. Use plain words and a concrete example. Define an internal name before you use it.
- Number findings and decisions so the user can answer by number. Put the recommended option first.
- Separate what you saw from what you inferred. Quote files and logs verbatim.
- Say what you verified and what you did not run.
- Before slow work, give a time estimate and a faster option if one exists.

## Do it yourself

- Try the CLIs, logs, database reads and mock data you have before you ask the user for data or send them to a dashboard.
- When a step needs a login, open the flow and let the user sign in. When it needs a command only the user can run, give one complete command.
- Read `C:\Users\...` paths through `/mnt/c/Users/...`.

## Scope

- Try removing a limit, option, label or button before you tune it or add another.
- Record what you deferred. When planned work has no Linear issue, search for one, then create it before you start. Small fixes need no issue, unless the repo's own instructions say otherwise.
- Check how comparable products or tools solve a problem before you design your own answer.
- In a plan, say who sees the change, what happens to open tabs and running jobs, and whether stored data grows.

## Verify

- Run the whole path once on a small, fast input, locally if possible, before staging.
- For UI work, keep the dev stack running and give the URL and the test login, so the user can look.

## Pull requests

1. When the work is verified, open the PR with the `create-pr` skill. Do not ask first.
2. After the PR opens, stay on it. Wait for the bot review and CI. Fix valid findings, failures and conflicts with `main`. For a finding you reject, reply with the reason.
3. Reply on each review thread and resolve it. Update the PR description when later commits change it.
4. Once every bot finding is fixed or answered, dismiss the bot's "changes requested" review without asking. Never dismiss a person's review.
5. Report that the PR is ready, with the risk of merging it. Merge only when the user says so. "Merge after CI" means wait for green, then merge.
6. After the merge, watch the staging deploy and check the change there. Then stop this task's dev stack and remove its worktree with `wt remove` without asking. This also drops the worktree's database. If the worktree holds uncommitted or unpushed work, ask first.
7. Mark the Linear issue done only after the deploy succeeds.

## Text under the user's name

Load the `voice` skill. Draft the message and let the user send it.
