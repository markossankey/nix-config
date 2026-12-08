{ pkgs, lib, ... }:

{
  home.packages = [ pkgs.quickshell ];
  xdg.configFile."quickshell/shell.qml".source = ./shell.qml;
  xdg.configFile."quickshell/NetworkStats.qml".source = ./NetworkStats.qml;

  systemd.user.services.quickshell = {
    Unit = {
      Description = "Quickshell toolbar";
      PartOf = [ "graphical-session.target" ];
      ConditionEnvironment = "WAYLAND_DISPLAY";
    };
    Service = {
      ExecStart = lib.getExe pkgs.quickshell;
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
