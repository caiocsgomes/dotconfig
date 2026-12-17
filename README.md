# ~/.config folder

My developer environment configuration and my notes

## Dependencies and notes

- Wezterm as terminal emulator
- oh-my-zsh
- Nerdfonts
- Gruvbox darker for terminal and gruvbox for nvim
- Zsh plugins -> plugins=(git zsh-autosuggestions zsh-syntax-highlighting)
- Telescope -> install ripgrep

## Scripts

```bash
## ~/.zshrc --> Add this to ~/.zshrc to make the file in this config the main configuration
if [ -r ~/.config/.zshrc ]; then
    source ~/.config/.zshrc
fi
```

## AI Agent Harness

Personal OpenCode configuration lives directly under `opencode/` with no symlink script required.

- `opencode/AGENTS.md`: Global instructions loaded in every OpenCode session.
- `opencode/opencode.json`: Global plugins, worktree directory (`.worktrees`), and git safety permissions.
- `opencode/cli.json`: Terminal UI preferences and TUI plugins.
- `opencode/skills/`: Personal skills in the standard `SKILL.md` format.
- `opencode/commands/`: Reusable slash commands (`/learn`, `/review`).
- `opencode/agents/`: Custom subagents (`reviewer`).

Private work files stay outside this repository under `~/code/` and load automatically only inside `~/code/`:

- `~/code/AGENTS.md`: Work-specific instructions.
- `~/code/opencode.json`: Work providers, plugins, MCP servers, `/digest` command, and `"skills": ["~/code/work-skills"]`.
- `~/code/work-skills/`: Private work skills.

Auth credentials stay in OpenCode's default data directory (`~/.local/share/opencode/`) and out of git.

## Sources

- https://neovim.io/doc/user/lua-guide.html#lua-guide


## Troubleshooting

:checkhealth
:messages

## Todo

- Fix python dap
- Add todo plugin
