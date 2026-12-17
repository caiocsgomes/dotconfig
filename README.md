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

Shared configuration for OpenCode, Claude Code, and Codex lives in this repository.

- `agents/AGENTS.md`: Global instructions loaded by all three tools.
- `agents/skills/`: Personal skills in the `SKILL.md` standard format.
- `agents/sync.sh`: Links `AGENTS.md` and skills into each tool's default path.
- `opencode/`: Personal OpenCode config (`opencode.json`, `cli.json`, and TUI plugins).

Private work files stay outside this repository under `~/code/`:
- `~/code/AGENTS.md`: Work-specific instructions (`~/code/CLAUDE.md` symlinks to it).
- `~/code/work-skills/`: Private work skills (linked automatically by `sync.sh` when present).
- `~/code/opencode.json`: Work providers, plugins, and MCP servers for OpenCode.

### Setup

Run the sync script on a new machine, or after you add or remove a skill folder:

```bash
~/.config/agents/sync.sh
```

Edits to `AGENTS.md` or existing `SKILL.md` files apply immediately through the symlinks. Auth credentials stay in each tool's default location and out of git.

## Sources

- https://neovim.io/doc/user/lua-guide.html#lua-guide


## Troubleshooting

:checkhealth
:messages

## Todo

- Fix python dap
- Add todo plugin
