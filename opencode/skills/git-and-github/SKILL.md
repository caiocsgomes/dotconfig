---
name: git-and-github
description: Git operations and GitHub workflows. Use when creating commits, pull requests, working with branches, checking CI status, reviewing a PR, or watching a PR for new comments and automated reviews (Copilot).
---

# Git and GitHub Workflow

## Git Push Policy

**IMPORTANT**: Always ask for user permission before pushing commits to GitHub. Do not push automatically after committing changes.

## Pull Request Creation

**IMPORTANT**: Always create pull requests as **drafts** using `gh pr create --draft`. Do not create PRs as ready for review unless explicitly asked.

**IMPORTANT**: Always open the PR in Chrome immediately after creating it. `gh pr create` prints the PR URL — pass it to Chrome explicitly rather than relying on the default browser:

```bash
open -a "Google Chrome" "$(gh pr view --json url --jq .url)"
```

Apply any repository-specific review trigger comments defined in project instructions.

**PR Title Requirements**:

- PR titles must be at least 75 characters long
- Use descriptive titles that explain the change, not just "Fix bug" or "Update code"
- Include context about what was changed and why

**Never use unchecked checkboxes** (`- [ ]`) in PR descriptions — GitHub bots commonly flag PRs with unchecked boxes as having issues.
Use plain bullet points or checked boxes only.

**PR Description Template**

The description should use following template.

```
## Context

What is the motivation and what are the goals of this PR?
What problem are we fixing or what features are we adding?

### Changes

What changes and how did we do.

### Info / Documentation

What does a user of this project need to know.

E.g. when it is a library, what changes should users of this library new version need to do?

```

## Non-CI Checks to Always Ignore

The following GitHub status checks are **not CI checks** and should be ignored when determining CI pass/fail:

- Any check with conclusion `skipping` or `SKIPPED`
- Any repository-specific non-CI checks listed in project instructions

These checks may show as `fail` or `pending` but do **not** indicate a CI problem. Never wait for them, never treat them as failures.

---

## PR Comment Watch

_Applies to **any** PR that comes into context — one just created, one resumed from an earlier session, or someone else's PR being reviewed. Not limited to the PR creation workflow._

**IMPORTANT**: Whenever work touches a specific PR, keep watching that PR for new comments for the rest of the session. Do not rely on remembering to re-check — a skill cannot run on a timer, so the polling must live in a background process.

### Step 1 — Sweep what is already there

Report unresolved review threads before starting the watcher. REST does not expose thread resolution state, so use GraphQL — otherwise already-resolved comments get raised again:

```bash
gh api graphql -f query='
query($owner:String!, $repo:String!, $pr:Int!) {
  repository(owner:$owner, name:$repo) {
    pullRequest(number:$pr) {
      reviewThreads(first:100) {
        nodes {
          isResolved
          isOutdated
          comments(first:10) { nodes { author { login } path line body url } }
        }
      }
    }
  }
}' -F owner=OWNER -F repo=REPO -F pr=NUMBER \
  --jq '.data.repository.pullRequest.reviewThreads.nodes[] | select(.isResolved == false)'
```

Also check conversation-level comments (`gh api repos/OWNER/REPO/issues/NUMBER/comments`) and review summaries (`gh api repos/OWNER/REPO/pulls/NUMBER/reviews`), where Copilot's overview lands.

### Step 2 — Launch the watcher in the background

```bash
~/.config/opencode/skills/git-and-github/scripts/pr-comment-watch.sh OWNER/REPO NUMBER --reset
```

- Run it in the background using the shell tool's background option. It polls every 30s and **exits the moment an unseen comment appears** — that exit is what surfaces the comment mid-session.
- Always pass `--reset` on launch so the baseline is "everything as of now"; step 1 already covered the backlog.
- It self-terminates after 2 hours (`PR_WATCH_MAX_SECONDS` overrides), or immediately when the PR merges or closes.
- Comments authored by the current `gh` user are recorded as seen but never reported, so replies posted on the user's behalf do not wake it.
- Watching several PRs at once is fine — one watcher per PR, state is keyed per repo+number.

### Step 3 — When the watcher reports (`PR_WATCH_NEW`)

**Report, then ask. Do not act unilaterally.**

- Summarize each new comment: author, file + line, and what is being asked.
- Propose a concrete fix (or a reason no change is needed) for each.
- **Wait for explicit approval** before editing files, pushing, or replying on GitHub. The watcher may fire while mid-task on something unrelated — surface it, do not derail into fixing it.
- Once approved, apply fixes, reply to every comment as described in "Replying to review comments" below, push the fixes, run any repository-specific review trigger from project instructions, and wait for new reviews via the watcher.

### Step 4 — Relaunch

Relaunch the watcher immediately after reporting — before fixes are discussed or approved — so comments arriving during that conversation are not missed. Use `--reset` again.

Stop watching when: the PR merges or closes, the user says to stop, or the session ends.

### Replying to review comments

**IMPORTANT**: Every review comment gets an explicit reply — never fix silently.

```bash
gh api repos/OWNER/REPO/pulls/NUMBER/comments/COMMENT_ID/replies -X POST -f body="Fixed in abc123."
```

For a comment where no change is warranted, reply with the reasoning instead. Resolve the thread only when the user asks.

---

## PR Creation Automated Workflow

_Only relevant when creating a PR. Skip this section for other git operations._

**Important!** When asked to create a PR, ask permission to run the following automated workflow.

### Step 1 — Create a draft PR

```bash
gh pr create --draft --title "..." --body "..."
open -a "Google Chrome" "$(gh pr view --json url --jq .url)"
```

Run any repository-specific review trigger command listed in project instructions.

Use the repo's PR template if one exists (check `.github/PULL_REQUEST_TEMPLATE.md`). Otherwise use the PR body template from the "Pull Request Creation" section above — the top-level heading **must** be `## Context`, never `## Summary`.

### Step 2 — Wait for CI to pass

- **Never use `gh pr checks --watch`** — it hangs forever on non-CI checks that require human action
- Instead, poll with `gh pr checks` (no `--watch`) in a loop, sleeping 20 seconds between checks
- Run the polling loop in the background so it does not block the conversation
- Consider CI done when all actual CI jobs (builds, tests, smoke tests) have passed or failed — ignore non-CI checks (see list above)
- Fix any issues that come up and push fixes
- If CI doesn't complete within 10 minutes, stop and notify the user for manual intervention

### Step 3 — Update agent configuration (separate PR)

- Update agent configuration with new gathered knowledge about working on the project.
- Update agent configuration with changes coming from this PR.

By agent configuration I mean things like `AGENTS.md`, `CLAUDE.md`, skills, hooks, memory files, and custom agents.
Both project specific and user level.

**IMPORTANT**: Agent configuration changes must be pushed as a **separate PR**, not included in the feature PR:

1. Create a new branch from the default branch (e.g., `update-agent-config-<topic>`)
2. Commit only the agent configuration file changes to that branch
3. Push the branch and create a separate draft PR for it
4. Continue the feature PR workflow from Step 4 onward on the original feature branch

If there are no agent configuration changes to make, skip this step.

### Step 4 — Update PR Description and Title (pre-ready)

- Reflect all changes so far (CI fixes, memory updates, etc.) — this is what reviewers see when the PR goes Ready.

### Step 5 — Move PR to "Ready for Review"

```bash
gh pr ready
```

### Step 6 — Run code review agents (while waiting for Copilot)

Run any configured code review subagents or skills listed in project instructions (or available in the active agent harness) in parallel.

After they complete, **print a concise context** for the user containing:

- Overall verdict (approve/changes needed)
- Actionable findings (must fix / should fix) with file + line references
- What looked good (brief bullet points)

Address actionable findings: make fixes or explain why no change is needed.
Push any fixes and wait for CI to pass again.

### Step 7 — Handle automated reviews (GATE — must complete before proceeding)

- After `gh pr ready` (step 5), automated reviewers like Copilot need time to run. Launch the watcher from "PR Comment Watch" step 2 and **treat 5 minutes as the gate deadline** — this step must not block the workflow indefinitely.
- If no automated reviews appear within 5 minutes, note this and proceed. **Leave the watcher running** — it lives for 2 hours, so a late Copilot review still surfaces after the workflow has moved on.
- Within this approved automated workflow, addressing arriving comments directly (fix, reply, push) is sanctioned — no need to ask first, unlike the default report-then-ask behaviour of the watcher outside this workflow.
- **IMPORTANT**: Reply to EVERY review comment on GitHub using `gh api repos/OWNER/REPO/pulls/PR/comments/COMMENT_ID/replies -X POST -f body="..."`. Do NOT just make fixes silently — each comment must get an explicit reply (e.g. "Fixed in abc123." or an explanation of why no change is needed). This is a mandatory step, not optional.
- Push any fixes and wait for CI to pass again

### Step 8 — Retrigger automated reviews (ONE retry only)

- If fixes were pushed in steps 6 or 7, run any repository-specific review trigger from project instructions, retrigger Copilot review, and relaunch the watcher (`--reset`) to wait for the new round of reviews
- Address any new comments from the retriggered review
- Loop back through steps 3-7 exactly **once** (to pick up memory updates and re-validate)
- Do NOT loop again — leave any remaining issues for human reviewers. The watcher keeps running regardless, so anything arriving later still gets surfaced; from that point on it follows the default report-then-ask behaviour.

### Step 9 — Update PR Description and Title (post-review)

- Reflect changes made from code review feedback; note any substantial review-driven changes.

### Step 10 — Enable auto-merge

```bash
gh pr merge --auto --squash
```

### Step 11 — Request human reviews

- **PREREQUISITE**: Steps 6-8 must be complete — all automated review comments (Copilot, code review agents) must be addressed before requesting human reviews. Do NOT skip ahead to this step.
- Follow the repository's review request workflow (for example, any comment trigger listed in project instructions or `gh pr edit --add-reviewer`).
- **IMPORTANT**: Never request reviews when any CI checks are failing
- **IMPORTANT**: Ask explicit permission before requesting human reviews, except when it is a small trivial change. I need to approve/disapprove the request of reviews, so we do not bother people before everything is ready.
