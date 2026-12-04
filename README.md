# toua-juukou

Personal Nix flake for NixOS, nix-darwin, and Home Manager.

## Commands

```sh
nix develop                       # enter the dev shell
just --list                       # list recipes
just build                        # build this machine
just diff                         # compare with the running system
just switch                       # build and activate
just deploy wall-e root@wall-e    # deploy over SSH
just check                        # check the flake
just fmt                          # format the repo
just update nixpkgs               # update one flake input
```

For a non-root SSH user, run `just deploy wall-e eek@wall-e --elevate=sudo`. Add `--ask-elevate-password` if sudo requires a password.

`just provision-wall-e root@HOST` installs Wall-E from scratch and **wipes the target disk**.

## Hosts

| Host | Role |
| --- | --- |
| `bender` | NixOS laptop |
| [baymax](hosts/baymax) | NixOS desktop, gaming, and media server. [USB install](hosts/baymax/INSTALL.md) |
| [mac](hosts/mac) | nix-darwin laptop |
| `ponkotsu` | WSL development |
| [wall-e](hosts/wall-e) | Public services, Headscale, and Borg backup server |

## Groups

Groups bundle reusable defaults. `cli` and `dev` enable tools, `gui` enables desktop settings and apps, `network` enables Tailscale, `server` enables infrastructure services, and `media` bundles media apps and services. [All groups](modules/groups.nix)

Each host explicitly selects groups with `mkDefaults` in its `toua = lib.mkMerge [ ... ];` block. A direct host setting such as `toua.programs.just.enable = false;` overrides the group default. Home Manager inherits host program selections as per-user defaults.

## Change configuration

- Declare a program toggle and wire it into Home Manager or Homebrew. Expose custom builds through the package overlay. [Shared options](modules/shared/options.nix) · [Darwin options](modules/darwin/options.nix) · [Home Manager](modules/programs/default.nix) · [Homebrew](modules/darwin/brew/default.nix) · [Package overlay](pkgs/overlay.nix)
- Add services with `mkServiceOption` and gate them on `toua.services.<name>.enable`. Both service directories import new modules automatically. [Shared services](modules/services/) · [NixOS services](modules/nixos/services/)

## Add a host

1. Create `hosts/<name>/default.nix` and register it in [hosts/default.nix](hosts/default.nix).
2. Select groups and configure hardware and filesystems. The default user is `eek`.
3. Run `just age-recipient` with the host's SSH public key. Add the recipient to [`.sops.yaml`](.sops.yaml) and the applicable rules, then run `just secrets-update` with an existing decryption identity.
4. For NixOS, add `preauthkey-<host>` to `secrets/services/tailscale.yaml` before building.

For key bootstrap and rotation, see the [secrets guide](secrets/README.md).

```sh
just secret secrets/services/kanidm.yaml  # edit a SOPS YAML file
just secrets-update                       # apply recipient changes
```

## Enrol a tailnet node

1. On Wall-E, use `headscale --help` to find the preauth-key command. Mint one key per host and store it as `preauthkey-<host>` with `just secret secrets/services/tailscale.yaml`.
2. Run `sudo tailscale logout` on a node moving from another control server.
3. On NixOS, run `just switch`. On macOS, run `sudo tailscale up --login-server=https://headscale.huxe.eu --auth-key=<key>`.

Point `headscale.huxe.eu` at Wall-E, forward UDP 3478, and back up `/var/lib/headscale`.

## Add service users

- Add a **Kanidm** person under `services.kanidm.provision.persons` and deploy Wall-E. On Wall-E, run `kanidm login --name idm_admin` and `kanidm person credential create-reset-token USERNAME --ttl 86400 --name idm_admin`. Send the setup link to the user. [Kanidm config](modules/nixos/services/kanidm.nix)
- For **Vaultwarden** SSO, add the user to Kanidm's `vaultwarden.access` group and deploy Wall-E. The user signs in and sets a vault master password. For password-only access, invite them from `vault.huxe.eu/admin`.
- To enrol an **Atuin** user, set `openRegistration = true;` and deploy. Have the user run `atuin register -u USERNAME -e EMAIL` and save the output of `atuin key`. Set `openRegistration = false;` and deploy again immediately. [Atuin config](modules/nixos/services/atuin.nix)
- For **Radicale**, run `nix shell nixpkgs#apacheHttpd -c htpasswd -nB USER`. Append the result under `htpasswd` using `just secret secrets/services/radicale.yaml`, then deploy Wall-E. The collection UI is at `https://dav.huxe.eu/.web/`.

## Back up and restore

Run these on Baymax for the `personal` job. It stores archives on Wall-E.

```sh
just borg-backup personal                  # run the job and show its log
just borg-list personal --last 3 --short   # list recent archives
just borg-list personal ::ARCHIVE --short  # inspect an archive
just borg-restore personal                  # extract latest to /var/tmp/borg-restore
just borg-restore personal ::ARCHIVE ~/out  # extract a specific archive
```

For an in-place restore, `just borg-restore personal "" /` overwrites existing files. Keep the private `eek` age identity, each Borg passphrase, and each repository's `borg key export` offline.

## Reach services

- Public endpoints include `sso.huxe.eu` (Kanidm), `vault.huxe.eu`, `atuin.huxe.eu`, `dav.huxe.eu` (Radicale), and `pics.huxe.eu`, `stream.huxe.eu`, and `music.huxe.eu` for media.
- Use `https://<service>.local.huxe.eu` for tailnet-only services. [Wall-E config](hosts/wall-e/default.nix)
- For LAN access, use `http://baymax:<port>`. [Baymax config](hosts/baymax/default.nix) · [Service port defaults](modules/nixos/services/)
- Point public names at Wall-E in Cloudflare. Keep `dav.huxe.eu` DNS-only for fail2ban. Certificates use the Cloudflare DNS challenge.

![Toha Heavy Industries](./toua-juukou.webp)
