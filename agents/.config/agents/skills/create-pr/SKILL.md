---
name: create-pr
description: Create and verify a pull request using repository conventions, Conventional Commit titles, truthful validation evidence, and the repository PR template. Use when asked to ship, open, create, raise, or make a PR. Accepts --draft to create a draft pull request.
---

# Create PR

Create the pull request end to end. Do not invent tests, results, issue links, reviewers, or deployment claims.

## Arguments

- `--draft`: create the pull request with `gh pr create --draft` and verify that `isDraft` is `true`.
- Without `--draft`, create a ready-for-review pull request and verify that `isDraft` is `false`.
- Treat remaining invocation text as context for the PR, not as raw flags to forward to `gh`.

## 1. Establish repository state

Before changing Git state:

1. Read the repository instructions and locate its pull request template. Use the repository template when one exists; use the fallback template below only when none exists.
2. Inspect the current branch, working tree, staged and unstaged diffs, upstream, remote, and commits relative to the target branch.
3. Identify the intended change. Do not stage or commit unrelated work.
4. Check whether the current branch already has an open pull request. Never create a duplicate; if one exists, return its URL and state instead. If the task produced new screenshots or videos, append them with `gh pr edit <number> --attach "<file>"`.
5. Determine the base branch from repository conventions or the remote default. Do not assume `main` when the repository says otherwise.

## 2. Branch, commit, and push

- Flow: feature branch → pull request → squash merge into the base branch. Never commit directly to the base branch.
- If the intended changes are uncommitted on the base branch, create an appropriately named feature branch before committing.
- Follow the repository's branch naming convention. If none exists, use a short kebab-case name describing the change.
- Stage only the intended files. Include `AGENTS.md`, `CLAUDE.md`, and other meta files only when they are part of the requested change; include them in the initial commit rather than hiding them in an amend.
- Use a Conventional Commit subject. Branch commits will be squashed, but each commit must still be truthful and coherent.
- Do not add AI attribution or AI co-author trailers. Preserve human contributor credit with `Co-authored-by: Name <email>` only when landing that contributor's work.
- Run commit and push as separate commands so each result is independently visible and recoverable.
- Push the feature branch and set its upstream before creating the pull request.
- Do not rewrite history, force-push, discard changes, or delete branches unless the user explicitly requested it.

Where repository rules say the base branch auto-deploys, treat merging as a deployment and describe relevant risk accurately.

## 3. Verify the change

Use evidence from the current task when it still applies to the exact diff. Otherwise run the smallest relevant checks required by the repository.

- Prefer scoped checks such as affected, changed, or staged targets.
- For a bug fix, confirm the original reproduction no longer fails.
- For a behavioral feature, exercise the changed path.
- For a UI change, verify the actual UI and capture screenshots or video when the repository requires them. Save captures (png, jpg, gif, webp, mp4, mov, webm) outside the repository, next to the temporary body file. They are attached in step 6, never committed.
- Never claim a check passed unless its successful result was observed.
- If a required check cannot run, state `Not run` and the concrete reason in the PR body.

## 4. Title

Format:

```text
<type>(<scope>): <title> [<linear-issue>]
```

Rules:

- `<type>` is one of `feat|fix|refactor|build|ci|chore|docs|style|perf|test`.
- `<scope>` is optional. Omit the parentheses when there is no meaningful scope.
- `[<linear-issue>]` is optional. Include it only when an issue identifier is known from the user, branch, repository context, or existing metadata. Never invent one.
- The title becomes the squash-merge commit subject. Describe the resulting behavior, not the work performed.
- Keep it plain and factual. Avoid promotional adjectives such as critical, crucial, comprehensive, robust, or elegant.

Examples:

- `fix(plamo): stop a layer rename from breaking every workspace read`
- `feat(icons): add magnifying-glass zoom-to-fit glyph [PRD-2485]`
- `docs: clarify local release verification`

## 5. Body

Use the repository template and preserve its required headings. Fill it from the actual diff, the reason for the change, and observed verification results. Remove unused optional sections and all template comments.

When the repository has no template, use this fallback:

```markdown
## What

<!-- The behavior this PR changes. Not a file list. -->

## Why

<!-- The reason for the change. Link Linear, Slack, designs, or incidents only when known. -->

## How

<!-- Key implementation decisions and tradeoffs. Omit when obvious. -->

## Impact / Risk

<!-- Breaking changes, migrations, deployment concerns, and regression risks. Omit when none. -->

## Testing

<!-- Checks and manual scenarios actually observed. Use "Not run — <reason>" when applicable. -->

## Screenshots / Videos

<!-- Required for user-facing UI changes. Omit when not applicable. -->

###### Closes [<linear-issue>](https://linear.app/illoca-com/issue/<linear-issue>)
```

Include the closing line only when the issue and its exact URL are known and this pull request should close it.

Write for reviewers:

- Explain intent, behavior, decisions, and risk—not a file-by-file diff narration.
- Keep the body concise but sufficient to review safely.
- Use tables only for real comparisons and Mermaid only for useful flows.
- Do not hard-wrap paragraphs. Write each prose paragraph as one line and let GitHub soft-wrap it.

Reference each capture by a path relative to the body file: `![After: empty state](./after.png)` for an image, or `./demo.mp4` alone on its own line for a video, which renders as a player and takes no alt text. `gh` rewrites these references to uploaded assets in step 6. Never hand-write `user-attachments` URLs.

Put each capture in its own collapsed `<details>` block so captures do not take over the body. The `<summary>` is a short caption of what the capture shows. Keep a blank line after `</summary>` and before `</details>`, or GitHub does not render the Markdown inside:

```markdown
<details>
<summary>After: empty state</summary>

![After: empty state](./after.png)

</details>
```

## 6. Create the pull request

Write commit and pull request bodies to files. Pass them with `git commit -F` and `gh pr create --body-file`; never inline a multiline body in a shell command or heredoc.

Create a temporary body file outside the repository so it cannot be committed accidentally. Then run one of:

```sh
gh pr create --base "<base>" --head "<branch>" --title "<title>" --body-file "<body-file>"
```

```sh
gh pr create --draft --base "<base>" --head "<branch>" --title "<title>" --body-file "<body-file>"
```

Use the second form only when `--draft` was requested. Do not use `--fill`; the reviewed title and body are authoritative.

Add `--attach "<file>"` once for every capture the body references (up to 50; requires push access). If the command exits non-zero but prints a URL, the pull request exists with some attachments missing. Do not create it again; attach the missing files with `gh pr edit <number> --attach "<file>"`.

## 7. Verify and report

After creation, query the pull request and verify its URL, title, base branch, head branch, and draft state. When media was attached, confirm the body has one `user-attachments/assets` URL per file, each inside its own `<details>` block, and no remaining local `./` media paths. Remove the temporary body and media files.

Return:

- Pull request URL
- Exact title
- Base ← head
- Draft or ready-for-review state
- Commit and push result
- Verification performed, including any check that could not run
