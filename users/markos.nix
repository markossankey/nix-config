{ pkgs, inputs, ... }:

{
  imports = [
    ../modules/vim.nix
    ../modules/quickshell
    ../modules/whisper-dictation
  ];

  home = {
    stateVersion = "26.11";
    packages = with pkgs; [
      git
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
