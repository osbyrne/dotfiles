# Secrets (`sops-nix`)

Secrets in this repository are encrypted with [sops](https://github.com/getsops/sops) using `age` keys and decrypted at activation time by [sops-nix](https://github.com/Mic92/sops-nix).

## Keys

- **Admin key (`user_osbyrne`)**: `~/.config/sops/age/keys.txt` (public key configured in [`.sops.yaml`](../.sops.yaml)).
- **NixOS host key (`host_air`)**: Derived automatically by `sops-nix` from `/etc/ssh/ssh_host_ed25519_key` on `air`.

## Onboarding `air` to `sops-nix`

1. After `air` boots into NixOS, obtain its age public key from its SSH host key:

   ```bash
   ssh-keyscan -t ed25519 air | ssh-to-age
   ```

2. Add that public key as `&host_air` in [`.sops.yaml`](../.sops.yaml) and add `*host_air` to the `secrets/hosts/air/` rule.

3. Create or edit `air`'s encrypted secrets file (for example, to supply `tailscale_authkey`):

   ```bash
   sops secrets/hosts/air/secrets.yaml
   ```

   Example content:

   ```yaml
   tailscale_authkey: tskey-auth-...
   ```

4. If you later add or rotate keys in `.sops.yaml`, re-encrypt existing secret files:

   ```bash
   sops updatekeys secrets/hosts/air/secrets.yaml
   ```
