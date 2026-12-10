# dotfiles

Multi-host Nix flake managing:

| Host | OS / Arch | Role |
| --- | --- | --- |
| `water` | macOS (`aarch64-darwin`, `nix-darwin`) | Primary laptop |
| `air` | NixOS (`x86_64-linux`, `disko` Btrfs) | Headless laptop dev server (web/DOM screenshot stack, Tailscale, Rayfish) |

Built with **Determinate Nix**, **flake-parts**, **Home Manager**, **direnv + nix-direnv**, **disko**, **ragenix + agenix-rekey**, **treefmt-nix**, **git-hooks.nix**, and GitHub Actions CI (`nix-fast-build` + `schemas-evaluator` + Hestia caching).

## Repository Layout

```text
flake.nix                           # Flake entrypoint (flake-parts, treefmt, pre-commit, agenix-rekey, hosts)
.envrc                              # direnv + nix-direnv (`use flake`)
nix/
  modules/
    common/base.nix                 # Shared nixpkgs channels (`pkgs-unstable`, `pkgs-stable`) & overlays
    common/home-manager.nix         # Shared Home Manager plumbing
    darwin/base.nix                 # Determinate Nix + agenix-rekey macOS base
    nixos/base.nix                  # Determinate Nix + zram + nh + SSH + agenix-rekey NixOS base
    nixos/headless-dev.nix          # Lid-close ignore, nix-ld, Chromium/Playwright/Puppeteer, fonts, dev tools
    nixos/rayfish.nix               # Declarative `rayfish.service` systemd unit
    nixos/hermes.nix                # Hermes Agent messaging gateway & dashboard
  hosts/
    water/configuration.nix         # macOS laptop (nix-darwin)
    air/                            # Headless NixOS laptop server
      configuration.nix
      disko.nix                     # GPT + EFI + unencrypted Btrfs (@, @home, @nix, @log)
      hardware-configuration.nix
      lid.nix                       # Lid-close backlight control
      macbook-wifi.nix              # MacBook Air 2017 Broadcom Wi-Fi workaround
  users/osbyrne/
    home.nix                        # Shared Home Manager (direnv + nix-direnv, git, ragenix, CLI tools)
    home-darwin.nix                 # macOS Home Manager entrypoint
    home-linux.nix                  # NixOS Home Manager entrypoint
secrets/                            # Master-encrypted & per-host rekeyed `.age` secrets
scripts/flash-nixos-iso.sh          # Helper to flash local NixOS ISO to USB
```

## Local Development (`direnv` + `nix-direnv`)

```bash
direnv allow
```

Entering this directory loads the flake devShell (`agenix`, `rage`, `ragenix`, `age`, `ssh-to-age`, `nh`, `nixfmt`, `deadnix`, `statix`, `nil`, `nixd`) and installs the `treefmt` pre-commit hook.

## Switching `water` (macOS)

```bash
nh darwin switch .
# or without nh:
sudo darwin-rebuild switch --flake .#water
```

## Installing NixOS on `air`

Your NixOS minimal installer ISO was downloaded at:

```text
~/Downloads/nixos-minimal-26.11.937.dd3cfcafd316-x86_64-linux.iso
```

### 1. Flash the ISO to a USB stick (from `water`)

Plug in a USB drive, find its disk identifier with `diskutil list external`, and run:

```bash
nix run .#flash-nixos-iso -- /dev/diskN
```

### 2. Boot `air` from the USB drive

On the booted NixOS live installer:

1. Connect to Wi-Fi (if not on Ethernet):
   ```bash
   sudo systemctl start wpa_supplicant
   # or use nmcli/iwctl depending on ISO
   ```
2. Set a temporary password for the `nixos` user (so you can SSH in from `water`):
   ```bash
   passwd
   ip addr
   ```
3. Check the target internal disk name (`lsblk`, e.g. `/dev/nvme0n1` or `/dev/sda`).

### 3. Install `air` remotely with `nixos-anywhere` (recommended)

From `water` (replace `<disk>` if not `/dev/nvme0n1` and `<air-ip>` with the live ISO IP):

```bash
nix run github:nix-community/nixos-anywhere -- \
  --flake .#air \
  --disk main /dev/nvme0n1 \
  --generate-hardware-config nixos-generate-config ./nix/hosts/air/hardware-configuration.nix \
  nixos@<air-ip>
```

> **Note:** After `nixos-anywhere` writes `nix/hosts/air/hardware-configuration.nix`, remove any duplicate `fileSystems.*` / `swapDevices` entries that conflict with `nix/hosts/air/disko.nix`, then commit the updated hardware modules.

#### Alternative: Direct install from the booted ISO

```bash
# Partition & mount using disko
sudo nix --experimental-features "nix-command flakes" run github:nix-community/disko/latest -- \
  --mode destroy,format,mount \
  --flake github:osbyrne/dotfiles#air

# Install NixOS
sudo nixos-install --flake github:osbyrne/dotfiles#air --no-root-passwd
sudo reboot
```

### 4. Post-install setup on `air`

1. Set a login password for `osbyrne` (or add your SSH public key to `ssh.identities.master` in `flake.nix` before installing):
   ```bash
   sudo passwd osbyrne
   ```
2. Bring up Tailscale and Rayfish:
   ```bash
   sudo tailscale up --hostname=air --ssh
   sudo ray up --hostname air --enable-ssh
   ```
3. Onboard `air` into `ragenix` + `agenix-rekey` — see [secrets/README.md](../secrets/README.md).

### 5. Rebuilding `air`

```bash
nh os switch
# or:
sudo nixos-rebuild switch --flake .#air
```
