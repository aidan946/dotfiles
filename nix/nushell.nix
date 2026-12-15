{ pkgs, ... }:
let
  catppuccinMocha = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/catppuccin/nushell/refs/heads/main/themes/catppuccin_mocha.nu";
    hash = "sha256-i6aHa8EQQYV4x3uEbZevmwteXXj3+4HiW8WwDbcyRgM=";
  };
  # Keep the upstream mappings, overriding their palette once at shell startup.
  theme =
    if pkgs.stdenv.hostPlatform.isLinux then
      pkgs.runCommand "noctalia.nu" { } ''
        substitute ${catppuccinMocha} "$out" --replace-fail 'let scheme = {' '
        let palette = ($nu.default-config-dir | path dirname | path join noctalia generated terminal.json)
        let theme = try { $theme | merge (open $palette) } catch { $theme }
        let scheme = {'
      ''
    else
      catppuccinMocha;
in
{
  programs.nushell = {
    enable = true;
    settings = {
      show_banner = false;
      buffer_editor = "nvim";
    };

    shellAliases = {
      cd = "z";
    };

    extraConfig = ''
      source ${theme}

      use ($nu.default-config-dir | path join mise.nu)
      mkdir ($nu.data-dir | path join "vendor/autoload")

      source ~/.zoxide.nu
    '';

    extraEnv = ''
      let mise_path = $nu.default-config-dir | path join mise.nu
      ^mise activate nu | save $mise_path --force

      zoxide init nushell | save -f ~/.zoxide.nu
    '';
  };
}
