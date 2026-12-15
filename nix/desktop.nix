{ config, lib, ... }:
let
  # These applications edit their own files. Leave generated themes outside Git.
  editable =
    path: config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/${path}";
  inir = name: {
    name = "niri/config.d/${name}";
    value.source = editable "niri/inir/config.d/${name}";
  };
in
{
  xdg.configFile = {
    "zed/settings.json".source = editable "zed/settings.json";
    "zed/keymap.json".source = editable "zed/keymap.json";
    "niri/config.kdl".source = editable "niri/inir/config.kdl";
  }
  // builtins.listToAttrs (map inir (lib.attrNames (builtins.readDir ../niri/inir/config.d)));
}
