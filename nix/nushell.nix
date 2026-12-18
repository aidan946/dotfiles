{ config, lib, ... }:

{
  programs.nushell = {
    enable = true;
    shellAliases = lib.mkForce (removeAttrs config.home.shellAliases [ "ls" ]);
    settings = {
      show_banner = false;
      buffer_editor = "nvim";
    };

    extraConfig = ''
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
