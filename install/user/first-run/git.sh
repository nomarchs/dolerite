# An upgrade, or a run of dolerite-setup-git, can have set the identity already.
if [[ -z $(git config --global user.name) || -z $(git config --global user.email) ]]; then
  dolerite-notification-send -u critical -g  "$(dolerite-i18n firstRun.gitTitle)" "$(dolerite-i18n firstRun.gitBody)" \
    --exec dolerite-launch-floating-terminal-with-presentation dolerite-setup-git
fi
