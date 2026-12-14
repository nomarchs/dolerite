# Dolerite CLI

Dolerite is usually controlled through the hotkeys and the Dolerite menu (`Super + Space`). But you can also control it through the `dolerite` CLI. This is particularly helpful when you're having an AI agent work with you on customization or configuration.

The CLI has access to all the internal tooling that is used both via the menu and otherwise. You can see everything that's available by running `dolerite` in the terminal.

It looks something like this:

```
~ ❯ dolerite
Dolerite command center

Usage:
  dolerite <command> [args...]
  dolerite commands [--all] [--json] [--check]
  dolerite <group> --help
  dolerite <group> <command> --help

Common commands:
  dolerite update              Update Dolerite and system packages
  dolerite theme list          List available themes
  dolerite theme set <name>    Apply a theme
  dolerite font list           List available fonts
  dolerite screenshot          Take a screenshot
  dolerite debug               Print debugging information

Groups:
  agent          AI coding agents, their usage, and subscription accounts
  audio          Audio input and output controls
  bar            Dolerite shell bar layout and settings
  battery        Battery status helpers
  bluetooth      Bluetooth device controls
  branch         Dolerite git branch management
  branding       About and screensaver branding
  brightness     Display and keyboard brightness
  capture        Screenshots and screen recording
  channel        Dolerite release channel management
  clipboard      Clipboard helpers
  cmd            Command and shortcut helpers
  config         System configuration helpers
  debug          Diagnostics and support logs
  ...
```

And you can dive deeper on every group:

```
~ ❯ dolerite capture
Capture commands — Screenshots and screen recording:
  dolerite capture qr                                                                                                                                                                                                       Decode a QR code from a screenshot region
  dolerite capture screenrecording [--fullscreen] [--with-desktop-audio] [--with-microphone-audio] [--with-webcam] [--webcam-device=<device>] [--webcam-size=<small|medium|large>] [--resolution=<size>] [--stop-recording]  Start or stop screen recording
  dolerite capture screenrecording with webcam                                                                                                                                                                              Pick a webcam and start a screen recording with it
  dolerite capture screenshot [smart|region|windows|fullscreen|scroll] [copy|save]                                                                                                                                          Take a screenshot
  dolerite capture text                                                                                                                                                                                                     Extract text from a screenshot region with OCR
  dolerite capture webcam resize <smaller|larger|reset|small|medium|large>                                                                                                                                                  Resize the active webcam recording overlay
```

Every command takes `--help` too, whether you ask a whole group (`dolerite capture --help`) or a single command (`dolerite capture screenshot --help`).

### Opening the menu from the terminal

The Dolerite menu is scriptable as well, which is handy for your own keybindings. `dolerite menu` opens it at the root, and you can jump straight to any point in the tree by naming it: `dolerite menu summon appearance.theme` goes right to the theme picker, `dolerite menu toggle system` opens the system menu and closes it again if it's already up, and `dolerite menu close` puts it away.
