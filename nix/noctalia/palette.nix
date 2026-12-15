{ lib }:
let
  color = role: "{{colors.${role}.default.hex}}";
  palette = lib.mapAttrs (_: color) {
    base = "terminal_background";
    mantle = "surface_container_low";
    crust = "surface_container_lowest";
    surface0 = "surface_container";
    surface1 = "surface_container_high";
    surface2 = "surface_container_highest";
    overlay0 = "outline";
    overlay1 = "on_surface_variant";
    overlay2 = "secondary";
    subtext0 = "on_surface_variant";
    subtext1 = "on_surface";
    text = "terminal_foreground";
    mauve = "primary";
    lavender = "secondary";
    pink = "tertiary";
    blue = "terminal_normal_blue";
    green = "terminal_normal_green";
    yellow = "terminal_normal_yellow";
    red = "terminal_normal_red";
    teal = "terminal_normal_cyan";
    maroon = "terminal_bright_red";
    flamingo = "tertiary";
    sky = "terminal_bright_cyan";
    sapphire = "terminal_bright_blue";
    rosewater = "secondary";
    peach = "terminal_bright_yellow";
  };
  # Use stronger Material surfaces for editor chrome. These roles follow
  # the current mode, including when the wallpaper background is near white.
  syntaxPalette =
    palette
    // lib.mapAttrs (_: color) {
      surface0 = "surface_container_high";
      surface1 = "surface_container_highest";
      surface2 = "outline_variant";
      overlay1 = "secondary";
      overlay2 = "on_surface_variant";
      mauve = "terminal_normal_magenta";
      pink = "terminal_bright_magenta";
      lavender = "tertiary";
      flamingo = "primary";
    };
in
{
  inherit color palette syntaxPalette;
}
