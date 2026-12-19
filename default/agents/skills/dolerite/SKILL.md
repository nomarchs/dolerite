---
name: dolerite
description: >
  REQUIRED for end-user customization of Linux desktop, window manager, or system config.
  Use when editing ANY file in ~/.config/, ~/.config/hypr/, ~/.config/dolerite/,
  ~/.config/alacritty/, ~/.config/foot/, ~/.config/kitty/, or ~/.config/ghostty/.
  Triggers: Hyprland, window rules, window behavior, animations, keybindings, monitors, gaps, borders,
  blur, opacity, dolerite-shell, bar, widgets, terminal config, themes, fonts, background,
  night light, idle, lock screen, screenshots, screen recording, reminders, layer rules, workspace
  settings, display config, appearance changes, and user-facing dolerite commands. Excludes Dolerite
  source development through `dolerite dev link` workflows.
---

# Dolerite Skill

Manage [Dolerite](https://github.com/nomarchs/dolerite) Linux systems - a beautiful, fun, agentic Arch Linux distribution with Hyprland.

This skill is for end-user customization on installed systems.
It is not for contributing to Dolerite source code.

## Topic Guides

Deeper instructions for common areas live next to this file. Read the
matching guide before starting:

- [`hyprland.md`](hyprland.md) - keybindings, monitors, window rules, and other Hyprland config
- [`plugins.md`](plugins.md) - the Dolerite shell: bar layout, widgets, plugins, idle behavior
- [`theming.md`](theming.md) - themes, backgrounds, and fonts
- [`hooks.md`](hooks.md) - automation hooks that run on system events
- [`capture.md`](capture.md) - screenshots, screen recordings, OCR text capture, and file sharing
- [`contributing.md`](contributing.md) - reporting Dolerite bugs and submitting fixes upstream

## Critical Safety Rules

For privileged commands, follow the Privilege Escalation rules below: `sudo` when a terminal is available for the password prompt, `pkexec` when it is not. Do not wrap commands that already manage privilege elevation themselves.

**For end-user customization tasks, NEVER modify anything in `/usr/share/dolerite/`** - but READING is safe and encouraged.

This directory is owned by the dolerite package. Any local changes will be
overwritten on the next `dolerite update`.

```
/usr/share/dolerite/     # READ-ONLY - NEVER EDIT (reading is OK)
├── bin/                    # Command source (packaged binaries are on PATH)
├── config/                 # Default config templates
├── themes/                 # Stock themes
├── default/                # System defaults
├── shell/                  # Dolerite shell source and defaults
├── migrations/             # Update migrations
└── install/                # Installation scripts
```

**Reading `/usr/share/dolerite/` is SAFE and useful** - do it freely to:
- Understand how dolerite commands work: `dolerite theme set --help` or `cat $(which dolerite-theme-set)`
- See default configs before customizing: `cat "$DOLERITE_PATH/config/dolerite/shell.json"`
- Check stock theme files to copy for customization
- Reference default hyprland settings: `cat /usr/share/dolerite/default/hypr/*`

**Always use these safe locations instead:**
- `~/.config/` - User configuration (safe to edit)
- `~/.config/dolerite/themes/<custom-name>/` - Custom themes
- `~/.config/dolerite/hooks/` - Custom automation hooks

If the request is to develop Dolerite itself, this skill is out of scope. Follow repository development instructions instead of this skill.

## Privilege Escalation

For an interactive script or command run in a visible terminal, use `sudo` for
privileged work. Dolerite may grant passwordless `sudo` access to particular
commands, and the terminal is the appropriate place to request a password
when one is needed.

Use `pkexec` only when the caller cannot interact with a terminal or cannot
enter a password there, such as a command launched by an agent or a graphical
background process. Do not replace `sudo` with `pkexec` merely because a
command changes system state.

## System Architecture

Dolerite is built on:

| Component | Purpose | Config Location |
|-----------|---------|-----------------|
| **Arch Linux** | Base OS | `/etc/`, `~/.config/` |
| **Hyprland** | Wayland compositor/WM | `~/.config/hypr/` |
| **Dolerite shell** | Status bar + notifications (Quickshell) | `~/.config/dolerite/shell.json` |
| **Launcher/menus** | Quickshell menu | `~/.config/dolerite/extensions/dolerite-menu.jsonc` |
| **Alacritty/Foot/Kitty/Ghostty** | Terminals | `~/.config/<terminal>/` |
| **Dolerite OSD** | On-screen display | Quickshell plugin |

## Command Discovery

Dolerite ships a single `dolerite` CLI that dispatches to all `dolerite-*` binaries via `dolerite <group> <action>`. Always prefer this form — it is self-documenting and stable. The underlying `dolerite-*` binaries still exist on `PATH` and remain safe to read for source.

```bash
# List every documented command and its summary (--all includes hidden commands)
dolerite commands

# Show the commands inside a group
dolerite theme --help
dolerite refresh --help
dolerite restart --help

# Show help for a specific command (does not execute it)
dolerite theme set --help

# Machine-readable listing (binary, route, summary, args, aliases)
dolerite commands --json

# Read a command's source to understand it
cat $(which dolerite-theme-set)
```

### Command Groups

Run `dolerite --help` for the full list. The most common groups:

| Group | Purpose | Example |
|-------|---------|---------|
| `dolerite refresh` | Reset config to defaults (backs up first) | `dolerite refresh shell` |
| `dolerite restart` | Restart a service/app | `dolerite restart shell` |
| `dolerite toggle` | Toggle feature on/off | `dolerite toggle nightlight` |
| `dolerite theme` | Theme management | `dolerite theme set <name>` |
| `dolerite bar` | Bar layout and widgets | `dolerite bar move dolerite.clock --section right` |
| `dolerite plugin` | Manage/clone shell plugins | `dolerite plugin clone dolerite.clock` |
| `dolerite hook` | Install automation hooks | `dolerite hook install theme-set <script>` |
| `dolerite install` | Install optional software / packages | `dolerite install docker dbs` |
| `dolerite launch` | Launch apps | `dolerite launch browser` |
| `dolerite capture` | Screenshots and recordings | `dolerite capture screenshot` |
| `dolerite reminder` | Desktop notification reminders | `dolerite reminder 15 "Pickup Jack"` |
| `dolerite pkg` | Package management | `dolerite pkg add <pkg>` |
| `dolerite setup` | Interactive setup wizards | `dolerite setup security fingerprint` |
| `dolerite update` | System updates | `dolerite update` |

## Configuration Locations

Hyprland config lives in `~/.config/hypr/` — see [`hyprland.md`](hyprland.md).
The Dolerite shell (bar, notifications, plugins, idle) is configured in
`~/.config/dolerite/shell.json` — see [`plugins.md`](plugins.md).

### Terminals

```
~/.config/alacritty/alacritty.toml
~/.config/foot/foot.ini
~/.config/kitty/kitty.conf
~/.config/ghostty/config
```

**Command:** `dolerite restart terminal`

### Other Configs

| App | Location |
|-----|----------|
| btop | `~/.config/btop/btop.conf` |
| fastfetch | `/etc/fastfetch/config.jsonc` default; `~/.config/fastfetch/config.jsonc` user override |
| lazygit (if installed) | `~/.config/lazygit/config.yml` |
| starship | `~/.config/starship.toml` |
| git | `~/.config/git/config` |

## Safe Customization Patterns

### Edit User Config Directly

For simple changes, edit files in `~/.config/`:

```bash
# 1. Read current config
cat ~/.config/hypr/bindings.lua

# 2. Backup before changes
cp ~/.config/hypr/bindings.lua ~/.config/hypr/bindings.lua.bak.$(date +%s)

# 3. Make changes with Edit tool

# 4. Apply changes
# - Hyprland: auto-reloads on save, but MUST validate with `hyprctl reload` and `hyprctl configerrors`
# - Dolerite shell: shell.json and user plugin code under ~/.config/dolerite/plugins/ hot-reload on save
# - Menus/launcher: ~/.config/dolerite/extensions/dolerite-menu.jsonc hot-reloads on save
# - Terminals: apply with `dolerite restart terminal` (reloads running terminals; foot picks changes up in new windows)
```

### Reset to Defaults -- ALWAYS SEEK USER CONFIRMATION BEFORE RUNNING

When customizations go wrong:

```bash
# Reset specific config (creates backup automatically)
dolerite refresh shell
dolerite refresh hyprland

# The refresh command:
# 1. Backs up current config with timestamp
# 2. Copies default from $DOLERITE_PATH/config/
# 3. Restarts the component where the refresh needs it (e.g. `refresh shell`)
```

## System Commands

```bash
dolerite update                  # Full system update
dolerite version                 # Show Dolerite version
dolerite debug --no-sudo --print # Debug info (ALWAYS use these flags)
dolerite system lock             # Lock screen
dolerite system shutdown         # Shutdown
dolerite system reboot           # Reboot
```

**IMPORTANT:** Always run `dolerite debug` with `--no-sudo --print` flags to avoid interactive sudo prompts that will hang the terminal.

## Troubleshooting

```bash
# Get debug information (ALWAYS use these flags to avoid interactive prompts)
dolerite debug --no-sudo --print

# Reset specific config to defaults
dolerite refresh <app>

# Refresh specific config file
# config-file path is relative to ~/.config/
# eg. `dolerite refresh config hypr/hyprland.lua` will refresh ~/.config/hypr/hyprland.lua
dolerite refresh config <config-file>

# Full reinstall of configs (nuclear option)
dolerite reinstall
```

## Decision Framework

When user requests system changes:

1. **Is it a stock dolerite command?** Use it directly
2. **Is it a config edit?** Edit in `~/.config/`, never `/usr/share/dolerite/`
3. **Is it a theme customization?** Follow [`theming.md`](theming.md); create a NEW custom theme directory
4. **Is it automation?** Follow [`hooks.md`](hooks.md); use `dolerite hook install` and the hook `.d` directories
5. **Is it a package install?** Use `dolerite pkg add <pkgs...>` (or `dolerite pkg aur add <pkgs...>` for AUR-only packages)
6. **Is it built-in shell/plugin code?** Follow [`plugins.md`](plugins.md); clone it with `dolerite plugin clone`, never edit the packaged copy
7. **Unsure if command exists?** Run `dolerite commands` (or `dolerite <group> --help` for one group)

### Reminder Requests

When the user asks to set a reminder, use `dolerite reminder <minutes> [message]` directly. Convert natural language durations to minutes and title-case short reminder labels when appropriate.

```bash
dolerite reminder 15 "Pickup Jack"
dolerite reminder 60 "Check laundry"
dolerite reminder show
dolerite reminder clear
```

## Out of Scope

This skill intentionally does not cover Dolerite source development. Do not use this skill for:
- Editing files in `/usr/share/dolerite/` (`bin/`, `config/`, `default/`, `shell/`, `themes/`, `migrations/`, etc.)
- Creating or editing migrations
- Running `dolerite dev ...` commands

## Example Requests

- "Change my theme to catppuccin" -> `dolerite theme set catppuccin`
- "Add a keybinding for Super+E to open file manager" -> Check existing bindings first, then use `o.rebind` to replace one or `o.bind` to add one in `~/.config/hypr/bindings.lua`
- "Configure my external monitor" -> Edit `~/.config/hypr/monitors.lua`
- "Make the window gaps smaller" -> Edit `~/.config/hypr/looknfeel.lua`
- "Turn on night light" -> `dolerite toggle nightlight` (for time-based schedules, edit `~/.config/hypr/hyprsunset.conf` profiles, then `dolerite restart hyprsunset`)
- "Set a reminder to pickup jack in 15 minutes" -> `dolerite reminder 15 "Pickup Jack"`
- "Show my reminders" -> `dolerite reminder show`
- "Clear all reminders" -> `dolerite reminder clear`
- "Customize the catppuccin theme colors" -> Overlay: put an edited `colors.toml` in `~/.config/dolerite/themes/catppuccin/`, then re-apply the theme (see `theming.md`)
- "Run a script every time I change themes" -> Install it with `dolerite hook install theme-set <script>`
- "Change how workspace labels are rendered" -> Clone `dolerite.workspaces`, which switches the bar to `<username>.workspaces`, then edit the clone
- "Lock after ten minutes" -> Set `idle.lock` to `600` in `~/.config/dolerite/shell.json`
- "Reset shell/bar to defaults" -> `dolerite refresh shell`
- "Record my screen" -> `dolerite screenrecord --fullscreen`, then `dolerite screenrecord --stop-recording` (see `capture.md`)
- "Report this bug to Dolerite" -> Gather diagnostics and a capture of the problem, then file it (see `contributing.md`)
