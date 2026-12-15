# Text Extraction & Dictation

### Text Extraction

Hit `Super + Ctrl + PrtScr` to select a region on the screen for text extraction. The tesseract open source OCR model will then quickly convert that selection into text and place it on the clipboard. Then you just hit `Super + V` to paste.

This is very helpful for grabbing addresses out of image footers or phone numbers embedded in website headlines.

 ![text-extraction](images/text-extraction.webp)

### Dictation

Dictation is off on fresh installs. Turn it on by choosing [Voxtype](https://voxtype.io/) through _Setup > Defaults > Dictation_ in the Dolerite menu. Selecting a backend installs it if needed and makes it the default for dictation. Voxtype loads a base English model that takes up 150MB; change the model with `voxtype setup model` and other settings through `~/.config/voxtype/config.toml`.

You dictate by holding down `Right Alt`, or by toggling with `Alt + Space`, and the dictated text will appear in the focused input area. These shortcuts use the selected backend. Right Alt also starts dictation when used in a modifier chord; use Left Alt for those chords. On keyboard layouts where Right Alt is AltGr, use `Alt + Space` to keep AltGr available for typing. Installs from before Alt + Space became the default keep `F9` for push-to-talk and `Super + Ctrl + X` to toggle, added to `~/.config/hypr/bindings.lua`; remove them there to give those keys back to applications.

The shortcuts work with any backend. Select your backend through Setup > Defaults > Dictation. The backend installer configures it and saves the selection. Run `dolerite default dictation` to see which one is selected. The selection is saved in `~/.config/dolerite/defaults/dictation`.

Dolerite loads the selected backend's desktop integration automatically. No backend configuration is needed in `~/.config/hypr/`.

Custom bindings and scripts can use `dolerite dictation start`, `dolerite dictation stop`, and `dolerite dictation toggle`. The selected backend handles the recording and transcription.

Additional backends can integrate without changing Dolerite. Provide an executable named `dolerite-dictation-<backend>` on PATH that accepts `start`, `stop`, and `toggle` and returns promptly, with a nonzero status on failure. Its installer configures the provider and calls `dolerite-dictation-use <backend>` after successful setup. This stops the previous backend and saves the selection atomically; `stop` must succeed when the provider is idle or unavailable. Backend names use lowercase letters, digits, and hyphens. Provide `dolerite-install-dictation-<backend>` for setup; `dolerite default dictation <backend>` launches it. Add a Defaults menu entry through a Dolerite menu extension to call that selector. Optional desktop integration can live in `${XDG_CONFIG_HOME:-$HOME/.config}/<backend>/shortcuts.lua`.
