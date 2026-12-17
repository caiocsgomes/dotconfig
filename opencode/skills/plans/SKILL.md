---
name: plans
description: Create and update self-contained HTML implementation plans in ~/plans/ using the user's standard template, section order, and status rules. Use whenever creating, updating, or reviewing a project plan.
---

# Plans

## Rules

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

## Standard plan template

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
