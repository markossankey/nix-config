{ lib, pkgs, ... }:

let
  model = pkgs.fetchurl {
    url = "https://huggingface.co/ggerganov/whisper.cpp/resolve/5359861c739e955e79d9a303bcbc70fb988958b1/ggml-base.en.bin";
    hash = "sha256-oDd5yG3zMjB19eeWyyzlAp8A7Ihp7uP9+4l6/jbG0AI=";
  };

  dictation = pkgs.writeShellApplication {
    name = "whisper-dictation";
    runtimeInputs = with pkgs; [
      hyprland
      pipewire
      whisper-cpp
      wl-clipboard
      wtype
    ];
    text = ''
      exec ${lib.getExe pkgs.python3} ${./dictation.py} ${model}
    '';
  };
in
{
  home.packages = [ dictation ];
  xdg.configFile."hypr/whisper-dictation.lua".text = ''
    hl.bind("SUPER + T", hl.dsp.exec_cmd("${lib.getExe dictation}"), { release = true })
  '';
}
