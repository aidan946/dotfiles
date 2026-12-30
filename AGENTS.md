# Dotfiles

This is the chezmoi source directory. Read README.md for setup and layout. Check git status before editing and keep unrelated local changes intact.

- Keep configuration easy to edit after installation. Provide sensible defaults and preserve local changes where practical. Prefer plain files unless a template, generator or script offers a clear benefit.
- Edit sources here. Use `chezmoi source-path <target>` to locate a managed file. Doom, Neovim, Zed and Niri use symlinks, so edits can be live immediately.
- For colours, inspect .chezmoidata/themes.json and the consuming templates. Check machine and OS conditions in .chezmoi.toml.tmpl and .chezmoiignore before changing defaults.
- Keep machine-specific Herdr notes in ~/.config/herdr-app/AGENTS.local.md. Check for live edits before applying mod changes.
- Personal instructions come from dot_agents/AGENTS.md. Edit shared skills in dot_agents/skills. The after-script in dot_claude/skills links them automatically. Match manual invocation in SKILL.md with `allow_implicit_invocation: false` in agents/openai.yaml.
- For Pi extensions, run `npm run typecheck` and `npm test` in the affected package when defined. Check package.json for package-specific commands.
- Preview managed changes with `chezmoi diff <targets>`. Apply only requested targets, then verify their diff is empty. Avoid a full apply for a scoped change.
- Run `git diff --check` and inspect new files. Keep repo-only root files in .chezmoiignore.
