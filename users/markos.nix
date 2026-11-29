{ config, pkgs, ... }:

{
  home = {
    stateVersion = "26.11";
    packages = with pkgs; [
      git
    ];
  };  
  programs.git = {
    enable = true;
    settings.user.email = "markossankey@icloud.com";
    settings.user.name = "Markos Sankey";      
  };
}
