# Dotfiles

To install on a fresh machine.

## 1. Install Nix and clone

Skip the Nix install on NixOS.

```sh
sh <(curl -L https://nixos.org/nix/install) --daemon
```

```sh
git clone https://github.com/aidan946/dotfiles.git ~/dotfiles
```

```sh
cd ~/dotfiles
```

On NixOS without Git, run `nix-shell -p git` first.

## 2. Apply the config

| Machine | Command |
| --- | --- |
| Linux laptop | `nix --extra-experimental-features 'nix-command flakes' run home-manager -- switch --flake .#aidan@laptop` |
| Linux desktop | `nix --extra-experimental-features 'nix-command flakes' run home-manager -- switch --flake .#aidan@desktop` |
| macOS | `sudo nix --extra-experimental-features 'nix-command flakes' run nix-darwin -- switch --flake .#aidan` |
| NixOS | `sudo nixos-rebuild switch --flake .#aidan-nixos --impure` |

After the first run, use `home-manager switch --flake .` on Linux and `sudo darwin-rebuild switch --flake .#aidan` on macOS.

## 3. Finish setup

| Step | Command |
| --- | --- |
| Install editor tools | `mise install` |
| Allow fish as a login shell | `command -v fish \| sudo tee -a /etc/shells` |
| Switch to fish | `chsh -s "$(command -v fish)"` |

- On standard linux, install Mise, Neovim 0.13, Emacs and iNiR with the system package manager before step 2.
- For OCaml, run `opam install ocaml-lsp-server ocamlformat` in your OPAM switch.
