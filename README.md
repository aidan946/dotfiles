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
| `dot_local/libexec/dotfiles/` | Session, launcher and wallpaper scripts used by the desktops and shells |
| `doom/`, `niri/`, `nvim/`, `zed/` | Configs symlinked into `~/.config`, so edits are live |
| `dot_config/systemd/user/` | Units for the shells, Emacs and wallpaper rotation |

## Coding agents

Edit personal instructions in `dot_agents/AGENTS.md`. Codex, Claude Code and Pi link to the installed file. The root `AGENTS.md` applies only to this repository.

Add shared skills under `dot_agents/skills/<name>/SKILL.md`. Run `chezmoi apply ~/.agents/skills ~/.claude/skills` to install them and create missing Claude links. The script leaves existing entries and Claude’s synced skills alone. When retiring a skill, check for a leftover Claude link.

Edit installed skills directly or use Pi’s skill toggle. To keep a local change in Git, run `chezmoi re-add ~/.agents/skills/how/SKILL.md` with the skill you edited before applying again. Synced skills stay read-only in Pi.

Pi settings are defaults. Change them in Pi and future applies will keep your choices.
