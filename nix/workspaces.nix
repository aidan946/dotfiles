{
  numbers = map toString (builtins.genList (i: i + 1) 9);
  directions = {
    h = "left";
    j = "down";
    k = "up";
    l = "right";
  };
  autostart = [
    "dbus-update-activation-environment --systemd --all"
    "noctalia"
  ];
}
