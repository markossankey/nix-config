{ pkgs, inputs, ... }:

{
  imports = [
    ../modules/firefox
    ../modules/vim.nix
    ../modules/neovim.nix
    ../modules/quickshell
    ../modules/whisper-dictation
  ];

  home = {
    stateVersion = "26.11";
    packages = with pkgs; [
      git
      zed-editor
      inputs.pi-harness.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };

  programs.git = {
    enable = true;
    settings.user = {
      email = "markossankey@icloud.com";
      name = "Markos Sankey";
    };
  };
}
