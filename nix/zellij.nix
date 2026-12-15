{ lib, pkgs, ... }:

let
  bind = keys: actions: {
    bind = {
      _args = lib.toList keys;
      _children = actions;
    };
  };

  action = name: { ${name} = { }; };
  actionWith = name: arg: { ${name}._args = [ arg ]; };
  mode = actionWith "SwitchToMode";
  # run the actions, then drop back to normal mode
  once = keys: actions: bind keys (actions ++ [ (mode "Normal") ]);

  directions = {
    h = "Left";
    j = "Down";
    k = "Up";
    l = "Right";
  };
  perDirection = f: lib.mapAttrsToList f directions;

  scrolling = [
    (bind [ "q" "Esc" ] [ (action "ScrollToBottom") (mode "Normal") ])
    (bind [ "j" "Down" ] [ (action "ScrollDown") ])
    (bind [ "k" "Up" ] [ (action "ScrollUp") ])
  ];

  bar = name: {
    pane = {
      _props = {
        size = 1;
        borderless = true;
      };
      plugin._props.location = name;
    };
  };
in
{
  programs.zellij = {
    enable = true;

    settings = {
      theme = if pkgs.stdenv.hostPlatform.isLinux then "noctalia" else "catppuccin-mocha";
      show_startup_tips = false;
      mouse_mode = true;
      scroll_buffer_size = 100000;
      ui.pane_frames.rounded_corners = true;

      keybinds = {
        _props.clear-defaults = true;

        shared_except = {
          _args = [ "locked" ];
          _children = [
            (bind "Ctrl s" [ (mode "Tmux") ])
            (bind "Ctrl g" [ (mode "Locked") ])
            (bind "Shift Left" [ (action "GoToPreviousTab") ])
            (bind "Shift Right" [ (action "GoToNextTab") ])
            (bind "Shift Down" [ (action "NewTab") ])
            (bind "Ctrl Alt [" [ (action "GoToPreviousTab") ])
            (bind "Ctrl Alt ]" [ (action "GoToNextTab") ])
          ]
          ++ perDirection (key: dir: bind "Alt ${key}" [ (actionWith "MoveFocus" dir) ]);
        };

        locked._children = [ (bind "Ctrl g" [ (mode "Normal") ]) ];

        tmux._children = [
          (once "Ctrl s" [ (actionWith "Write" 19) ])
          (bind "Esc" [ (mode "Normal") ])

          (once [ "-" "\"" ] [ (actionWith "NewPane" "Down") ])
          (once [ "|" "%" ] [ (actionWith "NewPane" "Right") ])
          (once "z" [ (action "ToggleFocusFullscreen") ])
          (once "f" [ (action "ToggleFloatingPanes") ])
          (once "x" [ (action "CloseFocus") ])

          (once "c" [ (action "NewTab") ])
          (once "n" [ (action "GoToNextTab") ])
          (once "p" [ (action "GoToPreviousTab") ])
          (once "<" [ (actionWith "MoveTab" "Left") ])
          (once ">" [ (actionWith "MoveTab" "Right") ])
          (bind "," [
            (mode "RenameTab")
            (actionWith "TabNameInput" 0)
          ])
          (once "&" [ (action "CloseTab") ])

          (bind "[" [ (mode "Scroll") ])
          (bind "d" [ (action "Detach") ])
          (once
            [ "s" "w" ]
            [
              {
                LaunchOrFocusPlugin = {
                  _args = [ "session-manager" ];
                  floating = true;
                  move_to_focused_tab = true;
                };
              }
            ]
          )
        ]
        ++ perDirection (key: dir: once key [ (actionWith "MoveFocus" dir) ])
        ++ perDirection (key: dir: bind (lib.toUpper key) [ (actionWith "Resize" "Increase ${dir}") ])
        ++ map (n: once (toString n) [ (actionWith "GoToTab" n) ]) (lib.range 1 9);

        # vi-style copy/scroll mode
        scroll._children = scrolling ++ [
          (bind "Ctrl d" [ (action "HalfPageScrollDown") ])
          (bind "Ctrl u" [ (action "HalfPageScrollUp") ])
          (bind "/" [
            (mode "EnterSearch")
            (actionWith "SearchInput" 0)
          ])
          (once "e" [ (action "EditScrollback") ])
        ];
        search._children = scrolling ++ [
          (bind "n" [ (actionWith "Search" "down") ])
          (bind "N" [ (actionWith "Search" "up") ])
        ];
        entersearch._children = [
          (bind "Enter" [ (mode "Search") ])
          (bind "Esc" [ (mode "Scroll") ])
        ];
        renametab._children = [
          (bind "Enter" [ (mode "Normal") ])
          (once "Esc" [ (action "UndoRenameTab") ])
        ];
      };
    };

    layouts.default.layout._children = [
      (bar "compact-bar")
      { pane = { }; }
      (bar "status-bar")
    ];
  };
}
