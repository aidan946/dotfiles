# Dotfiles

## Setup

```sh
chezmoi init --source ~/dotfiles --apply
```

Then `mise install` and switch to fish with `chsh -s "$(command -v fish)"`.

## Making changes

Edit the files in this repository and run `chezmoi apply`, using `chezmoi diff` first to see what will change. If an app edits one of its own managed files, `chezmoi re-add` brings a plain file back into the repository and `chezmoi merge` helps with templates.

## Layout

| Path | Contents |
| --- | --- |
| `.chezmoidata/` | Theme palettes, per machine values, and the package list |
| `.chezmoitemplates/` | Environment variables and aliases, written out for each shell |
| `.chezmoiscripts/` | Package installs, systemd reloads, desktop settings and macOS defaults |
| `dot_local/libexec/dotfiles/` | Session and wallpaper scripts used by mango, umbriel and Noctalia |
| `dot_config/systemd/user/` | Units for the shells, Emacs and wallpaper rotation |
