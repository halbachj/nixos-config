# Sops layout and workflow

## Files

```text
secrets/twostone.yaml          all personal user secrets (feather only)
secrets/nix-access-tokens.yaml Nix/GitHub token (feather + cobble)
hosts/<host>/secrets.yaml      host-specific secrets (one per host)
```

- `secrets/twostone.yaml` is encrypted to the admin age key and to feather's
  SSH host key. Only feather consumes these secrets at the moment.
- `secrets/nix-access-tokens.yaml` contains `github_token` and is encrypted to
  admin, feather, and cobble.
- `hosts/<host>/secrets.yaml` is encrypted to the admin age key and to that
  host's SSH host key.
- The admin age key lives in `~/.config/sops/age/keys.txt` on feather. Keep an
  offline backup; it is the break-glass key for editing every file.
- Hosts do **not** store the admin key. sops-nix decrypts using each host's
  `/etc/ssh/ssh_host_ed25519_key` (sops-nix's default `age.sshKeyPaths`).

## Editing

```bash
cd ~/nixos-config

# user secrets
sops secrets/twostone.yaml

# Nix/GitHub token (feather and cobble)
sops secrets/nix-access-tokens.yaml

# one host's secrets
sops hosts/feather/secrets.yaml
sops hosts/cobble/secrets.yaml
sops hosts/boulder/secrets.yaml
```

Sops finds the recipient list in `.sops.yaml` from the file path.

## Adding a host

A host's SSH host key is generated during installation, so no sops key needs to
be copied to it.

1. Get the host's public key and convert it to an age recipient:

   ```bash
   ssh <host> cat /etc/ssh/ssh_host_ed25519_key.pub \
     | cut -d' ' -f1,2 \
     | nix run nixpkgs#ssh-to-age
   ```

2. Add the resulting `age1...` key as an anchor in `.sops.yaml`, and add it to
   the `hosts/<host>/secrets.yaml` creation rule.

3. Create and encrypt the host file:

   ```bash
   printf '{}\n' > /tmp/empty.yaml
   sops --config .sops.yaml \
     --filename-override hosts/<host>/secrets.yaml \
     --encrypt --input-type yaml --output-type yaml /tmp/empty.yaml \
     > hosts/<host>/secrets.yaml
   shred -u /tmp/empty.yaml
   ```

4. If an existing host file already has secrets, re-encrypt it after changing
   `.sops.yaml`:

   ```bash
   sops updatekeys hosts/<host>/secrets.yaml
   ```

5. Add a `hosts/<host>/secrets.nix` module (imported only by that host) for any
   secrets the host consumes:

   ```nix
   { ... }:
   {
     sops.secrets.my_secret = {
       sopsFile = ./secrets.yaml;
     };
   }
   ```

## Letting another host read the user file

By default only feather decrypts `secrets/twostone.yaml`. If another host needs
one of those secrets:

1. Add its age recipient to the `secrets/twostone.yaml` rule in `.sops.yaml`.
2. Run `sops updatekeys secrets/twostone.yaml`.
3. Import the module that consumes the secret only on that host. Do not move a
   consumer into a shared module unless every host that imports it can decrypt
   the user file.

## Notes

- `opencode_openrouter_api_key`, `opencode_zotero_*`, `user_password`,
  `git_name`, and `git_email` live in `secrets/twostone.yaml`.
- `github_token` lives in `secrets/nix-access-tokens.yaml` so cobble can use it
  without receiving the rest of the user secrets. Cobble includes the rendered
  file from the system `/etc/nix/nix.conf`; feather includes it from the
  Home Manager user `nix.conf`.
- Git identity is wired through `sops.templates."git-user.conf"` and imported by
  feather's Home Manager config only. Move it into a shared user module once
  more hosts are recipients.
- Boulder's SSH host key is not registered in `.sops.yaml` yet. Until it is,
  `hosts/boulder/secrets.yaml` is encrypted to the admin key only.
- The installer no longer copies the admin age key to installed hosts.
- The old `/var/lib/sops-nix/key.txt` on feather is now unused (sops-nix reads
  the SSH host key instead). Remove it after verifying a rebuild.
