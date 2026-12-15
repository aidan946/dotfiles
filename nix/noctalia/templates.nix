{
  lib,
  pkgs,
  config,
  ...
}:

let
  inherit (import ./palette.nix { inherit lib; }) color palette;
in
{
  obsidian_personal = {
    output_path = "${config.home.sessionVariables.OBSIDIAN_VAULT}/.obsidian/snippets/noctalia.css";
    input_path = "${pkgs.writeText "noctalia-obsidian.css" ''
      /* Preserve the vault's layout, typography and semantic colours. */
      body.theme-{{mode}} {
        --background-primary: ${palette.base};
        --background-primary-alt: ${palette.mantle};
        --background-secondary: ${palette.surface0};
        --background-secondary-alt: ${palette.surface1};
        --background-modifier-border: ${palette.surface2};
        --text-normal: ${palette.text};
        --text-muted: ${palette.subtext0};
        --text-faint: ${palette.overlay0};
        --text-accent: ${palette.mauve};
        --link-color: ${palette.mauve};
        --link-external-color: ${palette.pink};
        --interactive-accent: ${palette.mauve};
        --text-on-accent: ${color "on_primary"};
        --text-selection: ${color "terminal_selection_bg"};
        --code-background: ${palette.surface0};
        --h1-color: ${palette.mauve};
        --h2-color: ${palette.lavender};
        --h3-color: ${palette.pink};
      }
    ''}";
  };
}
