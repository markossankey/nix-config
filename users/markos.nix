{ pkgs, inputs, ... }:

{
  imports = [ ../modules/vim.nix ];
  home = {
    stateVersion = "26.11";
    packages = with pkgs; [
      git
      inputs.pi-harness.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };  
  programs.git = {
    enable = true;
    settings.user.email = "markossankey@icloud.com";
    settings.user.name = "Markos Sankey";      
  };
}
