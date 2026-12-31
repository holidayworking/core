{ inputs, ... }:
{
  flake-file.inputs = {
    luciole.url = "github:noctalia-dev/luciole/cachix";
    umbriel.url = "github:noctalia-dev/umbriel/cachix";
  };

  den.aspects.desktop = {
    nixos =
      { config, ... }:
      {
        imports = [
          inputs.luciole.nixosModules.default
          inputs.umbriel.nixosModules.default
        ];

        home-manager.sharedModules = [
          inputs.umbriel.homeModules.default
          (
            { pkgs, config, ... }:
            {
              home.pointerCursor = {
                enable = true;
                package = pkgs.adwaita-icon-theme;
                gtk.enable = true;
                name = "Adwaita";
                size = 24;
              };

              programs = {
                noctalia = {
                  enable = true;

                  settings = {
                    bar.default = {
                      end = [
                        "tray"
                        "clipboard"
                        "battery"
                        "network"
                        "control-center"
                        "session"
                      ];

                      margin_ends = 0;

                      start = [ "workspaces" ];
                    };

                    dock = {
                      enabled = true;

                      pinned = [
                        "com.anthropic.Claude"
                        "slacky"
                        "md.obsidian.Obsidian"
                        "google-chrome"
                        "com.mitchellh.ghostty"
                      ];
                    };

                    shell = {
                      polkit_agent = true;
                      setup_wizard_enabled = false;
                    };

                    widget = {
                      battery.show_label = false;
                      control-center.glyph = "adjustments-horizontal";
                      network.show_label = false;
                    };
                  };
                };

                umbriel = {
                  enable = true;

                  settings = {
                    general.show_cheatsheet = false;

                    input.cursor = {
                      inherit (config.home.pointerCursor) size;
                      theme = config.home.pointerCursor.name;
                    };

                    keybinds = {
                      "Ctrl+1" = "workspace-switch 1";
                      "Mod+Ctrl+F" = "window-toggle-fullscreen";
                      "Mod+Ctrl+Q" = "spawn noctalia msg session lock";
                      "Mod+Q" = "window-close";
                      "Mod+Shift+3" = "spawn noctalia msg screenshot-fullscreen";
                      "Mod+Shift+4" = "spawn noctalia msg screenshot-region";
                      "Mod+Shift+5" = "spawn noctalia msg screenshot-window";
                      "Mod+Shift+Q" = "spawn noctalia msg session logout";
                      "Mod+Shift+Tab" = "spawn noctalia msg window-switcher hold all reverse";
                      "Mod+Space" = "spawn noctalia msg panel-toggle launcher";
                      "Mod+Tab" = "spawn noctalia msg window-switcher hold all";

                      XF86AudioLowerVolume = {
                        action = "spawn noctalia msg volume-down";
                        allow_when_locked = true;
                      };

                      XF86AudioMute = {
                        action = "spawn noctalia msg volume-mute";
                        allow_when_locked = true;
                        repeat = false;
                      };

                      XF86AudioNext = {
                        action = "spawn noctalia msg media next";
                        allow_when_locked = true;
                      };

                      XF86AudioPlay = {
                        action = "spawn noctalia msg media toggle";
                        allow_when_locked = true;
                        repeat = false;
                      };

                      XF86AudioPrev = {
                        action = "spawn noctalia msg media previous";
                        allow_when_locked = true;
                      };

                      XF86AudioRaiseVolume = {
                        action = "spawn noctalia msg volume-up";
                        allow_when_locked = true;
                      };

                      XF86LaunchA = "overview-toggle";

                      XF86MonBrightnessDown = {
                        action = "spawn noctalia msg brightness-down";
                        allow_when_locked = true;
                      };

                      XF86MonBrightnessUp = {
                        action = "spawn noctalia msg brightness-up";
                        allow_when_locked = true;
                      };

                      XF86Search = "spawn noctalia msg panel-toggle launcher";
                      XF86Sleep = "spawn noctalia msg notification-dnd-toggle";
                    };

                    layout.mode = "stacking";

                    # Later rules win, so this catch-all only covers apps without their own workspace.
                    window_rule = [
                      { default_workspace = "1"; }

                      {
                        default_focused = false;
                        default_fullscreen = true;
                        default_workspace = "2";
                        match.app_id = "^md\\.obsidian\\.Obsidian$";
                      }

                      {
                        default_fullscreen = true;
                        default_workspace = "3";
                        # Let a click on its notification bring it to the front.
                        focus_on_activate = true;
                        match.app_id = "^com\\.mitchellh\\.ghostty$";
                      }
                    ];

                    workspace = [
                      { name = "1"; }
                      { name = "2"; }
                      { name = "3"; }
                    ];
                  };
                };
              };

              xdg = {
                # The window rule above sends it to workspace 2 without taking focus.
                autostart = {
                  enable = true;

                  entries = [
                    "${config.programs.obsidian.package}/share/applications/md.obsidian.Obsidian.desktop"
                  ];
                };

                userDirs = {
                  enable = true;
                  createDirectories = true;
                  setSessionVariables = false;
                };
              };
            }
          )
        ];

        nix.settings = {
          extra-substituters = [ "https://noctalia.cachix.org" ];

          extra-trusted-public-keys = [
            "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
          ];
        };

        programs = {
          luciole.enable = true;

          noctalia = {
            enable = true;
            recommendedServices.enable = true;
            systemd.enable = true;
          };

          umbriel.enable = true;
        };

        services = {
          displayManager.noctalia-greeter.enable = true;
          # Luciole needs GVfs for Trash and remote folders.
          gvfs.enable = true;
          # XF86Sleep toggles DND in umbriel; GNOME used to keep logind from suspending on it.
          logind.settings.Login.HandleSuspendKey = "ignore";
          oo7.enable = true;
        };

        # umbriel-portals.conf already prefers Luciole's FileChooser over GTK's.
        xdg.portal.extraPortals = [ config.programs.luciole.package ];
      };
  };
}
