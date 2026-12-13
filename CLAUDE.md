# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Repo Is

A personal dotfiles/profile repo for macOS + zsh. It contains shell configuration, CLI utilities, editor configs (Neovim/LazyVim, Warp, Lazygit), and Claude Code configuration (agents, commands, settings, plugins). It is sourced from `~/meza-profile-zsh` and sets `CLAUDE_CONFIG_DIR` to `~/meza-profile-zsh/claude`.

## Key Paths

- `.zsh-profile` - Main shell profile (aliases, functions, PATH). Sourced via `source ~/meza-profile-zsh/.zsh-profile`.
- `.local-profile` - Machine-local secrets and env vars (gitignored). Sourced at the end of `.zsh-profile`.
- `bin/` - Executable scripts added to PATH.
- `agents/` - **Canonical harness-agnostic agent config.** `skills/`, `commands/`, `agents/` live here as the single source of truth, consumed by each harness via relative symlinks (`claude/skills -> ../agents/skills`, `opencode/skills -> ../agents/skills`, etc.). Edit files here, not under `claude/` or `opencode/`.
- `claude/` - Claude Code config dir. Symlinked to `~/.claude`. `claude/agents`, `claude/commands`, `claude/skills` are relative symlinks into `agents/`; `claude/settings.json` is tracked; everything else is gitignored local state.
- `nvim/` - LazyVim-based Neovim config. Symlinked to `~/.config/nvim`.
- `opencode/` - OpenCode AI agent config. Symlinked to `~/.config/opencode`. `opencode/agents`, `opencode/commands`, `opencode/skills` are relative symlinks into `agents/`.
- `opencode-home.json` - OpenCode restrictive permissions for home dir. Symlinked to `~/opencode.json`.
- `lazygit/config.yml` - Lazygit config (referenced by `LG_CONFIG_FILE` env var). Includes a `<C-a>` custom command that runs `ai_commit_generator`.
- `warp/` - Warp terminal keybindings and themes.
- `glow/theme.json` - Glow markdown renderer theme.

## CLI Utilities (bin/)

- `cmux-dispatch-claude` - Launches Claude Code sessions in new cmux tabs. Supports single prompt, file input (`-f`), batch mode (`-b <dir>`), custom working dir (`-d`), and tab naming (`-n`).
- `new-worktree` - Python script to create git worktrees at `~/Worktrees/{repo}-{branch}-{name}`. Auto-copies `.env*`, `.nvmrc`, `.npmrc` into the new worktree and runs `nvm use && npm i`. Shell wrapper `nwt` calls this and `cd`s into the result.
- `ai_commit_generator` - Python script that generates commit messages via Gemini API from staged diffs, copies to clipboard, and shows macOS notification. Integrated into Lazygit via `<C-a>`.
- `compress_to_webp` - Batch image converter using ffmpeg. Usage: `compress_to_webp -i <dir> [-o <dir>] [-w <width>] [-q <quality>]`.
- `setup-profile` - Idempotent setup script. Creates symlinks for nvim, opencode, and opencode-home configs.

## Agent Configuration (harness-agnostic)

Custom agents, commands, and skills are defined **once** in `agents/` and shared by Claude Code and opencode via symlinks. The same files work in both harnesses:

- **Agents** (`agents/agents/`): `atomic-design-architect`, `e2e-testing-expert`, `spec-maintainer`, `testing-expert`, `typescript-expert`, `worker`. Frontmatter is dual-compatible — `mode: subagent` (opencode; ignored by Claude), no `model:` (each harness uses its default), `color:` uses opencode's enum (`warning|success|info|accent|...`).
- **Commands** (`agents/commands/`): `/cmux-dispatch`, `/parallel-orchestrator`, `/parallel-worker <name>`, `/what`.
- **Skills** (`agents/skills/`): `changes`, `commit`, `recap`, `summary`, `tldr`, `i-have-adhd`.

To add a new one, drop it in `agents/{agents,commands,skills}/` — both harnesses pick it up on next session. No per-harness copies.

## Claude Code Configuration

### Plugins (settings.json)
Enabled: `superpowers`, `typescript-lsp`, `code-simplifier`, `playwright`, `frontend-design`.

### Hooks
- **Stop hook**: Sends macOS notification via `terminal-notifier` when Claude finishes.

## Shell Aliases & Functions

Key aliases defined in `.zsh-profile`:
- `zshrc` / `zshrco` / `zshrc-go` / `zshrc-local` - Edit/navigate profile files
- `refresh` - Re-source `.zsh-profile`
- `save` - Quick `git add . && commit "checkpoint" && push`
- `nwt <name>` - Create and cd into a new git worktree
- `lg` - Lazygit
- `gpsoc` - Push current branch to origin
- Docker Compose: `dc-rs`, `dc-rsd`, `dc-dw`, `dc-up`, `dc-upd`, `dc-it <container>`

## Working With This Repo

- After editing `.zsh-profile`, run `refresh` (or `source ~/meza-profile-zsh/.zsh-profile`) to apply changes.
- Scripts in `bin/` must be executable (`chmod +x`).
- Never commit `.local-profile` - it contains secrets and is gitignored.
- The `claude/` directory is mostly gitignored except `settings.json`, `agents/`, and `commands/`.
