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

## Switching things up

Theme, shell and editor are picked in `.chezmoidata/settings.toml`, and `dots` changes them for you:

```sh
dots                  # what is picked, and what you can pick from
dots theme            # choose with fzf; also dots shell, dots editor
dots theme rose-pine  # pick one by name
dots editor random    # any editor but the current one
dots surprise         # random theme, shell and editor
```

`dots` edits the settings file, runs `chezmoi apply` and reloads kitty, Ghostty, tmux and any running Emacs. Zed picks up its theme by itself; Neovim, zellij and herdr use the new choice next time they start.

- **theme** colours the terminals, multiplexers, fzf, lazysql, superfile, Codex, Neovim, Doom Emacs and Zed. To add a theme, add an entry to `.chezmoidata/themes.json` with its palette and the matching Neovim plugin and colour scheme, Doom theme and Zed theme. Doom needs a `doom sync` the first time it uses a theme from a new package; list that package in `doom/packages.el`.
- **shell** is what kitty, Ghostty, tmux, zellij and herdr start. Your login shell stays as it is.
- **editor** is what `$EDITOR` opens, through `~/.local/bin/dots-editor`.

The desktop is picked at the greetd login screen: umbriel with Noctalia, mango with Dux, or niri with iNiR. The desktop shells keep their own wallpaper colours.

## Layout

| Path | Contents |
| --- | --- |
| `.chezmoidata/` | Theme palettes, per machine values, the package list and wallpaper collections |
| `.chezmoitemplates/` | Environment variables and aliases, written out for each shell |
| `.chezmoiscripts/` | Package installs, systemd reloads, wallpaper links, desktop settings and macOS defaults |
| `dot_local/bin/` | `dots` and the `$EDITOR` wrapper |
| `dot_local/libexec/dotfiles/` | Session and wallpaper scripts used by mango, umbriel and Noctalia |
| `dot_config/systemd/user/` | Units for the shells, Emacs and wallpaper rotation |
