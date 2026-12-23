{ nixos-hardware, pkgs, ... }:

{
  imports = [
    /etc/nixos/hardware-configuration.nix
    nixos-hardware.nixosModules.apple-t2
  ];

  hardware.firmware = [
    (pkgs.stdenvNoCC.mkDerivation (final: {
      name = "brcm-firmware";
      src = /etc/nixos/firmware/apple/brcm;
      installPhase = ''
        mkdir -p $out/lib/firmware/brcm
        cp ${final.src}/* "$out/lib/firmware/brcm"
      '';
    }))
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.efi.efiSysMountPoint = "/boot";
  # Try s2idle instead of deep suspend if the T2 Mac hangs on wake.
  # boot.kernelParams = [ "mem_sleep_default=s2idle" ];

  # Avoid automatic suspend while troubleshooting GPU resume; manual suspend still works.
  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
    IdleAction = "ignore";
  };

  networking.hostName = "nixos";
  system.stateVersion = "26.11";
}
