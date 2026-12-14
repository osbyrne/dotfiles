# Secrets (`ragenix` + `agenix-rekey`)

Secrets in this repository are encrypted to a master key and automatically rekeyed per host by [agenix-rekey](https://github.com/oddlama/agenix-rekey), then decrypted at activation time by [ragenix](https://github.com/yaxitech/ragenix) (on NixOS, `nix-darwin`, and Home Manager).

## Keys

- **Master key (`ssh.identities.master` in `flake.nix`)**: `~/.ssh/master` — used for SSH `authorizedKeys` across the fleet and as `age.rekey.masterIdentities`.
- **Per-host keys (`ssh.hosts.<host>` in `flake.nix`)**: Each host's SSH ed25519 host key (`/etc/ssh/ssh_host_ed25519_key.pub`), used as `age.rekey.hostPubkey`.

## Onboarding a host

1. Obtain the host's ed25519 SSH host public key:

   ```bash
   ssh-keyscan -t ed25519 air
   ```

2. Add it under `ssh.hosts.air` (or `ssh.hosts.water`) in `flake.nix`.

3. Create or edit master-encrypted secrets using `agenix` (provided by the devShell):

   ```bash
   agenix edit secrets/hosts/air/tailscale_authkey.age
   agenix edit secrets/hosts/air/hermes_env.age
   ```

4. Generate any declarative secrets (such as `hermes_session_token.age`) and rekey for all hosts:

   ```bash
   agenix generate
   agenix rekey
   ```

5. Commit both the master-encrypted `secrets/hosts/.../*.age` files and the rekeyed `secrets/rekeyed/<host>/` files.
