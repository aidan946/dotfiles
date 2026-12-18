{
  lib,
  config,
  pkgs,
  ...
}:

let
  # Link originals so the time-based collections never move or duplicate images.
  collections = {
    morning = [
      "wallhaven-211xrg.jpg"
      "wallhaven-21jo2y.png"
      "wallhaven-5y6679.jpg"
      "wallhaven-8gpx71.jpg"
      "wallhaven-e82xxr.jpg"
      "wallhaven-gwvmdd.jpg"
      "wallhaven-jedz2y.png"
      "wallhaven-lyk5eq.jpg"
      "wallhaven-mlz139.png"
      "wallhaven-oglrv9.jpg"
      "wallhaven-po5y9j.jpg"
      "wallhaven-rq6qzq.png"
      "wallhaven-w557rr.jpg"
      "wallhaven-xe7vkl.jpg"
      "wallhaven-yqey3l.jpg"
      "wallhaven-yqvj5g.jpg"
      "wallhaven-zp2vzv.jpg"
    ];
    daydream = [
      "Green_Peace.png"
      "wallhaven-1qdz21.png"
      "wallhaven-21yp59.jpg"
      "wallhaven-d8386j.png"
      "wallhaven-d838pm.png"
      "wallhaven-jeew7y.jpg"
      "wallhaven-jerw1y.jpg"
      "wallhaven-polerm.jpg"
      "wallhaven-qd8v8d.png"
      "wallhaven-rqod21.png"
      "wallhaven-vpywv3.jpg"
      "wallhaven-vpz668.jpg"
      "wallhaven-yqg6r7.jpg"
      "wallhaven-xew98d.jpg"
    ];
    retro = [
      "120523661_p0.jpg"
      "wallhaven-3q3z9d.jpg"
      "wallhaven-3qqqkv.jpg"
      "wallhaven-7jm78v.jpg"
      "wallhaven-7jmqr9.jpg"
      "wallhaven-9oe8yd.jpg"
      "wallhaven-d8oegm.jpg"
      "wallhaven-jel1jq.jpg"
      "wallhaven-jev1dy.png"
      "wallhaven-qrgl87.jpg"
      "wallhaven-qrgvll.png"
      "wallhaven-rqwpjm.jpg"
      "wallpaper.png"
    ];
    dusk = [
      "wallhaven-21jxg6.png"
      "wallhaven-5yzd98.png"
      "wallhaven-7jmmyy.jpg"
      "wallhaven-9ode5x.jpg"
      "wallhaven-9oovg8.jpg"
      "wallhaven-jeej1q.jpg"
      "wallhaven-lyz3d2.png"
      "wallhaven-mlr9v8.jpg"
      "wallhaven-mlrox8.jpg"
      "wallhaven-mlwz78.png"
      "wallhaven-mly2vm.png"
      "wallhaven-ogjjpm.jpg"
      "wallhaven-ogy6zm.jpg"
      "wallhaven-xe6qdv.png"
      "wallhaven-xeeomd.jpg"
      "wallhaven-yqwkgx.png"
    ];
    abstract = [
      "G5uBmitWkAAyk8s.jpg"
      "G5uBmiuXUAAhFRP.jpg"
      "G5uBmivWkAAQ0ue.jpg"
      "G5uBml1W8AA-m9P.jpg"
      "WitchBroom_Meyers_6043.jpg"
      "wallhaven-21jx9m.png"
      "wallhaven-8geypo.png"
      "wallhaven-e8ejjw.jpg"
      "wallhaven-eojxkk.jpg"
      "wallhaven-jerq5m.jpg"
      "wallhaven-k82231.png"
      "wallhaven-lygeoq.png"
      "wallhaven-m9yz68.jpg"
      "wallhaven-og6jkp.png"
      "wallhaven-rqjj3j.png"
      "wallhaven-vpyqm8.jpg"
      "wallhaven-w5126q.jpg"
      "wallhaven-xeko23.png"
      "wallhaven-yqv2wx.jpg"
    ];
    midnight = [
      "137155645_p0.jpg"
      "cornelius-dammrich-2003-mainshot-crop-hd-04.jpg"
      "space.png"
      "wallhaven-21oyv6.jpg"
      "wallhaven-3q5lmy.jpg"
      "wallhaven-5y6915.jpg"
      "wallhaven-5yp7j8.jpg"
      "wallhaven-5yzpe5.jpg"
      "wallhaven-6l7zv6.png"
      "wallhaven-6lpw2w.png"
      "wallhaven-6ly7yw.png"
      "wallhaven-7j1d73.jpg"
      "wallhaven-7jeozo.jpg"
      "wallhaven-8gd69k.jpg"
      "wallhaven-8gr6go.png"
      "wallhaven-ex.png"
      "wallhaven-gw2gyq.png"
      "wallhaven-gwv563.png"
      "wallhaven-gwwdm3.png"
      "wallhaven-k8lxzq.png"
      "wallhaven-k8rkzq.jpg"
      "wallhaven-lyje9y.png"
      "wallhaven-lywevp.jpg"
      "wallhaven-polllj.jpg"
      "wallhaven-poy1zj.png"
      "wallhaven-qrzz57.jpg"
      "wallhaven-vppwv3.jpg"
      "wallhaven-w55o3q.png"
      "wallhaven-xewdj3.jpg"
      "wallhaven-zp523j.jpg"
    ];
  };
  wallpaperDir = "${config.home.homeDirectory}/Pictures/Wallpapers";
  collectionDir = "${config.xdg.dataHome}/umbriel/wallpapers";
  chooseCollection = pkgs.writeShellScript "wallpaper-collection" ''
    set -eu
    case "$(${pkgs.coreutils}/bin/date +%H)" in
      06|07|08|09) name=morning ;;
      10|11|12|13) name=daydream ;;
      14|15|16) name=retro ;;
      17|18|19) name=dusk ;;
      20|21) name=abstract ;;
      *) name=midnight ;;
    esac
    dir="${collectionDir}/$name"
    # An empty collection on another machine should still allow rotation.
    ${pkgs.findutils}/bin/find -L "$dir" -type f -print -quit | grep -q . || dir="${wallpaperDir}"
    current=$(noctalia msg config-get wallpaper.directory) || exit 0
    if [ "$current" != "'$dir'" ]; then
      noctalia msg config-set wallpaper.directory "'$dir'"
    fi
  '';
in
{
  xdg.dataFile = lib.concatMapAttrs (
    name: files:
    lib.genAttrs (map (file: "umbriel/wallpapers/${name}/${file}") files) (path: {
      source = config.lib.file.mkOutOfStoreSymlink "${wallpaperDir}/${baseNameOf path}";
    })
  ) collections;

  # Noctalia handles shuffling, pause and fullscreen. Only change the source here.
  systemd.user.services.wallpaper-collection = {
    Unit.Description = "Select the Noctalia wallpaper collection for local time";
    Service = {
      Type = "oneshot";
      ExecStart = chooseCollection;
    };
  };
  systemd.user.timers.wallpaper-collection = {
    Unit.Description = "Update wallpaper collection at time boundaries";
    Timer = {
      OnCalendar = "*-*-* 00,06,10,14,17,20,22:00:00";
      OnStartupSec = "30s";
      OnUnitActiveSec = "30min"; # Catch a late shell start or resume.
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };

  programs.noctalia.settings.wallpaper = {
    automation = {
      enabled = true;
      interval_seconds = 1800;
      order = "random";
      pause_on_fullscreen = true;
    };
    transition = [ "fade" ];
    transition_duration = 750.0;
  };
}
