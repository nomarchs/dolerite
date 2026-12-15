-- Essential application bindings.
o.bind("SUPER + RETURN", "Terminal", o.launch_terminal())
o.bind("SUPER + SHIFT + RETURN", "Browser", { dolerite = "browser" })
o.bind("SUPER + SHIFT + F", "File manager", { dolerite = "nautilus" })
o.bind("SUPER + ALT + SHIFT + F", "File manager (cwd)", { dolerite = "nautilus-cwd" })
o.bind("SUPER + SHIFT + B", "Browser", { dolerite = "browser" })
o.bind("SUPER + SHIFT + ALT + B", "Browser (private)", { dolerite = "browser --private" })
o.bind("SUPER + SHIFT + N", "Editor", { dolerite = "editor" })

if o.preinstalled_bindings_enabled() then
  -- Bindings for preinstalled Dolerite applications, TUIs, and web apps.
  o.bind("SUPER + ALT + RETURN", "Tmux", { dolerite = "terminal-tmux" })
  if o.cmd_present("omacalc") then
    o.bind("SUPER + SHIFT + Q", "Calculator", "omacalc")
    o.bind("XF86Calculator", "Calculator", "omacalc")
  end
  o.bind("SUPER + SHIFT + M", "Music", { dolerite = "spotify" })
  if o.cmd_present("cliamp") then
    o.bind("SUPER + SHIFT + ALT + M", "Music TUI", { tui = "cliamp", focus = true })
  end
  if o.cmd_present("lazydocker") then
    o.bind("SUPER + SHIFT + D", "Docker", { tui = "dolerite-launch-docker-tui" })
  end
  o.bind("SUPER + SHIFT + G", "Signal", { dolerite = "signal" })
  if o.cmd_present("obsidian") then
    o.bind("SUPER + SHIFT + O", "Obsidian", { launch = "obsidian", focus = "^obsidian$" })
  end
  if o.cmd_present("omawrite") then
    o.bind("SUPER + SHIFT + W", "Omawrite", { launch = "omawrite" })
  end
  o.bind("SUPER + SHIFT + SLASH", "Passwords", { dolerite = "1password" })

  o.bind("SUPER + SHIFT + A", "ChatGPT", { webapp = "https://chatgpt.com" })
  o.bind("SUPER + SHIFT + ALT + A", "Grok", { webapp = "https://grok.com" })
  o.bind("SUPER + SHIFT + C", "Calendar", { webapp = "https://app.hey.com/calendar/weeks/" })
  o.bind("SUPER + SHIFT + E", "Email", { webapp = "https://app.hey.com" })
  o.bind("SUPER + SHIFT + ALT + E", "New email", { webapp = "https://app.hey.com/messages/new?display=standalone&new_window=true" })
  o.bind("SUPER + SHIFT + Y", "YouTube", { webapp = "https://youtube.com/" })
  o.bind("SUPER + SHIFT + ALT + G", "WhatsApp", { webapp = "https://web.whatsapp.com/", focus = true })
  o.bind( "SUPER + SHIFT + CTRL + G", "Google Messages", { webapp = "https://messages.google.com/web/conversations", focus = true })
  o.bind("SUPER + SHIFT + P", "Google Photos", { webapp = "https://photos.google.com/", focus = true })
  o.bind("SUPER + SHIFT + S", "Google Maps", { webapp = "https://maps.google.com/", focus = true })
  o.bind("SUPER + SHIFT + X", "X", { webapp = "https://x.com/" })
  o.bind("SUPER + SHIFT + ALT + X", "X Post", { webapp = "https://x.com/compose/post" })
end
