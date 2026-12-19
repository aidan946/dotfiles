# Dotfiles

To install on a fresh machine.

## 1. Install Nix and clone

```sh
sh <(curl -L https://nixos.org/nix/install) --daemon
```

```sh
git clone https://github.com/aidan946/dotfiles.git ~/dotfiles
```

```sh
cd ~/dotfiles
```

## 2. Apply the config

| Machine | Command |
| --- | --- |
| Linux laptop | `nix --extra-experimental-features 'nix-command flakes' run home-manager -- switch --flake ~/dotfiles/#aidan@aidan-linux-laptop` |
| Linux desktop | `nix --extra-experimental-features 'nix-command flakes' run home-manager -- switch --flake ~/dotfiles/#aidan@aidan-linux-desktop` |
| macOS | `sudo nix --extra-experimental-features 'nix-command flakes' run nix-darwin -- switch --flake ~/dotfiles/#aidan` |

After the first run, use `home-manager switch --flake ~/dotfiles` on Linux (it picks the configuration from your hostname) and `sudo darwin-rebuild switch --flake` on macOS.

## 3. Finish setup

| Step | Command |
| --- | --- |
| Install editor tools | `mise install` |
| Allow fish as a login shell | `command -v fish \| sudo tee -a /etc/shells` |
| Switch to fish | `chsh -s "$(command -v fish)"` |
