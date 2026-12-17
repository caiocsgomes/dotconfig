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

- Store all plan files in `~/plans/`.
- Create the directory if it does not exist.
- Name new plan files `YYYY-MM-DD-project-topic.html`.
- Generate self-contained HTML that opens locally without a server or external dependencies.
- When updating a plan, edit its existing file.
- Start with the problem, expected outcome, and why the work matters now.
- Define how to verify success.
- Inspect existing code, utilities, and constraints before choosing an approach.
- Record the chosen approach, key assumptions, and unresolved questions.
- Order steps by importance and dependencies.
- Capture unrelated discoveries as follow-up work.
- Include verification steps alongside implementation steps.
- Keep progress, decisions, blockers, and the next action current.
- Keep the Goal and Context sections unchanged during execution unless the user explicitly requests a revision.
- Record new findings and changed assumptions in Progress rather than rewriting the original Goal or Context.
- Finish with a short summary of changes, verification results, and remaining work.
- Keep the plan proportional to the task.

### Standard plan template

- Maintain the shared template at `~/plans/_template.html`.
- Start each new plan from the shared template.
- Embed the template styles in each plan so it remains self-contained.
- Use the same section order for every plan:
  1. Overview: title, status, last updated, and next action.
  2. Goal: problem, priority, expected outcome, and success criteria.
  3. Context: findings, constraints, and relevant links.
  4. Approach: chosen solution, assumptions, and unresolved questions.
  5. Steps: ordered tasks, dependencies, status, and verification.
  6. Progress: decisions, blockers, and dated updates.
  7. Follow-up: related work outside the current scope.
  8. Completion: changes, verification results, and remaining work.
- Keep every section present. Write “None” or “Not yet available” where needed.
- Use these task statuses: Not started, In progress, Blocked, and Done.
- Use a single-column layout with a maximum width of 960 pixels.
- Use a warm cream background, serif headings, muted terracotta accents, generous spacing, and subtle borders.
- Use local system fonts and accessible contrast.
- Show status with text labels. Do not rely on color alone.
- Include navigation links to each section.
- Put supporting details in expandable sections.
- Keep the overview and next action visible without expanding anything.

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
