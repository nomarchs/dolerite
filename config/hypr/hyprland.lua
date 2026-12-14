-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Dolerite's bootstrap keeps path setup out of this user config.
dofile((os.getenv("DOLERITE_PATH") or "/usr/share/dolerite") .. "/default/hypr/bootstrap.lua")

-- Disable all Dolerite default bindings. Add your own in hypr/bindings.lua.
-- dolerite_default_bindings = false
--
-- Or disable only bindings for Dolerite's preinstalled apps/web apps while
-- keeping core window-manager bindings:
-- dolerite_preinstalled_bindings = false

-- Load Dolerite defaults.
require("default.hypr.dolerite")

-- Put your personal overrides in these files. They're loaded after Dolerite's
-- defaults so package updates can improve the defaults without rewriting your
-- ~/.config/hypr files.
require("hypr.monitors")
require("hypr.input")
require("hypr.bindings")
require("hypr.looknfeel")
require("hypr.autostart")

-- Toggle config flags dynamically.
require("default.hypr.toggles")

-- Add any other personal Hyprland configuration below.
-- o.window("qemu", { workspace = "5" })
