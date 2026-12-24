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

## GitHub SSH

Home Manager starts a user SSH agent at login and tells OpenSSH to use
`~/.ssh/github` for `github.com`. The key stays outside this repo and the Nix
store. It is added to the agent on first use, so you don't need to run
`ssh-add`. If the key has a passphrase, SSH prompts on first use after login
or whenever the agent has restarted.

After rebuilding, log out and back in, then test with `ssh -T git@github.com`.
A successful test says you've authenticated, even though GitHub does not
provide shell access. Use an SSH Git remote such as `git@github.com:OWNER/REPO.git`.

## Adding a device with different settings

Create a module under `hosts/` and register it in `flake.nix` with `mkHost`.
Add new Nix files to Git so the flake can see them. Select your new profile with
`--flake .#<profile>` when rebuilding.
