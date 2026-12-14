# Setup user theme folder and seed the default only when no theme exists yet.
mkdir -p ~/.config/dolerite/themes

if [[ ! -s $HOME/.local/state/dolerite/current/theme.name ]]; then
  # iso-chroot and provision-owner both run without a live session to notify.
  if [[ ${DOLERITE_SETUP_CONTEXT:-runtime} != "runtime" ]]; then
    DOLERITE_THEME_HEADLESS=1 dolerite-theme-set "Tokyo Night"
    rm -f ~/.config/chromium/SingletonLock # otherwise archiso owns the Chromium singleton
  else
    dolerite-theme-set "Tokyo Night"
  fi
fi
dolerite-theme-set-pi --activate
dolerite-theme-set-fcitx5 --activate

mkdir -p ~/.config/btop/themes
ln -snf "$HOME/.local/state/dolerite/current/theme/btop.theme" ~/.config/btop/themes/current.theme
