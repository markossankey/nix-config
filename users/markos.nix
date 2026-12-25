{ config, pkgs, inputs, ... }:

{
  imports = [
    ../modules/firefox
    ../modules/hyprland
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

  services.ssh-agent.enable = true;

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."github.com" = {
      User = "git";
      IdentityFile = "~/.ssh/github";
      IdentityAgent = "\${XDG_RUNTIME_DIR}/${config.services.ssh-agent.socket}";
      IdentitiesOnly = true;
      AddKeysToAgent = "yes";
    };
  };

  programs.git = {
    enable = true;
    settings.user = {
      email = "markossankey@icloud.com";
      name = "Markos Sankey";
    };
  };
}
