# Updates

Dolerite and your packages are kept up to date via _Update > Dolerite_ in the Dolerite menu (`Super + Space`).

Dolerite itself is installed as regular pacman packages from the [Dolerite Package Repository](https://github.com/nomarchs/dolerite-pkgs), so an update installs [the latest Dolerite release](https://github.com/nomarchs/dolerite/releases), runs any pending migrations to get your system in sync with the latest, and updates all system packages from Arch Linux's mirrors and the [AUR](https://aur.archlinux.org/) (if you have installed any AUR packages).

When new releases are made, a circle arrow icon will appear to the right of your clock. Click it and the update process will start.

![update-available](images/update-available.webp)

### Channels

There are two channels. On stable, the default, Dolerite's own packages come from the `[dolerite]` repository, and everything else straight from Arch Linux's mirrors, rolling, the same as on any Arch system. Arch's repositories come first, so a package Arch ships is always Arch's build. You get Arch updates as soon as they're available, so read what an update wants to change before you confirm it, and keep snapshots enabled so you can boot back into the state before an update if something breaks.

The dev channel links Dolerite directly to a git checkout of [the source code](https://github.com/nomarchs/dolerite) in `~/dolerite`, and updates pull that checkout. It uses the same repositories as stable and keeps the Dolerite packages installed. You should only use this channel if you're an experienced Linux user, working directly on Dolerite, and willing to tolerate breakage.

You can switch between the two using _Update > Channel_ from the Dolerite menu (or `dolerite-channel-set` in the terminal).

### Switching kernels

Dolerite boots Arch's stock `linux` kernel, but you can keep others installed next to it, like `linux-lts` or an experimental build you're testing. When there's more than one, _Update > Kernel_ in the Dolerite menu lists them with a check next to the one that boots by default. Pick another, enter your password once, and it'll boot after the next restart. The other kernels stay in the boot menu, so you can still pick one by hand if the new default gives you trouble. In the terminal, it's `dolerite-kernel` to see the current default, `dolerite-kernel list` for what's installed, and `dolerite-kernel set <kernel>` to switch.

### Firmware updates

Your packages aren't the only thing that goes stale. Many laptops and peripherals ship BIOS, SSD, and dock firmware through the Linux Vendor Firmware Service, and _Update > Firmware_ in the Dolerite menu will fetch and install whatever your hardware has waiting. It installs `fwupd` the first time you run it. Plenty of firmware can only be written during a reboot, so don't be surprised to be asked for one.

### Warning about direct pacman/yay updates

If you're already familiar with Arch, you might be tempted to just run `pacman -Syu` or `yay -Syu` yourself, but if you do that, you'll miss the snapshot, migrations, and configuration updates that Dolerite runs together with new packages. That's why Dolerite will actually stop a direct system upgrade and point you to `dolerite update` instead. (If you really know what you're doing, the guard will tell you how to bypass it for a single transaction.)

### Rolling back bad updates

If you ever have a problem after doing an update, you can rollback your system to the snapshot taken before the update. Just restart and pick the snapshot in the boot loading menu from before you started the update.

![bootloader](images/bootloader.webp)

If somehow your configuration files have been corrupted, you can also perform a Dolerite reinstall using `dolerite reinstall` in the terminal. This will reinstall all the default Dolerite packages, put you on stable and downgrade any packages that are too new, and reset all the configuration files. Note that all your user config changes to the Dolerite defaults will be overwritten doing this!
