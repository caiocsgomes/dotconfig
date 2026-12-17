---
description: Review current git changes for bugs, security risks, and missing tests
agent: reviewer
subagent: true
---

Review the current changes (focus: $ARGUMENTS).

Check `git status` and `git diff` (staged, unstaged, or committed changes against the default branch).
Report findings in severity order with exact file and line references:
- Must fix (bugs, regressions, security risks)
- Should fix (edge cases, missing tests, error handling gaps)
- What looks solid (brief bullets)
