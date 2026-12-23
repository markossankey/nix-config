# NixOS configuration

`configuration.nix` contains the shared desktop and system settings. The Apple
T2 Mac is `t2-nixbook`; the non-T2 laptop is `nixos`. Each uses its own generated
`/etc/nixos/hardware-configuration.nix`; don't copy that file between machines.

## Rebuilding either laptop

Run the matching command from the repo on the laptop you're updating:

```sh
sudo nixos-rebuild switch --flake .#t2-nixbook --impure # Apple T2 Mac only
sudo nixos-rebuild switch --flake .#nixos --impure      # non-T2 laptop
```

Use the explicit `.#t2-nixbook` target for the first switch on the Mac, while
its current hostname is still `nixos`. There is no hardware autodetection:
T2 settings are only included when you select the `t2-nixbook` configuration.

`--impure` lets Nix read the local hardware configuration. The `t2-nixbook`
profile also needs `/etc/nixos/firmware/apple/brcm`; only this profile imports
T2 support and applies the Mac's suspend workarounds. Both profiles currently
default to UEFI systemd-boot with the EFI partition mounted at `/boot`. Check
that this matches the other laptop before switching, and preserve the
`system.stateVersion` from its existing installation if it differs.

## Adding a device with different settings

Create a module under `hosts/` and register it in `flake.nix` with `mkHost`.
Add new Nix files to Git so the flake can see them. Select your new profile with
`--flake .#<profile>` when rebuilding.
