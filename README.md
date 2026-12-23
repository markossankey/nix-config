# NixOS configuration

`configuration.nix` contains the shared desktop and system settings. `flake.nix`
combines those settings and the shared Home Manager setup with a device's module
under `hosts/`.

The existing `nixos` target is the Apple T2 Mac. Its host module imports the T2
hardware support and keeps the Mac's suspend workarounds and Broadcom firmware
local to that host. To rebuild it, keep `/etc/nixos/hardware-configuration.nix`
and `/etc/nixos/firmware/apple/brcm` in place and run:

```sh
sudo nixos-rebuild switch --flake .#nixos --impure
```

## Adding another device

1. Create `hosts/<name>/default.nix`. Import the new device's generated
   `hardware-configuration.nix`, then set its hostname, bootloader and
   `system.stateVersion`. Don't import the T2 host module on non-T2 devices.
2. Add `nixosConfigurations.<name> = mkHost ./hosts/<name>;` to `flake.nix`.
3. Add the new host files to Git so Nix can see them. Rebuild with
   `sudo nixos-rebuild switch --flake .#<name>`; add `--impure` if the host
   imports its hardware configuration from `/etc/nixos` rather than the repo.
