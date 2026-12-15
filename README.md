# Dotfiles

Keep this checkout at `~/dotfiles`. Doom, Zed, iNiR and Neovim’s package lock use that path. The root flake pins Nixpkgs and Home Manager for all three systems.

## Apply a configuration

Run the command for your host from the repository root with Nix flakes enabled.

| Host | Command |
| --- | --- |
| Standalone Linux | `home-manager switch --flake .#aidan` |
| macOS | `sudo darwin-rebuild switch --flake .#aidan` |
| NixOS with hardware settings in /etc/nixos | `sudo nixos-rebuild switch --flake .#aidan-nixos --impure` |

NixOS also accepts a Git-tracked `nixos/hardware-configuration.nix` for pure builds. Keep the machine’s actual filesystem and boot settings. Niri is the default session and Plasma remains available.

Standalone Linux uses the host’s Mise, Neovim 0.13, Emacs, terminals and desktop programs. Run `mise install` after activation to install the editor tools. OCaml uses an OPAM switch with `ocaml-lsp-server` and `ocamlformat`. To use Fish as your login shell, ensure its executable is listed in `/etc/shells` and run `chsh -s "$(command -v fish)"` from Bash or Zsh.

## Configuration ownership

- Shared packages, session paths, Git identity and `OBSIDIAN_VAULT` live in [common.nix](nix/common.nix).
- [workspaces.nix](nix/workspaces.nix) shares workspace numbers, directions and startup commands between Mango and Umbriel.
- [desktop.nix](nix/desktop.nix) links the editable Zed files and the current [iNiR profile](niri/inir/config.kdl) on standalone Linux. Install iNiR separately for its startup scripts. [niri/config.kdl](niri/config.kdl) is the alternate profile. Noctalia manages the generated theme separately.
- Home Manager backs up conflicting files with a `.backup` suffix. Compare existing backups before another migration.
- Neovim writes plugin revisions directly to [nvim/nvim-pack-lock.json](nvim/nvim-pack-lock.json). Restart Neovim after switching generations.

## Check changes

Build without switching with `nix build --no-link .#homeConfigurations.aidan.activationPackage`. After switching, validate the installed desktop configuration with `mango -p`, `umbriel config validate`, `niri validate`, `noctalia config validate` and `zellij setup --check`.
