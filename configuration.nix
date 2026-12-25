{ pkgs, ... }:

{
  imports = [ ./modules/tailscale ];

  networking.networkmanager.enable = true;

  time.timeZone = "America/Chicago";

  services.displayManager.plasma-login-manager.enable = true;
  services.xserver.enable = true;
  services.upower.enable = true;

  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  programs.git.enable = true;

  users.users.markos = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  environment.systemPackages = with pkgs; [
    bitwarden-cli
    jq
    hyprlock
    kitty
    waybar
    wofi
    wl-clipboard
  ];
}
