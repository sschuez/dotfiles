# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is a comprehensive macOS dotfiles repository focused on modern bash configuration with theme management. The setup prioritizes speed, modularity, and unified theming across terminal applications.

## Installation & Setup

Primary setup command:
```bash
~/code/dotfiles/install_sschuez.sh
```

This installs modern bash, creates symlinks, backs up existing configs, and installs essential tools via Homebrew.

## Core Architecture

### Configuration Structure
- **bashrc**: Main entry point that sources all modular components
- **bash/**: Modular bash configuration split into logical files:
  - `aliases`: All command shortcuts and custom functions
  - `envs`: Environment variables and PATH configuration
  - `functions`: Utility functions (compression, media transcoding)
  - `prompt`: Prompt customization
  - `shell`: Shell settings, completion, history
  - `init`: Initialization scripts and tool setup
  - `inputrc`: Readline configuration

### Theme Management System
Unified theming across applications with per-theme folder structure (inspired by omarchy):
- **themes/**: Each theme has its own folder containing all assets:
  ```
  themes/
  ├── rose-pine/
  │   ├── alacritty.toml    # Alacritty theme colors
  │   ├── ghostty.conf      # Ghostty theme colors
  │   ├── tmux.conf         # tmux statusline theme
  │   ├── neovim.lua        # Neovim colorscheme plugin spec
  │   ├── wallpaper.png     # Desktop wallpaper (.jpg or .png)
  │   └── light.mode        # Empty file (presence = light theme)
  └── ...
  ```
- **scripts/apply_theme.sh**: Master theme switcher using gum for selection
- Automatically switches system dark/light mode based on `light.mode` file presence
- Updates tmux, Alacritty, Ghostty, Neovim, Claude Code, and wallpaper simultaneously
- **scripts/apply_claude_theme.sh**: Generates the Claude Code theme `~/.claude/themes/dotfiles.json` from the theme's `ghostty.conf` palette; running Claude Code sessions reload it live. Select it once with `"theme": "custom:dotfiles"` in `~/.claude/settings.json`
- **codex/dotfiles.tmTheme**: Static Codex CLI theme, linked into `~/.codex/themes` by the install script; select `dotfiles` once via `/theme`. It names terminal palette colors (bat's ANSI encoding, read by Codex 0.167.0), so the switcher needs no Codex step and running sessions recolor live. The `codex` alias in `bash/aliases` sets `FORCE_COLOR=1`, so Codex draws its UI/diffs with palette colors only and light/dark switches recolor live too; `[shell_environment_policy.filters] FORCE_COLOR = "exclude"` in `~/.codex/config.toml` keeps it out of child commands
- **scripts/set_wallpaper_everywhere.py**: Sets the wallpaper on every display and Space stored in macOS's wallpaper store (`~/Library/Application Support/com.apple.wallpaper/Store/Index.plist`), so monitors connected later show it too, then restarts `WallpaperAgent`. Falls back to `osascript` (connected displays only) if the store format changes

### Application Configurations
- **alacritty/**: Terminal emulator config with modular theme/font includes
- **tmux/**: Terminal multiplexer with theme sourcing
- **aerospace/**: Tiling window manager configuration
- **api_keys**: Secure storage for API tokens (preserved during installs)

## Common Commands

### Theme & Appearance
```bash
theme       # or 'th' - Interactive theme selector
font        # or 'ft' - Font family selector  
fontsize    # or 'fs' - Font size selector
fs+         # Increment font size
fs-         # Decrement font size
td          # Toggle system dark mode
```

### Development Workflow
```bash
# Git shortcuts
gacp "msg"  # Add all, commit with message, push
gac "msg"   # Add all, commit with message
gcm "msg"   # Git commit with message

# Docker development
dcu         # Docker compose up with logs
dcb         # Docker compose build
dcr         # Docker compose run app
dce         # Docker compose exec app

# Kamal deployment
kl          # Kamal app logs -f
kd          # Kamal deploy
krd         # Kamal redeploy
```

### Navigation & Tools
```bash
# Enhanced directory navigation (uses zoxide)
cd          # Smart cd with zoxide integration
proj        # ~/code/projects
sub         # ~/code/submissio/submissio with nvim
dot         # ~/code/dotfiles with nvim

# File operations
ls          # eza with icons and git status
lt          # Tree view (level 2)
ff          # fzf with bat preview
```

### Homebrew Management
```bash
bri <pkg>   # Install package and update brew lists
bric <pkg>  # Install cask and update brew lists
```

Scripts automatically maintain `brew-formulas.txt` and `brew-casks.txt` for reproducible installs.

## Development Patterns

### Worktrees
`scripts/wt` (alias `wt`) creates and removes git worktrees with their own
ports, Docker project and databases: `wt new <name>`, `wt rm <name>`, `wt ls`.
Claude Code's `WorktreeCreate` / `WorktreeRemove` hooks
(`scripts/worktree-create-hook.sh`, `scripts/worktree-cleanup-hook.sh`) call
`wt hook create|remove`. `scripts/wt` is a copy of
omarchy-dotfiles/bin/.local/bin/wt: change it there and copy it here. See the
README's Worktrees section.

### Claude Code mods
`claude-mods/` is a plugin marketplace (`context-bar`: `/context-bar` or `/cb`),
installed by `install_sschuez.sh` and read in place by Claude Code. It is a copy
of omarchy-dotfiles/claude-mods: change it there and copy it here. See the
README's Claude Code mods section.

### Theme Development
When adding new themes:
1. Create a new folder in `themes/<theme-name>/`
2. Add theme files:
   - `alacritty.toml` - Alacritty color configuration
   - `ghostty.conf` - Ghostty color configuration
   - `tmux.conf` - tmux statusline colors
   - `neovim.lua` - Neovim colorscheme plugin spec
   - `wallpaper.jpg` or `wallpaper.png` - Desktop wallpaper
3. For light themes: create an empty `light.mode` file in the theme folder
4. Add theme name to `THEME_NAMES` array in `scripts/apply_theme.sh`

### Configuration Backup
The install script automatically creates timestamped backups in `backup/YYYYMMDD_HHMMSS/` before making changes.

## Tool Dependencies

Essential tools installed by setup:
- **eza**: Modern ls replacement with icons
- **bat**: Syntax-highlighted cat
- **fzf**: Fuzzy finder
- **ripgrep**: Fast grep alternative  
- **zoxide**: Smart cd command
- **gum**: Interactive UI components for scripts
- **tmux**: Terminal multiplexer
- **neovim**: Text editor
- **aerospace**: Tiling window manager

## Version Management

The bash configuration supports:
- **mise**: Primary tool (unified version manager)
- **Fallbacks**: nvm, pyenv, rbenv for compatibility
- Automatic detection and PATH setup in `bash/envs`
