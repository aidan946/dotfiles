# Dotfiles

My Linux and macOS configs, managed with [chezmoi](https://www.chezmoi.io). This repository is the chezmoi source, so `dot_config` becomes `~/.config` and so on. The `nvim`, `doom`, `zed` and `niri` folders are symlinked into `~/.config` instead, so those apps can edit their own files in place.

## Installing on a new machine

Clone the repository and apply it with chezmoi.

```sh
git clone https://github.com/aidan946/dotfiles.git ~/dotfiles
chezmoi init --source ~/dotfiles --apply
```

Run the apply in a proper terminal, as on Arch it installs any missing packages with `paru`, which needs the sudo password. The machine profile (laptop, desktop or mac) is picked from the hostname in `.chezmoi.toml.tmpl`.

Once that is done, install the editor tools with `mise install` and switch to fish with `chsh -s "$(command -v fish)"`.

## Making changes

Edit the files in this repository and run `chezmoi apply`, using `chezmoi diff` first to see what will change. If an app edits one of its own managed files, `chezmoi re-add` brings a plain file back into the repository and `chezmoi merge` helps with templates.

Anything that differs between the laptop and desktop is either an `if .laptop` block in a template or a value in `.chezmoidata/machines.toml`.

## Layout

| Path | Contents |
| --- | --- |
| `.chezmoidata/` | Theme palettes, per machine values, the package list and wallpaper collections |
| `.chezmoitemplates/` | Environment variables and aliases, written out for each shell |
| `.chezmoiscripts/` | Package installs, systemd reloads, wallpaper links, desktop settings and macOS defaults |
| `dot_local/libexec/dotfiles/` | Session and wallpaper scripts used by mango, umbriel and Noctalia |
| `dot_config/systemd/user/` | Units for the shells, Emacs and wallpaper rotation |
