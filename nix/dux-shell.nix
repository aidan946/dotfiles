{
  config,
  lib,
  machine,
  wallpapers,
  pkgs,
  mmsg,
  radius,
  innerGap,
  outerGap,
  border,
}:

let
  dms = pkgs.writeShellScript "mango-dms" ''
    export PATH="$PATH:${
      lib.makeBinPath [
        pkgs.matugen
        pkgs.quickshell
      ]
    }"
    exec "$(command -v dms || printf '%s\n' ${pkgs.dux-shell}/bin/dms)" "$@"
  '';

  duxBar = {
    enabled = true;
    position = 0;
    island = true;
    dot = false;
    autoHide = false;
    attachToScreenEdge = false;
    maximizeDetection = false;
    spacing = 8;
    barInsetPadding = outerGap;
    fontScale = 1.05;
    iconScale = 1.0;
    widgetStyle = "segments";
    followInterfaceStyle = false;
    transparency = 0.92;
    widgetFollowInterfaceStyle = false;
    widgetTransparency = 0.92;
    surfaceColor = "default";
    noBackground = false;

    # Reserve the top strip so tiled windows never slide under the island.
    # Dux adds 2px below 40px, giving a 40px face at compact size 38.
    islandPlacement = "edge";
    islandFloating = false;
    islandUseOverlayLayer = false;
    islandOuterGap = outerGap;
    islandCompactThickness = 38;
    islandReserveThickness = outerGap + 40;
    islandNotch = false;
    islandPillShape = true;
    islandPalette = "dim";
    islandExpandedOpacity = 0.96;
    islandSpringStiffness = 640;
    islandSpringDamping = 48;
    islandSpringMass = 1;

    islandHomeLayout = [ "clock" ];
    islandHomeClockDisplay = "both";
    islandHomeCompactTight = false;
    islandInteractionMode = "click";
    islandRouteDash = "island";
    islandDashDefaultTab = "overview";
    islandDashTabs = true;
    islandActivitiesEnabled = true;
    islandSystemOsd = true;
    islandNotificationPopups = false;
    islandNotificationExpand = true;
    islandRouteMedia = "island";
    islandMediaAutoSwitch = false;
    islandMediaControls = true;
    islandMediaClockVisible = true;

    # A section background attaches to the screen edge. Float the pills instead.
    islandSatellitesEnabled = true;
    islandSatellitePosition = "edges";
    islandSatelliteBackground = false;
    leftWidgets = [
      {
        id = "workspaceSwitcher";
        enabled = true;
        dwlShowAllTags = true;
        showWorkspaceIndex = true;
        showWorkspaceApps = false;
        workspaceIndicatorStyle = "pills";
        workspaceIndicatorRoundness = 100;
        workspaceColorMode = "primary";
        workspaceOccupiedColorMode = "none";
        workspaceUnfocusedColorMode = "none";
      }
    ];
    centerWidgets = [ ];
    rightWidgets = [
      "systemTray"
      "notificationButton"
    ]
    ++ lib.optional machine.laptop {
      id = "battery";
      enabled = true;
      showBatteryPercent = true;
    }
    ++ [
      {
        id = "controlCenterButton";
        enabled = true;
        showAudioIcon = true;
        showNetworkIcon = true;
        showBatteryIcon = false;
      }
    ];
  };

  # Dux's overview uses a six-column grid. Keep the calendar and media controls.
  card = id: col: row: w: h: {
    inherit
      id
      col
      row
      w
      h
      ;
  };
  duxSettings = {
    currentThemeName = "dynamic";
    currentThemeCategory = "dynamic";
    runDmsMatugenTemplates = true;
    matugenTemplateGtk = true;
    matugenTemplateMangowc = true;
    matugenTemplateVesktop = true;
    matugenTemplateKitty = false;
    matugenTemplateGhostty = false;
    matugenTemplateFoot = false;
    matugenTemplateAlacritty = false;
    matugenTemplateWezterm = false;

    frameEnabled = false;
    matugenSurfaceTint = "low";
    widgetBackgroundColor = "default";
    # The island clock uses the shell font scale, independent of the bar widgets.
    fontFamily = "Google Sans Flex";
    displayFontFamily = "Google Sans Flex";
    systemTrayIconTintMode = "monochrome";
    fontWeight = 500;
    fontScale = 1.05;
    clockFormat = "24h";
    clockDateFormat = "ddd d MMM";
    radiusMode = "scale";
    radiusStrength = 40;
    lockScreenBlurStrength = 55;
    lockScreenScrimOpacity = 48;
    mangoLayoutGapsOverride = innerGap;
    mangoLayoutGapsOutOverride = outerGap;
    mangoLayoutRadiusOverride = radius;
    mangoLayoutBorderSize = border;
    notificationPopupShadowEnabled = true;
    popupTransparency = 0.96;
    weatherEnabled = true;
    dashCards = [
      (card "clock" 0 0 2 1)
      (card "weather" 2 0 1 1)
      (card "calendar" 0 1 3 3)
      (card "media" 0 4 3 1)
      (
        (card "sysmon" 3 0 3 1)
        // {
          config.metrics = [
            {
              device = "cpu";
              vals = [ "usage" ];
              on = true;
            }
            {
              device = "memory";
              vals = [ "used" ];
              on = true;
            }
          ];
        }
      )
      (card "notifications" 3 1 3 4)
    ];
  };

  # Dux saves settings back to disk. Merge before launch and preserve extra bars.
  prepareDux = pkgs.writeShellScript "prepare-dux" ''
    set -eu
    umask 077
    update() {
      file=$1
      shift
      mkdir -p "$(dirname "$file")"
      tmp=$(mktemp "$file.XXXXXX")
      trap 'rm -f "$tmp"' EXIT
      if [ -s "$file" ]; then
        ${pkgs.jq}/bin/jq -e "$@" "$file" > "$tmp"
      else
        echo '{}' | ${pkgs.jq}/bin/jq -e "$@" > "$tmp"
      fi
      mv "$tmp" "$file"
      trap - EXIT
    }
    update "${config.xdg.configHome}/dms/settings.json" \
      --argjson settings '${builtins.toJSON duxSettings}' \
      --argjson bar '${builtins.toJSON duxBar}' '
        . + $settings |
        .barConfigs |= (
          if length == 0 then [{id:"default", name:"Main Bar", screenPreferences:["all"]}] else . end |
          (map(.id) | index("default") // 0) as $i |
          .[$i] += $bar
        )'
    update "${config.xdg.stateHome}/dms/session.json" '
      .wallpaperCyclingEnabled = false |
      .monitorCyclingSettings |= ((. // {}) | map_values(.enabled = false)) |
      .wallpaperTransition = "fade" |
      .wallpaperTransitionDuration = 600'
  '';

  # Apply Dux colors after existing imports only while the Mango shell runs.
  gtkColors = pkgs.writeShellScript "mango-gtk-colors" ''
    set -eu
    export PATH=${
      lib.makeBinPath [
        pkgs.coreutils
        pkgs.gawk
        pkgs.gnugrep
        pkgs.gnused
      ]
    }
    for dir in ${lib.escapeShellArg config.xdg.configHome}/gtk-{3,4}.0; do
      css="$dir/gtk.css"
      [ ! -L "$css" ] || continue
      if [ "$1" = start ]; then
        mkdir -p "$dir"
        touch "$css"
        grep -qsF 'dank-colors.css' "$css" && continue
        tmp=$(mktemp "$css.XXXXXX")
        trap 'rm -f "$tmp"' EXIT
        # Keep CSS imports above style rules, with Dux after the existing imports.
        awk '
          { lines[NR] = $0 }
          /^[[:space:]]*@(charset|import)[[:space:]]/ { lastImport = NR }
          END {
            for (i = 0; i <= NR; i++) {
              if (i > 0) print lines[i]
              if (i == lastImport) print "@import url(\"dank-colors.css\"); /* dms-mango */"
            }
          }
        ' "$css" > "$tmp"
        chmod --reference="$css" "$tmp"
        mv "$tmp" "$css"
        trap - EXIT
      elif [ -f "$css" ]; then
        sed -i '/dank-colors\.css.*dms-mango/d' "$css"
      fi
    done
  '';

  wallpaper = pkgs.writeShellScript "mango-wallpaper" ''
    set -euo pipefail
    paused="$XDG_RUNTIME_DIR/mango-wallpaper-paused"
    case "$1" in
      toggle)
        if rm "$paused" 2>/dev/null; then state=resumed; else touch "$paused"; state=paused; fi
        exec ${dms} ipc call toast info "Wallpaper rotation $state" ;;
      prev) exec ${dms} ipc call wallpaper prev ;;
      auto)
        [ ! -e "$paused" ] || exit 0
        [ "$(${dms} ipc call lock isLocked)" = false ] || exit 0
        ${mmsg} get all-clients |
          ${pkgs.jq}/bin/jq -e 'all(.clients[]; (.is_visible and .is_fullscreen) | not)' >/dev/null || exit 0 ;;
      next) ;;
      *) exit 2 ;;
    esac
    file=$(${wallpapers.pick} "$(${dms} ipc call wallpaper get)")
    [ -n "$file" ] || exit 0
    result=$(${dms} ipc call wallpaper set "$file")
    if [[ "$result" == ERROR:* ]]; then
      printf '%s\n' "$result" >&2
      exit 1
    fi
  '';
  rotation = wallpapers.schedule {
    name = "mango-wallpaper";
    shellService = "dms-mango.service";
    startDelay = "10s";
    command = "${wallpaper} auto";
  };
in
{
  inherit dms wallpaper;

  homeModule = {
    # The packaged dms.service is wanted by every graphical session, including umbriel's
    # Noctalia one, so run DMS from a mango-only unit instead.
    systemd.user.services = rotation.services // {
      dms-mango = {
        Unit = {
          Description = "Dux Modular Shell for mango";
          PartOf = [ "mango-session.target" ];
          After = [ "mango-session.target" ];
          Before = [ "tray.target" ];
          StartLimitIntervalSec = 60;
          StartLimitBurst = 5;
        };
        Service = {
          Type = "notify";
          NotifyAccess = "main";
          BusName = "org.freedesktop.Notifications";
          ExecStartPre = [
            "${prepareDux}"
            "${gtkColors} start"
          ];
          ExecStopPost = "${gtkColors} stop";
          ExecStart = "${dms} run --session";
          ExecReload = "${pkgs.coreutils}/bin/kill -USR1 $MAINPID";
          Environment = [ "QS_DISABLE_CRASH_HANDLER=1" ];
          Restart = "on-failure";
          RestartSec = 3;
          TimeoutStartSec = 90;
          TimeoutStopSec = 10;
        };
        Install.WantedBy = [ "mango-session.target" ];
      };
    };
    systemd.user.timers = rotation.timers;
  };
}
