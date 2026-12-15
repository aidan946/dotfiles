# One theme for every editor. Pick it with `my.editorTheme` (set in
# common.nix). Neovim and Doom Emacs read ~/.config/editor-theme; Zed's
# theme line is rewritten on each switch because Zed owns its settings file.
#
# To add a theme: add an entry below, then teach nvim/plugin/01-theme.lua and
# doom/config.el the same name.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  themes = {
    # Colours picked from the wallpaper by Noctalia (Linux only; Mocha elsewhere).
    wallpaper.zed = "Noctalia";
    catppuccin-mocha.zed = "Catppuccin Mocha";
    catppuccin-macchiato.zed = "Catppuccin Macchiato";
    catppuccin-frappe.zed = "Catppuccin Frappé";
    catppuccin-latte.zed = "Catppuccin Latte";
  };
  theme = themes.${config.my.editorTheme};
  zedSettings = "${config.xdg.configHome}/zed/settings.json";
in
{
  options.my.editorTheme = lib.mkOption {
    type = lib.types.enum (lib.attrNames themes);
    default = "catppuccin-mocha";
    description = "Colour theme shared by Neovim, Doom Emacs and Zed.";
  };

  config = {
    xdg.configFile."editor-theme".text = config.my.editorTheme + "\n";

    # Neovim picks the change up when it next gains focus.
    home.activation.editorTheme = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      if [ -f "${zedSettings}" ]; then
        run ${pkgs.gnused}/bin/sed -i --follow-symlinks \
          's/^\(    "dark": \)"[^"]*",$/\1"${theme.zed}",/' "${zedSettings}"
      fi
      for client in /usr/bin/emacsclient "$HOME/.nix-profile/bin/emacsclient" /opt/homebrew/bin/emacsclient; do
        [ -x "$client" ] || continue
        for server in server notes; do
          [ -S "''${XDG_RUNTIME_DIR:-/tmp}/emacs/$server" ] || continue
          run "$client" -s "$server" \
            -e '(when (fboundp (quote my/apply-editor-theme)) (my/apply-editor-theme))' >/dev/null || true
        done
        break
      done
    '';
  };
}
