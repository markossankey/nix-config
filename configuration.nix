{ pkgs, ... }:

{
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

  programs.firefox = {
    enable = true;
    policies.ExtensionSettings = {
      # Bitwarden Password Manager
      "{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
        installation_mode = "normal_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/bitwarden-password-manager/latest.xpi";
      };
      # Vimium-FF
      "vimium_ff@akhodakivskiy" = {
        installation_mode = "normal_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/vimium-ff/latest.xpi";
      };
    };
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
    dunst
    hyprlock
    hyprpaper
    kitty
    way-displays
    waybar
    wofi
    wl-clipboard
  ];
}
