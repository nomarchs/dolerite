# The catalog entry holds a real newline, not a literal \n: the card renders the
# body as it arrives, and elides past three lines.
dolerite-notification-send -u critical -g  "$(dolerite-i18n firstRun.keybindingsTitle)" \
  "$(dolerite-i18n firstRun.keybindingsBody)" \
  --exec dolerite-menu-keybindings
