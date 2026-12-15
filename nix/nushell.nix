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

      use ($nu.cache-dir | path join mise.nu)
      mkdir ($nu.data-dir | path join "vendor/autoload")
    '';

    extraEnv = ''
      # Cache the host-installed mise integration and publish it atomically.
      let binary = (which mise | first | get path)
      let module = ($nu.cache-dir | path join mise.nu)
      if (not ($module | path exists)) or ((ls -l $binary | first).modified > (ls $module | first).modified) {
        mkdir $nu.cache-dir
        let script = (^mise activate nu | complete)
        if $script.exit_code == 0 {
          let tmp = ($nu.cache-dir | path join $"mise-($nu.pid).nu")
          $script.stdout | save --force $tmp
          mv --force $tmp $module
        }
      }
    '';
  };
}
