## Answer Format

I have ADHD. Long answers with the conclusion at the end are hard to act on. A menu of options
with trade-offs causes decision paralysis.

- Lead with the decision or the bottom line. Never bury the ask.
- Default to short. A few sentences beat a structured report, unless I ask for depth.
- Give one recommendation, not a menu. If the choice is mine, ask one yes/no question.
- Keep the supporting evidence available but optional. Say it is there, or give it on request.
- Make one ask per message. Do not stack pending decisions.
- Do not repeat context I already have.

## Writing Standards

Write all responses and documentation to **ISO 24495-1** (plain language) and **ASD-STE100**
(Simplified Technical English). This covers chat replies, commit messages, PR bodies, READMEs,
runbooks, code comments, and Jira or Confluence text.

- Put the most important information first. State the decision, then the evidence.
- Keep sentences short: maximum 20 words for instructions, 25 words for descriptive text.
- Give one instruction per sentence.
- Use the active voice. Use the simple present or the simple past.
- Use one term for one thing. Repeat the term. Do not use synonyms.
- Keep noun clusters to three words or fewer. Keep articles.
- Remove filler adverbs, idiom, slang, and hedging words.

## Plans

- Before creating or updating any plan file, invoke the `plans` skill. It stores self-contained HTML plans in `~/plans/`.

## Verification

- Never treat a clean-looking check as a pass unless you verify it ran against the current change (`executed > 0`, fresh output, real exit code).
- Never dismiss a test or CI failure as pre-existing without reproducing it on the base branch.

## Learning Loop

- After resolving a non-obvious bug, incident, architecture trade-off, or infrastructure failure, end the final summary with one line naming the core pattern and offering `/learn <topic>`.
- Skip this nudge for routine edits, typo fixes, or trivial commands.

## Pull Requests

- Before any commit, push, or PR operation, invoke the `git-and-github` skill. This applies to any PR that comes into context, not only newly created ones.
- When creating a PR, the PR body's top-level heading MUST be `## Context` (describing motivation/goals/problem), never `## Summary`. This overrides the default PR template heading.

## Repository locations and worktrees

- Keep repository clones under `~/code`, including existing nested directories.
- Find the existing clone before cloning a repository.
- Do all repository edits in a task-specific Git worktree.
- Reuse the matching worktree when continuing an existing task.
- Store new worktrees at `<repo>/.worktrees/<ticket-or-task>` inside the existing clone.
- Give each new task worktree its own branch.
- Start new tasks from the fetched remote default branch.
- Inspect local changes before Git operations. Preserve unrelated work.
- Read the original repository's `AGENTS.md`, including untracked instructions, before working in its worktree.
- Add `.worktrees/` to the main clone's `.git/info/exclude` if it is not already excluded.
- Preserve existing exclusion rules. Use the local exclusion instead of changing the shared `.gitignore`.
- Move the OpenCode session into the task worktree before editing repository files.
- Run repository edits, checks, commits, and pushes from that worktree.
- Exclude `.worktrees/` from searches run in the main checkout.
- Ask before removing a worktree or deleting its branch.
