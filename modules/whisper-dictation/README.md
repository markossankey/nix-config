# Whisper dictation for Hyprland

With this Home Manager module imported, add the following to your existing `~/.config/hypr/hyprland.lua` (the module does not replace it):

```lua
if package.searchpath("whisper-dictation", package.path) then
    require("whisper-dictation")
end
```

After activating Home Manager, run `hyprctl reload`. Focus a text field, press **Super+T**, speak into the default PipeWire microphone, then press **Super+T** again. Recording stops automatically after two minutes. Whisper transcribes locally in English; Nix downloads the pinned `base.en` model at build time. Temporary audio is removed when the command finishes.

The transcript replaces the clipboard and is pasted with Ctrl+V (Ctrl+Shift+V in Kitty and Konsole). If focus changes before the paste or the app uses a different shortcut, paste from the clipboard yourself.
